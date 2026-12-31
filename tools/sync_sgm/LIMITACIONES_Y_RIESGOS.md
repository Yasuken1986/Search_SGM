# Limitaciones conocidas y riesgos pendientes

## Estado de aceptación

- **Pendiente la aprobación de Cris.** La versión 2.1 no debe considerarse apta para repositorios reales hasta recibirla.
- No se ejecutó ninguna sincronización real ni se usaron credenciales reales durante esta entrega.
- Las pruebas sintéticas demuestran comportamiento local; no autorizan el uso con GitHub o GitLab reales.

## Cambios de seguridad de la versión 2.1

1. **URLs efectivas:** antes de consultar o publicar se comparan las URLs declaradas con las URLs que Git resuelve para lectura y push. Se comprueban `insteadOf` y `pushInsteadOf` en los contextos del repositorio local y del repositorio temporal, incluidos configuración global, local, `include.path` y variables de entorno. La comprobación del push se hace en el contexto temporal antes de cualquier consulta remota (`ls-remote`). Si el resultado difiere de la URL exacta autorizada, la operación se detiene.
2. **Revalidación:** las URLs efectivas se comprueban de nuevo antes de `dry-run`, antes del push y antes de verificar el resultado. No se imprime la URL reescrita si difiere, porque podría contener credenciales.
3. **Autenticación y reescrituras:** se conserva la configuración local de credenciales, HTTP y SSH en el repositorio temporal. Las reglas `url.*` locales, incluidas las heredadas por `include.path`, también se copian al contexto temporal para que la validación y el push compartan las mismas reescrituras; no se copian `pushurl`. El push y el `dry-run` usan el remoto temporal sin `pushurl`, igual que la comprobación. La salida bruta de Git no se escribe en el registro para evitar exponer credenciales.
4. **Selección obligatoria:** `--path` es obligatorio y puede repetirse. No se archiva `.` ni el repositorio completo por omisión. Las rutas se validan, deben existir en el commit remoto y no pueden solaparse.
5. **Contenido final:** se comprueba el árbol generado para que solo contenga las rutas seleccionadas y `SGM_ORIGEN.txt`. No hay exclusiones automáticas generales: si el usuario selecciona un directorio, se archiva su contenido dentro de esa selección.
6. **Actualizaciones:** `--update` exige que la selección actual cubra todos los archivos existentes del archivo SGM y rechaza cualquier borrado o cambio de tipo de archivo. No se fuerza el push.

## Funcionalidad deliberadamente no implementada

- No hay sincronización bidireccional ni dirección GitLab → GitHub.
- No es una plataforma general de sincronización Git: no realiza fusiones, rebase ni resolución de conflictos.
- No copia etiquetas ni el historial de GitHub al archivo inicial.
- No archiva archivos no confirmados o no rastreados porque lee el árbol del commit, no el worktree.

## Límites operativos

1. **Destino existente:** sin `--update` se rechaza. Con `--update` solo se acepta un HEAD de archivo SGM con metadatos coincidentes y procedencia válida.
2. **Divergencia:** si el commit de origen registrado ya no es ancestro del origen actual, se rechaza. No se reescribe el historial ni se fuerzan pushes.
3. **Cambios de selección:** si la selección actual no cubre un archivo existente del destino, `--update` se rechaza. Si una actualización eliminaría información o cambiaría el tipo de un archivo, también se rechaza; use otra rama o revisión manual.
4. **Selección de contenido:** no hay una lista de exclusión general de archivos sensibles. El usuario debe revisar cuidadosamente las rutas, especialmente si selecciona dependencias, archivos temporales o posibles archivos sensibles. La selección explícita no sustituye una revisión de secretos.
5. **URLs y configuración de Git:** las reescrituras `insteadOf` y `pushInsteadOf` que alteran las URLs autorizadas son motivo de rechazo. Un wrapper SSH personalizado, proxy, redirección HTTP o hook de servidor forma parte del entorno de transporte y debe revisarse antes de un uso autorizado; no se prueba en esta suite.
6. **`dry-run`:** contacta el remoto mediante `push --dry-run`; puede requerir autenticación y no es una comprobación offline. No actualiza referencias.
7. **Interrupción o red ambigua:** si se interrumpe el push, el remoto puede haber cambiado. El script no declara éxito y exige comprobar el SHA remoto antes de reintentar.
8. **Recursos:** repositorios grandes pueden exigir más espacio temporal, memoria o tiempo de red. No hay reanudación automática ni división del archivo en varios pushes.
9. **Entorno real:** no se probó en un dispositivo Android/Termux físico ni contra un servidor GitLab real. Las pruebas se ejecutaron con Git 2.39.5 en el entorno de pruebas.
10. **Autenticación:** el script no gestiona ni almacena tokens. La autenticación segura y los permisos de GitLab son responsabilidad del entorno autorizado, fuera de esta entrega.

## Riesgo residual de publicación

La protección combina autorización con URL exactas, comprobación de URLs efectivas, refspec de una sola rama, confirmación, push sin forzar y verificación posterior. Un servidor, hook, proxy o configuración de transporte malintencionada o incorrecta puede alterar el resultado. La revisión del `dry-run`, el registro y la comprobación manual después de cualquier error son obligatorios.

## Próximos pasos antes de uso real

1. Revisión y aprobación explícita de **Cris**.
2. Prueba controlada en un laboratorio GitHub/GitLab sintético autorizado por el responsable, sin datos sensibles.
3. Verificación en Termux real de dependencias, URLs, autenticación, permisos y comportamiento ante interrupciones.
4. Revisión de las rutas seleccionadas y del contenido para cada proyecto.
