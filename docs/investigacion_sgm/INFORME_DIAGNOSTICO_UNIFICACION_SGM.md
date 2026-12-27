# INFORME DE DIAGNÓSTICO — UNIFICACIÓN DOCUMENTAL SGM (ETAPA 1) · VERSIÓN CORREGIDA

**Proyecto:** Biblioteca de fuentes SGM (Santo Grial Musical)
**Encargo:** Revisión y corrección del diagnóstico de unificación documental (observaciones de la auditoría de ChatGPT)
**Responsable de la inspección y de la revisión:** Arena
**Fecha del diagnóstico original:** 27 de diciembre de 2026
**Fecha de esta revisión:** 27 de diciembre de 2026
**Fecha del ajuste final:** 27 de diciembre de 2026
**Estado:** Fase 1 — **Diagnóstico final corregido.** No autorizado para implementar la unificación.
**Destino del informe:** auditoría independiente de ChatGPT sobre la versión publicada.

**Alcance de esta revisión:** se corrige el informe anterior y se contrasta nuevamente con los tres documentos originales. No se fusionan documentos, no se crea el documento maestro, no se modifican los originales ni se introduce criterio metodológico nuevo.

---

## A. Verificación de las fuentes

### A.1 Ramos, commits y versión canónica

| Rama | Commit | Contenido relevante |
|---|---|---|
| `Project-search-SGM` | **`125d0db`** | Publicación de los tres documentos (los dos primeros, además, en `public/assets/aistudio/`) |
| `Project-Alice-SDV-SDI` | **`2a23b7b`** | Metodología **V1.3** canónica, referenciada por el Protocolo V1.1 |
| `Project-Alice-SDV-SDI` | **`213f684`** | Metodología **V1.2.1**, base de integración declarada por V1.3 |

**Comprobaciones realizadas (C7):**

- El blob de `docs/investigacion_sgm/INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.3.md` en el commit **`2a23b7b`** tiene SHA git **`5a011484…`**, **idéntico** al documento V1.3 publicado en `Project-search-SGM`. Ambos miden 96.779 bytes. → Verificado.
- En el commit **`213f684`** existe `INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.2.md`, cuya cabecera declara **«Versión: 1.2.1»**. Es la base que la propia V1.3 declara («Base de integración: metodología v1.2.1, commit 213f684»). → Verificado.
- `213f684` es de 2026-12-25 y `2a23b7b` de 2026-12-26: **etapas secuenciales de la misma evolución documental**, no versiones rivales.
- **Versión canónica que debe usar el documento maestro:** **Metodología V1.3, commit `2a23b7b`** (el Protocolo V1.1 ya la fija así). La copia de `Project-search-SGM` es byte-idéntica y sirve de duplicado local.

### A.2 Rutas exactas y metadatos (Project-search-SGM, `125d0db`)

| # | Ruta exacta | Bytes | Líneas | Blob git |
|---|---|---:|---:|---|
| 1 | `INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.3.md` | 96.779 | 781 | `5a011484…` |
| 2 | `PROTOCOLO OPERATIVO SGM V1.1.md` | 25.914 | 453 | `f794df82…` |
| 3 | `Search_SGM.md` | 27.933 | 560 | `54f68acb…` |

**Copias duplicadas (byte-idénticas, mismo blob):**

- `public/assets/aistudio/INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.3_378d83f9.md` → idéntico al documento 1.
- `public/assets/aistudio/PROTOCOLO_OPERATIVO_SGM_V1.1_3e2ba967.md` → idéntico al documento 2.
- `Search_SGM.md` no tiene copia.

### A.3 Confirmación de lectura completa

Los tres documentos fueron leídos íntegramente (781 / 453 / 560 líneas; el documento 1 en dos pasadas). No se utilizó ninguna versión externa ni copia local como sustituto de los documentos publicados en GitHub. La revisión contrastó de nuevo las secciones citadas con los textos originales.

### A.4 Genealogía de versiones (corrección del punto C7)

| Etapa | Commit | Archivo | Versión | Fecha |
|---|---|---|---|---|
| Base | — | documento base | v1.1 | — |
| Base de integración | `213f684` | `INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.2.md` | **1.2.1** | 2026-12-25 |
| Integración | `2a23b7b` | `INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.3.md` | **1.3** | 2026-12-26 |
| Copia local | `125d0db` | `INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.3.md` | 1.3 | 2026-12-26 |

**Interpretación corregida:** las referencias `213f684` y `2a23b7b` **no son versiones rivales**. `213f684` es la base (v1.2.1) y `2a23b7b` es la integración v1.3 que el Protocolo V1.1 ya declaró como referencia. La copia de `Project-search-SGM` coincide en SHA con `2a23b7b`. No existe conflicto de versiones; existe una genealogía que el documento maestro debe declarar.

---

## B. Análisis comparativo (corregido)

### B.1 Duplicaciones exactas (se mantienen)

| # | Instrucción | Search_SGM.md | Protocolo V1.1 | Metodología V1.3 |
|---|---|---|---|---|
| D1 | Evidencia antes que reputación; ninguna edición es superior por nombre, país, formato o precio | §4.1 | §3.1, §3.4–§3.7 | §0.3 (vi)–(viii), §1 |
| D2 | Prohibido inventar ediciones, catálogos, matrices, mediciones, URLs o enlaces | §12, §9.J, §7 | §3.13, §5, §12 | §13.3 |
| D3 | El DR no es un veredicto ni un umbral automático | §6 Fase 5 regla 1, §12 | §3.8, §4 CAPA 3 | §9.3 |
| D4 | La ausencia de LOG/CUE/documentación no demuestra defecto | §8 | §3.9, §4 CAPA 2 | §12.2 |
| D5 | Disponibilidad ≠ autenticidad ≠ autorización | §8, §12 | §3.15, §4 CAPA 5, §12 | §12.1 C, §10.4 |
| D6 | Separación: edición / prensada / transferencia / archivo | §4.3 | §6.2 | §2, §9.4.1 |
| D7 | Cuatro ejes y tres estados del universo | §6 Fase 6, §9.G | §6.1 | §9.4.1 |
| D8 | No declarar SGM definitivo sin evidencia y escucha | §9.L, §12 | §11 | §12.2 |
| D9 | No afirmar haber escuchado o inspeccionado material no recibido | §8, §10, §12 | §11, §12 | §9.4.1 |
| D10 | Modelo de cinco capas | §8 | §4 | §2 |
| D11 | Instrucción de inicio | §13 | §13 | §14 (paso 1) |
| D12 | Independencia de fuentes | §6 Fase 7, §9.J | §5 | §16, §10.3 |

### B.2 Coincidencias parciales (se mantienen)

| # | Contenido | Diferencia relevante |
|---|---|---|
| P1 | Principios obligatorios | Search_SGM §4 (3 bloques), Protocolo §3 (19 ítems), Metodología §0.3 (8 confusiones). Misma doctrina, distinta granularidad. |
| P2 | Cinco capas | Metodología §2 y Protocolo §4 comparten orden; Search_SGM §8 reordena. |
| P3 | Formatos admitidos | Metodología §9.5 (códecs), Search_SGM §5 (soportes y plataformas), Protocolo §4 CAPA 4 (formato/códec real). |
| P4 | Ripeadores | Metodología §7 (fuente) vs Protocolo §4 y Search_SGM §6 (genérico). |
| P5 | Japonesas / MFSL / primer prensado | Metodología §3, §4, §6 (desarrolla) vs Protocolo §3.4–§3.6 y Search_SGM §4.1/§5 (principio). |
| P6 | Adquisición | Metodología §10 (detallado) vs Protocolo §4 CAPA 5 y Search_SGM §8/§12 (genérico). |
| P7 | Flujo de trabajo | Metodología §14 (8 pasos) vs Search_SGM §6 (7 fases) vs Protocolo §4/§6. |
| P8 | Control de calidad / seguridad / limitaciones | Search_SGM §10, Protocolo §12, Metodología §15. Solapamiento parcial, funciones distintas. |
| P9 | Fuentes | Metodología §16 vs Protocolo §5 vs Search_SGM §6 Fase 7 y §9.J. |
| P10 | Conservación vs categorías | Protocolo §7 (3 estados) vs Metodología §12.2 (6 categorías) vs Search_SGM §8 (sin categorías). |

### B.3 Contenidos complementarios (se mantienen)

1. **Metodología** define *qué* se evalúa y *por qué*.
2. **Protocolo** define *cómo* se investiga y se informa.
3. **Search_SGM** define *qué debe hacer Alice*.
4. Search_SGM §3 → metodología + protocolo; Protocolo §1 → metodología; Metodología §16/§18 → estructura externa.

### B.4 Estado corregido de los puntos de contradicción

| # | Punto | Estado corregido | Fundamento |
|---|---|---|---|
| **C1** | Estructuras de informe | **No es una incompatibilidad.** Son tres estructuras con distinta granularidad; el Protocolo §9 permite adaptarlas; la integración es posible sin perder campos. | Protocolo §9 («adaptándola cuando el tipo de fuente no requiera alguno de los campos»); Search_SGM §9; Metodología §13 |
| **C2** | Taxonomías de afirmación | **No son equivalentes ni rivales.** Mezclan dimensiones distintas; requiere tabla de correspondencias y taxonomía canónica por ejes. | Search_SGM §4.2; Protocolo §8; Metodología §13.3 |
| **C3** | Cinco capas | **No es una contradicción.** Equivalencias con distinto orden y desglose; Search_SGM no redefine la metodología. | Metodología §2; Protocolo §4; Search_SGM §8 |
| **C4** | Comunidades vs fuentes ilegales | Se mantiene: distinguir uso documental de adquisición/difusión. | Metodología §10.3; Search_SGM §12 |
| **C5** | Publicación vs no modificar repositorio | Se mantiene: publicar informes nuevos; no modificar rectores. | Search_SGM §11; Protocolo §13 |
| **C6** | Secuencia de inicio | Se mantiene: arranque único. | Protocolo §13; Search_SGM §13 |
| **C7** | Referencias y commits | **Corregido:** no son versiones rivales; son etapas de la misma evolución; canónica = V1.3 en `2a23b7b`. | Verificado por SHA (A.1 y A.4) |
| **C8** | Identificación preliminar | Se mantiene: excepción con autorización, marcada preliminar. | Search_SGM §3.4; Protocolo §1 |
| **C9** | Tablas de evidencia | Se mantiene: unificar esquema. | Search_SGM §9.F; Protocolo §9.C; Metodología §13.2 |
| **C10** | Nomenclatura | Se mantiene: normalizar. | — |

---

## C. Jerarquía y relaciones (se mantiene)

### C.1 Función de cada documento

1. **Metodología V1.3 — documento rector.** Criterios: SGM, cinco capas, A/B/C, seis categorías, formatos, clasificación, limitaciones, pendientes.
2. **Protocolo V1.1 — documento operativo.** Procedimientos, controles, evidencias, certeza, informe, estados operativos. No reemplaza ni redefine al rector.
3. **Search_SGM.md — instrucciones para Alice.** Búsquedas, identificación, fuentes, informes, entrega. Declara a los otros dos como autoridad.

### C.2 Autoridad

**Metodología V1.3 > Protocolo V1.1 > Search_SGM.md.** El protocolo lo declara (§1, §12); Search_SGM §3 lo refuerza.

### C.3 Dependencias

Search_SGM → metodología + protocolo; Protocolo → metodología; Metodología → registro de pendientes y bibliografía externos. La genealogía de versiones (A.4) no altera esta jerarquía.

---

## D. Propuesta corregida de integración

### D.1 Principios de arquitectura

1. Un solo documento de consulta para Alice, en tres bloques que reflejen la jerarquía: requisitos metodológicos → procedimientos operativos → instrucciones de trabajo.
2. Conservar literalmente los criterios metodológicos (Parte I).
3. Eliminar solo duplicaciones reales.
4. Mantener las distinciones con funciones distintas (seis categorías vs tres estados; A/B/C vs cinco capas; criterio vs procedimiento vs instrucción).
5. Resolver las contradicciones sin ocultarlas, con tablas de correspondencia y procedencia.
6. No introducir criterios nuevos.

### D.2 Índice propuesto del documento maestro (se mantiene con ajustes)

**Parte 0 — Identidad, autoridad y uso**

- 0.1 Propósito y alcance · 0.2 Jerarquía y prevalencia · 0.3 Procedencia y genealogía de versiones · 0.4 Cómo usarlo (Alice) · 0.5 Taxonomías canónicas y equivalencias

**Parte I — Requisitos metodológicos** (de V1.3, se conserva)

- I.1 SGM y las cuatro preguntas (§0–§1) · I.2 Cinco capas de evidencia (§2) · I.3 Evaluaciones A/B/C (§12.1) · I.4 Seis categorías y promoción/degradación (§12.2–§12.3) · I.5 Formatos y documentación mínima (§9.5) · I.6 Primer prensado, ediciones japonesas, MFSL, riperes (§3–§7) · I.7 Integridad de extracción (§8) · I.8 Evaluación técnica y cuatro ejes (§9.1–§9.4.1) · I.9 Disponibilidad y adquisición (§10) · I.10 Relevancia para stems (§11) · I.11 Limitaciones (§15)

**Parte II — Procedimientos operativos** (de V1.1, se conserva/adapta)

- II.1 Función y responsabilidad (§2) · II.2 Principios obligatorios (§3) · II.3 Modelo operativo de cinco capas (§4) + equivalencia · II.4 Investigación web y fuentes (§5) · II.5 Identificación y comparación (§6) · II.6 Clasificación operativa (§7) + equivalencia con las seis categorías · II.7 Estado de la evidencia (§8) + taxonomía canónica · II.8 Interacción con el usuario (§10) · II.9 Investigación vs evaluación auditiva (§11) · II.10 Reglas de seguridad (§12)

**Parte III — Instrucciones de trabajo para Alice** (de Search_SGM.md, se conserva/adapta)

- III.1 Rol y objetivo (§2) · III.2 Datos de entrada y arranque (§1, §13) · III.3 Alcance (§5) · III.4 Plan de investigación: 7 fases (§6) + equivalencia con capas/evaluaciones · III.5 Búsqueda en Yandex (§7) · III.6 Evaluación y priorización (§8) · III.7 Formato del informe (formato canónico A–P, ver D.3) · III.8 Control de calidad (§10) · III.9 Publicación y entrega (§11) · III.10 Límites y prohibiciones (§12)

**Parte IV — Anexos**

- A. Plantilla de informe canónica · B. Fichas de edición y de archivo · C. Tablas de evidencia · D. Glosario y equivalencias (taxonomías, capas, secciones) · E. Bibliografía (Metodología §16) · F. Registro de pendientes D1–D10 + pendientes locales · G. Registro de cambios del maestro

### D.3 Estructura del informe canónica (resolución de C1) y cobertura de campos

**Procedencia y adaptabilidad:** el Protocolo §9 A–H es la estructura operativa y **permite adaptar los campos**; Search_SGM §9 A–L es la estructura de entrega para Alice, más granular; la Metodología §13 es la plantilla por álbum con la ficha de archivo y la evaluación A/B/C. El formato canónico se construye sobre la estructura más granular (Search_SGM) e incorpora los campos que aportan el Protocolo y la Metodología.

**Índice A–P corregido:**

| Sección canónica | Contenido | Procedencia |
|---|---|---|
| **A. Identificación de la obra y del encargo** | Artista, álbum/título, año original, edición investigada, país, sello, catálogo, matriz y códigos (Metodología §13.1); fecha de investigación, alcance y formatos, documentos consultados y versiones, limitaciones de acceso (Search_SGM §9.A); ediciones localizadas y alcance (Protocolo §9.A) | Fusión |
| **B. Resumen ejecutivo** | Identificación lograda, familias/ediciones, prioridades, incertidumbres, universo de masterings determinado o no (Search_SGM §9.B) | Conservar |
| **C. Mapa de ediciones** | Tabla: ID, país/año, formato, sello, catálogo, barcode, variante, masterización/fuente declarada, certeza (Search_SGM §9.C) | Conservar |
| **D. Fichas de las ediciones** | Sello, catálogo, país, año, formato, matrices/SID/IFPI, identificadores, evidencia de identidad, diferencias (Protocolo §9.B); nombre exacto, barcode, matriz completa, ingeniero/estudio/transferencia, evidencia técnica, confirmado/inferido/pendiente, fuentes directas (Search_SGM §9.D); ingeniero, año, diferencias, evidencia de dinámica/procesado, observaciones (Metodología §13.1); **ficha técnica del archivo**: formato/extensión, códec real, modo, PCM/DSD, resolución y canales, integridad de decodificación (Metodología §13.2) | Fusión |
| **E. Genealogía de masterings** | Relaciones confirmadas, declaradas e inferidas (Search_SGM §9.E) | Conservar |
| **F. Evaluación A — masterización contextualizada** | Objeto; resultado técnico (indicador, valor y unidad, método y versión, objeto y alcance, referencia, limitación); escucha; registro de los cuatro ejes; búsqueda del universo y estado; referencia a B (Protocolo §9.C + Metodología §13.2) | Fusión |
| **G. Evaluación B — identidad, extracción, integridad y procedencia** | Evidencia de extracción, procedencia, responsable del ripeo, confianza, distinción extracción/integridad/autenticidad (Protocolo §9.C + Metodología §13.2) | Fusión |
| **H. Evaluación C — localización, disponibilidad y adquisición** | Cuatro campos separados (localización, disponibilidad, adquisición, autorización) con estado, fuente y fecha (Protocolo §9.C + Metodología §12.1) | Fusión |
| **I. Comparación entre ediciones** | Diferencias demostradas; validez del contraste por objetos, método y etapas (masterización, transferencia, soporte, extracción, procesamiento) (Protocolo §9.D) | Conservar |
| **J. Evidencia técnica y discrepancias** | Tabla: objeto exacto, indicador/dato, valor y unidad, método y versión, fuente, naturaleza de la afirmación, limitación (Search_SGM §9.F + Metodología §13.2) | Fusión |
| **K. Clasificación SGM y operativa** | Categoría de la escala de seis niveles (Metodología §12.2) y estado CONSERVAR / EN OBSERVACIÓN / DESCARTAR (Protocolo §9.G y §7), con justificación, evidencia decisiva e información pendiente | Fusión |
| **L. Riesgos, contradicciones y pendientes** | Registro trazable de pendientes vinculado a apartado y evidencia; referencia al registro D1–D10 (Protocolo §9.E + Search_SGM §9.K + Metodología §18) | Fusión |
| **M. Priorización y próximos pasos** | Por qué merece localizarse, identificadores, evidencia que falta, dato físico, qué cambia la prioridad; solicitudes concretas (LOG, CUE, fotos, identificadores, metadatos, hashes, muestras) (Search_SGM §9.H + Protocolo §9.H) | Fusión |
| **N. Consultas preparadas para Yandex** | Consultas agrupadas por candidato (Search_SGM §9.I) | Conservar |
| **O. Fuentes consultadas** | URL, título, tipo, afirmación que respalda, fecha, limitaciones (Protocolo §9.F + Search_SGM §9.J) | Fusión |
| **P. Conclusión provisional** | Mejor identificadas, prioridad, masterizaciones, qué no afirmar, conclusión SGM o pendiente (Search_SGM §9.L) | Conservar |

**Cobertura de campos de las plantillas originales:**

| Campo original | Fuente | Sección A–P |
|---|---|---|
| Artista, álbum, título, año original, ediciones localizadas, alcance | Protocolo §9.A; Search_SGM §9.A; Metodología §13.1 | **A** |
| Edición investigada, país, sello, catálogo, matriz, códigos | Metodología §13.1; Protocolo §9.B | **A, D** |
| Fecha de investigación, documentos consultados y versiones, limitaciones de acceso | Search_SGM §9.A | **A** |
| Resumen ejecutivo | Search_SGM §9.B | **B** |
| Mapa de ediciones | Search_SGM §9.C | **C** |
| Fichas: sello, catálogo, país, año, formato, matrices/SID/IFPI, identificadores, evidencia, diferencias | Protocolo §9.B; Search_SGM §9.D | **D** |
| Ficha técnica del archivo (códec, modo, resolución, integridad) | Metodología §13.2 | **D** |
| Masterización: ingeniero, año, diferencias, dinámica/procesado, observaciones | Metodología §13.1 | **D, F** |
| Extracción: LOG/CUE, AccurateRip/CTDB, controles, alcance | Metodología §13.1 | **G** |
| Integridad y procedencia del archivo: códec, decodificación, hashes, vínculo, confianza | Metodología §13.1 | **G** |
| Disponibilidad: localización, existencia, adquisición, autorización | Metodología §13.1 | **H** |
| Evaluación final: A, B, categoría, evidencias favorables/desfavorables/pendientes | Metodología §13.1 | **F, G, K, L** |
| Evaluación A contextualizada (objeto, resultado técnico, escucha, registro de ejes, referencia a B) | Metodología §13.2 | **F** |
| Evaluación B (extracción e integridad/procedencia) | Metodología §13.2 | **G** |
| Evaluación C (estado de disponibilidad) | Metodología §13.2 | **H** |
| Cuatro ejes y tres estados del universo | Metodología §9.4.1; Protocolo §6.1 | **F** |
| Clasificación operativa (3 estados) | Protocolo §7 | **K** |
| Clasificación SGM (6 categorías) | Metodología §12.2 | **K** |
| Comparación entre ediciones | Protocolo §9.D | **I** |
| Evidencia técnica y discrepancias | Search_SGM §9.F; Metodología §13.2 | **J** |
| Genealogía de masterings | Search_SGM §9.E | **E** |
| Consultas Yandex | Search_SGM §9.I | **N** |
| Fuentes consultadas | Protocolo §9.F; Search_SGM §9.J | **O** |
| Pendientes y plan de comprobación | Protocolo §9.E; Search_SGM §9.K | **L** |
| Priorización para localización | Search_SGM §9.H | **M** |
| Próximos pasos | Protocolo §9.H | **M** |
| Conclusión provisional | Search_SGM §9.L | **P** |
| Clases de afirmación | Search_SGM §4.2; Protocolo §8; Metodología §13.3 | **Anexo D / taxonomía canónica (D.4)** |

**Conclusión de C1:** el índice A–P **sí contempla todos los elementos** de las tres plantillas. Se conserva, con la incorporación explícita de la **ficha técnica del archivo** en la sección D y del **registro de pendientes** en la sección L. El Protocolo §9 sigue permitiendo omitir campos que el tipo de fuente no requiera.

### D.4 Correspondencia de taxonomías de afirmación (resolución de C2)

**Tabla de correspondencias:**

| Etiqueta original | Documento | Significado | Equivalencia propuesta | Tratamiento en el documento maestro |
|---|---|---|---|---|
| HECHO DOCUMENTADO | Search_SGM §4.2 | Respaldado directamente por una fuente identificable | Equivalente a «Datos comprobados» (Metodología §13.3) y a HECHO DOCUMENTADO (Protocolo §8) | Categoría epistemológica canónica |
| Datos comprobados | Metodología §13.3 | Verificado contra fuentes identificables (Discogs, MusicBrainz, LOG, checksums, fotografías) | Equivalente a HECHO DOCUMENTADO | Unificar bajo HECHO DOCUMENTADO, conservando los ejemplos de fuentes |
| DECLARACIÓN DE FABRICANTE/SELLO/INGENIERO | Search_SGM §4.2 | Información atribuida a quien la declara; no es verificación independiente | **Parcial** con «Declaraciones del publicador» (Metodología §13.3); el ámbito es más amplio | Tipo de fuente canónico; conservar el ámbito |
| Declaraciones del publicador | Metodología §13.3 | Afirmaciones de quien publica el archivo o del responsable del ripeo, no contrastables con artefactos | **Parcial** con la anterior | Tipo de fuente canónico; distinguir de la declaración de fabricante/sello/ingeniero |
| DATO DE BASE DE DATOS | Search_SGM §4.2 | Registro de Discogs, MusicBrainz, DR Database u otra base; conservar referencia y límites | **Sin equivalente exacto** en las otras dos | Tipo de fuente canónico |
| Opiniones de comunidad | Metodología §13.3 | Valoraciones de foros y comparaciones, identificadas como tales | **Sin equivalente exacto** | Tipo de fuente canónico |
| INFERENCIA | Search_SGM §4.2 | Conclusión razonable derivada de indicios, no confirmada | Equivalente a INFERENCIA (Protocolo §8) y a «Inferencias de Alice» (Metodología §13.3) | Categoría epistemológica canónica; conservar la autoría |
| Inferencias de Alice | Metodología §13.3 | Deducciones metodológicas marcadas como inferencias, nunca como hechos | Equivalente a INFERENCIA | Unificar, conservando la autoría explícita |
| HIPÓTESIS | Search_SGM §4.2 | Posibilidad que necesita comprobación | Equivalente a HIPÓTESIS (Protocolo §8) | Categoría epistemológica canónica |
| NO DETERMINADO | Search_SGM §4.2 | La información disponible no permite concluir | **Parcial** con ASUNTO PENDIENTE (Protocolo §8), pero de naturaleza distinta (epistémica vs flujo) | Categoría epistemológica canónica; no fusionar con ASUNTO PENDIENTE |
| CONTRADICCIÓN DOCUMENTAL | Search_SGM §4.2 | Dos o más fuentes incompatibles no reconciliadas | **Parcial** con la expresión «contradictoria» (Protocolo §8) | Categoría epistemológica canónica; unificar la expresión |
| ASUNTO PENDIENTE | Protocolo §8 | Cuestión no resuelta que requiere información, documentación o comprobación | **Parcial** con NO DETERMINADO, pero es un estado de flujo | Estado de flujo canónico, separado de la naturaleza epistemológica |
| verificada / parcialmente respaldada / no verificada / contradictoria | Protocolo §8 | Grado de respaldo de una conclusión; no son categorías SGM | **Sin equivalente exacto** | Eje de verificación canónico, separado de la naturaleza epistemológica |

**Taxonomía canónica propuesta (tres ejes ortogonales):**

- **Eje 1 — Naturaleza epistemológica:** HECHO DOCUMENTADO · INFERENCIA · HIPÓTESIS · NO DETERMINADO · CONTRADICCIÓN DOCUMENTAL.
- **Eje 2 — Tipo de fuente / autoría:** DECLARACIÓN DE FABRICANTE/SELLO/INGENIERO · DECLARACIÓN DEL PUBLICADOR O RESPONSABLE DEL RIP · DATO DE BASE DE DATOS · OPINIÓN DE COMUNIDAD.
- **Eje 3 — Estado:**
  - **3a. Grado de verificación:** verificada · parcialmente respaldada · no verificada · contradictoria.
  - **3b. Estado de trabajo:** ASUNTO PENDIENTE.

> **Precisión (observación C2):** el **ASUNTO PENDIENTE** es un **estado de trabajo**, no un grado de verificación. Describe una cuestión que requiere información o comprobación posterior; nunca debe registrarse como «verificada / parcial / no verificada / contradictoria». Los tres ejes son ortogonales: la naturaleza epistemológica (1), la procedencia de la información (2) y el estado (3) no se sustituyen entre sí.

**Justificación de la necesidad:** las tres taxonomías originales **mezclan dimensiones distintas** en una sola lista. Por ejemplo, «DATO DE BASE DE DATOS» no es equivalente a «Declaraciones del publicador» (son tipos de fuente distintos), y «NO DETERMINADO» no es equivalente a «ASUNTO PENDIENTE» (uno es un estado epistémico y otro un estado de flujo). Forzar una equivalencia plana eliminaría distinciones útiles. Separar los tres ejes conserva **todas** las etiquetas originales y las relaciones entre ellas, y es coherente con la propia nota del Protocolo §8 (las expresiones de verificación «no son nuevas categorías SGM ni puntuaciones»). No se introduce ningún criterio nuevo: solo se reorganiza lo ya existente.

### D.5 Correspondencia de las cinco capas (resolución de C3)

| Capa | Metodología §2 | Protocolo §4 | Search_SGM §8 | Relación |
|---|---|---|---|---|
| 1 | Identificación de edición | Identidad de la edición | Identificación | **Equivalente** |
| 2 | Extracción del soporte | Integridad de extracción | Integridad/extracción (3.º en Search_SGM) | **Equivalente**; distinto orden |
| 3 | Masterización | Calidad de masterización | Masterización (2.º en Search_SGM) | **Equivalente**; distinto orden |
| 4 | Archivo: integridad y procedencia | Autenticidad y procedencia del archivo | Procedencia/autenticidad | **Equivalente con distinto desglose**: Metodología agrupa integridad del archivo y procedencia; Protocolo y Search_SGM separan la integridad de extracción (capa 2) de la autenticidad/procedencia (capa 4) |
| 5 | Disponibilidad y adquisición | Disponibilidad y situación de adquisición | Disponibilidad/localización | **Equivalente** |

**Funciones diferenciadas:** la Metodología define la **evidencia y sus límites**; el Protocolo la convierte en **estructura operativa de recopilación** (y aclara que no sustituye a A/B/C); Search_SGM la aplica como **evaluación de candidatas**. Search_SGM **no redefine** la metodología: se limita a reordenar y renombrar. La referencia rectora sigue siendo la Metodología §2 y el Protocolo §4; el maestro debe adoptar su orden y nombre y añadir una tabla de equivalencia con la de Search_SGM.

**Precisión (observación C3):** en B deben mantenerse separadas tres nociones que no son intercambiables: **integridad de la extracción** (lectura correcta del soporte: LOG, CUE, AccurateRip, CTDB), **integridad del archivo** (decodificación y conservación de los datos sin errores) y **autenticidad/procedencia** (vínculo del archivo con la edición y extracción declaradas). Un LOG correcto no demuestra la integridad del archivo ni su procedencia; un archivo íntegro no demuestra su origen. El documento maestro las separa expresamente (Parte 1, §§1.4 y 1.10; Parte 2, §2.5; Anexo B, sección G).

### D.6 Resolución de los puntos que se mantienen

| # | Solución | Fundamento |
|---|---|---|
| C4 | Distinguir **uso documental** (admitido por Metodología §10.3) de **adquisición/difusión** (prohibida por Search_SGM §12). | La metodología es rectora y más precisa; la prohibición de Search_SGM se aplica a la adquisición, no a la evidencia. |
| C5 | Mantener Search_SGM §11 (publicar un informe nuevo a petición) y aclarar que Protocolo §13 prohíbe modificar los rectores y los informes existentes. | Search_SGM es la instrucción de entrega; el protocolo protege los documentos, no el trabajo de Alice. |
| C6 | Arranque único: comprobar datos de entrada (Search_SGM §13) + confirmar acceso y resumir A/B/C y estados (Protocolo §13). | Son complementarios. |
| C8 | Incluir la excepción de identificación preliminar (Search_SGM §3.4) bajo la regla del protocolo de no afirmar haber leído el rector. | Preserva la capacidad de avance con autorización y marca el carácter preliminar. |
| C9 | Unificar la tabla de evidencia: objeto exacto · indicador/dato · valor y unidad · método y versión · fuente · naturaleza de la afirmación · limitación. | **Corregido:** los **tres esquemas de tabla** originales (Search_SGM §9.F; Protocolo §9.C; Metodología §13.2) no tienen las mismas columnas; sus campos se conservan como partes del esquema único, no como «tres columnas» equivalentes. |
| C10 | Normalizar: «Identificación de la obra y del encargo», nombres literales de las seis categorías y mención explícita de A/B/C. | Elimina confusiones terminológicas sin cambiar criterios. |

### D.7 Genealogía de versiones y versión canónica (resolución de C7)

- **Genealogía:** v1.2.1 (`213f684`, base) → v1.3 (`2a23b7b`, integración) → copia local en `Project-search-SGM` (`125d0db`). Etapas de la misma evolución, no versiones rivales.
- **Versión canónica para el documento maestro:** **Metodología V1.3, commit `2a23b7b`**. La copia de `Project-search-SGM` es byte-idéntica y se considera duplicado local.
- **Declaración del maestro:** debe identificar la versión canónica, la genealogía y la equivalencia de las copias, para evitar deriva y confusiones de repositorio.

### D.8 Contenidos que se fusionan, conservan o reubican

- **Fusionan:** principios obligatorios (Search_SGM §4 + Protocolo §3 + Metodología §0.3), prohibiciones (Search_SGM §12 + Protocolo §12), estructuras de informe (A–P), tablas de evidencia, fuentes, instrucción de inicio, cinco capas.
- **Conservan por separado:** seis categorías (Metodología) vs tres estados operativos (Protocolo); A/B/C vs cinco capas operativas; requisitos metodológicos vs procedimientos vs instrucciones de Alice.
- **Reubican:** Yandex (Search_SGM §7) y publicación (§11) pasan a la Parte III como instrucciones de entrega; la bibliografía y D1–D10 pasan a anexos; el ejemplo de *Thriller* no se incorpora como norma, solo como referencia de aplicación.

### D.9 Verificación de la propuesta A–P (punto 3 del encargo)

| Comprobación | Resultado |
|---|---|
| Cada sección tiene procedencia documental identificable | **Sí.** Tablas de D.3 y D.4. |
| No se pierden instrucciones ni campos de las plantillas originales | **Sí.** Tabla de cobertura de D.3; el único campo que faltaba (ficha técnica del archivo) se incorporó en D. |
| Las instrucciones metodológicas no quedan subordinadas a las prácticas de Alice | **Sí.** Parte I (requisitos) precede y prevalece sobre la Parte III; Parte II media. |
| Los procedimientos operativos no se confunden con las categorías SGM | **Sí.** Parte II contiene procedimientos; las seis categorías están en la Parte I (§12.2) y se aplican en K. |
| Los estados de conservación siguen diferenciados de las categorías de evaluación | **Sí.** Sección K separa las seis categorías de los tres estados; el protocolo §7 ya lo establece. |
| No se introducen requisitos nuevos | **Sí.** Todo se rastrea a los originales; la taxonomía de tres ejes es una reorganización, no un criterio nuevo. |
| Las repeticiones solo se eliminan si son duplicaciones reales | **Sí.** D.8 y B.1. |

**Precisión (observación C1):** la estructura A–P conserva expresamente la información funcional de los tres documentos: la **contextualización de resultados** (F e I), las **interpretaciones** (F, I y K), las **limitaciones** (J y L) y las **conclusiones permitidas** (P). La contextualización no queda subordinada a la mera presentación de datos.

**Precisión (observación D2):** todas las referencias normativas de este informe y del documento maestro se verifican contra las secciones de los tres documentos originales (Metodología V1.3, Protocolo V1.1 y Search_SGM.md). No se cita ninguna norma que no exista en ellos; cuando un documento remite a otro, la cita respalda el punto exacto que se le atribuye.

---

## E. Riesgos de la integración (se mantienen)

1. **Pérdida de matices metodológicos** si la Parte I se resume. *Mitigación:* conservar los criterios literalmente.
2. **Pérdida de detalle operativo para Alice** (Yandex, control de calidad, publicación). *Mitigación:* mantener la Parte III íntegra.
3. **Aplanamiento incorrecto de las taxonomías.** *Mitigación:* tres ejes ortogonales + tabla de correspondencias (D.4).
4. **Deriva de versiones.** *Mitigación:* genealogía y versión canónica declaradas (D.7).
5. **Orfandad del registro D1–D10.** *Mitigación:* anexo F y referencia cruzada desde L.
6. **El maestro se convierta en una nueva autoridad.** *Mitigación:* procedencia por sección, declaración de integración y registro de cambios.
7. **Instrucciones que deben mantenerse literalmente:** nombres y definiciones de las **seis categorías**, los **tres estados del universo**, los **cuatro ejes**, las **cinco capas**, la lista de **formatos y modos**, el **registro D1–D10**, las **plantillas de Yandex**, la **lista de control de calidad** y las **reglas de seguridad**.
8. **Ambigüedades a resolver antes de implementar:** régimen del maestro (sustituye o convive), numeración de versión y nombre/ruta definitivos.

---

## F. Conclusión (se mantiene)

1. **¿Pueden integrarse adecuadamente?** Sí. Los tres documentos están jerarquizados y son complementarios; las duplicaciones son de principios y formatos, no de criterios. Los puntos revisados (C1, C2, C3, C7) se han reformulado: **no son contradicciones metodológicas**, sino diferencias de estructura, taxonomía y presentación, resolubles sin alterar ningún criterio rector.
2. **¿La propuesta garantiza conservar los requisitos funcionales?** Sí, con la condición de conservar la Parte I literal, las distinciones de la Parte II y los detalles de la Parte III. La tabla de cobertura (D.3) demuestra que el índice A–P recoge todos los campos de las plantillas originales.
3. **Decisiones que requieren aprobación:** formato de informe canónico, taxonomía de tres ejes, orden de capas, interpretación de comunidades, reglas de publicación, versión canónica y régimen del maestro.

---

## G. Trazabilidad de esta revisión (punto 4 del encargo)

| Elemento | Valor |
|---|---|
| Fecha real de revisión | 27 de diciembre de 2026 |
| Rama examinada (documentos originales) | `Project-search-SGM` |
| Commit de referencia de los documentos originales | `125d0db` |
| Metodología canónica | V1.3, commit `2a23b7b` (`Project-Alice-SDV-SDI`) |
| Base de integración | V1.2.1, commit `213f684` |
| Rutas exactas | `INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.3.md` · `PROTOCOLO OPERATIVO SGM V1.1.md` · `Search_SGM.md` |
| Archivo corregido | `docs/investigacion_sgm/INFORME_DIAGNOSTICO_UNIFICACION_SGM.md` (mismo archivo, historial conservado) |
| Documento maestro propuesto | `docs/investigacion_sgm/DOCUMENTO_MAESTRO_SGM.md` |

**Cambios realizados respecto del diagnóstico anterior:**

1. **C1:** se reformula como estructuras adaptables, no como incompatibilidad; se añade la tabla de cobertura de campos y la **ficha técnica del archivo** a la sección D del formato A–P.
2. **C2:** se sustituye la propuesta de dos ejes por una **taxonomía de tres ejes** con tabla de correspondencias completa y sin equivalencias forzadas.
3. **C3:** se reformula como equivalencia con distinto orden/desglose; se añade la tabla de correspondencias de las cinco capas.
4. **C7:** se corrige; se verifica por SHA que la metodología de `2a23b7b` coincide con la de `Project-search-SGM` y se presenta la genealogía de versiones.
5. **A.4:** se sustituye la sección de versiones por la genealogía corregida.
6. Se añade la **D.9** de verificación de la propuesta A–P.
7. Se añade la **G** de trazabilidad y el registro de cambios.
8. Se consignan la fecha del diagnóstico original y la fecha de revisión.
9. **Ajuste final (27/12/2026):** precisión C2 (ASUNTO PENDIENTE como estado de trabajo, no grado de verificación), C3 (separación de integridad de extracción / integridad del archivo / autenticidad-procedencia), C9 (tres **esquemas de tabla**, no tres columnas), C1 (verificación explícita de contextualización, interpretaciones, limitaciones y conclusiones permitidas) y D2 (verificación de referencias normativas).
10. Se añade el **documento maestro universal propuesto** (`DOCUMENTO_MAESTRO_SGM.md`), orientado a la utilidad práctica y a cualquier asistente.

---

*Fin del informe de diagnóstico corregido. Fase 1 — sin implementación.*
