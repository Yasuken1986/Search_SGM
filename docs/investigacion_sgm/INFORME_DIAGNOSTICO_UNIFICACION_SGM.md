# INFORME DE DIAGNÓSTICO — UNIFICACIÓN DOCUMENTAL SGM (ETAPA 1)

**Proyecto:** Biblioteca de fuentes SGM (Santo Grial Musical)
**Encargo:** Inspección y propuesta de unificación documental de los tres documentos que regulan la investigación de Alice
**Responsable de la inspección:** Arena
**Fecha del informe:** 27 de diciembre de 2026
**Estado:** Fase 1 — Diagnóstico documental. Propuesta de arquitectura. **No implementado.**
**Destino del informe:** revisión y decisión de aprobación por el propietario (ChatGPT)

---

## A. Verificación de las fuentes

### A.1 Rama inspeccionada

- El encargo nombra la rama **`Project-search-SGM`** de `Yasuken1986/Search_SGM`. Los tres documentos fueron localizados y leídos en esa rama (cabecera **`125d0db`**, «Add files via upload», 2026-12-26), a través del árbol real del repositorio, **sin cambiar de rama**.
- **Nota de contexto:** la rama de la sesión Arena es `arena/aff25a33-search-sgm`, basada en `main` (`abbf9aa`). Esa rama no contiene `Search_SGM.md`; solo contiene las dos copias de `public/assets/aistudio/`. Este informe se **publica en la rama de la sesión** por instrucción del usuario, pero la inspección de contenidos se hizo sobre la rama nombrada en el encargo.
- Ninguna rama fue creada, renombrada, cambiada o eliminada durante la inspección.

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

Los tres documentos fueron leídos íntegramente (781 / 453 / 560 líneas; el documento 1 en dos pasadas de 400 líneas). No se utilizó ninguna versión externa ni copia local como sustituto de los documentos publicados en GitHub.

### A.4 Versiones y diferencias relevantes

| Documento | Versión declarada | Estado | Autoría / procedencia |
|---|---|---|---|
| Metodología | **V1.3** («integración metodológica») | Pendiente de auditoría y aprobación del propietario | Base v1.1 Alice AI; v1.2 CodeRabbit; integración v1.3 Arena.ai |
| Protocolo | **V1.1** | Actualización operativa de V1.0; no sustituye al rector | Fija como rectora a la metodología V1.3 |
| Search_SGM | **1.0** | Prompt maestro reutilizable | Uso: Gemini, Alice u otro asistente |

- Las copias de `public/assets/aistudio/` son **duplicados exactos**, no versiones divergentes.
- El protocolo fija la referencia metodológica en el commit **`2a23b7b…`** del repositorio `Project-Alice-SDV-SDI`; la propia metodología V1.3 declara como base la v1.2.1 (commit **`213f684`**). No hay versión v1.2 en este repositorio.
- Los tres documentos remiten a un repositorio externo (`Project-Alice-SDV-SDI`) para la metodología; en `Search_SGM` son copias locales. Este punto es relevante para la arquitectura del documento unificado (ver C7 y D).
- **Documentos auxiliares no reguladores** (evidencia de aplicación práctica): `INFORME_SGM_MICHAEL_JACKSON_THRILLER.md` en `Project-search-SGM` sigue el formato **A–H del protocolo**; `docs/investigacion_sgm/EXPEDIENTE_SGM_THRILLER_COMPLETADO.md` en `main` usa las **cinco capas operativas**. Confirman que el protocolo es el formato efectivamente aplicado.

---

## B. Análisis comparativo

### B.1 Duplicaciones exactas (instrucciones que expresan esencialmente lo mismo)

| # | Instrucción | Search_SGM.md | Protocolo V1.1 | Metodología V1.3 |
|---|---|---|---|---|
| D1 | Evidencia antes que reputación; ninguna edición es superior por nombre, país, formato o precio | §4.1 | §3.1, §3.4–§3.7 | §0.3 (vi)–(viii), §1 |
| D2 | Prohibido inventar ediciones, catálogos, matrices, mediciones, URLs o enlaces | §12, §9.J, §7 | §3.13, §5, §12 | §13.3 («sin conclusión inventada») |
| D3 | El DR no es un veredicto ni un umbral automático | §6 Fase 5 regla 1, §12 | §3.8, §4 CAPA 3 | §9.3 |
| D4 | La ausencia de LOG/CUE/documentación no demuestra defecto | §8 («no fuerces un ganador») | §3.9, §4 CAPA 2 | §12.2 |
| D5 | Disponibilidad ≠ autenticidad ≠ autorización de adquisición | §8, §12 | §3.15, §4 CAPA 5, §12 | §12.1 C, §10.4 |
| D6 | Separación estricta: edición / prensada / transferencia / archivo | §4.3 | §6.2 | §2, §9.4.1 |
| D7 | Cuatro ejes contextuales y tres estados del universo de masterings | §6 Fase 6, §9.G | §6.1 | §9.4.1 |
| D8 | No declarar SGM definitivo sin evidencia y evaluación perceptual | §9.L, §12 | §11 | §12.2 |
| D9 | No afirmar haber escuchado, descargado o inspeccionado material no recibido | §8, §10, §12 | §11, §12 | §9.4.1 |
| D10 | Modelo de cinco capas (identidad, extracción, masterización, archivo, disponibilidad) | §8 | §4 | §2 |
| D11 | Instrucción de inicio (comprobar acceso a los documentos rectores) | §13 | §13 | §14 (paso 1) |
| D12 | Independencia de fuentes: no presentar como independientes fuentes que se copian | §6 Fase 7, §9.J | §5 | §16, §10.3 |

### B.2 Coincidencias parciales (mismo fondo, distinto alcance, precisión o matices)

| # | Contenido | Diferencia relevante |
|---|---|---|
| P1 | Principios obligatorios | Search_SGM §4 los agrupa en 3 bloques; Protocolo §3 los enumera en 19; Metodología §0.3 los expresa como 8 confusiones prohibidas. Misma doctrina, distinta granularidad. |
| P2 | Cinco capas | Metodología §2 y Protocolo §4 comparten orden; **Search_SGM §8 intercambia las capas 2 y 3** y separa/distinta «procedencia/autenticidad». |
| P3 | Formatos admitidos | Metodología §9.5 (códecs lossless/DSD y modos) vs Search_SGM §5 (soportes físicos y plataformas, incl. streaming) vs Protocolo §4 CAPA 4 (formato/códec real). Distinto recorte. |
| P4 | Ripeadores | Metodología §7 (marco de 12 puntos y historial documental) es la fuente; Protocolo §4 CAPA 2/4 y Search_SGM §6 Fase 3/5 lo mencionan de forma genérica. |
| P5 | Ediciones japonesas, MFSL, primer prensado | Metodología §3, §4 y §6 desarrollan criterios; Protocolo §3.4–§3.6 y §4 CAPA 1 y Search_SGM §4.1/§5 solo enuncian el principio. |
| P6 | Adquisición y disponibilidad | Metodología §10 (detallado, con estados de autorización) vs Protocolo §4 CAPA 5 (genérico) vs Search_SGM §8/§12 (prohibiciones). |
| P7 | Flujo de trabajo | Metodología §14 (8 pasos) vs Search_SGM §6 (7 fases) vs Protocolo §4/§6 (capas y comparación). Función equivalente, distinto nivel. |
| P8 | Control de calidad vs reglas de seguridad vs limitaciones | Search_SGM §10 (17 verificaciones), Protocolo §12 (15 prohibiciones), Metodología §15 (limitaciones del método). Solapamiento parcial, funciones distintas. |
| P9 | Fuentes | Metodología §16 (bibliografía y alcance) vs Protocolo §5 (prioridad y reglas) vs Search_SGM §6 Fase 7 y §9.J (registro por informe). |
| P10 | Estados de conservación vs categorías | Protocolo §7 (3 estados operativos) vs Metodología §12.2 (6 categorías) vs Search_SGM §8 (no define categorías). El protocolo los separa explícitamente; conviene mantener la distinción. |

### B.3 Contenidos complementarios (se necesitan mutuamente, funciones distintas)

1. **Metodología** define *qué* se evalúa y *por qué* (SGM, cinco capas, A/B/C, seis categorías, formatos, reglas de clasificación, D1–D10).
2. **Protocolo** define *cómo* se investiga y se informa (procedimientos, controles, evidencias, niveles de certeza, estructura del informe, estados operativos).
3. **Search_SGM** define *qué debe hacer Alice* (búsquedas en Yandex, identificación de ediciones, preparación de informes, entrega).
4. La metodología sin el protocolo carece de procedimiento operativo; el protocolo sin la metodología carece de criterios; Search_SGM sin ambos carece de autoridad y tendería a inventar criterios (de hecho §3 lo prohíbe expresamente).
5. Dependencias concretas: Search_SGM §3 → metodología + protocolo; Protocolo §1 → metodología; Metodología §18/§16 → estructura externa de pendientes y bibliografía.

### B.4 Contradicciones e incompatibilidades

| # | Conflicto | Evidencia | Tipo |
|---|---|---|---|
| **C1** | **Tres formatos de informe obligatorios distintos.** Cada documento dice «esta estructura». | Search_SGM §9 (A–L) vs Protocolo §9 (A–H) vs Metodología §13 (6 bloques + campos) | Incompatibilidad operativa mayor |
| **C2** | **Tres taxonomías de certeza/afirmación distintas.** | Search_SGM §4.2 (7 etiquetas) vs Protocolo §8 (4 categorías + 4 grados de verificación) vs Metodología §13.3 (4 clases) | Incompatibilidad terminológica |
| **C3** | **Denominación y orden de las cinco capas.** | Metodología §2 y Protocolo §4 (identidad → extracción → masterización → archivo → disponibilidad) vs Search_SGM §8 (identificación → **masterización → integridad/extracción** → procedencia → disponibilidad) | Inconsistencia de orden/nomenclatura |
| **C4** | **Comunidades de intercambio vs prohibición de fuentes ilegales.** | Metodología §10.3 admite RuTracker y comunidades como fuente documental, con reglas, vs Search_SGM §12 prohíbe «recomendar fuentes ilegales o eludir controles de acceso» | Tensión de alcance (evidencia vs adquisición) |
| **C5** | **Publicación en GitHub vs «no modifiques documentos del repositorio».** | Search_SGM §11 autoriza publicar un informe nuevo a petición del usuario vs Protocolo §13 «No modifiques documentos del repositorio» | Tensión operativa |
| **C6** | **Secuencia de inicio.** | Protocolo §13 (8 pasos: confirmar, resumir, explicar A/B/C, explicar estados, esperar) vs Search_SGM §13 (3 comprobaciones y «comienza sin pedir datos imprescindibles») | Distinto énfasis, posible conflicto |
| **C7** | **Referencia de versión y repositorio.** | Protocolo §1 fija el commit `2a23b7b…` en `Project-Alice-SDV-SDI`; la metodología declara base v1.2.1 `213f684`; los tres documentos viven en `Search_SGM` | Ambigüedad de fuente canónica |
| **C8** | **Excepción de identificación preliminar.** | Search_SGM §3.4 la permite con autorización expresa y marcada como preliminar; Protocolo §1 solo dice informar y solicitar, sin excepción | Laguna |
| **C9** | **Tres esquemas de tablas de evidencia.** | Search_SGM §9.F vs Protocolo §9.C vs Metodología §13.2 | Incompatibilidad de formato |
| **C10** | **Nomenclatura de secciones y conceptos.** | «Identificación del encargo» (Search_SGM §9.A) vs «Identificación de la obra» (Protocolo §9.A) vs «Identificación» (Metodología §13.1); «SGM definitiva» (Search_SGM §12) vs seis categorías (Metodología §12.2); Search_SGM nunca nombra A/B/C | Terminología |

---

## C. Jerarquía y relaciones

### C.1 Función de cada documento

1. **Metodología V1.3 — documento rector.** Establece los criterios metodológicos: definición de SGM, cinco capas, evaluaciones A/B/C, seis categorías, familias de formatos, reglas de promoción/degradación, limitaciones y registro de pendientes. Es la autoridad de último recurso.
2. **Protocolo V1.1 — documento operativo.** Desarrolla procedimientos, controles, evidencias, niveles de certeza, estructura del informe y estados operativos de conservación. Declara expresamente que **no reemplaza, no redefine categorías y no modifica criterios**; que complementa al rector.
3. **Search_SGM.md — instrucciones dirigidas a Alice.** Prompt de trabajo: búsquedas, identificación de ediciones, investigación de fuentes, elaboración de informes y entrega. Declara a los otros dos como «autoridad metodológica» y prohíbe inventar categorías.

### C.2 Autoridad de sus instrucciones

- **Prevalencia:** Metodología V1.3 > Protocolo V1.1 > Search_SGM.md. El propio protocolo lo establece (§1 y §12: «si existe una contradicción, prevalece el documento rector y se informa»).
- Search_SGM §3 refuerza la misma jerarquía y añade la regla de no usar documentos antiguos ni taxonomías preliminares que contradigan a V1.3/V1.1.
- La jerarquía del encargo coincide con la declarada en los documentos; no hay que modificarla, solo hacerla explícita en el maestro.

### C.3 Dependencias entre contenidos

- Search_SGM depende de la metodología y del protocolo (§3).
- El protocolo depende de la metodología (§1, §6.3, §9.E, §13).
- La metodología depende externamente del registro de pendientes y de la bibliografía (§16, §18) y de un commit de referencia.
- Las cinco capas, los cuatro ejes y los tres estados del universo se repiten en los tres como andamiaje conceptual; el maestro debe fijarlos **una sola vez** y referenciarlos.

---

## D. Propuesta de integración

### D.1 Principios de arquitectura

1. **Un solo documento de consulta para Alice**, organizado en tres bloques que reflejen la jerarquía real: requisitos metodológicos → procedimientos operativos → instrucciones de trabajo.
2. **Conservar literalmente los criterios metodológicos** (Parte I); no resumirlos ni simplificarlos.
3. **Eliminar solo duplicaciones reales** (principios repetidos, listas de prohibiciones solapadas, formatos de informe redundantes).
4. **Mantener las distinciones** que cumplen funciones distintas (seis categorías vs tres estados operativos; A/B/C vs cinco capas; criterio vs procedimiento vs instrucción).
5. **Resolver las contradicciones sin ocultarlas**, con tabla de equivalencias y procedencia por sección.
6. **No introducir criterios nuevos**; todo criterio proviene de los tres documentos.

### D.2 Índice propuesto del documento maestro

**Parte 0 — Identidad, autoridad y uso**

- 0.1 Propósito y alcance · 0.2 Jerarquía y prevalencia · 0.3 Procedencia y versiones · 0.4 Cómo usarlo (Alice) · 0.5 Taxonomías canónicas y equivalencias

**Parte I — Requisitos metodológicos** (de V1.3, se conserva)

- I.1 SGM y las cuatro preguntas (§0–§1) · I.2 Cinco capas de evidencia (§2) · I.3 Evaluaciones A/B/C (§12.1) · I.4 Seis categorías y promoción/degradación (§12.2–§12.3) · I.5 Formatos y documentación mínima (§9.5) · I.6 Primer prensado, ediciones japonesas, MFSL, riperes (§3–§7) · I.7 Integridad de extracción (§8) · I.8 Evaluación técnica y cuatro ejes (§9.1–§9.4.1) · I.9 Disponibilidad y adquisición (§10) · I.10 Relevancia para stems (§11) · I.11 Limitaciones (§15)

**Parte II — Procedimientos operativos** (de V1.1, se conserva/adapta)

- II.1 Función y responsabilidad (§2) · II.2 Principios obligatorios (§3) · II.3 Modelo operativo de cinco capas (§4) + equivalencia · II.4 Investigación web y fuentes (§5) · II.5 Identificación y comparación (§6) · II.6 Clasificación operativa (§7) + equivalencia con las seis categorías · II.7 Estado de la evidencia (§8) + taxonomía canónica · II.8 Interacción con el usuario (§10) · II.9 Investigación vs evaluación auditiva (§11) · II.10 Reglas de seguridad (§12)

**Parte III — Instrucciones de trabajo para Alice** (de Search_SGM.md, se conserva/adapta)

- III.1 Rol y objetivo (§2) · III.2 Datos de entrada y arranque (§1, §13) · III.3 Alcance (§5) · III.4 Plan de investigación: 7 fases (§6) + equivalencia con capas/evaluaciones · III.5 Búsqueda en Yandex (§7) · III.6 Evaluación y priorización (§8) · III.7 Formato del informe (formato canónico, ver D.3) · III.8 Control de calidad (§10) · III.9 Publicación y entrega (§11) · III.10 Límites y prohibiciones (§12)

**Parte IV — Anexos**

- A. Plantilla de informe canónica · B. Ficha de edición y de archivo · C. Tablas de evidencia · D. Glosario y equivalencias · E. Bibliografía (Metodología §16) · F. Registro de pendientes D1–D10 + pendientes locales · G. Registro de cambios del maestro

### D.3 Formato canónico del informe (resolución de C1)

| Sección canónica | Procedencia | Decisión |
|---|---|---|
| A. Identificación de la obra y del encargo | Search_SGM §9.A + Protocolo §9.A + Metodología §13.1 | **Fusionar** |
| B. Resumen ejecutivo | Search_SGM §9.B | **Conservar** |
| C. Mapa de ediciones | Search_SGM §9.C | **Conservar** |
| D. Fichas de las ediciones | Protocolo §9.B + Search_SGM §9.D + Metodología §13.1 | **Fusionar** |
| E. Genealogía de masterings | Search_SGM §9.E | **Conservar** |
| F. Evaluación A — masterización (cuatro ejes y estados del universo) | Protocolo §9.C + Metodología §13.2 | **Fusionar** |
| G. Evaluación B — identidad, extracción, integridad y procedencia | Protocolo §9.C + Metodología §13.2 | **Fusionar** |
| H. Evaluación C — localización, disponibilidad y adquisición | Protocolo §9.C + Metodología §12.1 | **Fusionar** |
| I. Comparación entre ediciones | Protocolo §9.D | **Conservar** |
| J. Evidencia técnica y discrepancias | Search_SGM §9.F + Metodología §13.2 | **Fusionar** |
| K. Clasificación SGM (seis categorías) y operativa (tres estados) | Metodología §12.2 + Protocolo §9.G y §7 | **Fusionar** |
| L. Riesgos, contradicciones y pendientes | Protocolo §9.E + Search_SGM §9.K + Metodología §18 | **Fusionar** |
| M. Priorización y próximos pasos | Search_SGM §9.H + Protocolo §9.H | **Fusionar** |
| N. Consultas preparadas para Yandex | Search_SGM §9.I | **Conservar** |
| O. Fuentes consultadas | Protocolo §9.F + Search_SGM §9.J | **Fusionar** |
| P. Conclusión provisional | Search_SGM §9.L | **Conservar** |

### D.4 Resolución de las contradicciones (B.4)

| # | Solución propuesta | Justificación |
|---|---|---|
| C1 | Adoptar el formato canónico A–P de D.3. | El protocolo es la autoridad operativa de informes y el ejemplo real (`INFORME…THRILLER`) ya lo aplica; se le añaden los entregables propios de Alice. No se pierde ninguna sección. |
| C2 | Definir una **taxonomía canónica de dos ejes**: (a) naturaleza epistemológica — HECHO DOCUMENTADO / INFERENCIA / HIPÓTESIS / NO DETERMINADO / CONTRADICCIÓN DOCUMENTAL; (b) tipo de fuente — DECLARACIÓN DE FABRICANTE/SELLO/INGENIERO / DATO DE BASE DE DATOS / OPINIÓN DE COMUNIDAD / DECLARACIÓN DEL PUBLICADOR; más el estado de verificación (verificada / parcialmente respaldada / no verificada / contradictoria) y ASUNTO PENDIENTE como estado de flujo. | Las tres taxonomías son dimensiones complementarias, no categorías rivales; el esquema las conserva todas y elimina la ambigüedad. |
| C3 | Adoptar el orden y nombre de Metodología §2 / Protocolo §4 e incluir una **tabla de equivalencia** con el orden de Search_SGM §8. | Dos de tres documentos ya coinciden; la variante de Search_SGM es presentacional. |
| C4 | Distinguir **uso documental** (admitido por Metodología §10.3) de **adquisición/difusión** (prohibida por Search_SGM §12). Redactar: las comunidades son fuente de investigación; no se recomiendan descargas no autorizadas ni se eluden controles. | La metodología es rectora y más precisa; la prohibición de Search_SGM se aplica a la adquisición, no a la evidencia. |
| C5 | Mantener Search_SGM §11 (publicar un informe nuevo a petición) y aclarar que Protocolo §13 prohíbe modificar los documentos rectores y los informes existentes, no publicar entregables nuevos. | Search_SGM es la instrucción de entrega; el protocolo protege los documentos, no el trabajo de Alice. |
| C6 | Fusionar en un **único arranque**: comprobar datos de entrada (Search_SGM §13) + confirmar acceso y resumir aplicación de A/B/C y estados (Protocolo §13). | Son complementarios; no hay conflicto sustantivo. |
| C7 | Declarar en el maestro la **fuente canónica** (Metodología V1.3, commit `2a23b7b…` en `Project-Alice-SDV-SDI`, según Protocolo §1) y que las copias de `Search_SGM` son duplicados locales. | Evita deriva de versiones y confusiones de repositorio. |
| C8 | Incluir la excepción de identificación preliminar (Search_SGM §3.4) bajo la regla del protocolo de no afirmar haber leído el rector. | Preserva la capacidad de avance con autorización y marca claramente el carácter preliminar. |
| C9 | Unificar la tabla de evidencia en: objeto exacto · indicador/dato · valor y unidad · método y versión · fuente · naturaleza de la afirmación · limitación. | Las tres columnas existentes se conservan como campos del esquema único. |
| C10 | Normalizar nomenclatura: «Identificación de la obra y del encargo», nombres literales de las seis categorías, y mención explícita de A/B/C. | Elimina confusiones terminológicas sin cambiar criterios. |

### D.5 Contenidos que se fusionan, conservan por separado o reubican

- **Fusionan:** principios obligatorios (Search_SGM §4 + Protocolo §3 + Metodología §0.3), prohibiciones (Search_SGM §12 + Protocolo §12), formatos de informe, tablas de evidencia, fuentes, instrucción de inicio, cinco capas.
- **Conservan por separado:** seis categorías (Metodología) vs tres estados operativos (Protocolo); evaluaciones A/B/C (Metodología/Protocolo) vs cinco capas operativas; requisitos metodológicos vs procedimientos vs instrucciones de Alice.
- **Reubican:** Yandex (Search_SGM §7) y publicación (§11) pasan a la Parte III como instrucciones de entrega; la biblioteca y D1–D10 pasan a anexos; el ejemplo de *Thriller* no se incorpora como norma, solo como referencia de aplicación.

---

## E. Riesgos de la integración

1. **Pérdida de matices metodológicos** si la Parte I se resume. *Mitigación:* conservar los criterios literalmente; el maestro no redefine, solo organiza.
2. **Pérdida de detalle operativo para Alice** (plantillas de Yandex, lista de control, reglas de publicación). *Mitigación:* mantener la Parte III íntegra.
3. **Aplanamiento incorrecto de las tres taxonomías.** *Mitigación:* esquema de dos ejes + tabla de equivalencias (D.4, C2).
4. **Deriva de versiones** (V1.3 / V1.1 / 1.0 y commits `2a23b7b` vs `213f684`). *Mitigación:* tabla de procedencia y declaración de fuente canónica.
5. **Orfandad del registro D1–D10.** *Mitigación:* anexo F y referencia cruzada desde la sección de pendientes.
6. **El maestro se convierta en una nueva autoridad** que compita con los originales. *Mitigación:* marcar procedencia por sección, declarar que es una integración de trabajo y no una nueva metodología, y mantener registro de cambios.
7. **Instrucciones que deben mantenerse literalmente:** nombres y definiciones de las **seis categorías**, los **tres estados del universo**, los **cuatro ejes**, las **cinco capas**, la lista de **formatos y modos**, el **registro D1–D10**, las **plantillas de Yandex**, la **lista de control de calidad** y las **reglas de seguridad**. Cualquier cambio en estas cadenas altera el sistema SGM.
8. **Ambigüedades que deben resolverse antes de implementar:** formato de informe canónico, taxonomía canónica, orden de capas, interpretación de comunidades, reglas de publicación, repositorio/commit canónicos, y si el maestro **sustituye** o **convive** con los tres originales.

---

## F. Conclusión

1. **¿Pueden integrarse adecuadamente?** Sí. Los tres documentos están jerarquizados de forma coherente y son mayoritariamente complementarios: la metodología fija criterios, el protocolo fija procedimientos y Search_SGM fija el trabajo de Alice. Las duplicaciones son de principios y formatos, no de criterios; las contradicciones detectadas (C1–C10) son **operativas y terminológicas**, no metodológicas, y se resuelven sin alterar ningún criterio rector.
2. **¿La propuesta garantiza conservar los requisitos funcionales?** Sí, siempre que la Parte I se conserve literal, las distinciones de la Parte II se mantengan y la Parte III conserve los detalles de ejecución. Las tablas de equivalencia (taxonomía, capas, secciones del informe) aseguran que ninguna instrucción se pierda al fusionar.
3. **Decisiones que requieren aprobación antes de implementar:**
   - Formato de informe canónico (D.3).
   - Taxonomía de certeza/afirmación canónica (D.4, C2).
   - Orden y nombre canónicos de las cinco capas (C3).
   - Interpretación de las comunidades de intercambio frente a las prohibiciones (C4).
   - Reglas de publicación en GitHub (C5).
   - Fuente y commit canónicos de la metodología (C7).
   - Nombre, ruta y régimen del maestro (sustituye o convive) y su numeración de versión.

**Recomendación:** autorizar la redacción del documento maestro respetando la jerarquía y las tablas de equivalencia aquí propuestas, y dejar los tres originales intactos hasta que el propietario apruebe el integrado.

---

*Fin del informe de diagnóstico. Fase 1 — sin implementación.*
