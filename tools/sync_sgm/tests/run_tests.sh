#!/usr/bin/env bash
# Pruebas sintéticas de sync_sgm.sh. No usa repositorios externos ni credenciales.
# Las URLs SSH ficticias usan un wrapper local que ejecut Git upload-pack/receive-pack
# sobre repositorios bare temporales; no hay conexiones de red.
set -eu
set -o pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../../.." && pwd -P)"
SCRIPT="$ROOT_DIR/tools/sync_sgm/sync_sgm.sh"
REAL_GIT="$(command -v git)"
REAL_RM="$(command -v rm)"
SUITE_TMP="$(mktemp -d)"
ORIGINAL_PATH="$PATH"
PASS=0
FAIL=0
CASE_N=0
CASE_NAME=""
CASE_FAILED=0

limpiar_suite() {
  rm -r -- "$SUITE_TMP" 2>/dev/null || true
}
trap limpiar_suite EXIT

begin_case() {
  CASE_NAME="$1"
  CASE_FAILED=0
  printf '\n[CASE] %s\n' "$CASE_NAME"
}

fail_case() {
  CASE_FAILED=1
  printf '  FAIL: %s\n' "$*"
}

finish_case() {
  if [ "$CASE_FAILED" -eq 0 ]; then
    PASS=$((PASS + 1))
    printf '  PASS: %s\n' "$CASE_NAME"
  else
    FAIL=$((FAIL + 1))
    printf '  OUTPUT (últimas líneas):\n'
    tail -n 18 "$CASE_DIR/output.log" 2>/dev/null | sed 's/^/    /' || true
  fi
}

check_rc_ok() {
  [ "$RC" -eq 0 ] || fail_case "se esperaba éxito y el código fue $RC"
}

check_rc_fail() {
  [ "$RC" -ne 0 ] || fail_case "se esperaba rechazo y el código fue 0"
}

check_contains() {
  if ! grep -Fq "$1" "$CASE_DIR/output.log"; then
    fail_case "la salida no contiene: $1"
  fi
}

check_no_success() {
  if grep -Fq '[OK] Publicación verificada' "$CASE_DIR/output.log"; then
    fail_case "apareció un mensaje de éxito de publicación"
  fi
}

ref_sha() {
  git --git-dir="$1" rev-parse --verify "$2" 2>/dev/null || true
}

check_no_target() {
  if git --git-dir="$GITLAB_BARE" show-ref --verify --quiet refs/heads/main; then
    fail_case "la rama de destino fue creada o modificada"
  fi
}

check_redirect_empty() {
  if git --git-dir="$REDIRECT_BARE" show-ref --quiet; then
    fail_case "el repositorio de redirección fue modificado"
  fi
}

check_no_push() {
  if [ -f "$CASE_DIR/transport.log" ] && grep -Fq 'git-receive-pack' "$CASE_DIR/transport.log"; then
    fail_case "se intentó una publicación antes del rechazo"
  fi
}

check_no_transport() {
  if [ -s "$CASE_DIR/transport.log" ]; then
    fail_case "se contactó el transporte antes del rechazo"
  fi
}

new_fixture() {
  CASE_N=$((CASE_N + 1))
  CASE_DIR="$SUITE_TMP/case-$CASE_N"
  SRC="$CASE_DIR/work/proyecto"
  ORIGIN_BARE="$CASE_DIR/origin.git"
  GITLAB_BARE="$CASE_DIR/gitlab.git"
  REDIRECT_BARE="$CASE_DIR/redirected.git"
  GITCONFIG="$CASE_DIR/gitconfig"
  ORIGIN_URL="ssh://git@github.com/sintetico/origin.git"
  GITLAB_URL="ssh://git@gitlab.com/sintetico/archivo.git"
  ALLOW="proyecto|$ORIGIN_URL|$GITLAB_URL"
  TEST_REPO="proyecto"
  mkdir -p "$SRC"
  : > "$GITCONFIG"
  : > "$CASE_DIR/transport.log"

  # Aislar la configuración heredada de cada caso.
  unset GIT_CONFIG_COUNT GIT_CONFIG_KEY_0 GIT_CONFIG_KEY_1 GIT_CONFIG_VALUE_0 GIT_CONFIG_VALUE_1 \
    GIT_CONFIG_PARAMETERS GIT_CONFIG 2>/dev/null || true
  export GIT_CONFIG_GLOBAL="$GITCONFIG"
  export GIT_CONFIG_NOSYSTEM=1
  export GIT_TERMINAL_PROMPT=0
  PATH="$ORIGINAL_PATH"
  export PATH
  unset SGM_TEST_INTERRUPT_PUSH SYNC_CONFIG_ENV SYNC_CONFIG_PUSH_ENV SYNC_STDIN_SET SYNC_STDIN SYNC_PTY TMPDIR 2>/dev/null || true

  git init -q "$SRC"
  git -C "$SRC" branch -M main
  git -C "$SRC" config user.name 'Prueba SGM'
  git -C "$SRC" config user.email 'prueba@example.invalid'
  printf 'contenido inicial\n' > "$SRC/README.md"
  printf 'conservar\n' > "$SRC/keep.txt"
  mkdir -p "$SRC/docs" "$SRC/node_modules"
  printf 'guía\n' > "$SRC/docs/guia.txt"
  printf 'otro documento\n' > "$SRC/docs/other.txt"
  printf 'dependencia\n' > "$SRC/node_modules/dependencia.js"
  printf 'secreto sintético\n' > "$SRC/.env"
  printf 'temporal\n' > "$SRC/temporal.log"
  git -C "$SRC" add -A
  git -C "$SRC" commit -qm 'fixture inicial'
  git -C "$SRC" tag v1

  git init -q --bare "$ORIGIN_BARE"
  git init -q --bare "$GITLAB_BARE"
  git init -q --bare "$REDIRECT_BARE"
  git -C "$SRC" remote add origin "$ORIGIN_URL"
  git -C "$SRC" remote add gitlab "$GITLAB_URL"

  # Sembrar el origen por una ruta local, sin usar insteadOf ni red.
  git -C "$SRC" push -q "$ORIGIN_BARE" main
  git -C "$SRC" push -q "$ORIGIN_BARE" v1

  # Emular el transporte SSH solamente para las pruebas. Git sigue recibiendo
  # las URLs SSH autorizadas y no hay ninguna regla url.*.insteadOf activa.
  cat > "$CASE_DIR/ssh-wrapper" <<'EOF'
#!/usr/bin/env bash
set -u
cmd="${!#}"
host=''
for arg in "$@"; do
  case "$arg" in
    *@github.com|*github.com) host=github ;;
    *@gitlab.com|*gitlab.com) host=gitlab ;;
  esac
done
printf '%s %s\n' "$host" "$cmd" >> "$SGM_TEST_TRANSPORT_LOG"
# Git puede hacer una sondeo inicial sin comando; no es una operación Git.
case "$cmd" in *@github.com|*@gitlab.com) exit 0 ;; esac
case "$host" in
  github) bare="$SGM_TEST_ORIGIN_BARE" ;;
  gitlab) bare="$SGM_TEST_GITLAB_BARE" ;;
  *) printf 'host desconocido\n' >&2; exit 255 ;;
esac
case "$cmd" in
  *git-upload-pack*) exec "$SGM_TEST_REAL_GIT" upload-pack "$bare" ;;
  *git-receive-pack*) exec "$SGM_TEST_REAL_GIT" receive-pack "$bare" ;;
  *) printf 'comando SSH desconocido\n' >&2; exit 255 ;;
esac
EOF
  chmod +x "$CASE_DIR/ssh-wrapper"
}

run_sync() {
  local stdin_file="$CASE_DIR/stdin"
  local extra_env=()
  : > "$stdin_file"
  if [ "${SYNC_STDIN_SET:-0}" -eq 1 ]; then
    printf '%s' "$SYNC_STDIN" > "$stdin_file"
  fi
  if [ "${SYNC_CONFIG_ENV:-0}" -eq 1 ] || [ "${SYNC_CONFIG_PUSH_ENV:-0}" -eq 1 ]; then
    config_key="url.file://$REDIRECT_BARE.insteadOf"
    if [ "${SYNC_CONFIG_PUSH_ENV:-0}" -eq 1 ]; then
      config_key="url.file://$REDIRECT_BARE.pushInsteadOf"
    fi
    extra_env=(
      'GIT_CONFIG_COUNT=1'
      "GIT_CONFIG_KEY_0=$config_key"
      "GIT_CONFIG_VALUE_0=$GITLAB_URL"
    )
  fi
  local -a command=(env
    SGM_WORK_DIR="$CASE_DIR/work"
    SGM_LOG_FILE="$CASE_DIR/sync.log"
    SGM_ALLOWED_REPOS="$ALLOW"
    GIT_CONFIG_GLOBAL="$GITCONFIG"
    GIT_CONFIG_NOSYSTEM=1
    GIT_TERMINAL_PROMPT=0
    GIT_SSH_COMMAND="$CASE_DIR/ssh-wrapper"
    SGM_TEST_TRANSPORT_LOG="$CASE_DIR/transport.log"
    SGM_TEST_ORIGIN_BARE="$ORIGIN_BARE"
    SGM_TEST_GITLAB_BARE="$GITLAB_BARE"
    SGM_TEST_REAL_GIT="$REAL_GIT"
    "${extra_env[@]}"
    bash "$SCRIPT" --repo "$TEST_REPO" "$@")

  if [ "${SYNC_PTY:-0}" -eq 1 ]; then
    # script crea un PTY y el escritor mantiene abierta la entrada, como en
    # Termux. timeout es sólo una red de seguridad para detectar regresiones.
    local fifo="$CASE_DIR/pty-input" command_line writer
    rm -f "$fifo"
    mkfifo "$fifo"
    ( cat "$stdin_file"; sleep 30 ) >"$fifo" & writer=$!
    printf -v command_line '%q ' "${command[@]}"
    if timeout -k 1 15 script -qec "$command_line" /dev/null <"$fifo" >"$CASE_DIR/output.log" 2>&1; then
      RC=0
    else
      RC=$?
    fi
    kill "$writer" 2>/dev/null || true
    wait "$writer" 2>/dev/null || true
    rm -f "$fifo"
  elif "${command[@]}" <"$stdin_file" >"$CASE_DIR/output.log" 2>&1; then
    RC=0
  else
    RC=$?
  fi
}

new_tmp_dir() {
  mkdir -p "$CASE_DIR/tmp"
  export TMPDIR="$CASE_DIR/tmp"
}

finish_tmp_dir() {
  unset TMPDIR
}

check_tmp_empty() {
  if [ ! -d "$CASE_DIR/tmp" ] || [ -n "$(find "$CASE_DIR/tmp" -mindepth 1 -print -quit 2>/dev/null)" ]; then
    fail_case "quedan archivos en el directorio temporal de la prueba"
  fi
}

make_interrupt_wrapper() {
  local signal="$1"
  mkdir -p "$CASE_DIR/bin"
  cat > "$CASE_DIR/bin/git" <<EOF
#!/usr/bin/env bash
for arg in "\$@"; do
  if [ "\$arg" = push ] && [ "\${SGM_TEST_INTERRUPT_PUSH:-0}" = "1" ]; then
    kill -$signal "\$PPID"
    exit 143
  fi
done
exec "$REAL_GIT" "\$@"
EOF
  chmod +x "$CASE_DIR/bin/git"
}

# 1. URL autorizada sin redirecciones: publicación correcta y selección explícita.
begin_case "URL autorizada sin redirecciones y publicación correcta"
new_fixture
run_sync --yes --path README.md --path keep.txt --path docs
check_rc_ok
check_contains '[OK] Publicación verificada'
archive_sha="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
source_sha="$(ref_sha "$ORIGIN_BARE" refs/heads/main)"
[ -n "$archive_sha" ] || fail_case "no se creó la rama de destino"
[ -n "$source_sha" ] || fail_case "no se encontró el commit de origen"
meta="$(git --git-dir="$GITLAB_BARE" show refs/heads/main:SGM_ORIGEN.txt 2>/dev/null || true)"
printf '%s\n' "$meta" | grep -Fq "origen_commit: $source_sha" \
  || fail_case "no se conservó el commit de origen"
files="$(git --git-dir="$GITLAB_BARE" ls-tree -r --name-only refs/heads/main 2>/dev/null || true)"
for required in README.md keep.txt docs/guia.txt docs/other.txt SGM_ORIGEN.txt; do
  printf '%s\n' "$files" | grep -Fxq "$required" || fail_case "falta $required"
done
for forbidden in .env temporal.log node_modules/dependencia.js; do
  if printf '%s\n' "$files" | grep -Fxq "$forbidden"; then
    fail_case "se incluyó un archivo ajeno a la selección: $forbidden"
  fi
done
if git --git-dir="$GITLAB_BARE" show-ref --tags --quiet; then
  fail_case "se copiaron etiquetas"
fi
finish_case

# 2. Varias rutas válidas: solo esas rutas, sin archivos ajenos.
begin_case "varias rutas válidas y archivos no seleccionados"
new_fixture
run_sync --yes --path docs --path README.md
check_rc_ok
files="$(git --git-dir="$GITLAB_BARE" ls-tree -r --name-only refs/heads/main 2>/dev/null || true)"
printf '%s\n' "$files" | grep -Fxq 'docs/guia.txt' || fail_case "falta docs/guia.txt"
printf '%s\n' "$files" | grep -Fxq 'README.md' || fail_case "falta README.md"
for forbidden in keep.txt .env temporal.log node_modules/dependencia.js; do
  if printf '%s\n' "$files" | grep -Fxq "$forbidden"; then
    fail_case "se incluyó un archivo no seleccionado: $forbidden"
  fi
done
finish_case

# 3. Dry-run con una ruta válida no publica.
begin_case "dry-run sin publicación"
new_fixture
run_sync --dry-run --path docs
check_rc_ok
check_contains 'DRY-RUN completado; no se publicó nada.'
check_no_target
finish_case

# 4. Repositorio no autorizado.
begin_case "repositorio no autorizado"
new_fixture
TEST_REPO="otro"
run_sync --yes --path docs
check_rc_fail
check_contains 'Repositorio no autorizado'
check_no_target
finish_case

# 5. Remoto de destino con otra URL, aunque el host sea GitLab.
begin_case "remoto incorrecto por URL"
new_fixture
git -C "$SRC" remote set-url gitlab ssh://git@gitlab.com/otro/archivo.git
run_sync --yes --path docs
check_rc_fail
check_contains 'no coincide con la URL autorizada'
check_no_target
finish_case

# 6. Host incorrecto.
begin_case "remoto incorrecto por host"
new_fixture
git -C "$SRC" remote set-url gitlab ssh://git@example.com/sintetico/archivo.git
run_sync --yes --path docs
check_rc_fail
check_contains 'host incorrecto'
check_no_target
finish_case

# 7. Remoto ausente.
begin_case "remoto de destino ausente"
new_fixture
git -C "$SRC" remote remove gitlab
run_sync --yes --path docs
check_rc_fail
check_contains "remoto 'gitlab' no existe"
check_no_target
finish_case

# 8. Rama de origen inexistente.
begin_case "rama de origen inexistente"
new_fixture
run_sync --yes --path docs --source-branch no-existe
check_rc_fail
check_contains 'no existe en GitHub'
check_no_target
finish_case

# 9. Cambios locales sin confirmar.
begin_case "cambios locales sin confirmar"
new_fixture
printf 'cambio sin confirmar\n' >> "$SRC/README.md"
run_sync --yes --path docs
check_rc_fail
check_contains 'cambios locales sin confirmar'
check_no_target
finish_case

# 10. Fallo real del push mediante un hook sintético.
begin_case "fallo de publicación y ausencia de falso éxito"
new_fixture
cat > "$GITLAB_BARE/hooks/pre-receive" <<'HOOK'
#!/bin/sh
echo 'fallo sintético de recepción' >&2
exit 1
HOOK
chmod +x "$GITLAB_BARE/hooks/pre-receive"
run_sync --yes --path docs
check_rc_fail
check_contains 'Falló la publicación'
check_no_success
check_no_target
finish_case

# 11. Interrupción en el límite del push, mediante un wrapper temporal de git.
begin_case "interrupción durante el proceso"
new_fixture
make_interrupt_wrapper TERM
PATH="$CASE_DIR/bin:$ORIGINAL_PATH"
export PATH
export SGM_TEST_INTERRUPT_PUSH=1
run_sync --yes --path docs
unset SGM_TEST_INTERRUPT_PUSH
PATH="$ORIGINAL_PATH"
export PATH
check_rc_fail
[ "$RC" -eq 143 ] || fail_case "TERM debe devolver 143; se recibió $RC"
check_contains 'Interrupción'
check_no_success
check_no_target
finish_case

# 12. Una operación rechazada conserva el commit y los archivos existentes.
begin_case "conservación de datos ante operación rechazada"
new_fixture
run_sync --yes --path README.md --path keep.txt --path docs
check_rc_ok
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
old_content="$(git --git-dir="$GITLAB_BARE" show refs/heads/main:README.md 2>/dev/null || true)"
run_sync --yes --path README.md --path keep.txt --path docs
check_rc_fail
check_contains 'ya existe'
new_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
new_content="$(git --git-dir="$GITLAB_BARE" show refs/heads/main:README.md 2>/dev/null || true)"
[ "$old_target" = "$new_target" ] || fail_case "cambió el commit de destino"
[ "$old_content" = "$new_content" ] || fail_case "cambió el contenido de destino"
finish_case

# 13. Actualización válida: commit hijo y fast-forward, sin forzar.
begin_case "actualización SGM válida con fast-forward"
new_fixture
run_sync --yes --path README.md --path keep.txt --path docs
check_rc_ok
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
printf 'nuevo contenido\n' > "$SRC/nuevo.txt"
git -C "$SRC" add nuevo.txt
git -C "$SRC" commit -qm 'nuevo commit de desarrollo'
git -C "$SRC" push -q "$ORIGIN_BARE" main
new_source="$(ref_sha "$ORIGIN_BARE" refs/heads/main)"
run_sync --yes --update --path README.md --path keep.txt --path docs --path nuevo.txt
check_rc_ok
new_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
[ -n "$new_target" ] && [ "$new_target" != "$old_target" ] \
  || fail_case "no se creó un nuevo commit de archivo"
parent="$(git --git-dir="$GITLAB_BARE" rev-parse "$new_target^" 2>/dev/null || true)"
[ "$parent" = "$old_target" ] || fail_case "el nuevo commit no es hijo del archivo anterior"
meta="$(git --git-dir="$GITLAB_BARE" show refs/heads/main:SGM_ORIGEN.txt 2>/dev/null || true)"
printf '%s\n' "$meta" | grep -Fq "origen_commit: $new_source" \
  || fail_case "no se actualizó la referencia de origen"
if ! git --git-dir="$GITLAB_BARE" cat-file -e refs/heads/main:nuevo.txt 2>/dev/null; then
  fail_case "no se archivó la nueva ruta seleccionada"
fi
finish_case

# 14. Divergencia real: el commit anterior registrado no es ancestro del origen.
begin_case "divergencia del origen detectada y destino conservado"
new_fixture
other="$CASE_DIR/other"
snapshot="$CASE_DIR/target-snapshot"
index="$CASE_DIR/target-index"
mkdir -p "$other" "$snapshot"
git init -q "$other"
git -C "$other" branch -M main
git -C "$other" config user.name 'Historia alternativa'
git -C "$other" config user.email 'alternativa@example.invalid'
printf 'historia alternativa\n' > "$other/alternativa.txt"
git -C "$other" add -A
git -C "$other" commit -qm 'historia alternativa'
alternative_sha="$(git -C "$other" rev-parse HEAD)"
git --git-dir="$GITLAB_BARE" fetch -q "$other" main
cat > "$snapshot/SGM_ORIGEN.txt" <<EOF
origen_repositorio: $ORIGIN_URL
origen_rama: main
origen_commit: $alternative_sha
destino_repositorio: $GITLAB_URL
destino_rama: main
EOF
GIT_INDEX_FILE="$index" git --git-dir="$GITLAB_BARE" --work-tree="$snapshot" read-tree --empty
GIT_INDEX_FILE="$index" git --git-dir="$GITLAB_BARE" --work-tree="$snapshot" add -A
target_tree="$(GIT_INDEX_FILE="$index" git --git-dir="$GITLAB_BARE" write-tree)"
git --git-dir="$GITLAB_BARE" config user.name 'Archivo sintético'
git --git-dir="$GITLAB_BARE" config user.email 'archivo@example.invalid'
divergent_target="$(printf 'Archivo SGM: fixture divergente\n' | git --git-dir="$GITLAB_BARE" commit-tree "$target_tree" -p "$alternative_sha")"
git --git-dir="$GITLAB_BARE" update-ref refs/heads/main "$divergent_target"
run_sync --yes --update --path docs
check_rc_fail
check_contains 'Divergencia detectada'
after_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
[ "$after_target" = "$divergent_target" ] || fail_case "la divergencia modificó el destino"
finish_case

# 15. La confirmación interactiva puede cancelar sin modificar el destino.
begin_case "cancelación en la confirmación interactiva"
new_fixture
SYNC_STDIN_SET=1
SYNC_STDIN=$'n\n'
run_sync --path docs
unset SYNC_STDIN_SET SYNC_STDIN
check_rc_fail
check_contains 'Publicación cancelada'
check_no_success
check_no_target
finish_case

# 16. La ausencia de --path se rechaza incluso con --dry-run.
begin_case "rechazo por ausencia de --path"
new_fixture
run_sync --dry-run
check_rc_fail
check_contains 'al menos una ruta'
check_no_target
check_no_transport
finish_case

# 17. Una sola ruta válida publica únicamente su contenido.
begin_case "una ruta válida y contenido exclusivamente seleccionado"
new_fixture
run_sync --yes --path docs
check_rc_ok
files="$(git --git-dir="$GITLAB_BARE" ls-tree -r --name-only refs/heads/main 2>/dev/null || true)"
printf '%s\n' "$files" | grep -Fxq 'docs/guia.txt' || fail_case "falta docs/guia.txt"
printf '%s\n' "$files" | grep -Fxq 'SGM_ORIGEN.txt' || fail_case "falta la referencia de origen"
for forbidden in README.md keep.txt .env temporal.log node_modules/dependencia.js; do
  if printf '%s\n' "$files" | grep -Fxq "$forbidden"; then
    fail_case "se incluyó un archivo ajeno: $forbidden"
  fi
done
finish_case

# 18. Una ruta inexistente en el commit remoto se rechaza antes del push.
begin_case "ruta inexistente en el commit remoto"
new_fixture
run_sync --yes --path docs/no-existe
check_rc_fail
check_contains 'no existe en el commit remoto'
check_no_target
check_no_push
finish_case

# 19. Una ruta que escapa de la raíz se rechaza antes de cualquier transporte.
begin_case "ruta fuera de la raíz del repositorio"
new_fixture
run_sync --yes --path ../README.md
check_rc_fail
check_contains 'no válida'
check_no_target
check_no_transport
# Un componente . final también es una ruta inválida, no una selección ambigua.
run_sync --yes --path docs/.
check_rc_fail
check_contains 'no válida'
check_no_target
check_no_transport
finish_case

# 20. Rutas duplicadas o solapadas se rechazan como ambiguas.
begin_case "rutas ambiguas o solapadas"
new_fixture
run_sync --yes --path docs --path docs/guia.txt
check_rc_fail
check_contains 'solapan'
check_no_target
check_no_transport
finish_case

# 21. insteadOf global redirige el destino autorizado: rechazo antes de publicar.
begin_case "insteadOf global redirige el destino"
new_fixture
cat >> "$GITCONFIG" <<EOF
[url "file://$REDIRECT_BARE"]
    insteadOf = $GITLAB_URL
EOF
run_sync --yes --path docs
check_rc_fail
check_contains 'reescribe la URL de destino'
check_no_target
check_redirect_empty
check_no_transport
finish_case

# 22. insteadOf local redirige el destino autorizado: rechazo antes de publicar.
begin_case "insteadOf local redirige el destino"
new_fixture
git -C "$SRC" config "url.file://$REDIRECT_BARE.insteadOf" "$GITLAB_URL"
run_sync --yes --path docs
check_rc_fail
check_contains 'reescribe la URL de destino'
check_no_target
check_redirect_empty
check_no_transport
finish_case

# 23. Una regla heredada por variables de entorno también se detecta.
begin_case "insteadOf heredado por configuración de entorno"
new_fixture
SYNC_CONFIG_ENV=1
run_sync --yes --path docs
unset SYNC_CONFIG_ENV
check_rc_fail
check_contains 'reescribe la URL de destino'
check_no_target
check_redirect_empty
check_no_transport
finish_case

# 24. pushInsteadOf local se comprueba antes del push.
begin_case "pushInsteadOf local redirige el push"
new_fixture
git -C "$SRC" remote set-url --push gitlab "$GITLAB_URL"
git -C "$SRC" config "url.file://$REDIRECT_BARE.pushInsteadOf" "$GITLAB_URL"
run_sync --yes --path docs
check_rc_fail
check_contains 'pushInsteadOf'
check_no_target
check_redirect_empty
check_no_transport
check_no_push
finish_case

# 25. Una reescritura del origen también impide continuar.
begin_case "destino efectivo incorrecto en el origen"
new_fixture
cat >> "$GITCONFIG" <<EOF
[url "file://$REDIRECT_BARE"]
    insteadOf = $ORIGIN_URL
EOF
run_sync --yes --path docs
check_rc_fail
check_contains 'reescribe la URL de origen'
check_no_target
check_redirect_empty
check_no_transport
finish_case

# 26. Una URL reescrita con un secreto ficticio no se imprime en salida ni log.
begin_case "credenciales ficticias no aparecen en registros"
new_fixture
SECRET_FICTICIO='secreto-sintetico-26'
cat >> "$GITCONFIG" <<EOF
[url "https://user:$SECRET_FICTICIO@gitlab.com/otro/archivo.git"]
    insteadOf = $GITLAB_URL
EOF
run_sync --yes --path docs
check_rc_fail
if grep -Fq "$SECRET_FICTICIO" "$CASE_DIR/output.log" "$CASE_DIR/sync.log"; then
  fail_case "el secreto ficticio aparece en la salida o el registro"
fi
check_no_target
check_redirect_empty
check_no_transport
finish_case

# 27. Una actualización que eliminaría información existente se rechaza.
begin_case "actualización sin borrado de archivos existentes"
new_fixture
run_sync --yes --path README.md --path docs
check_rc_ok
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
git -C "$SRC" rm -q docs/other.txt
git -C "$SRC" commit -qm 'eliminar archivo del origen sintético'
git -C "$SRC" push -q "$ORIGIN_BARE" main
run_sync --yes --update --path README.md --path docs
check_rc_fail
check_contains 'eliminaría'
after_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
[ "$after_target" = "$old_target" ] || fail_case "la actualización borró información existente"
finish_case

# 28. pushInsteadOf global también se detecta con pushurl explícito.
begin_case "pushInsteadOf global con pushurl explícito"
new_fixture
git -C "$SRC" remote set-url --push gitlab "$GITLAB_URL"
cat >> "$GITCONFIG" <<EOF
[url "file://$REDIRECT_BARE"]
    pushInsteadOf = $GITLAB_URL
EOF
run_sync --yes --path docs
check_rc_fail
check_contains 'pushInsteadOf'
check_no_target
check_redirect_empty
check_no_transport
check_no_push
finish_case

# 29. pushInsteadOf heredado por include.path local también se detecta.
begin_case "pushInsteadOf local heredado por include.path"
new_fixture
git -C "$SRC" remote set-url --push gitlab "$GITLAB_URL"
cat > "$CASE_DIR/included-config" <<EOF
[url "file://$REDIRECT_BARE"]
    pushInsteadOf = $GITLAB_URL
EOF
git -C "$SRC" config --local include.path "$CASE_DIR/included-config"
run_sync --yes --path docs
check_rc_fail
check_contains 'pushInsteadOf'
check_no_target
check_redirect_empty
check_no_transport
check_no_push
finish_case

# 30. pushInsteadOf heredado por variables de entorno también se detecta.
begin_case "pushInsteadOf por configuración de entorno"
new_fixture
git -C "$SRC" remote set-url --push gitlab "$GITLAB_URL"
SYNC_CONFIG_PUSH_ENV=1
run_sync --yes --path docs
unset SYNC_CONFIG_PUSH_ENV
check_rc_fail
check_contains 'pushInsteadOf'
check_no_target
check_redirect_empty
check_no_transport
check_no_push
finish_case

# 31. Un archivo normal convertido en symlink se rechaza sin tocar el destino.
begin_case "actualización normal a symlink rechazada y destino intacto"
new_fixture
run_sync --yes --path README.md
check_rc_ok
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
old_entry="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- README.md 2>/dev/null || true)"
: > "$CASE_DIR/transport.log"
git -C "$SRC" rm -q README.md
ln -s docs/guia.txt "$SRC/README.md"
git -C "$SRC" add -A
git -C "$SRC" commit -qm 'convertir archivo normal en symlink'
git -C "$SRC" push -q "$ORIGIN_BARE" main
run_sync --yes --update --path README.md
check_rc_fail
check_contains 'tipo'
check_no_success
check_no_push
after_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
after_entry="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- README.md 2>/dev/null || true)"
[ "$after_target" = "$old_target" ] || fail_case "el rechazo modificó el commit del destino"
[ "$after_entry" = "$old_entry" ] || fail_case "el rechazo modificó la entrada o el contenido del destino"
finish_case

# 32. Un archivo normal conservado como archivo normal se acepta.
begin_case "archivo normal conservado como archivo normal"
new_fixture
run_sync --yes --path README.md
check_rc_ok
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
printf 'contenido normal actualizado\n' > "$SRC/README.md"
git -C "$SRC" add README.md
git -C "$SRC" commit -qm 'actualizar contenido de archivo normal'
git -C "$SRC" push -q "$ORIGIN_BARE" main
run_sync --yes --update --path README.md
check_rc_ok
check_contains '[OK] Publicación verificada'
new_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
[ -n "$new_target" ] && [ "$new_target" != "$old_target" ] \
  || fail_case "la actualización de un archivo normal no creó un commit hijo"
mode="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- README.md 2>/dev/null | awk 'NR == 1 {print $1}')"
[ "$mode" = '100644' ] || fail_case "el archivo normal cambió de modo: $mode"
content="$(git --git-dir="$GITLAB_BARE" show refs/heads/main:README.md 2>/dev/null || true)"
[ "$content" = 'contenido normal actualizado' ] \
  || fail_case "no se conservó el contenido actualizado del archivo normal"
finish_case

# 33. Un symlink existente convertido en archivo normal se rechaza y el destino queda intacto.
begin_case "actualización symlink a archivo normal rechazada y destino intacto"
new_fixture
ln -s keep.txt "$SRC/enlace"
git -C "$SRC" add enlace
git -C "$SRC" commit -qm 'añadir symlink sintético'
git -C "$SRC" push -q "$ORIGIN_BARE" main
run_sync --yes --path enlace
check_rc_ok
initial_mode="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- enlace 2>/dev/null | awk 'NR == 1 {print $1}')"
[ "$initial_mode" = '120000' ] || fail_case "el fixture inicial no conservó el symlink: $initial_mode"
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
old_entry="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- enlace 2>/dev/null || true)"
: > "$CASE_DIR/transport.log"
git -C "$SRC" rm -q enlace
printf 'ahora es un archivo normal\n' > "$SRC/enlace"
git -C "$SRC" add enlace
git -C "$SRC" commit -qm 'convertir symlink en archivo normal'
git -C "$SRC" push -q "$ORIGIN_BARE" main
run_sync --yes --update --path enlace
check_rc_fail
check_contains 'tipo'
check_no_success
check_no_push
after_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
after_entry="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- enlace 2>/dev/null || true)"
[ "$after_target" = "$old_target" ] || fail_case "el rechazo modificó el commit del destino"
[ "$after_entry" = "$old_entry" ] || fail_case "el rechazo modificó la entrada o el contenido del destino"
finish_case

# 34. Un directorio existente convertido en archivo normal se rechaza.
begin_case "actualización de directorio a archivo rechazada"
new_fixture
run_sync --yes --path docs
check_rc_ok
initial_mode="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- docs 2>/dev/null | awk 'NR == 1 {print $1}')"
[ "$initial_mode" = '040000' ] || fail_case "el fixture inicial no conservó el directorio: $initial_mode"
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
old_entry="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- docs/guia.txt 2>/dev/null || true)"
: > "$CASE_DIR/transport.log"
git -C "$SRC" rm -q -r docs
printf 'archivo en lugar de directorio\n' > "$SRC/docs"
git -C "$SRC" add docs
git -C "$SRC" commit -qm 'convertir directorio en archivo'
git -C "$SRC" push -q "$ORIGIN_BARE" main
run_sync --yes --update --path docs
check_rc_fail
check_contains 'tipo'
check_no_success
check_no_push
after_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
after_entry="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- docs/guia.txt 2>/dev/null || true)"
[ "$after_target" = "$old_target" ] || fail_case "el rechazo modificó el commit del destino"
[ "$after_entry" = "$old_entry" ] || fail_case "el rechazo modificó el contenido del destino"
finish_case

# 35. Un submódulo existente convertido en archivo normal se rechaza.
begin_case "actualización de submódulo a archivo rechazada"
new_fixture
printf 'archivo normal en vendor\n' > "$SRC/vendor"
git -C "$SRC" add vendor
git -C "$SRC" commit -qm 'añadir archivo vendor sintético'
git -C "$SRC" push -q "$ORIGIN_BARE" main
run_sync --yes --path vendor
check_rc_ok
# Sustituir solo el fixture temporal de destino por un árbol con un gitlink.
snapshot="$CASE_DIR/submodule-snapshot"
index="$CASE_DIR/submodule-index"
mkdir -p "$snapshot"
source_sha="$(ref_sha "$ORIGIN_BARE" refs/heads/main)"
git --git-dir="$GITLAB_BARE" show refs/heads/main:SGM_ORIGEN.txt > "$snapshot/SGM_ORIGEN.txt"
GIT_INDEX_FILE="$index" git --git-dir="$GITLAB_BARE" read-tree --empty
GIT_INDEX_FILE="$index" git --git-dir="$GITLAB_BARE" --work-tree="$snapshot" add SGM_ORIGEN.txt
GIT_INDEX_FILE="$index" git --git-dir="$GITLAB_BARE" update-index --add --cacheinfo 160000 "$source_sha" vendor
target_tree="$(GIT_INDEX_FILE="$index" git --git-dir="$GITLAB_BARE" write-tree)"
git --git-dir="$GITLAB_BARE" config user.name 'Prueba SGM'
git --git-dir="$GITLAB_BARE" config user.email 'prueba@example.invalid'
old_target="$(printf 'Archivo SGM: fixture con submódulo\n' | git --git-dir="$GITLAB_BARE" commit-tree "$target_tree")"
git --git-dir="$GITLAB_BARE" update-ref refs/heads/main "$old_target"
old_entry="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- vendor 2>/dev/null || true)"
initial_mode="$(printf '%s\n' "$old_entry" | awk 'NR == 1 {print $1}')"
[ "$initial_mode" = '160000' ] || fail_case "el fixture inicial no contiene el gitlink: $initial_mode"
: > "$CASE_DIR/transport.log"
run_sync --yes --update --path vendor
check_rc_fail
check_contains 'tipo'
check_no_success
check_no_push
after_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
after_entry="$(git --git-dir="$GITLAB_BARE" ls-tree refs/heads/main -- vendor 2>/dev/null || true)"
[ "$after_target" = "$old_target" ] || fail_case "el rechazo modificó el commit del destino"
[ "$after_entry" = "$old_entry" ] || fail_case "el rechazo modificó el submódulo del destino"
finish_case

# 36. La salida exitosa termina bajo un PTY, limpia TMP_ROOT y conserva el PWD.
begin_case "éxito, cierre y limpieza con terminal pseudo-interactiva"
new_fixture
new_tmp_dir
before_pwd=$PWD
SYNC_PTY=1
run_sync --yes --path README.md
unset SYNC_PTY
finish_tmp_dir
check_rc_ok
check_contains '[OK] Publicación verificada'
[ "$PWD" = "$before_pwd" ] || fail_case "el shell invocador cambió de directorio"
check_tmp_empty
[ -n "$(ref_sha "$GITLAB_BARE" refs/heads/main)" ] || fail_case "no se verificó la publicación"
finish_case

# 37. Un error antes de publicar conserva el código 1 y también cierra el PTY.
begin_case "error antes de publicar con terminal pseudo-interactiva"
new_fixture
new_tmp_dir
SYNC_PTY=1
run_sync --yes --path docs/no-existe
unset SYNC_PTY
finish_tmp_dir
check_rc_fail
[ "$RC" -eq 1 ] || fail_case "el error previo debe devolver 1; se recibió $RC"
check_tmp_empty
check_no_target
check_no_push
finish_case

# 38. La cancelación interactiva conserva su código y no deja procesos colgados.
begin_case "cancelación con terminal pseudo-interactiva"
new_fixture
new_tmp_dir
SYNC_STDIN_SET=1
SYNC_STDIN=$'n\n'
SYNC_PTY=1
run_sync --path docs
unset SYNC_STDIN_SET SYNC_STDIN SYNC_PTY
finish_tmp_dir
check_rc_fail
[ "$RC" -eq 1 ] || fail_case "la cancelación debe devolver 1; se recibió $RC"
check_contains 'Publicación cancelada'
check_tmp_empty
check_no_target
check_no_push
finish_case

# 39–40. INT y TERM conservan 130/143 y limpian el contexto bajo un PTY.
for signal in INT TERM; do
  begin_case "interrupción $signal con terminal pseudo-interactiva"
  new_fixture
  new_tmp_dir
  make_interrupt_wrapper "$signal"
  PATH="$CASE_DIR/bin:$ORIGINAL_PATH"
  export PATH
  export SGM_TEST_INTERRUPT_PUSH=1
  SYNC_PTY=1
  run_sync --yes --path docs
  unset SGM_TEST_INTERRUPT_PUSH SYNC_PTY
  PATH="$ORIGINAL_PATH"
  export PATH
  finish_tmp_dir
  if [ "$signal" = INT ]; then expected_rc=130; else expected_rc=143; fi
  check_rc_fail
  [ "$RC" -eq "$expected_rc" ] || fail_case "$signal debe devolver $expected_rc; se recibió $RC"
  check_contains 'Interrupción'
  check_tmp_empty
  check_no_target
  check_no_success
  finish_case
done

# 41. Un error sintético de rm se muestra y registra sin cambiar el código original.
begin_case "error de limpieza visible y código original"
new_fixture
mkdir -p "$CASE_DIR/bin"
cat > "$CASE_DIR/bin/rm" <<EOF
#!/usr/bin/env bash
printf 'fallo sintético de limpieza\\n' >&2
"$REAL_RM" "\$@"
exit 1
EOF
chmod +x "$CASE_DIR/bin/rm"
PATH="$CASE_DIR/bin:$ORIGINAL_PATH"
export PATH
run_sync --yes --path README.md
PATH="$ORIGINAL_PATH"
export PATH
check_rc_ok
check_contains 'fallo sintético de limpieza'
check_contains 'No se pudo limpiar'
if ! grep -Fq 'No se pudo limpiar' "$CASE_DIR/sync.log"; then
  fail_case "el error de limpieza no quedó registrado"
fi
[ -n "$(ref_sha "$GITLAB_BARE" refs/heads/main)" ] || fail_case "el fallo de limpieza alteró la publicación"
finish_case

printf '\nRESUMEN: %s casos correctos; %s casos fallidos.\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
