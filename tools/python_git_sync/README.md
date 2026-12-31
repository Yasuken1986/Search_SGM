# Sincronizador GitLab ↔ GitHub en Python

Herramienta local para orquestar transferencias Git con Python y Git nativo. No
necesita paquetes Python externos ni servicios de pago.

## Recuperación y arquitectura

No se encontró una implementación Python anterior en el árbol y el historial
local inspeccionados, ni en las ramas accesibles de `Will5733620/Rep_ChatGpt`.
Por tanto, **esta versión se desarrolló desde cero**; no se afirma haber recuperado
un programa anterior. El archivo Bash adjunto se usó solo como referencia de la
functionalidad deseada.

El prototipo Bash tiene problemas concretos: ruta fija, `git pull`, suposición
de `main`/`master`, falta de ramas independientes, ausencia de detección de
divergencias y confirmación, y un `[OK]` incluso cuando un push falla. La opción
bidireccional era solo un marcador de posición.

La arquitectura elegida es pequeña y previsible:

- Python solo orquesta; Git transporta objetos, autores, fechas y commits.
- El origen se lee en un repositorio `mirror` temporal, nunca en el directorio
  de trabajo del usuario.
- Las rutas y URLs se pasan como argumentos separados, sin shell; los espacios
  en directorios son compatibles.
- El destino se consulta y se hace `fetch` explícitamente antes de publicar.
- No se usa `git pull`, no se hacen merges automáticos y no se borran referencias.
- El directorio temporal se elimina al terminar; el PWD del invocador no cambia.

## Seguridad del historial

Cada operación calcula primero si el destino está vacío, es un ancestro del
origen o contiene una situación insegura:

| Situación | Comportamiento |
|---|---|
| Rama destino inexistente | Crea la rama con el SHA del origen, previa confirmación. |
| Destino ancestro del origen | Permite únicamente una publicación de avance rápido. |
| Mismo SHA | No publica nada. |
| Destino más avanzado | Rechaza; no pierde los commits del destino. |
| Historiales divergentes | Rechaza; no hace merge automático. |
| Historiales sin ancestro común | Rechaza y explica la alternativa segura. |

Para el caso de un commit inicial independiente en el destino, la herramienta no
hace push forzado ni borra ese commit. La alternativa segura es elegir una rama
destino nueva y repetir la operación, o integrar manualmente ambos historiales
en una copia revisada y después usar una actualización de avance rápido. El
programa no decide por el usuario cómo resolver esa divergencia.

`--all-branches` transfiere **todas las ramas del origen conservando sus nombres**.
Es una elección explícita del usuario, no una suposición. Antes de publicar
analiza todas las ramas; si una es insegura, no publica ninguna. No borra ramas
que existan solamente en el destino. Para nombres diferentes entre varios
pares de ramas, usa varias operaciones con `--source-branch` y
`--destination-branch`.

`--include-tags` agrega únicamente etiquetas nuevas. Si una etiqueta ya existe
con otro valor, se rechaza la operación antes del push. Las etiquetas y ramas
existentes no se sobrescriben ni se eliminan.

## Instalación en Termux

Desde la raíz del repositorio:

```bash
pkg install git python
python3 --version
git --version
```

No hace falta `pip install`. Se recomienda Python 3.8 o posterior y una versión
actual de Git.

## Uso interactivo

```bash
python3 tools/python_git_sync/sync_git.py
```

El menú está en español y permite elegir dirección, repositorios, ramas,
simulación e inclusión de etiquetas. Antes de cualquier publicación solicita una
confirmación explícita.

## Uso por argumentos CLI

Simulación de GitLab → GitHub con ramas diferentes (usa marcadores de posición, no los
repositorios reales del caso):

```bash
python3 tools/python_git_sync/sync_git.py gitlab-to-github \
  --source 'https://gitlab.com/USUARIO/REPOSITORIO.git' \
  --source-branch main \
  --destination 'https://github.com/USUARIO/REPOSITORIO.git' \
  --destination-branch Rama_Nueva \
  --dry-run
```

Para publicar después de revisar el plan, repite el comando sin `--dry-run` y
responde `s` a la confirmación. El comando inverso es:

```bash
python3 tools/python_git_sync/sync_git.py github-to-gitlab \
  --source 'https://github.com/USUARIO/REPOSITORIO.git' \
  --source-branch Rama_Origen \
  --destination 'https://gitlab.com/USUARIO/REPOSITORIO.git' \
  --destination-branch Rama_Destino \
  --dry-run
```

También existe `sync` para cualquier par de remotos Git, útil para rutas locales:

```bash
python3 tools/python_git_sync/sync_git.py sync \
  --source '/ruta/origen' --source-branch main \
  --destination '/ruta/destino.git' --destination-branch Destino \
  --dry-run
```

Transferencia completa de ramas con el mismo nombre:

```bash
python3 tools/python_git_sync/sync_git.py sync \
  --source '/ruta/origen' --destination '/ruta/destino.git' \
  --all-branches --dry-run
```

Agregar etiquetas nuevas:

```bash
# Añade --include-tags a cualquiera de los comandos anteriores.
```

`--yes` omite la confirmación y debe usarse solo cuando el usuario haya
autorizado expresamente esa publicación. Sin `--yes`, la CLI siempre pregunta.

## Credenciales y errores

No guardes tokens, contraseñas ni claves en el código, el README ni archivos
versionados. Usa la configuración de credenciales de Git o un agente SSH ya
autorizado. Aunque la salida redacta URLs con credenciales, incluir una URL con
token en el comando puede dejarla en el historial del shell o en la lista de
procesos; por eso se recomienda no hacerlo.

Los errores de conexión y autenticación se muestran sin una traza innecesaria y
sin publicar. `GIT_TERMINAL_PROMPT=0` evita que Git quede esperando credenciales
interactivas; la autenticación debe resolverse mediante Git/SSH configurado.

Códigos de salida: `0` para operación segura, simulación o destino ya actualizado;
`1` para error, rechazo o cancelación; `130` para interrupción; `2` para error de
argumentos de `argparse`.

## Pruebas locales

```bash
python3 -m unittest discover -s tools/python_git_sync/tests -v
```

La suite usa solamente repositorios Git temporales y locales. Cubre ramas con
nombres diferentes, conservación de SHA/autor/fecha, destinos vacíos y no vacíos,
avance rápido, divergencia, historiales independientes, rechazo de
sobrescrituras, ida y vuelta, rutas con espacios, errores de conectividad y
autenticación, cancelación, etiquetas, modo completo y menú interactivo.

Resultado de la ejecución local: **13 pruebas correctas, 0 fallidas**.

## Limitaciones y publicación

- No se ejecutó la transferencia real del caso GitLab → GitHub del encargo.
- No se probó en un Termux físico ni contra servicios reales; las pruebas son
  locales y reproducibles.
- Solo se transfieren commits presentes en las referencias del origen; cambios
  locales sin commit no forman parte del historial transferido.
- No se hacen merges automáticos ante divergencias.
- La publicación múltiple y la publicación con etiquetas usan `--atomic`; si el
  servidor no admite esa capacidad, Git rechaza la operación en lugar de publicar
  parcialmente.
- Publicación autorizada por el usuario: esta entrega se publica en la rama
  `arena/aff25a33-search-sgm` del repositorio `Yasuken1986/Search_SGM`, donde la
  sesión tiene acceso. No se creó `tools/python-git-sync`, no se publicó en
  `Will5733620/Rep_ChatGpt`, no se modificó `main` y no se creó un PR nuevo; el
  PR existente de la sesión no se modificó. El SHA y los enlaces exactos se
  incluyen en el informe final.
