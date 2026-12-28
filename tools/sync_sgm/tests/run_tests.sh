#!/usr/bin/env bash
# Pruebas sintéticas de sync_sgm.sh. No usa repositorios externos ni credenciales.
# Las URL ficticias se reescriben a repositorios bare dentro de un directorio temporal.
set -eu
set -o pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../../.." && pwd -P)"
SCRIPT="$ROOT_DIR/tools/sync_sgm/sync_sgm.sh"
REAL_GIT="$(command -v git)"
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

new_fixture() {
  CASE_N=$((CASE_N + 1))
  CASE_DIR="$SUITE_TMP/case-$CASE_N"
  SRC="$CASE_DIR/work/proyecto"
  ORIGIN_BARE="$CASE_DIR/origin.git"
  GITLAB_BARE="$CASE_DIR/gitlab.git"
  GITCONFIG="$CASE_DIR/gitconfig"
  ORIGIN_URL="https://github.com/sintetico/origin.git"
  GITLAB_URL="https://gitlab.com/sintetico/archivo.git"
  ALLOW="proyecto|$ORIGIN_URL|$GITLAB_URL"
  TEST_REPO="proyecto"
  mkdir -p "$SRC"
  : > "$GITCONFIG"
  export GIT_CONFIG_GLOBAL="$GITCONFIG"
  export GIT_CONFIG_NOSYSTEM=1
  export GIT_TERMINAL_PROMPT=0

  git init -q "$SRC"
  git -C "$SRC" branch -M main
  git -C "$SRC" config user.name 'Prueba SGM'
  git -C "$SRC" config user.email 'prueba@example.invalid'
  printf 'contenido inicial\n' > "$SRC/README.md"
  printf 'conservar\n' > "$SRC/keep.txt"
  mkdir -p "$SRC/docs" "$SRC/node_modules"
  printf 'guía\n' > "$SRC/docs/guia.txt"
  printf 'dependencia\n' > "$SRC/node_modules/dependencia.js"
  printf 'secreto sintético\n' > "$SRC/.env"
  printf 'temporal\n' > "$SRC/temporal.log"
  git -C "$SRC" add -A
  git -C "$SRC" commit -qm 'fixture inicial'
  git -C "$SRC" tag v1

  git init -q --bare "$ORIGIN_BARE"
  git init -q --bare "$GITLAB_BARE"
  git -C "$SRC" remote add origin "$ORIGIN_URL"
  git -C "$SRC" remote add gitlab "$GITLAB_URL"

  # Todas las URL ficticias usadas por las pruebas tienen réplica local.
  cat > "$GITCONFIG" <<EOF
[url "file://$ORIGIN_BARE"]
    insteadOf = $ORIGIN_URL
[url "file://$GITLAB_BARE"]
    insteadOf = $GITLAB_URL
    insteadOf = https://gitlab.com/otro/archivo.git
    insteadOf = https://example.com/sintetico/archivo.git
[credential]
    helper =
EOF
  git -C "$SRC" push -q origin main
  git -C "$SRC" push -q origin v1
}

run_sync() {
  local stdin_file="$CASE_DIR/stdin"
  : > "$stdin_file"
  if [ "${SYNC_STDIN_SET:-0}" -eq 1 ]; then
    printf '%s' "$SYNC_STDIN" > "$stdin_file"
  fi
  if env \
      SGM_WORK_DIR="$CASE_DIR/work" \
      SGM_LOG_FILE="$CASE_DIR/sync.log" \
      SGM_ALLOWED_REPOS="$ALLOW" \
      GIT_CONFIG_GLOBAL="$GITCONFIG" \
      GIT_CONFIG_NOSYSTEM=1 \
      GIT_TERMINAL_PROMPT=0 \
      bash "$SCRIPT" --repo "$TEST_REPO" "$@" <"$stdin_file" >"$CASE_DIR/output.log" 2>&1; then
    RC=0
  else
    RC=$?
  fi
}

# 1. Publicación correcta, exclusiones y ausencia de etiquetas.
begin_case "publicación correcta y archivos seleccionados por defecto"
new_fixture
run_sync --yes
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
for required in README.md keep.txt docs/guia.txt SGM_ORIGEN.txt; do
  printf '%s\n' "$files" | grep -Fxq "$required" || fail_case "falta $required"
done
for forbidden in .env temporal.log node_modules/dependencia.js; do
  if printf '%s\n' "$files" | grep -Fxq "$forbidden"; then
    fail_case "se archivó un archivo excluido: $forbidden"
  fi
done
if git --git-dir="$GITLAB_BARE" show-ref --tags --quiet; then
  fail_case "se copiaron etiquetas"
fi
finish_case

# 2. Selección explícita de rutas.
begin_case "selección explícita con --path"
new_fixture
run_sync --yes --path docs --path README.md
check_rc_ok
files="$(git --git-dir="$GITLAB_BARE" ls-tree -r --name-only refs/heads/main 2>/dev/null || true)"
printf '%s\n' "$files" | grep -Fxq 'docs/guia.txt' || fail_case "falta docs/guia.txt"
printf '%s\n' "$files" | grep -Fxq 'README.md' || fail_case "falta README.md"
if printf '%s\n' "$files" | grep -Fxq 'keep.txt'; then
  fail_case "se incluyó una ruta no solicitada"
fi
finish_case

# 3. Dry-run no publica.
begin_case "dry-run sin publicación"
new_fixture
run_sync --dry-run
check_rc_ok
check_contains 'DRY-RUN completado; no se publicó nada.'
check_no_target
finish_case

# 4. Repositorio no autorizado.
begin_case "repositorio no autorizado"
new_fixture
TEST_REPO="otro"
run_sync --yes
check_rc_fail
check_contains 'Repositorio no autorizado'
check_no_target
finish_case

# 5. Remoto de destino con otra URL, aunque el host sea GitLab.
begin_case "remoto incorrecto por URL"
new_fixture
git -C "$SRC" remote set-url gitlab https://gitlab.com/otro/archivo.git
run_sync --yes
check_rc_fail
check_contains 'no coincide con la URL autorizada'
check_no_target
finish_case

# 6. Host incorrecto.
begin_case "remoto incorrecto por host"
new_fixture
git -C "$SRC" remote set-url gitlab https://example.com/sintetico/archivo.git
run_sync --yes
check_rc_fail
check_contains 'host incorrecto'
check_no_target
finish_case

# 7. Remoto ausente.
begin_case "remoto de destino ausente"
new_fixture
git -C "$SRC" remote remove gitlab
run_sync --yes
check_rc_fail
check_contains "remoto 'gitlab' no existe"
check_no_target
finish_case

# 8. Rama de origen inexistente.
begin_case "rama de origen inexistente"
new_fixture
run_sync --yes --source-branch no-existe
check_rc_fail
check_contains 'no existe en GitHub'
check_no_target
finish_case

# 9. Cambios locales sin confirmar.
begin_case "cambios locales sin confirmar"
new_fixture
printf 'cambio sin confirmar\n' >> "$SRC/README.md"
run_sync --yes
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
run_sync --yes
check_rc_fail
check_contains 'Falló la publicación'
if ! grep -Fq 'fallo sintético de recepción' "$CASE_DIR/sync.log"; then
  fail_case "el detalle del error no quedó en el registro"
fi
check_no_success
check_no_target
finish_case

# 11. Interrupción en el límite del push, mediante un wrapper temporal de git.
begin_case "interrupción durante el proceso"
new_fixture
mkdir -p "$CASE_DIR/bin"
cat > "$CASE_DIR/bin/git" <<EOF
#!/usr/bin/env bash
for arg in "\$@"; do
  if [ "\$arg" = "push" ] && [ "\${SGM_TEST_INTERRUPT_PUSH:-0}" = "1" ]; then
    kill -TERM "\$PPID"
    exit 143
  fi
done
exec "$REAL_GIT" "\$@"
EOF
chmod +x "$CASE_DIR/bin/git"
PATH="$CASE_DIR/bin:$ORIGINAL_PATH"
export PATH
export SGM_TEST_INTERRUPT_PUSH=1
run_sync --yes
unset SGM_TEST_INTERRUPT_PUSH
PATH="$ORIGINAL_PATH"
export PATH
check_rc_fail
check_contains 'Interrupción'
check_no_success
check_no_target
finish_case

# 12. Una operación rechazada conserva el commit y los archivos existentes.
begin_case "conservación de datos ante operación rechazada"
new_fixture
run_sync --yes
check_rc_ok
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
old_content="$(git --git-dir="$GITLAB_BARE" show refs/heads/main:README.md 2>/dev/null || true)"
run_sync --yes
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
run_sync --yes
check_rc_ok
old_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
printf 'nuevo contenido\n' > "$SRC/nuevo.txt"
git -C "$SRC" add nuevo.txt
git -C "$SRC" commit -qm 'nuevo commit de desarrollo'
git -C "$SRC" push -q origin main
new_source="$(ref_sha "$ORIGIN_BARE" refs/heads/main)"
run_sync --yes --update
check_rc_ok
new_target="$(ref_sha "$GITLAB_BARE" refs/heads/main)"
[ -n "$new_target" ] && [ "$new_target" != "$old_target" ] \
  || fail_case "no se creó un nuevo commit de archivo"
parent="$(git --git-dir="$GITLAB_BARE" rev-parse "$new_target^" 2>/dev/null || true)"
[ "$parent" = "$old_target" ] || fail_case "el nuevo commit no es hijo del archivo anterior"
meta="$(git --git-dir="$GITLAB_BARE" show refs/heads/main:SGM_ORIGEN.txt 2>/dev/null || true)"
printf '%s\n' "$meta" | grep -Fq "origen_commit: $new_source" \
  || fail_case "no se actualizó la referencia de origen"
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
# El objeto alternativo queda disponible al fetch del destino temporal.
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
run_sync --yes --update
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
run_sync
unset SYNC_STDIN_SET SYNC_STDIN
check_rc_fail
check_contains 'Publicación cancelada'
check_no_success
check_no_target
finish_case

printf '\nRESUMEN: %s casos correctos; %s casos fallidos.\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
