# Resultados de las pruebas sintéticas

## Identificación de las versiones

- **Versión anterior 2.0:** commit `505e3a81eff36cbef698405c91d97e7caa0d03c1`.
  Sus 15 casos fueron ejecutados antes de esta corrección y terminaron con **15 correctos y 0 fallos**.
  Esos resultados son históricos: la suite actual adapta los casos 1–15 porque `--path` ahora es obligatorio y las URLs de las pruebas ya no se reescriben con `insteadOf`.
- **Versión corregida 2.1:** suite actual, ejecutada en la rama `arena/aff25a33-search-sgm`.
  Resultado final: **41 casos correctos y 0 casos fallidos**.
  Las ejecuciones anteriores de 30 casos (`7b88bf69419f081e5439e46125a50b85e7c08e77`) y 35 casos (`664c243b49287e326ad7c545102762989c17e7ca`) son históricas; los casos 36–41 corresponden a esta corrección de cierre.
- La aprobación técnica final de **Cris** sigue pendiente. Ninguna prueba autoriza el uso con repositorios reales.

## Ejecución de la versión corregida

```bash
bash tools/sync_sgm/tests/run_tests.sh
```

```text
RESUMEN: 41 casos correctos; 0 casos fallidos.
```

La suite crea repositorios Git y `bare` dentro de un directorio temporal. Las URLs SSH ficticias se resuelven mediante un wrapper local que ejecuta `git upload-pack` y `git receive-pack` sobre esos repositorios; no hay conexiones externas. No se usan repositorios reales, credenciales reales ni publicación externa. El secreto del caso 26 es ficticio y sirve para comprobar que no aparece en la salida o el registro.

## Causa y corrección del cierre

La reproducción con un PTY mostró que `rm -r` solicitaba confirmación para los archivos de solo lectura creados por Git (modo `444`) y quedaba esperando una respuesta. La limpieza usa ahora stdin no interactivo (`</dev/null`), sin `rm -rf`, para evitar ese prompt. Los errores de `rm` permanecen visibles y se añade una advertencia `WARN` al registro; el código de salida original se conserva.

Los casos 36–40 ejecutan el script completo bajo un PTY con `script` y `timeout` como red de seguridad. Estas herramientas son sólo dependencias de las pruebas; el script no las requiere.

## Casos de la versión corregida

La columna «Origen» distingue los casos conservados/adaptados de los nuevos.

| # | Origen | Caso | Resultado observado |
|---|---|---|---|
| 1 | Conservado/adaptado | URL autorizada sin redirecciones y publicación correcta | **PASS**. Se verificó el SHA remoto, la referencia de origen y la ausencia de archivos no seleccionados y etiquetas. |
| 2 | Conservado/adaptado | Varias rutas válidas y archivos no seleccionados | **PASS**. Solo se archivaron `docs` y `README.md`. |
| 3 | Conservado/adaptado | `dry-run` | **PASS**. No creó ni modificó la rama de destino. |
| 4 | Conservado/adaptado | Repositorio no autorizado | **PASS**. Fue rechazado antes de publicar. |
| 5 | Conservado/adaptado | Remoto incorrecto por URL | **PASS**. La URL distinta de la autorizada fue rechazada. |
| 6 | Conservado/adaptado | Remoto incorrecto por host | **PASS**. El host no permitido fue rechazado. |
| 7 | Conservado/adaptado | Remoto de destino ausente | **PASS**. La operación terminó en error. |
| 8 | Conservado/adaptado | Rama de origen inexistente | **PASS**. No se publicó nada. |
| 9 | Conservado/adaptado | Cambios locales sin confirmar | **PASS**. El worktree sucio bloqueó la operación. |
| 10 | Conservado/adaptado | Fallo de publicación | **PASS**. El hook sintético hizo fallar el push; no hubo mensaje de éxito ni rama creada. |
| 11 | Conservado/adaptado | Interrupción durante el proceso | **PASS**. TERM devolvió exactamente `143`; no hubo mensaje de éxito ni rama creada. |
| 12 | Conservado/adaptado | Conservación ante operación rechazada | **PASS**. El commit y el contenido del destino permanecieron idénticos. |
| 13 | Conservado/adaptado | Actualización válida con fast-forward | **PASS**. El nuevo commit fue hijo del anterior y conservó la referencia actualizada. |
| 14 | Conservado/adaptado | Divergencia del origen | **PASS**. Se detectó y el destino conservó su SHA. |
| 15 | Conservado/adaptado | Cancelación interactiva | **PASS**. Responder `n` canceló sin crear la rama. |
| 16 | **Nuevo** | Ausencia de `--path` | **PASS**. Se rechazó incluso con `--dry-run`, antes de contactar el transporte. |
| 17 | **Nuevo** | Una ruta válida | **PASS**. Publicó solamente el contenido de `docs` y `SGM_ORIGEN.txt`. |
| 18 | **Nuevo** | Ruta inexistente en el commit remoto | **PASS**. Fue rechazada antes del push. |
| 19 | **Nuevo** | Ruta fuera de la raíz | **PASS**. `../README.md` y el componente final `docs/.` fueron rechazados antes de cualquier transporte. |
| 20 | **Nuevo** | Rutas ambiguas o solapadas | **PASS**. `docs` y `docs/guia.txt` fueron rechazadas antes del transporte. |
| 21 | **Nuevo** | `insteadOf` global redirige el destino | **PASS**. Se detectó la URL efectiva distinta y no se contactó el transporte. |
| 22 | **Nuevo** | `insteadOf` local redirige el destino | **PASS**. Se detectó y no se publicó. |
| 23 | **Nuevo** | `insteadOf` heredado por variables de entorno | **PASS**. La configuración heredada fue detectada. |
| 24 | **Nuevo** | `pushInsteadOf` local con `pushurl` explícito | **PASS**. Se rechazó antes de cualquier transporte. |
| 25 | **Nuevo** | Destino efectivo incorrecto en el origen | **PASS**. La reescritura del origen impidió continuar. |
| 26 | **Nuevo** | Credenciales ficticias en una URL reescrita | **PASS**. El secreto ficticio no apareció en la salida ni en `sync_sgm.log`. |
| 27 | **Nuevo** | Actualización que eliminaría archivos | **PASS**. Se rechazó y el commit del destino no cambió. |
| 28 | **Nuevo** | `pushInsteadOf` global con `pushurl` explícito | **PASS**. Se detectó la reescritura antes de cualquier transporte y no se modificó el destino. |
| 29 | **Nuevo** | `pushInsteadOf` local heredado por `include.path` | **PASS**. Se copió la regla heredada y se rechazó antes de cualquier transporte. |
| 30 | **Nuevo** | `pushInsteadOf` por configuración de entorno | **PASS**. Se detectó la regla heredada antes de cualquier transporte. |
| 31 | **Nuevo** | Archivo normal convertido en symlink | **PASS**. Se rechaza por los modos `100644` → `120000`; el commit y la entrada del destino permanecen intactos. |
| 32 | **Nuevo** | Archivo normal conservado como archivo normal | **PASS**. La actualización de contenido se publica y el modo permanece `100644`. |
| 33 | **Nuevo** | Symlink existente convertido en archivo normal | **PASS**. Se rechaza por los modos `120000` → `100644`; el commit y el contenido del destino permanecen intactos. |
| 34 | **Nuevo** | Directorio convertido en archivo normal | **PASS**. Se detecta la entrada `040000` y se rechaza sin modificar el destino. |
| 35 | **Nuevo** | Submódulo convertido en archivo normal | **PASS**. Se detecta el gitlink `160000` y se rechaza sin modificar el destino. |
| 36 | **Nuevo** | Éxito y cierre bajo PTY | **PASS**. Devolvió `0`, verificó la publicación, conservó el `PWD` del invocador y dejó `TMPDIR` vacío. |
| 37 | **Nuevo** | Error antes de publicar bajo PTY | **PASS**. Devolvió `1`, no creó el destino y dejó la limpieza temporal vacía. |
| 38 | **Nuevo** | Cancelación bajo PTY | **PASS**. Devolvió `1`, conservó el mensaje de cancelación y no dejó procesos ni archivos temporales. |
| 39 | **Nuevo** | INT bajo PTY | **PASS**. Devolvió exactamente `130` y completó la limpieza temporal. |
| 40 | **Nuevo** | TERM bajo PTY | **PASS**. Devolvió exactamente `143` y completó la limpieza temporal. |
| 41 | **Nuevo** | Error visible de limpieza | **PASS**. El error sintético de `rm` aparece en salida y registro; el código original y la publicación no cambiaron. |

## Pruebas de la versión anterior

Los 15 casos de la versión 2.0 cubrieron: publicación correcta, selección con `--path`, `dry-run`, repositorio no autorizado, remoto incorrecto por URL y host, remoto ausente, rama inexistente, cambios locales, fallo de push, interrupción, conservación ante rechazo, actualización fast-forward, divergencia y cancelación interactiva. Todos fueron **PASS** en el commit `505e3a8`.

Esos casos de prueba usaban `insteadOf` para redirigir URLs HTTPS ficticias a repositorios locales. Esa técnica ya no es válida para las pruebas de seguridad de la versión 2.1: los casos nuevos comprueban precisamente su rechazo, y las operaciones positivas usan URLs SSH sin reescrituras.

## Límites de la ejecución

- No se probaron autenticación real de GitLab, permisos de servidor, red real ni Termux en un dispositivo físico.
- La interrupción se simuló en el límite del push; no representa todas las interrupciones posibles de red.
- Las pruebas demuestran el comportamiento local de validación, preparación, push y verificación; no autorizan el uso real.
- Los casos PTY requieren `script` y `timeout` en el entorno de pruebas; no se probaron en un Termux físico.
