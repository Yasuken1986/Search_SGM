import React, { useState } from 'react';
import { FileText, Copy, Check, Download, BookOpen } from 'lucide-react';

export const DocumentViewer: React.FC = () => {
  const [selectedDoc, setSelectedDoc] = useState<'informe' | 'protocolo' | 'metodologia'>('informe');
  const [copied, setCopied] = useState(false);

  // Sample or placeholder excerpts / summaries since full markdown files can be read or displayed
  const informeContent = `# INFORME DE INVESTIGACIÓN SGM — MICHAEL JACKSON: THRILLER (1982)

**Proyecto:** Biblioteca de fuentes musicales SGM (Santo Grial Musical)  
**Documento rector aplicado:** INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.3.md  
**Protocolo operativo aplicado:** PROTOCOLO_OPERATIVO_SGM_V1.1.md  
**Fecha de corte:** 26 de diciembre de 2026.  
**Estado:** Investigación documental preliminar sobre ediciones y masterizaciones. No se han evaluado archivos de audio concretos, LOGs, CUEs ni hashes.

---

## A. Identificación de la obra
- **Artista:** Michael Jackson
- **Álbum:** Thriller (9 pistas originales)
- **Año original:** 1982 (Epic Records)
- **Ingeniería:** Quincy Jones, Bruce Swedien (Acusonic Recording Process), Bernie Grundman (Masterización).

## B. Fichas de las 7 Ediciones Principales
1. **Vinilo original EE. UU. (1982) — QE 38112:** Variante sin crédito Co-producer en tirajes iniciales.
2. **CD Japón primera publicación (1983) — 35·8P-11:** Contiene pre-emphasis y mezcla temprana de "Billie Jean".
3. **CD temprano EE. UU. — EK 38112:** Múltiples matrices (DIDP 50011 con pre-emphasis vs DIDP 20022 sin pre-emphasis).
4. **SACD Sony/Epic (1999-2000) — ES 38112 / ESGA 503:** Masterización DSD por Bernie Grundman y derivado Hi-Res PCM 24/176.4 en Qobuz.
5. **Special Edition (2001):** Remasterización expandida (~DR9).
6. **Thriller 25 (2008) & Thriller 40 (2022):** Ediciones con compresión dinámica notable (~DR8 a ~DR6).
7. **Mobile Fidelity (MoFi 2022) — UDSACD 2251 / UD1S 1-042:** Transferencia analógica a DSD256 con alta dinámica (~DR13-14).

---
*(Selecciona el protocolo o la metodología en las pestañas superiores para ver el texto íntegro)*`;

  const protocoloContent = `# PROTOCOLO OPERATIVO SGM V1.1

**IA INVESTIGADORA — BIBLIOTECA SGM (SANTO GRIAL MUSICAL)**

## 1. Jerarquía Documental
La referencia principal es INVESTIGACIÓN SGM — ETAPA 1, versión 1.3.

## 2. Principios Obligatorios (Resumen)
- La evidencia prevalece sobre la reputación.
- Cada edición debe evaluarse individualmente.
- La resolución nominal no demuestra calidad por sí sola.
- Un valor DR no constituye un veredicto universal.
- Mantén separados hechos, hipótesis, inferencias y asuntos pendientes.

## 3. Las Cinco Capas Operativas
1. **Identidad de la edición** (catálogos, matrices, sellos).
2. **Integridad de extracción** (LOG, CUE, AccurateRip).
3. **Calidad de masterización** (DR, picos, compresión).
4. **Autenticidad y procedencia** (códec, muestreo, hashes).
5. **Disponibilidad y adquisición** (comercial, segunda mano).`;

  const metodologiaContent = `# INVESTIGACIÓN SGM — ETAPA 1: METODOLOGÍA (V1.3)

Documento rector oficial para la identificación, evaluación y clasificación de fuentes musicales de alta fidelidad.

## Secciones Principales:
- **§9.4.1 y §13.2:** Evaluación de masterización contextualizada y 4 ejes autónomos.
- **§12.1:** Criterios de localización, disponibilidad y adquisición (Evaluación C).
- **§12.2:** Seis categorías oficiales de clasificación SGM provisional.
- **§18:** Registro maestro de asuntos pendientes (D1 a D10).`;

  const currentContent = 
    selectedDoc === 'informe' ? informeContent :
    selectedDoc === 'protocolo' ? protocoloContent : metodologiaContent;

  const handleCopy = () => {
    navigator.clipboard.writeText(currentContent);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <div className="space-y-6 pb-16">
      {/* Header & Tabs */}
      <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 sm:p-8 shadow-xl flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-white flex items-center space-x-3">
            <FileText className="w-8 h-8 text-indigo-400" />
            <span>Visor Documental SGM</span>
          </h1>
          <p className="text-sm text-slate-400 mt-1">
            Consulta los documentos rectores y expedientes de investigación en formato original.
          </p>
        </div>

        <div className="flex flex-wrap gap-2">
          <button
            onClick={() => setSelectedDoc('informe')}
            className={`px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
              selectedDoc === 'informe'
                ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/20'
                : 'bg-slate-800 text-slate-300 hover:bg-slate-700'
            }`}
          >
            Informe Thriller (1982)
          </button>
          <button
            onClick={() => setSelectedDoc('protocolo')}
            className={`px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
              selectedDoc === 'protocolo'
                ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/20'
                : 'bg-slate-800 text-slate-300 hover:bg-slate-700'
            }`}
          >
            Protocolo V1.1
          </button>
          <button
            onClick={() => setSelectedDoc('metodologia')}
            className={`px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
              selectedDoc === 'metodologia'
                ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/20'
                : 'bg-slate-800 text-slate-300 hover:bg-slate-700'
            }`}
          >
            Metodología V1.3
          </button>
        </div>
      </div>

      {/* Document Container */}
      <div className="bg-slate-900/90 border border-slate-800 rounded-2xl shadow-2xl overflow-hidden">
        <div className="bg-slate-950 px-6 py-4 border-b border-slate-800 flex justify-between items-center">
          <div className="flex items-center space-x-2 text-xs font-mono text-slate-400">
            <BookOpen className="w-4 h-4 text-indigo-400" />
            <span>{selectedDoc === 'informe' ? 'docs/investigacion_sgm/INFORME_SGM_MICHAEL_JACKSON_THRILLER.md' : selectedDoc === 'protocolo' ? 'public/assets/aistudio/PROTOCOLO_OPERATIVO_SGM_V1.1_3e2ba967.md' : 'public/assets/aistudio/INVESTIGACION_SGM_ETAPA_1_METODOLOGIA_V1.3_378d83f9.md'}</span>
          </div>
          <button
            onClick={handleCopy}
            className="flex items-center space-x-1.5 px-3 py-1.5 bg-slate-800 hover:bg-slate-700 text-slate-200 rounded-lg text-xs font-medium transition-colors"
          >
            {copied ? <Check className="w-3.5 h-3.5 text-emerald-400" /> : <Copy className="w-3.5 h-3.5" />}
            <span>{copied ? 'Copiado' : 'Copiar Texto'}</span>
          </button>
        </div>

        <div className="p-6 sm:p-10 font-mono text-sm text-slate-300 whitespace-pre-wrap leading-relaxed overflow-x-auto bg-slate-900/50">
          {currentContent}
        </div>
      </div>
    </div>
  );
};
