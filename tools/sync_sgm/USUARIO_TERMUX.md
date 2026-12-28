# `sync_sgm.sh` 2.0 — funcionamiento y uso en Termux

> **Estado: pendiente de aprobación de Cris.** No ejecutar contra repositorios reales hasta esa aprobación. Las pruebas sintéticas no conceden autorización de uso.

## 1. Propósito

Archiva de forma controlada un proyecto terminado desde **GitHub** (desarrollo principal) hacia **GitLab** (archivo). No hay sincronización bidireccional, publicación en GitHub ni fusión automática de ramas.

El archivo se genera desde el commit concreto de la rama de GitHub. El repositorio local se usa solo para validaciones y lecturas; la preparación y el commit se hacen en un repositorio temporal `bare`.

## 2. Dependencias

Termux debe proporcionar:

- Bash 4 o superior.
- Git con soporte de `git archive`, pathspec de exclusión y `commit-tree`.
- `tar` y utilidades básicas de coreutils (`mktemp`, `date`, `dirname`, `cat`, `wc`).
- `awk` para leer la referencia de origen.

No se necesita Python, Node ni un servicio adicional. En un Termux real, comprobar los comandos con `command -v bash git tar awk` antes de usar el script.

## 3. Configuración obligatoria

El directorio de trabajo debe contener una carpeta por repositorio autorizado. Los nombres de remotos predeterminados son `origin` (GitHub) y `gitlab` (GitLab).

```bash
export SGM_WORK_DIR="/storage/emulated/0/Download/GitHub Store/lab_sgm"

# Ejemplo de configuración para un repositorio autorizado; no executes la sincronización.
git -C "$SGM_WORK_DIR/mi_proyecto" remote add origin \
  https://github.com/owner/mi_proyecto.git
git -C "$SGM_WORK_DIR/mi_proyecto" remote add gitlab \
  https://gitlab.com/group/mi_proyecto.git

export SGM_ALLOWED_REPOS='mi_proyecto|https://github.com/owner/mi_proyecto.git|https://gitlab.com/group/mi_proyecto.git'
```

Formato de cada entrada:

```text
nombre_local|URL_exacta_de_GitHub|URL_exacta_de_GitLab
```

Varias entradas se separan con espacios o saltos de línea. Las URL configuradas en los remotos deben coincidir **exactamente** con la autorización. No se aceptan URLs con credenciales, consultas o fragmentos. Se admiten HTTPS, SSH y el formato `git@host:ruta`; para GitLab autoalojado, configurable `SGM_GITLAB_HOST` con el host y, si corresponde, el puerto.

Otras variables opcionales:

```text
SGM_GITHUB_HOST (defecto: github.com)
SGM_GITLAB_HOST (defecto: gitlab.com)
SGM_ORIGIN_REMOTE (defecto: origin)
SGM_GITLAB_REMOTE (defecto: gitlab)
SGM_SOURCE_BRANCH (defecto: main)
SGM_TARGET_BRANCH (defecto: main)
SGM_LOG_FILE (defecto: $SGM_WORK_DIR/sync_sgm.log)
SGM_GIT_USER y SGM_GIT_EMAIL (autor del commit de archivo)
```

No escribas tokens, contraseñas ni claves privadas en el script, la autorización o el registro.

## 4. Revisión sin publicar

Desde la raíz del repositorio:

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --dry-run
```

El `dry-run`:

- valida autorización, remotos, ramas, estado local y destino;
- prepara el commit temporal;
- ejecuta solamente `git push --dry-run` para comprobar su viabilidad;
- no actualiza referencias ni publica información.

Puede contactar el remoto y usar la autenticación ya configurada; no es una operación offline.

Para limitar el archivo a rutas concretas, repetir `--path`:

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto \
  --path docs --path README.md --dry-run
```

Sin `--path`, se archiva el árbol del commit con las exclusiones aplicadas. Los archivos no confirmados o no rastreados no se copian porque el árbol procede del commit, no del worktree. Un archivo ignorado pero ya rastreado puede archivarse si no coincide con una exclusión.

## 5. Publicación controlada

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto
```

El script muestra repositorio, URL de destino, rama y commit, y espera confirmación `s`. Cualquier otra respuesta cancela la operación. `--yes` evita la pregunta solo cuando se usa conscientemente en automatización:

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --yes
```

No usar `--yes` como sustituto de la revisión del `dry-run`.

### Si la rama de destino ya existe

Sin `--update`, el script se niega a sobrescribirla. `--update` solo es válido para una rama de archivo SGM reconocida:

- el HEAD debe ser un commit con mensaje `Archivo SGM:`;
- debe existir `SGM_ORIGEN.txt` con la misma URL, rama y destino;
- el commit de origen anterior debe ser ancestro del commit actual, o ser el mismo;
- el nuevo commit debe ser hijo del archivo anterior y el push debe ser fast-forward.

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --update --dry-run
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --update
```

Si el destino contiene cambios manuales o no es un archivo SGM reconocible, hay que revisarlo manualmente; el script no realiza fusiones ni fuerza el push.

## 6. Referencia y contenido del archivo

Cada commit contiene `SGM_ORIGEN.txt` con:

```text
origen_repositorio
origen_rama
origen_commit
fecha_archivo
archivador
destino_repositorio
destino_rama
gitlab_project
```

El commit inicial es raíz: no enlaza con los commits de GitHub. Las etiquetas no se copian. Las exclusiones se aplican siempre a `.git`, `.svn`, `node_modules`, entornos Python, `build`, `dist`, `coverage`, `out`, cachés de herramientas, `.env`, `.env.*`, `*.tmp`, `*.log` y `*.swp` (incluidos subdirectorios para los patrones temporales).

## 7. Registro, errores e interrupciones

El registro predeterminado es `$SGM_WORK_DIR/sync_sgm.log`. Contiene validaciones, commits, salida detallada de Git y errores.

- Código `0`: éxito verificado o `dry-run` completado.
- Código `1`: validación, preparación, push o verificación fallida.
- Código `130`: interrupción `INT`.
- Código `143`: interrupción `TERM`.

Después de un error de red o una interrupción durante el push, el estado puede ser ambiguo. El script no declara éxito y pide comprobar GitLab antes de reintentar. No afirma que el destino quedó intacto sin consultarlo.

## 8. Enlaces

- [Auditoría de la v1](AUDITORIA_V1.md)
- [Resultados de pruebas sintéticas](RESULTADOS_PRUEBAS.md)
- [Limitaciones y riesgos pendientes](LIMITACIONES_Y_RIESGOS.md)
- [Suite reproducible](tests/run_tests.sh)
