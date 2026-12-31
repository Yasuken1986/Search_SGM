#!/usr/bin/env bash
# =============================================================================
# sync_sgm.sh — Archivador controlado GitHub -> GitLab (SGM)
# =============================================================================
# Versión: 2.1
#
# Flujo admitido: GitHub (desarrollo) -> GitLab (archivo de proyectos terminados).
# No implementa sincronización bidireccional. No publica en GitHub.
#
# Seguridad:
#   * Autoriza cada repositorio con sus URL exactas de origen y destino.
#   * Valida nombres, remotos, ramas y URLs antes de operar.
#   * Comprueba las URLs efectivas: rechaza insteadOf/pushInsteadOf que las desvíen.
#   * Exige al menos una ruta --path; nunca archiva el repositorio completo por omisión.
#   * Detecta cambios locales y divergencias; no fusiona ni sobrescribe ramas.
#   * Prohibidos push --force, reset --hard y operaciones destructivas.
#   * dry-run, confirmación explícita y verificación real del resultado.
#   * Registro de operaciones, manejo de interrupciones y limpieza temporal.
#
# Compatible con Android/Termux (bash + git + tar + coreutils).
# =============================================================================
set -u
set -o pipefail
set -f

# No heredar la selección de repositorio/objetos del entorno; se conserva la
# configuración Git necesaria para detectar reescrituras y autenticarse.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY \
  GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_NAMESPACE GIT_COMMON_DIR

PROGRAMA="sync_sgm.sh"
VERSION="2.1"

# Configuración por entorno; las pruebas pueden usar directorios temporales.
WORK_DIR="${SGM_WORK_DIR:-/storage/emulated/0/Download/GitHub Store/lab_sgm}"
GITHUB_HOST="${SGM_GITHUB_HOST:-github.com}"
GITLAB_HOST="${SGM_GITLAB_HOST:-gitlab.com}"
ORIGIN_REMOTE="${SGM_ORIGIN_REMOTE:-origin}"
GITLAB_REMOTE="${SGM_GITLAB_REMOTE:-gitlab}"
SOURCE_BRANCH="${SGM_SOURCE_BRANCH:-main}"
TARGET_BRANCH="${SGM_TARGET_BRANCH:-main}"
# Formato de cada entrada: nombre|URL_GitHub|URL_GitLab
# Las entradas se separan por espacios o saltos de línea.
ALLOWED_REPOS="${SGM_ALLOWED_REPOS:-}"
LOG_FILE="${SGM_LOG_FILE:-$WORK_DIR/sync_sgm.log}"
GIT_USER="${SGM_GIT_USER:-SGM Archiver}"
GIT_EMAIL="${SGM_GIT_EMAIL:-sgm-archive@localhost}"

# No hay exclusiones automáticas: el contenido se limita a las rutas --path.
TMP_ROOT=""
INCLUDE_PATHS=()
CHECK_REMOTE="sgm-url-check-$$"
GIT_CHECK_CMD=()

# --------------------------------- Registro ---------------------------------
log() {
  local nivel="$1"
  shift
  local line
  line="[$(date '+%Y-%m-%d %H:%M:%S')] [$nivel] $*"
  if ! printf '%s\n' "$line" >> "$LOG_FILE" 2>/dev/null; then
    printf '%s\n' "$line" >&2
    return 1
  fi
  printf '%s\n' "$line"
}

die() {
  log FAIL "$*" || true
  exit 1
}

# No registrar salida bruta de Git: una URL reescrita o un helper podría incluir
# credenciales. Se conserva el estado de la operación mediante los mensajes de registro.
registrar_salida_git() {
  local archivo="$1"
  if [ -s "$archivo" ]; then
    printf '%s\n' '--- detalle de Git omitido para proteger credenciales ---' >> "$LOG_FILE" 2>/dev/null || true
    printf '%s\n' 'Detalle de Git omitido para proteger credenciales.' >&2
  fi
}

# Conservar autenticación y reglas url.* locales para validarlas en el contexto
# temporal, incluidas las heredadas por include.path. Los valores se copian sin
# imprimirlos; no se copian pushurl.
copiar_config_local_segura() {
  local archivo="$TMP_ROOT/auth-config" entrada clave valor
  git -C "$REPO_ROOT" config --local --includes --null --get-regexp '^(credential|http)\.|^core\.sshcommand$|^url\.' \
    >"$archivo" 2>/dev/null || true
  while IFS= read -r -d '' entrada; do
    case "$entrada" in
      *$'\n'*) clave="${entrada%%$'\n'*}"; valor="${entrada#*$'\n'}" ;;
      *) clave="$entrada"; valor="true" ;;
    esac
    git --git-dir="$GIT_DIR" config --add "$clave" "$valor" >/dev/null 2>&1 \
      || die "No se pudo conservar la configuración local temporal."
  done < "$archivo"
}

limpiar() {
  local rc=$?
  trap - EXIT INT TERM
  # TMP_ROOT siempre lo crea mktemp; nunca se borra el repositorio de trabajo.
  # Git crea objetos de solo lectura: redirigir stdin evita que rm pida
  # confirmación en Termux y deje el proceso esperando una respuesta.
  if [ -n "${TMP_ROOT:-}" ] && [ -d "$TMP_ROOT" ]; then
    if ! rm -r -- "$TMP_ROOT" </dev/null; then
      log WARN "No se pudo limpiar el directorio temporal $TMP_ROOT; revise los permisos." || true
    fi
  fi
  if [ "$rc" -ne 0 ]; then
    log FAIL "Proceso terminado con código $rc; revisa el registro." || true
  fi
  exit "$rc"
}
trap limpiar EXIT
trap 'log FAIL "Interrupción INT. El destino puede estar parcialmente actualizado; verifícalo antes de reintentar." || true; exit 130' INT
trap 'log FAIL "Interrupción TERM. El destino puede estar parcialmente actualizado; verifícalo antes de reintentar." || true; exit 143' TERM

# ------------------------------- Validaciones -------------------------------
repo_valido() {
  local valor="$1"
  [[ "$valor" =~ ^[A-Za-z0-9._-]+$ ]] || return 1
  [ "$valor" != "." ] && [ "$valor" != ".." ] && [[ "$valor" != -* ]]
}

remoto_valido() {
  local valor="$1"
  [[ "$valor" =~ ^[A-Za-z0-9._-]+$ ]] || return 1
  [[ "$valor" != -* ]]
}

rama_valida() {
  local valor="$1"
  [ -n "$valor" ] || return 1
  case "$valor" in
    HEAD|refs/*|-*|*..*|*'@{'*|*\\*|*' '*|*$'\t'*|*$'\n'*) return 1 ;;
  esac
  git check-ref-format --branch "$valor" >/dev/null 2>&1
}

ruta_valida() {
  local valor="$1"
  # No se admiten rutas absolutas, componentes . o .., metacaracteres de pathspec,
  # separadores ambiguos, caracteres de control ni nombres reservados.
  case "$valor" in
    ""|.|..|/*|*/|*//*|./*|*/./*|*/./|*/.|../*|*/../*|*/..) return 1 ;;
  esac
  case "$valor" in
    *':'*|*\\*|*'*'*|*'?'*|*'['*|*']'*) return 1 ;;
  esac
  case "$valor" in
    -*|'!'*|.git|.git/*|*/.git|*/.git/*|.svn|.svn/*|*/.svn|*/.svn/*) return 1 ;;
  esac
  if [[ "$valor" =~ [[:cntrl:]] ]]; then
    return 1
  fi
  case "${valor,,}" in
    sgm_origen.txt|sgm_origen.txt/*) return 1 ;;
  esac
  return 0
}

# Dos selecciones idénticas o una contenida en otra son ambiguas. La comparación
# sin mayúsculas también evita colisiones en sistemas de archivos que no distinguen mayúsculas.
rutas_ambiguas() {
  local a="${1,,}" b="${2,,}"
  [ "$a" = "$b" ] && return 0
  case "$a" in "$b"/*) return 0 ;; esac
  case "$b" in "$a"/*) return 0 ;; esac
  return 1
}

ruta_cubierta() {
  local archivo="$1" ruta
  for ruta in "${INCLUDE_PATHS[@]}"; do
    [ "$archivo" = "$ruta" ] && return 0
    case "$archivo" in "$ruta"/*) return 0 ;; esac
  done
  return 1
}

sha_valido() {
  local valor="$1"
  [ "${#valor}" -eq 40 ] || [ "${#valor}" -eq 64 ] || return 1
  case "$valor" in
    *[!0-9a-fA-F]*) return 1 ;;
  esac
  return 0
}

# Solo HTTPS, SSH o el formato scp-like git@host:ruta. El host debe coincidir
# exactamente; no se aceptan credenciales, consultas ni fragmentos en la URL.
url_valida() {
  local url="$1" esperado="$2"
  local resto authority path host
  [ -n "$url" ] || return 1
  case "$url" in
    *[[:space:]]*|*'?'*|*'#'*|*\\*) return 1 ;;
  esac
  case "$esperado" in
    ""|*/*|*'@'*|*[[:space:]]*) return 1 ;;
  esac

  case "$url" in
    https://*)
      resto="${url#https://}"
      authority="${resto%%/*}"
      [ "$resto" != "$authority" ] || return 1
      path="${resto#*/}"
      [ -n "$path" ] || return 1
      case "$authority" in ""|*@*) return 1 ;; esac
      host="$authority"
      ;;
    ssh://*)
      resto="${url#ssh://}"
      authority="${resto%%/*}"
      [ "$resto" != "$authority" ] || return 1
      path="${resto#*/}"
      [ -n "$path" ] || return 1
      case "$authority" in git@*) host="${authority#git@}" ;; *) return 1 ;; esac
      ;;
    git@*:*)
      authority="${url%%:*}"
      path="${url#*:}"
      [ "$authority" != "$url" ] && [ -n "$path" ] || return 1
      case "$authority" in git@*) host="${authority#git@}" ;; *) return 1 ;; esac
      ;;
    *) return 1 ;;
  esac

  [ "${host,,}" = "${esperado,,}" ] || return 1
  case "/$path/" in
    *"/../"*|*"/./"*|*"//"*) return 1 ;;
  esac
  return 0
}

# Estas consultas resuelven las reescrituras de Git sin contactar el servidor.
# No se imprime la URL resultante si difiere: podría contener credenciales.
comprobar_url_efectiva() {
  local url="$1" etiqueta="$2" remoto="${3:-}" efectivo
  if ! efectivo="$("${GIT_CHECK_CMD[@]}" ls-remote --get-url "$url" 2>/dev/null)"; then
    die "No se pudo resolver la URL efectiva de $etiqueta; se detiene antes de publicar."
  fi
  if [ "$efectivo" != "$url" ]; then
    die "Git reescribe la URL de $etiqueta (insteadOf); la URL efectiva no coincide con la autorizada."
  fi
  # Solo el destino se publica. Si se indica un remoto, se comprueba también
  # la URL de push con las reglas pushInsteadOf aplicables.
  if [ -n "$remoto" ]; then
    if ! efectivo="$("${GIT_CHECK_CMD[@]}" remote get-url --push "$remoto" 2>/dev/null)"; then
      die "No se pudo resolver la URL efectiva de push de $etiqueta; se detiene antes de publicar."
    fi
    if [ "$efectivo" != "$url" ]; then
      die "Git reescribe la URL de push de $etiqueta (insteadOf/pushInsteadOf); no coincide con la autorizada."
    fi
  fi
}

# --------------------------------- Argumentos --------------------------------
DRY_RUN=0
ASSUME_YES=0
UPDATE=0
REPO=""
GITLAB_PROJECT=""
MOSTRAR_AYUDA=0

uso() {
  cat <<'USO'
Uso: sync_sgm.sh --repo <nombre> [opciones]

Obligatorio:
  --repo <nombre>          Repositorio local autorizado.

Opciones:
  --source-branch <rama>   Rama de origen en GitHub (defecto: main).
  --target-branch <rama>   Rama de archivo en GitLab (defecto: main).
  --gitlab-project <ruta>  Proyecto de GitLab solo para el registro (opcional).
  --path <ruta>            Obligatoria; indicar al menos una. Repetir para varias.
                           Las rutas son relativas a la raíz del commit de origen.
  --update                 Permite añadir un commit sobre una rama de archivo SGM
                           existente. Exige fast-forward; nunca fuerza.
  --dry-run                Prepara y valida el plan, pero no publica nada.
  --yes                    Confirma la publicación sin preguntar (automatización).
  --help                   Muestra esta ayuda.

Autorización (obligatoria):
  SGM_ALLOWED_REPOS='nombre|https://github.com/owner/repo.git|https://gitlab.com/group/repo.git'
  Separar varias autorizaciones con espacios o saltos de línea. Las URL de los
  remotos locales deben coincidir exactamente con las autorizadas.

Otras variables:
  SGM_WORK_DIR, SGM_GITHUB_HOST, SGM_GITLAB_HOST, SGM_ORIGIN_REMOTE,
  SGM_GITLAB_REMOTE, SGM_SOURCE_BRANCH, SGM_TARGET_BRANCH, SGM_LOG_FILE,
  SGM_GIT_USER, SGM_GIT_EMAIL

Ejemplo:
  SGM_ALLOWED_REPOS='lab_sgm|https://github.com/owner/lab_sgm.git|https://gitlab.com/group/lab_sgm.git' \
    sync_sgm.sh --repo lab_sgm --path docs --dry-run
USO
}

while [ $# -gt 0 ]; do
  case "$1" in
    --repo)
      [ $# -ge 2 ] || die "Falta el valor de --repo"
      REPO="$2"; shift 2 ;;
    --source-branch)
      [ $# -ge 2 ] || die "Falta el valor de --source-branch"
      SOURCE_BRANCH="$2"; shift 2 ;;
    --target-branch)
      [ $# -ge 2 ] || die "Falta el valor de --target-branch"
      TARGET_BRANCH="$2"; shift 2 ;;
    --gitlab-project)
      [ $# -ge 2 ] || die "Falta el valor de --gitlab-project"
      GITLAB_PROJECT="$2"; shift 2 ;;
    --path)
      [ $# -ge 2 ] || die "Falta el valor de --path"
      INCLUDE_PATHS+=("$2"); shift 2 ;;
    --update)  UPDATE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --yes)     ASSUME_YES=1; shift ;;
    --help|-h) MOSTRAR_AYUDA=1; shift ;;
    *)         die "Opción desconocida: $1" ;;
  esac
done

if [ "$MOSTRAR_AYUDA" -eq 1 ]; then
  uso
  exit 0
fi

# --------------------------- Configuración inicial ---------------------------
[ -n "$REPO" ] || { uso >&2; die "Debe indicarse --repo."; }
repo_valido "$REPO" || die "Nombre de repositorio no válido: '$REPO'."
remoto_valido "$ORIGIN_REMOTE" || die "Nombre de remoto de origen no válido."
remoto_valido "$GITLAB_REMOTE" || die "Nombre de remoto de destino no válido."
[ "$ORIGIN_REMOTE" != "$GITLAB_REMOTE" ] || die "Los remotos de origen y destino deben ser diferentes."
rama_valida "$SOURCE_BRANCH" || die "Rama de origen no válida: '$SOURCE_BRANCH'."
rama_valida "$TARGET_BRANCH" || die "Rama de destino no válida: '$TARGET_BRANCH'."
case "$GITLAB_PROJECT" in
  *$'\n'*|*$'\r'*|*'|'*) die "El proyecto de GitLab contiene caracteres no permitidos." ;;
esac
if [ "${#INCLUDE_PATHS[@]}" -eq 0 ]; then
  die "Debe indicar al menos una ruta con --path; no se archivará el repositorio completo."
fi
for ((i = 0; i < ${#INCLUDE_PATHS[@]}; i++)); do
  ruta="${INCLUDE_PATHS[i]}"
  ruta_valida "$ruta" || die "Ruta de archivo no válida o ambigua: '$ruta'."
  for ((j = i + 1; j < ${#INCLUDE_PATHS[@]}; j++)); do
    if rutas_ambiguas "$ruta" "${INCLUDE_PATHS[j]}"; then
      die "Las rutas --path se solapan o están duplicadas; revise la selección."
    fi
  done
done

[ -d "$WORK_DIR" ] || die "El directorio de trabajo no existe: $WORK_DIR."
if ! mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || ! : >> "$LOG_FILE" 2>/dev/null; then
  printf 'ERROR: no se puede escribir el registro: %s\n' "$LOG_FILE" >&2
  exit 1
fi

# Autorización exacta: nombre + URL de GitHub + URL de GitLab.
EXPECTED_ORIGIN_URL=""
EXPECTED_GITLAB_URL=""
AUTORIZACION_ENCONTRADA=0
for entrada in $ALLOWED_REPOS; do
  nombre=""; origen_esperado=""; destino_esperado=""; resto=""
  IFS='|' read -r nombre origen_esperado destino_esperado resto <<< "$entrada"
  if [ "$nombre" = "$REPO" ]; then
    [ "$AUTORIZACION_ENCONTRADA" -eq 0 ] || die "Autorización duplicada para '$REPO'."
    [ -n "$origen_esperado" ] && [ -n "$destino_esperado" ] && [ -z "$resto" ] \
      || die "Autorización mal formada para '$REPO'; use nombre|URL_GitHub|URL_GitLab."
    EXPECTED_ORIGIN_URL="$origen_esperado"
    EXPECTED_GITLAB_URL="$destino_esperado"
    AUTORIZACION_ENCONTRADA=1
  fi
done
[ "$AUTORIZACION_ENCONTRADA" -eq 1 ] \
  || die "Repositorio no autorizado: '$REPO'. Configure SGM_ALLOWED_REPOS explícitamente."

# --------------------------------- Repositorio -------------------------------
cd "$WORK_DIR" || die "No se puede entrar en $WORK_DIR."
[ -d "$REPO" ] || die "La carpeta del repositorio no existe: $WORK_DIR/$REPO."
REPO_CAMINO="$(cd "$WORK_DIR/$REPO" 2>/dev/null && pwd -P)" || die "No se puede resolver $WORK_DIR/$REPO."
REPO_ROOT="$(cd "$REPO_CAMINO" 2>/dev/null && git rev-parse --show-toplevel 2>/dev/null)" \
  || die "'$REPO' no es un repositorio Git válido."
REPO_ROOT="$(cd "$REPO_ROOT" 2>/dev/null && pwd -P)" || die "No se puede resolver la raíz del repositorio."
[ "$REPO_ROOT" = "$REPO_CAMINO" ] \
  || die "La carpeta '$REPO' no es la raíz del repositorio Git; no se operará en otra carpeta."
[ "$(git -C "$REPO_ROOT" rev-parse --is-inside-work-tree 2>/dev/null)" = "true" ] \
  || die "'$REPO' no es un repositorio Git de trabajo."

# Leer la configuración local sin pasar por remote get-url, que aplica insteadOf.
origin_url="$(git -C "$REPO_ROOT" config --local --includes --get-all "remote.$ORIGIN_REMOTE.url" 2>/dev/null || true)"
gitlab_url="$(git -C "$REPO_ROOT" config --local --includes --get-all "remote.$GITLAB_REMOTE.url" 2>/dev/null || true)"
gitlab_pushurl_rc=0
gitlab_pushurl="$(git -C "$REPO_ROOT" config --local --includes --get-all "remote.$GITLAB_REMOTE.pushurl" 2>/dev/null)" \
  || gitlab_pushurl_rc=$?
[ -n "$origin_url" ] || die "El remoto '$ORIGIN_REMOTE' no existe o no tiene URL."
[ -n "$gitlab_url" ] || die "El remoto '$GITLAB_REMOTE' no existe o no tiene URL."
url_valida "$origin_url" "$GITHUB_HOST" \
  || die "URL de origen no válida o host incorrecto."
url_valida "$gitlab_url" "$GITLAB_HOST" \
  || die "URL de destino no válida o host incorrecto."
[ "$origin_url" = "$EXPECTED_ORIGIN_URL" ] \
  || die "El remoto de origen no coincide con la URL autorizada para '$REPO'."
[ "$gitlab_url" = "$EXPECTED_GITLAB_URL" ] \
  || die "El remoto de destino no coincide con la URL autorizada para '$REPO'; no se publicará."
if [ "$gitlab_pushurl_rc" -eq 0 ]; then
  [ "$gitlab_pushurl" = "$gitlab_url" ] \
    || die "El remoto de destino tiene un pushurl distinto o vacío; no se publicará."
elif [ "$gitlab_pushurl_rc" -ne 1 ]; then
  die "No se pudo leer el pushurl del destino; se detiene la operación."
fi

# Comprobar la lectura en el repositorio local; el push se valida en el contexto
# temporal que se prepara a continuación.
GIT_CHECK_CMD=(git -C "$REPO_ROOT")
comprobar_url_efectiva "$origin_url" "origen"
comprobar_url_efectiva "$gitlab_url" "destino"

# ------------------------- Repositorio temporal ------------------------------
# Preparar el contexto de publicación antes de cualquier consulta remota. Así una
# reescritura de push se rechaza antes de consultar el origen o el destino.
TMP_ROOT="$(mktemp -d 2>/dev/null)" || die "No se pudo crear el directorio temporal."
GIT_DIR="$TMP_ROOT/repo.git"
SNAPSHOT="$TMP_ROOT/snapshot"
INDEX_FILE="$TMP_ROOT/index"
mkdir -p "$SNAPSHOT" || die "No se pudo crear el área temporal."
git init -q --bare "$GIT_DIR" || die "No se pudo inicializar el repositorio temporal."
git --git-dir="$GIT_DIR" config user.name "$GIT_USER" || die "No se pudo configurar el autor temporal."
git --git-dir="$GIT_DIR" config user.email "$GIT_EMAIL" || die "No se pudo configurar el correo temporal."
copiar_config_local_segura
git --git-dir="$GIT_DIR" remote add "$ORIGIN_REMOTE" "$origin_url" || die "No se pudo registrar el origen temporal."
git --git-dir="$GIT_DIR" remote add "$GITLAB_REMOTE" "$gitlab_url" || die "No se pudo registrar el destino temporal."
# Este remoto temporal no tiene pushurl: se usa tanto para comprobar la URL de
# push como para publicar, de modo que Git resuelva ambas operaciones igual.
git --git-dir="$GIT_DIR" remote add "$CHECK_REMOTE" "$gitlab_url" || die "No se pudo registrar el remoto temporal de push."
check_pushurl_rc=0
git --git-dir="$GIT_DIR" config --includes --get-all "remote.$CHECK_REMOTE.pushurl" >/dev/null 2>&1 \
  || check_pushurl_rc=$?
if [ "$check_pushurl_rc" -eq 0 ]; then
  die "No se pudo aislar el pushurl del remoto temporal de push; se detiene la operación."
elif [ "$check_pushurl_rc" -ne 1 ]; then
  die "No se pudo comprobar el pushurl del remoto temporal; se detiene la operación."
fi

# El repositorio temporal no hereda automáticamente la configuración local del
# origen. La copia segura anterior y la configuración global/entorno se validan
# en este contexto antes de cualquier consulta remota.
GIT_CHECK_CMD=(git --git-dir="$GIT_DIR")
comprobar_url_efectiva "$origin_url" "origen temporal"
comprobar_url_efectiva "$gitlab_url" "destino temporal" "$CHECK_REMOTE"

log INFO "Repositorio autorizado: $REPO"
log INFO "Origen validado: $ORIGIN_REMOTE"
log INFO "Destino validado: $GITLAB_REMOTE"
log INFO "Ramas: origen=$SOURCE_BRANCH destino=$TARGET_BRANCH"
log INFO "Etiquetas: no se copian; solo se archiva una rama y un commit."
log INFO "Contenido: únicamente las rutas explícitas --path."

# ------------------------- Cambios locales y ramas ---------------------------
if ! status_local="$(git -C "$REPO_ROOT" status --porcelain --untracked-files=all 2>&1)"; then
  die "No se pudo comprobar el estado local: $status_local"
fi
[ -z "$status_local" ] \
  || die "Hay cambios locales sin confirmar. Confirma o revisalos manualmente antes de archivar."

if ! source_listing="$(git -C "$REPO_ROOT" ls-remote "$origin_url" "refs/heads/$SOURCE_BRANCH" 2>&1)"; then
  die "No se pudo consultar la rama de origen; no se publicó nada."
fi
source_sha="$(printf '%s\n' "$source_listing" | awk 'NR == 1 {print $1}')"
sha_valido "$source_sha" \
  || die "La rama de origen '$SOURCE_BRANCH' no existe en GitHub o no devolvió un commit válido."

if ! destino_listing="$(git -C "$REPO_ROOT" ls-remote "$gitlab_url" "refs/heads/$TARGET_BRANCH" 2>&1)"; then
  die "No se pudo consultar la rama de destino; no se publicó nada."
fi
target_sha=""
if [ -n "$destino_listing" ]; then
  target_sha="$(printf '%s\n' "$destino_listing" | awk 'NR == 1 {print $1}')"
  sha_valido "$target_sha" || die "GitLab devolvió un commit de destino no válido."
fi

if [ -n "$target_sha" ] && [ "$UPDATE" -eq 0 ]; then
  die "La rama de destino '$TARGET_BRANCH' ya existe. No se sobrescribe; usa otra rama o revisa --update."
fi
if [ -z "$target_sha" ] && [ "$UPDATE" -eq 1 ]; then
  die "--update requiere que la rama de destino ya exista."
fi

local_source_sha="$(git -C "$REPO_ROOT" rev-parse --verify "refs/heads/$SOURCE_BRANCH" 2>/dev/null || true)"
if [ -n "$local_source_sha" ] && [ "$local_source_sha" != "$source_sha" ]; then
  die "La rama local '$SOURCE_BRANCH' difiere de GitHub. Revisa la divergencia manualmente; no se archiva."
fi
log INFO "Commit de origen verificado en GitHub: $source_sha"
if [ -n "$target_sha" ]; then
  log INFO "Rama de destino existente: $target_sha"
else
  log INFO "La rama de destino no existe; se creará una nueva."
fi

if ! git --git-dir="$GIT_DIR" fetch --no-tags --no-recurse-submodules --quiet "$origin_url" "refs/heads/$SOURCE_BRANCH" >"$TMP_ROOT/fetch-origin.log" 2>&1; then
  registrar_salida_git "$TMP_ROOT/fetch-origin.log"
  die "No se pudo obtener el commit de origen; no se publicó nada."
fi
fetched_source="$(git --git-dir="$GIT_DIR" rev-parse FETCH_HEAD 2>/dev/null || true)"
[ "$fetched_source" = "$source_sha" ] \
  || die "GitHub cambió durante la lectura; reintenta para evitar archivar un commit inesperado."

# Cada selección debe existir en el commit remoto, no solo en el worktree local.
for ruta in "${INCLUDE_PATHS[@]}"; do
  if ! git --git-dir="$GIT_DIR" cat-file -e "$source_sha:$ruta" 2>/dev/null; then
    die "La ruta seleccionada no existe en el commit remoto: '$ruta'."
  fi
done

# Si el destino ya es un archivo SGM, validar procedencia antes de --update.
if [ -n "$target_sha" ]; then
  if ! git --git-dir="$GIT_DIR" fetch --no-tags --no-recurse-submodules --quiet "$gitlab_url" "refs/heads/$TARGET_BRANCH" >"$TMP_ROOT/fetch-target.log" 2>&1; then
    registrar_salida_git "$TMP_ROOT/fetch-target.log"
    die "No se pudo obtener el destino para --update; no se publicó nada."
  fi
  fetched_target="$(git --git-dir="$GIT_DIR" rev-parse FETCH_HEAD 2>/dev/null || true)"
  [ "$fetched_target" = "$target_sha" ] \
    || die "El destino cambió durante la lectura; no se publicó nada."

  target_message="$(git --git-dir="$GIT_DIR" log -1 --format=%s "$target_sha" 2>/dev/null || true)"
  case "$target_message" in
    "Archivo SGM:"*) : ;;
    *) die "El HEAD de destino no es un commit de archivo SGM; se rechaza --update para proteger datos manuales." ;;
  esac
  if ! target_meta="$(git --git-dir="$GIT_DIR" show "$target_sha:SGM_ORIGEN.txt" 2>/dev/null)"; then
    die "El destino existente no contiene SGM_ORIGEN.txt; se rechaza --update."
  fi
  meta_valor() {
    printf '%s\n' "$1" | awk -v clave="$2" 'index($0, clave ": ") == 1 {print substr($0, length(clave) + 3); exit}'
  }
  previous_origin="$(meta_valor "$target_meta" origen_repositorio)"
  previous_branch="$(meta_valor "$target_meta" origen_rama)"
  previous_source="$(meta_valor "$target_meta" origen_commit)"
  previous_destination="$(meta_valor "$target_meta" destino_repositorio)"
  previous_target_branch="$(meta_valor "$target_meta" destino_rama)"
  [ "$previous_origin" = "$origin_url" ] && [ "$previous_branch" = "$SOURCE_BRANCH" ] \
    || die "La procedencia del archivo de destino no coincide con el origen solicitado."
  [ "$previous_destination" = "$gitlab_url" ] && [ "$previous_target_branch" = "$TARGET_BRANCH" ] \
    || die "El archivo de destino pertenece a otra URL o rama; se rechaza --update."
  sha_valido "$previous_source" || die "El commit de origen registrado en el destino no es válido."
  if [ "$previous_source" != "$source_sha" ]; then
    git --git-dir="$GIT_DIR" cat-file -e "$previous_source^{commit}" 2>/dev/null \
      || die "No se puede verificar la progresión del origen; revisa el historial manualmente."
    git --git-dir="$GIT_DIR" merge-base --is-ancestor "$previous_source" "$source_sha" \
      || die "Divergencia detectada: el commit de origen ya no desciende del archivo anterior. No se publica."
  fi
  # En una actualización, ningún archivo ajeno a la selección actual puede
  # permanecer en el árbol base. Esto evita conservar contenido no autorizado.
  if ! git --git-dir="$GIT_DIR" ls-tree -r --name-only -z "$target_sha" >"$TMP_ROOT/target-files"; then
    die "No se pudo comprobar el contenido del archivo de destino."
  fi
  # Conservar también las entradas de directorios y los modos reales para la
  # comparación posterior; -r no incluye los directorios por sí solo.
  if ! git --git-dir="$GIT_DIR" ls-tree -r -t -z "$target_sha" >"$TMP_ROOT/target-entries"; then
    die "No se pudieron leer las entradas del árbol de destino."
  fi
  while IFS= read -r -d '' archivo; do
    [ "$archivo" = "SGM_ORIGEN.txt" ] && continue
    if ! ruta_cubierta "$archivo"; then
      die "La selección actual no cubre un archivo existente del destino; se rechaza --update."
    fi
  done < "$TMP_ROOT/target-files"
  log INFO "Archivo SGM existente validado; se creará un commit hijo, sin forzar."
fi

# ------------------------------ Árbol del archivo ----------------------------
# Git archive recibe solamente las rutas explícitas; no se añade '.' ni
# ninguna exclusión general que pueda alterar la selección del usuario.
if ! git --git-dir="$GIT_DIR" archive --format=tar "$source_sha" -- "${INCLUDE_PATHS[@]}" 2>"$TMP_ROOT/archive-error.log" \
    | tar -x -C "$SNAPSHOT" 2>>"$TMP_ROOT/archive-error.log"; then
  registrar_salida_git "$TMP_ROOT/archive-error.log"
  die "No se pudo preparar el árbol del commit de origen; no se publicó nada."
fi
if [ -e "$SNAPSHOT/SGM_ORIGEN.txt" ] || [ -L "$SNAPSHOT/SGM_ORIGEN.txt" ]; then
  die "El origen contiene el nombre reservado SGM_ORIGEN.txt; no se sobrescribirá."
fi

fecha_iso="$(date -u '+%Y-%m-%dT%H:%M:%SZ' 2>/dev/null || date '+%Y-%m-%dT%H:%M:%SZ')"
cat > "$SNAPSHOT/SGM_ORIGEN.txt" <<EOF || die "No se pudo escribir la referencia de origen."
origen_repositorio: $origin_url
origen_rama: $SOURCE_BRANCH
origen_commit: $source_sha
fecha_archivo: $fecha_iso
archivador: $PROGRAMA v$VERSION
destino_repositorio: $gitlab_url
destino_rama: $TARGET_BRANCH
gitlab_project: ${GITLAB_PROJECT:-<no indicado>}
EOF

# Construir el índice desde el snapshot. En --update se parte del árbol de
# destino, pero se rechaza cualquier borrado o cambio de tipo de archivo.
if [ -n "$target_sha" ]; then
  GIT_INDEX_FILE="$INDEX_FILE" git --git-dir="$GIT_DIR" read-tree "$target_sha" \
    || die "No se pudo preparar la base del archivo existente."
else
  GIT_INDEX_FILE="$INDEX_FILE" git --git-dir="$GIT_DIR" read-tree --empty \
    || die "No se pudo inicializar el índice temporal."
fi
if ! GIT_INDEX_FILE="$INDEX_FILE" git --git-dir="$GIT_DIR" --work-tree="$SNAPSHOT" add -A; then
  die "No se pudieron preparar los archivos del archivo; no se publicó nada."
fi
tree_sha="$(GIT_INDEX_FILE="$INDEX_FILE" git --git-dir="$GIT_DIR" write-tree 2>/dev/null || true)"
sha_valido "$tree_sha" || die "No se pudo crear el árbol del commit de archivo."

# Verificación final del árbol: además de las rutas seleccionadas solo se permite
# el metadato obligatorio SGM_ORIGEN.txt.
if ! git --git-dir="$GIT_DIR" ls-tree -r --name-only -z "$tree_sha" >"$TMP_ROOT/archive-files"; then
  die "No se pudo comprobar el árbol final del archivo."
fi
if ! git --git-dir="$GIT_DIR" ls-tree -r -t -z "$tree_sha" >"$TMP_ROOT/new-entries"; then
  die "No se pudieron leer las entradas del nuevo árbol."
fi
while IFS= read -r -d '' archivo; do
  [ "$archivo" = "SGM_ORIGEN.txt" ] && continue
  if ! ruta_cubierta "$archivo"; then
    die "El árbol final contiene un archivo ajeno a la selección; no se publicará."
  fi
done < "$TMP_ROOT/archive-files"

# Comparar las entradas reales de ambos árboles, no solo el tipo de objeto:
# 100644/100755 son archivos normales, 120000 es un symlink, 160000 un
# submódulo y 040000 un directorio. El metadato SGM_ORIGEN.txt se actualiza
# deliberadamente y queda excluido de esta comparación.
if [ -n "$target_sha" ]; then
  declare -A nuevo_modo=()
  declare -A nuevo_tipo=()
  while IFS= read -r -d '' entrada_nueva; do
    meta_nueva="${entrada_nueva%%$'\t'*}"
    ruta_nueva="${entrada_nueva#*$'\t'}"
    modo_nueva="${meta_nueva%% *}"
    resto_nueva="${meta_nueva#* }"
    tipo_nueva="${resto_nueva%% *}"
    nuevo_modo["$ruta_nueva"]="$modo_nueva"
    nuevo_tipo["$ruta_nueva"]="$tipo_nueva"
  done < "$TMP_ROOT/new-entries"

  while IFS= read -r -d '' entrada_anterior; do
    meta_anterior="${entrada_anterior%%$'\t'*}"
    ruta_anterior="${entrada_anterior#*$'\t'}"
    [ "$ruta_anterior" = "SGM_ORIGEN.txt" ] && continue
    modo_anterior="${meta_anterior%% *}"
    resto_anterior="${meta_anterior#* }"
    tipo_anterior="${resto_anterior%% *}"
    if [ -z "${nuevo_modo[$ruta_anterior]+existe}" ]; then
      die "La actualización eliminaría una entrada existente; se rechaza."
    fi

    # Los bits de ejecución no cambian la categoría de archivo normal; se
    # conservan como tales para no alterar ese comportamiento existente.
    modo_anterior_comparable="$modo_anterior"
    modo_nuevo_comparable="${nuevo_modo[$ruta_anterior]}"
    case "$modo_anterior_comparable" in
      100644|100755) modo_anterior_comparable="100644" ;;
    esac
    case "$modo_nuevo_comparable" in
      100644|100755) modo_nuevo_comparable="100644" ;;
    esac
    if [ "$modo_anterior_comparable" != "$modo_nuevo_comparable" ] ||
       [ "$tipo_anterior" != "${nuevo_tipo[$ruta_anterior]}" ]; then
      die "La actualización cambiaría el tipo de una entrada existente; se rechaza."
    fi
  done < "$TMP_ROOT/target-entries"
fi

commit_msg="Archivo SGM: $REPO ($SOURCE_BRANCH $source_sha)"
if [ -n "$target_sha" ]; then
  if ! archive_sha="$(printf '%s\n' "$commit_msg" | git --git-dir="$GIT_DIR" commit-tree "$tree_sha" -p "$target_sha")"; then
    die "No se pudo crear el commit hijo de archivo."
  fi
else
  if ! archive_sha="$(printf '%s\n' "$commit_msg" | git --git-dir="$GIT_DIR" commit-tree "$tree_sha")"; then
    die "No se pudo crear el commit de archivo."
  fi
fi
sha_valido "$archive_sha" || die "Git devolvió un commit de archivo no válido."
git --git-dir="$GIT_DIR" update-ref refs/heads/sgm-archive "$archive_sha" \
  || die "No se pudo registrar el commit temporal."
log INFO "Commit de archivo creado localmente: $archive_sha"
if ! file_count="$(git --git-dir="$GIT_DIR" ls-tree -r --name-only "$archive_sha" | wc -l | tr -d ' ')"; then
  die "No se pudo comprobar el contenido del commit de archivo."
fi
log INFO "Archivos en el commit: $file_count"

REFSPEC="refs/heads/sgm-archive:refs/heads/$TARGET_BRANCH"

# Revalidar inmediatamente antes de cualquier operación de publicación.
GIT_CHECK_CMD=(git --git-dir="$GIT_DIR")
comprobar_url_efectiva "$origin_url" "origen temporal"
comprobar_url_efectiva "$gitlab_url" "destino temporal" "$CHECK_REMOTE"

# ---------------------------------- dry-run ----------------------------------
if [ "$DRY_RUN" -eq 1 ]; then
  log INFO "DRY-RUN: se validará el push al remoto $GITLAB_REMOTE ($REFSPEC) sin publicar."
  if ! git --git-dir="$GIT_DIR" -c push.followTags=false -c push.recurseSubmodules=false push --dry-run "$CHECK_REMOTE" "$REFSPEC" >"$TMP_ROOT/push-dry-run.log" 2>&1; then
    registrar_salida_git "$TMP_ROOT/push-dry-run.log"
    die "DRY-RUN: el push no es viable; no se publicó nada."
  fi
  log OK "DRY-RUN completado; no se publicó nada."
  exit 0
fi

# -------------------------- Confirmación y publicación -----------------------
if [ "$ASSUME_YES" -eq 0 ]; then
  printf 'Publicar "%s" en el remoto %s (rama %s) -> commit %s\n' "$REPO" "$GITLAB_REMOTE" "$TARGET_BRANCH" "$archive_sha"
  printf '¿Confirmar? [s/N]: '
  respuesta=""
  IFS= read -r respuesta || true
  case "$respuesta" in
    s|S|sí|SI|si|yes|y|Y) : ;;
    *) die "Publicación cancelada; no se modificó el destino." ;;
  esac
fi

# Nueva lectura justo antes del push. Un push normal ya protege contra
# cambios posteriores, pero estas comprobaciones reducen la ventana de carrera.
GIT_CHECK_CMD=(git -C "$REPO_ROOT")
comprobar_url_efectiva "$origin_url" "origen"
comprobar_url_efectiva "$gitlab_url" "destino"
if ! destino_listing="$(git -C "$REPO_ROOT" ls-remote "$gitlab_url" "refs/heads/$TARGET_BRANCH" 2>&1)"; then
  die "No se pudo revalidar el destino; no se intentó el push."
fi
destino_actual=""
if [ -n "$destino_listing" ]; then
  destino_actual="$(printf '%s\n' "$destino_listing" | awk 'NR == 1 {print $1}')"
  sha_valido "$destino_actual" || die "El destino cambió a un valor no válido; no se intentó el push."
fi
[ "$destino_actual" = "$target_sha" ] \
  || die "El destino cambió durante la preparación; no se intentó el push."
GIT_CHECK_CMD=(git --git-dir="$GIT_DIR")
comprobar_url_efectiva "$origin_url" "origen temporal"
comprobar_url_efectiva "$gitlab_url" "destino temporal" "$CHECK_REMOTE"

log INFO "Publicando una sola rama en el remoto $GITLAB_REMOTE, sin forzar..."
push_rc=0
git --git-dir="$GIT_DIR" -c push.followTags=false -c push.recurseSubmodules=false push "$CHECK_REMOTE" "$REFSPEC" >"$TMP_ROOT/push.log" 2>&1 || push_rc=$?
if [ "$push_rc" -ne 0 ]; then
  registrar_salida_git "$TMP_ROOT/push.log"
fi

# Una interrupción o un error de red puede dejar un push ambiguo. Siempre se
# consulta el remoto; nunca se afirma que el destino quedó intacto sin comprobarlo.
GIT_CHECK_CMD=(git -C "$REPO_ROOT")
comprobar_url_efectiva "$origin_url" "origen"
comprobar_url_efectiva "$gitlab_url" "destino"
if ! remote_listing="$(git -C "$REPO_ROOT" ls-remote "$gitlab_url" "refs/heads/$TARGET_BRANCH" 2>&1)"; then
  die "No se pudo verificar el resultado del push (código $push_rc). Puede haber publicación parcial; revisa GitLab antes de reintentar."
fi
remote_sha=""
if [ -n "$remote_listing" ]; then
  remote_sha="$(printf '%s\n' "$remote_listing" | awk 'NR == 1 {print $1}')"
  sha_valido "$remote_sha" || die "El remoto devolvió un commit no válido después del push; revisión manual obligatoria."
fi

if [ "$push_rc" -eq 0 ] && [ "$remote_sha" = "$archive_sha" ]; then
  log OK "Publicación verificada: $remote_sha en el remoto $GITLAB_REMOTE ($TARGET_BRANCH)."
  log INFO "Referencia conservada: origen autorizado · $SOURCE_BRANCH · $source_sha"
  exit 0
fi

if [ "$push_rc" -ne 0 ] && [ "$remote_sha" = "$archive_sha" ]; then
  die "El push informó error (código $push_rc), pero el remoto ya contiene el commit. No se declara éxito; revisión manual obligatoria."
fi
if [ "$push_rc" -ne 0 ]; then
  die "Falló la publicación (código $push_rc). Estado remoto: ${remote_sha:-rama inexistente}. No se declara éxito; verifica antes de reintentar."
fi
die "El push terminó, pero el remoto no coincide con el commit local ($remote_sha != $archive_sha). No se declara éxito."
