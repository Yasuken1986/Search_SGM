# Auditoría de `sync_sgm.sh` v1

## Alcance y estado

- Se auditó estáticamente el adjunto `bash sync_sgm.sh` (2561 bytes), que contiene un script generador y el código de la v1.
- No se ejecutó la v1 ni se conectó a GitHub o GitLab reales.
- La versión corregida es **2.0**, en [`sync_sgm.sh`](sync_sgm.sh).
- La aprobación de **Cris** sigue pendiente; esta auditoría no autoriza su uso con repositorios reales.

## Decisión arquitectónica aplicada

La v2 implementa únicamente **GitHub → GitLab**, como archivador controlado de proyectos terminados. No implementa la opción bidireccional ni la dirección GitLab → GitHub. El archivo se crea a partir de un commit concreto de la rama de GitHub, con una referencia registrada en `SGM_ORIGEN.txt`; no se copian indiscriminadamente ramas, etiquetas ni el historial del origen.

## Defectos declarados y corrección

| # | Defecto de la v1 | Evidencia en la v1 | Corrección en la v2 |
|---|---|---|---|
| 1 | La opción bidireccional no realiza operación | El caso `3)` solo imprime «Script preparado para expansiones futuras» | Se eliminó el menú bidireccional. Solo existe el flujo unidireccional GitHub → GitLab. |
| 2 | No valida el repositorio de trabajo | Solo comprueba `[ -d "$REPO" ]`; no comprueba que sea Git ni que sea la raíz | Se validan nombre, directorio, repositorio Git, raíz real y árbol de trabajo limpio antes de operar. |
| 3 | No comprueba ramas remotas | Usa `checkout`/`pull` con `main` o `master` sin verificar la rama remota | Se consultan `refs/heads/<rama>` con `ls-remote`, se obtiene el commit y se comprueba que no cambie durante la lectura. |
| 4 | Oculta errores y puede informar éxitos falsos | `git push ... 2>/dev/null || echo ...` y después `[OK] Sincronización ... completada` | Los errores de Git se muestran y registran. El mensaje de éxito solo aparece si `push` terminó con código 0 y `ls-remote` confirma el mismo SHA. |
| 5 | No detecta divergencias | No compara el origen local/remoto ni el archivo de destino existente | Se rechaza una rama local distinta de GitHub, se valida la procedencia del archivo existente y se comprueba que el commit anterior sea ancestro del origen actual. |
| 6 | No valida direcciones ni nombres de remotos | No hay lista de repos, validación de hosts ni comprobación de URLs | Cada autorización exige `nombre|URL_GitHub|URL_GitLab`; se validan nombres de remotos, hosts exactos, esquemas y URLs exactas. |
| 7 | No gestiona adecuadamente ramas y etiquetas | Cambia ramas localmente y empuja la rama existente sin control de referencias o etiquetas | Solo se archiva una rama explícita, con `fetch --no-tags` y un refspec de una rama. No se copian etiquetas ni historial del origen. |
| 8 | Faltan mecanismos contra publicaciones parciales o destinos incorrectos | No hay `dry-run`, confirmación, refspec explícito ni verificación posterior | Hay autorización exacta, `dry-run`, confirmación, una única refspec sin forzar, nueva lectura antes del push y verificación del SHA remoto. |

## Hallazgos adicionales de la v1

1. La opción 2 invierte el flujo previsto (GitLab → GitHub), contrario a la decisión arquitectónica.
2. `git pull` puede modificar el trabajo local según la configuración de Git; no existe una política de divergencia o conflictos.
3. `checkout main 2>/dev/null || git checkout master` puede ocultar el error de la primera operación y cambiar de rama sin una comprobación controlada.
4. El push publica el historial y el árbol de la rama local existente, no un commit de archivo limpio y seleccionado.
5. No hay exclusiones para dependencias, archivos temporales o posibles archivos sensibles.
6. No hay registro permanente, manejo de `INT`/`TERM`, limpieza temporal ni tratamiento de un push ambiguo por interrupción de red.
7. No hay confirmación explícita ni protección contra un destino que ya contiene información.
8. El generador exterior imprime éxito al crear el archivo, lo que no debe confundirse con una sincronización correcta.

## Medidas de seguridad de la v2

- Repositorio temporal `bare`; el repositorio local de trabajo solo se lee.
- Árbol obtenido con `git archive` desde el commit remoto, no desde archivos locales no confirmados.
- Commit de archivo creado con `commit-tree`; actualización solo como commit hijo y `push` normal, sin `--force` ni `reset --hard`.
- `SGM_ORIGEN.txt` conserva URL, rama y SHA de origen, además de URL y rama de destino.
- Las operaciones rechazadas no modifican el destino; las interrupciones se comunican como estado ambiguo si corresponde.

## Verificación

La suite sintética [`tests/run_tests.sh`](tests/run_tests.sh) ejecutó **15 casos con 0 fallos**. El detalle está en [`RESULTADOS_PRUEBAS.md`](RESULTADOS_PRUEBAS.md). Las pruebas no usan repositorios externos, credenciales ni publicaciones reales.
