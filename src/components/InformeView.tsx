import React from 'react';
import { ShieldCheck, Disc, AlertTriangle, CheckCircle, ExternalLink, Award, FileText, ArrowRight } from 'lucide-react';
import { EDITIONS_DATA } from '../data';

interface InformeViewProps {
  setActiveTab: (tab: string) => void;
}

export const InformeView: React.FC<InformeViewProps> = ({ setActiveTab }) => {
  return (
    <div className="space-y-8 pb-16">
      {/* Hero Banner */}
      <div className="relative overflow-hidden rounded-2xl bg-gradient-to-r from-slate-900 via-indigo-950 to-slate-900 border border-slate-800 p-8 sm:p-12 shadow-2xl">
        <div className="absolute top-0 right-0 -mt-12 -mr-12 w-96 h-96 bg-amber-500/10 rounded-full blur-3xl pointer-events-none"></div>
        <div className="absolute bottom-0 left-0 -mb-12 -ml-12 w-96 h-96 bg-indigo-500/10 rounded-full blur-3xl pointer-events-none"></div>
        
        <div className="relative z-10 max-w-3xl">
          <div className="inline-flex items-center space-x-2 px-3 py-1 rounded-full bg-amber-500/15 border border-amber-500/30 text-amber-300 text-xs font-semibold mb-4">
            <ShieldCheck className="w-4 h-4" />
            <span>Investigación SGM — Edición Preliminar Oficial</span>
          </div>
          <h1 className="text-3xl sm:text-5xl font-extrabold text-white tracking-tight leading-tight mb-4">
            Michael Jackson: <span className="bg-gradient-to-r from-amber-400 to-orange-300 bg-clip-text text-transparent">Thriller (1982)</span>
          </h1>
          <p className="text-slate-300 text-base sm:text-lg leading-relaxed mb-6">
            Análisis documental exhaustivo de las ediciones y masterizaciones históricas del álbum más vendido de todos los tiempos, aplicando la metodología SGM V1.3 y el protocolo operativo V1.1.
          </p>
          <div className="flex flex-wrap gap-4">
            <button
              onClick={() => setActiveTab('ediciones')}
              className="px-6 py-3 rounded-xl bg-gradient-to-r from-amber-500 to-orange-600 text-white font-semibold shadow-lg shadow-amber-500/25 hover:from-amber-400 hover:to-orange-500 transition-all flex items-center space-x-2"
            >
              <Disc className="w-5 h-5" />
              <span>Explorar las 7 Ediciones</span>
            </button>
            <button
              onClick={() => setActiveTab('documentos')}
              className="px-6 py-3 rounded-xl bg-slate-800/80 border border-slate-700 text-slate-200 font-semibold hover:bg-slate-800 hover:border-slate-600 transition-all flex items-center space-x-2"
            >
              <FileText className="w-5 h-5 text-indigo-400" />
              <span>Ver Informe Completo (Markdown)</span>
            </button>
          </div>
        </div>
      </div>

      {/* Overview Stats & Disclaimer */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="bg-slate-900/80 border border-slate-800 rounded-xl p-6 shadow-lg">
          <div className="flex items-center space-x-3 mb-3">
            <div className="w-10 h-10 rounded-lg bg-amber-500/10 flex items-center justify-center text-amber-400">
              <Disc className="w-5 h-5" />
            </div>
            <div>
              <h3 className="text-white font-bold text-lg">7 Familias</h3>
              <p className="text-xs text-slate-400">Ediciones documentadas</p>
            </div>
          </div>
          <p className="text-slate-300 text-sm">
            Desde el vinilo original de 1982 y el CD japonés de 1983 hasta los lanzamientos de Mobile Fidelity (MoFi) en 2022.
          </p>
        </div>

        <div className="bg-slate-900/80 border border-slate-800 rounded-xl p-6 shadow-lg">
          <div className="flex items-center space-x-3 mb-3">
            <div className="w-10 h-10 rounded-lg bg-indigo-500/10 flex items-center justify-center text-indigo-400">
              <Award className="w-5 h-5" />
            </div>
            <div>
              <h3 className="text-white font-bold text-lg">Rango Dinámico</h3>
              <p className="text-xs text-slate-400">~DR15 a ~DR6</p>
            </div>
          </div>
          <p className="text-slate-300 text-sm">
            Fuerte evolución en la compresión dinámica entre los transfers analógicos/digitales tempranos y las remasterizaciones modernas.
          </p>
        </div>

        <div className="bg-slate-900/80 border border-slate-800 rounded-xl p-6 shadow-lg">
          <div className="flex items-center space-x-3 mb-3">
            <div className="w-10 h-10 rounded-lg bg-emerald-500/10 flex items-center justify-center text-emerald-400">
              <ShieldCheck className="w-5 h-5" />
            </div>
            <div>
              <h3 className="text-white font-bold text-lg">Estado Provisional</h3>
              <p className="text-xs text-slate-400">Investigación documental</p>
            </div>
          </div>
          <p className="text-slate-300 text-sm">
            Sin archivos de audio concretos, LOGs ni CUEs aportados. Categorías sujetas a verificación de ejemplares físicos.
          </p>
        </div>
      </div>

      {/* Key Findings Section */}
      <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 sm:p-8 shadow-xl">
        <h2 className="text-2xl font-bold text-white mb-6 flex items-center space-x-3">
          <span className="w-2.5 h-7 bg-amber-500 rounded-full"></span>
          <span>Hallazgos Principales del Informe SGM</span>
        </h2>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <div className="bg-slate-950/60 border border-slate-800/80 rounded-xl p-6">
            <h3 className="text-lg font-semibold text-amber-400 mb-3 flex items-center space-x-2">
              <CheckCircle className="w-5 h-5 text-amber-400" />
              <span>Diferencias de Mezcla y Masterización</span>
            </h3>
            <ul className="space-y-3 text-slate-300 text-sm leading-relaxed">
              <li className="flex items-start space-x-2">
                <span className="text-amber-500 font-bold">•</span>
                <span><strong>Mezcla temprana de Billie Jean:</strong> El CD japonés de 1983 (<code className="text-amber-300">35·8P-11</code>) y el vinilo original de 1982 conservan la mezcla temprana previa a la revisión estándar.</span>
              </li>
              <li className="flex items-start space-x-2">
                <span className="text-amber-500 font-bold">•</span>
                <span><strong>Pre-emphasis:</strong> Las primeras unidades japonesas y extractos tempranos incluyen bandera de pre-emphasis, requiriendo de-emphasis correcto para evitar agudos excesivos.</span>
              </li>
              <li className="flex items-start space-x-2">
                <span className="text-amber-500 font-bold">•</span>
                <span><strong>Intención Artística de Bruce Swedien:</strong> Rechazo declarado a la compresión y limitación excesiva, priorizando transitorios limpios y rango dinámico natural (*Acusonic Recording Process*).</span>
              </li>
            </ul>
          </div>

          <div className="bg-slate-950/60 border border-slate-800/80 rounded-xl p-6">
            <h3 className="text-lg font-semibold text-indigo-400 mb-3 flex items-center space-x-2">
              <AlertTriangle className="w-5 h-5 text-indigo-400" />
              <span>Evolución Dinámica & Riesgos</span>
            </h3>
            <ul className="space-y-3 text-slate-300 text-sm leading-relaxed">
              <li className="flex items-start space-x-2">
                <span className="text-indigo-400 font-bold">•</span>
                <span><strong>Loudness War en Reediciones:</strong> Las ediciones *Special Edition* (2001, ~DR9) y *Thriller 40* (2022, ~DR8 o menor) muestran compresión dinámica acentuada frente a los valores ~DR12–15 de los años 80.</span>
              </li>
              <li className="flex items-start space-x-2">
                <span className="text-indigo-400 font-bold">•</span>
                <span><strong>Mobile Fidelity (MoFi 2022):</strong> Transferencia desde cinta máster de 1/2" a DSD256 con valores ~DR13 (SACD) y ~DR14 (One-Step LP), destacando por su fidelidad analógica.</span>
              </li>
              <li className="flex items-start space-x-2">
                <span className="text-indigo-400 font-bold">•</span>
                <span><strong>Sin Ganador Absoluto:</strong> La ausencia de archivos auditados y escuchas comparativas controladas mantiene el veredicto provisional (pendiente de matrices físicas y LOGs).</span>
              </li>
            </ul>
          </div>
        </div>
      </div>

      {/* Summary Table of Editions Preview */}
      <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 sm:p-8 shadow-xl">
        <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center mb-6 gap-4">
          <div>
            <h2 className="text-2xl font-bold text-white">Resumen de Familias de Ediciones</h2>
            <p className="text-sm text-slate-400">Las 7 ediciones analizadas en el expediente SGM</p>
          </div>
          <button
            onClick={() => setActiveTab('ediciones')}
            className="px-4 py-2 rounded-xl bg-amber-500/10 border border-amber-500/30 text-amber-300 hover:bg-amber-500/20 text-sm font-semibold transition-all flex items-center space-x-2"
          >
            <span>Ver Catálogo Completo</span>
            <ArrowRight className="w-4 h-4" />
          </button>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm text-slate-300">
            <thead className="bg-slate-950 text-slate-400 uppercase text-xs tracking-wider border-b border-slate-800">
              <tr>
                <th className="px-4 py-3">Edición / Sello</th>
                <th className="px-4 py-3">Catálogo</th>
                <th className="px-4 py-3">Año</th>
                <th className="px-4 py-3">DR Ref.</th>
                <th className="px-4 py-3">Estado SGM</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-800">
              {EDITIONS_DATA.map((edition) => (
                <tr key={edition.id} className="hover:bg-slate-800/40 transition-colors">
                  <td className="px-4 py-3 font-medium text-white">
                    {edition.name}
                    <div className="text-xs text-slate-400 font-normal">{edition.format}</div>
                  </td>
                  <td className="px-4 py-3 text-amber-300 font-mono text-xs">{edition.catalog}</td>
                  <td className="px-4 py-3">{edition.year}</td>
                  <td className="px-4 py-3 font-mono text-indigo-300">{edition.dr}</td>
                  <td className="px-4 py-3">
                    <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold ${
                      edition.status === 'CONSERVAR'
                        ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                        : edition.status === 'EN OBSERVACIÓN'
                        ? 'bg-amber-500/15 text-amber-300 border border-amber-500/30'
                        : 'bg-rose-500/15 text-rose-300 border border-rose-500/30'
                    }`}>
                      {edition.status}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
};
