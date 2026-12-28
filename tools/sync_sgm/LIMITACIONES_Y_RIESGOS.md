# Limitaciones conocidas y riesgos pendientes

## Estado de aceptación

- **Pendiente la aprobación de Cris.** El script no debe considerarse apto para repositorios reales hasta recibirla.
- No se ejecutó ninguna sincronización real ni se usaron credenciales reales durante esta entrega.
- Las pruebas sintéticas demuestran comportamiento local, no autorizan el uso con GitHub o GitLab reales.

## Funcionalidad deliberadamente no implementada

- No hay sincronización bidireccional ni dirección GitLab → GitHub.
- No es una plataforma general de sincronización Git: no realiza fusiones, rebase ni resolución de conflictos ni replicación continua.
- No copia etiquetas ni el historial de GitHub al archivo inicial.
- No archiva archivos no confirmados o no rastreados porque lee el árbol del commit, no el worktree.

## Límites operativos

1. **Destino existente:** sin `--update` se rechaza. Con `--update` solo se acepta un HEAD de archivo SGM con metadatos coincidentes. Cambios manuales, un HEAD con historia reescrita o una rama ajena requieren revisión manual.
2. **Divergencia:** si el commit de origen registrado ya no es ancestro del origen actual, se rechaza. No se reescribe el historial ni se fuerzan pushes.
3. **Conflictos:** no se resuelven automáticamente. Una actualización que no cumpla las validaciones de procedencia debe revisarse fuera del script.
4. **Exclusiones:** la lista es una lista de exclusión de archivos temporales y posibles archivos sensibles, no un escáner garantizado de información sensible. Revisar siempre las rutas con `--dry-run` y el contenido antes de publicar.
5. **URL y configuración de Git:** `insteadOf`, credential helpers, hooks y configuración de servidor pueden cambiar el comportamiento efectivo. Las pruebas usan `insteadOf` deliberadamente para redirigir URLs ficticias a repositorios locales; revísalos también en Termux antes de un uso autorizado.
6. **Dry-run:** contacta el remoto mediante `push --dry-run`; puede requerir autenticación y no es una comprobación offline. No actualiza referencias.
7. **Interrupción o red ambigua:** si se interrumpe el push, el remoto puede haber cambiado. El script no declara éxito y exige comprobar el SHA remoto antes de reintentar.
8. **Recursos:** repositorios grandes pueden exigir más espacio temporal, memoria o tiempo de red. No hay reanudación automática ni división del archivo en varios pushes.
9. **Entorno real:** no se probó en un dispositivo Android/Termux físico ni contra un servidor GitLab real. Las pruebas se ejecutaron con Git 2.39.5 en el entorno de pruebas.
10. **Autenticación:** el script no gestiona ni almacena tokens. La autenticación segura y los permisos de GitLab son responsabilidad del entorno autorizado, fuera de esta entrega.

## Riesgo residual de publicación

La protección combina lista de autorizaciones con URL exactas, refspec de una sola rama, confirmación, push sin forzar y verificación posterior. Aun así, un servidor, hook o configuración de Git malintencionada o incorrecta puede alterar el resultado. La revisión del `dry-run`, el registro y la comprobación manual después de cualquier error son obligatorios.

## Próximos pasos antes de uso real

1. Revisión y aprobación explícita de **Cris**.
2. Prueba controlada en un laboratorio GitHub/GitLab sintético autorizado por el responsable, sin datos sensibles.
3. Verificación en Termux real de dependencias, URLs, permisos y comportamiento ante interrupciones.
4. Revisión de los archivos seleccionados y de las exclusiones para cada proyecto.
