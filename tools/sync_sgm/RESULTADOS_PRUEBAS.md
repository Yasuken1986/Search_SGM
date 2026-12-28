# Resultados de las pruebas sintéticas

## Ejecución

Comando reproducible:

```bash
bash tools/sync_sgm/tests/run_tests.sh
```

Resultado observado:

```text
RESUMEN: 15 casos correctos; 0 casos fallidos.
```

La suite crea repositorios Git y `bare` dentro de un directorio temporal. Las URL ficticias de GitHub/GitLab se reescriben mediante una configuración temporal de Git a esos repositorios locales. No se utilizaron redes externas, repositorios reales, credenciales reales ni publicación externa. El wrapper de interrupción y el hook de fallo son artefactos sintéticos de la suite.

## Casos y resultados

| Caso | Resultado observado |
|---|---|
| 1. Publicación correcta | **PASS**. Se creó la rama de destino y se verificó el SHA remoto. `SGM_ORIGEN.txt` conservó el commit de origen; se excluyeron `.env`, `temporal.log` y `node_modules`; no se copiaron etiquetas. |
| 2. Selección con `--path` | **PASS**. Se incluyeron solo `docs` y `README.md`, además de la referencia obligatoria. |
| 3. `dry-run` | **PASS**. Terminó con código 0 y no creó ni modificó la rama de destino. |
| 4. Repositorio no autorizado | **PASS**. Fue rechazado antes de publicar. |
| 5. Remoto incorrecto por URL | **PASS**. Una URL de GitLab distinta de la autorizada fue rechazada. |
| 6. Remoto incorrecto por host | **PASS**. Un host no permitido fue rechazado. |
| 7. Remoto de destino ausente | **PASS**. Fue detectado y la operación terminó en error. |
| 8. Rama de origen inexistente | **PASS**. `ls-remote` no encontró la rama y no se publicó nada. |
| 9. Cambios locales sin confirmar | **PASS**. El estado sucio del worktree bloqueó la operación. |
| 10. Fallo de publicación | **PASS**. Un hook sintético `pre-receive` hizo fallar el push; el script devolvió error, no imprimió éxito y no creó la rama de destino. El detalle quedó en el registro. |
| 11. Interrupción durante el proceso | **PASS**. Una señal `TERM` simulada en el límite del push produjo código de error, advertencia de interrupción y ningún mensaje de éxito. |
| 12. Conservación ante rechazo | **PASS**. Al intentar archivar sobre una rama existente sin `--update`, el commit y el contenido del destino permanecieron idénticos. |
| 13. Actualización válida | **PASS**. El nuevo archivo fue un commit hijo del anterior, con push fast-forward y referencia de origen actualizada. |
| 14. Divergencia del origen | **PASS**. Un commit anterior que no era ancestro del origen actual fue detectado; el destino conservó su SHA. |
| 15. Cancelación interactiva | **PASS**. Responder `n` canceló la publicación, devolvió error y no creó la rama de destino. |

## Cobertura y límites de esta ejecución

- Se comprobó el comportamiento local de validación, preparación, push y verificación.
- No se probaron autenticación real de GitLab, permisos de servidor, red real ni un dispositivo Android/Termux físico.
- La interrupción se simuló en el límite del push; no simula todas las posibles interrupciones de red.
- Una prueba sintética no autoriza el uso con repositorios reales. La aprobación de **Cris** sigue pendiente.

## Artefactos

- Script: [`sync_sgm.sh`](sync_sgm.sh)
- Suite: [`tests/run_tests.sh`](tests/run_tests.sh)
- Uso: [`USUARIO_TERMUX.md`](USUARIO_TERMUX.md)
- Riesgos: [`LIMITACIONES_Y_RIESGOS.md`](LIMITACIONES_Y_RIESGOS.md)
