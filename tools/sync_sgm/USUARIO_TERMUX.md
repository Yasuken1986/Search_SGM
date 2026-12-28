# `sync_sgm.sh` 2.1 — funcionamiento y uso en Termux

> **Estado: pendiente de aprobación de Cris.** No ejecutar contra repositorios reales hasta esa aprobación. Las pruebas sintéticas no conceden autorización de uso.

## 1. Propósito

Archiva de forma controlada un proyecto terminado desde **GitHub** (desarrollo principal) hacia **GitLab** (archivo). No hay sincronización bidireccional, publicación en GitHub ni fusión automática de ramas.

El archivo se genera desde el commit concreto de la rama de GitHub. El repositorio local se usa para validaciones y lecturas; la preparación y el commit se hacen en un repositorio temporal `bare`.

## 2. Dependencias

Termux debe proporcionar:

- Bash 4 o superior.
- Git con `git archive`, pathspec, `commit-tree` y `git ls-remote --get-url`.
- `tar` y utilidades básicas de coreutils (`mktemp`, `date`, `dirname`, `cat`, `wc`).
- `awk` para leer la referencia de origen.

No se necesita Python, Node ni un servicio adicional. En Termux, comprobar los comandos con `command -v bash git tar awk` antes de usar el script.

## 3. Configuración obligatoria

El directorio de trabajo debe contener una carpeta por repositorio autorizado. Los nombres de remotos predeterminados son `origin` (GitHub) y `gitlab` (GitLab).

```bash
export SGM_WORK_DIR="/storage/emulated/0/Download/GitHub Store/lab_sgm"

# Ejemplo de configuración; no executes la sincronización.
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

Varias entradas se separan con espacios o saltos de línea. Las URLs de los remotos deben coincidir **exactamente** con la autorización. No se aceptan URLs con credenciales en el componente de autoridad, consultas o fragmentos. Se admiten HTTPS, SSH y el formato `git@host:ruta`; para GitLab autoalojado, configure `SGM_GITLAB_HOST` con el host y, si corresponde, el puerto.

### URLs efectivas y autenticación

Antes de operar, el script comprueba con Git las URLs efectivas de lectura y push. La validación del push se hace antes de cualquier consulta remota (`ls-remote`). Si una regla global, local, heredada por `include.path` o de entorno `insteadOf` o `pushInsteadOf` las cambia, se detiene antes de consultar o publicar. No basta con que la URL declarada parezca correcta.

Se conserva la configuración local de credenciales, HTTP y SSH necesaria para autenticación. Las reglas `url.*` locales, incluidas las heredadas por `include.path`, se copian al repositorio temporal para que la validación y el push compartan el mismo contexto; no se copian `pushurl`. El push y el `dry-run` usan el remoto temporal sin `pushurl`, de modo que la comprobación y la publicación aplican la misma resolución de Git. Si una regla desvía una URL autorizada, la operación se detiene. No escriba tokens, contraseñas, claves privadas ni cabeceras de autenticación en el script, la autorización o el registro. El script omite la salida bruta de Git de los registros para proteger credenciales.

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

## 4. Selección obligatoria de rutas

**Debe indicar al menos un `--path`.** Sin esa opción, incluso con `--dry-run`, el script rechaza la operación. No archiva el repositorio completo por omisión.

Las rutas son relativas a la raíz del commit remoto de origen. Puede repetir `--path` para varias rutas:

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto \
  --path docs --path README.md --dry-run
```

Reglas de selección:

- Cada ruta debe existir en el commit remoto seleccionado.
- No se admiten rutas absolutas, componentes `..` o `.`, separadores ambiguos, metacaracteres de pathspec ni rutas que escapen de la raíz.
- Las rutas duplicadas o solapadas, como `docs` y `docs/guia.txt`, se rechazan.
- Solo se archivan los contenidos de las rutas indicadas y el metadato obligatorio `SGM_ORIGEN.txt`.
- **No hay exclusiones automáticas generales.** Si selecciona un directorio, su contenido se incluye dentro de esa selección. Revise especialmente dependencias, archivos temporales y posibles archivos sensibles antes de publicar.

## 5. Revisión sin publicar

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --path docs --dry-run
```

El `dry-run` valida autorización, URLs efectivas, remotos, ramas, estado local, rutas y destino; prepara el commit temporal y ejecuta solamente `git push --dry-run`. No actualiza referencias ni publica información. Puede contactar el remoto y usar la autenticación ya configurada; no es una operación offline.

## 6. Publicación controlada

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --path docs
```

El script muestra repositorio, remoto de destino autorizado, rama y commit, y espera confirmación `s`. Cualquier otra respuesta cancela la operación. `--yes` evita la pregunta solo cuando se usa conscientemente en automatización:

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --path docs --yes
```

No usar `--yes` como sustituto de la revisión del `dry-run`.

### Si la rama de destino ya existe

Sin `--update`, el script se niega a sobrescribirla. `--update` solo es válido para una rama de archivo SGM reconocida:

- el HEAD debe ser un commit con mensaje `Archivo SGM:`;
- debe existir `SGM_ORIGEN.txt` con la misma URL, rama y destino;
- el commit de origen anterior debe ser ancestro del commit actual, o ser el mismo;
- la selección actual debe cubrir todos los archivos existentes del archivo de destino;
- no se permite eliminar archivos existentes ni cambiar su tipo;
- el nuevo commit debe ser hijo del archivo anterior y el push debe ser fast-forward.

```bash
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --path docs --update --dry-run
bash tools/sync_sgm/sync_sgm.sh --repo mi_proyecto --path docs --update
```

Si el destino contiene cambios manuales, no es un archivo SGM reconocible o la selección cambia de forma insegura, hay que revisarlo manualmente; el script no realiza fusiones ni fuerza el push.

## 7. Referencia y contenido del archivo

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

El commit inicial es raíz: no enlaza con los commits de GitHub. Las etiquetas no se copian. El árbol final se comprueba para impedir que queden archivos ajenos a la selección.

## 8. Registro, errores e interrupciones

El registro predeterminado es `$SGM_WORK_DIR/sync_sgm.log`. Contiene validaciones, commits y errores de la operación. La salida bruta de Git se omite para evitar exponer credenciales.

- Código `0`: éxito verificado o `dry-run` completado.
- Código `1`: validación, preparación, push o verificación fallida.
- Código `130`: interrupción `INT`.
- Código `143`: interrupción `TERM`.

Después de un error de red o una interrupción durante el push, el estado puede ser ambiguo. El script no declara éxito y pide comprobar GitLab antes de reintentar. No afirma que el destino quedó intacto sin consultarlo.

## 9. Enlaces

- [Auditoría de la v1 y resolución de hallazgos](AUDITORIA_V1.md)
- [Resultados de pruebas sintéticas](RESULTADOS_PRUEBAS.md)
- [Limitaciones y riesgos pendientes](LIMITACIONES_Y_RIESGOS.md)
- [Suite reproducible](tests/run_tests.sh)
