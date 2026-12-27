import React, { useState } from 'react';
import { Layers, ShieldCheck, CheckCircle2, BookOpen, Sliders } from 'lucide-react';
import { OPERATIONAL_LAYERS, PRINCIPLES } from '../data';

export const MethodologyView: React.FC = () => {
  const [activeTab, setActiveTab] = useState<'layers' | 'principles' | 'evaluations'>('layers');

  return (
    <div className="space-y-8 pb-16">
      {/* Header */}
      <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 sm:p-8 shadow-xl">
        <div className="inline-flex items-center space-x-2 px-3 py-1 rounded-full bg-amber-500/15 border border-amber-500/30 text-amber-300 text-xs font-semibold mb-3">
          <Layers className="w-4 h-4" />
          <span>Protocolo V1.1 & Metodología V1.3</span>
        </div>
        <h1 className="text-3xl font-bold text-white mb-2">Marco Metodológico SGM</h1>
        <p className="text-slate-300 text-sm sm:text-base max-w-3xl leading-relaxed">
          Santo Grial Musical (SGM) establece principios rigurosos y capas operativas para investigar, identificar y evaluar fuentes musicales de alta fidelidad sin sesgos comerciales ni mitos de audiófilo.
        </p>

        {/* Sub-tabs */}
        <div className="flex flex-wrap gap-2 mt-6 border-b border-slate-800 pb-4">
          <button
            onClick={() => setActiveTab('layers')}
            className={`px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
              activeTab === 'layers'
                ? 'bg-amber-500 text-slate-950 shadow-lg shadow-amber-500/20'
                : 'bg-slate-800/80 text-slate-300 hover:bg-slate-800'
            }`}
          >
            Cinco Capas Operativas
          </button>
          <button
            onClick={() => setActiveTab('principles')}
            className={`px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
              activeTab === 'principles'
                ? 'bg-amber-500 text-slate-950 shadow-lg shadow-amber-500/20'
                : 'bg-slate-800/80 text-slate-300 hover:bg-slate-800'
            }`}
          >
            19 Principios Obligatorios
          </button>
          <button
            onClick={() => setActiveTab('evaluations')}
            className={`px-4 py-2 rounded-xl text-sm font-semibold transition-all ${
              activeTab === 'evaluations'
                ? 'bg-amber-500 text-slate-950 shadow-lg shadow-amber-500/20'
                : 'bg-slate-800/80 text-slate-300 hover:bg-slate-800'
            }`}
          >
            Evaluaciones Formales (A, B, C)
          </button>
        </div>
      </div>

      {/* Layers Tab */}
      {activeTab === 'layers' && (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {OPERATIONAL_LAYERS.map((layer) => (
            <div key={layer.number} className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 shadow-xl flex flex-col justify-between">
              <div>
                <div className="flex items-center space-x-3 mb-4">
                  <div className="w-10 h-10 rounded-xl bg-amber-500/10 border border-amber-500/30 text-amber-400 font-bold flex items-center justify-center text-lg">
                    {layer.number}
                  </div>
                  <h3 className="text-lg font-bold text-white">{layer.title}</h3>
                </div>
                <p className="text-slate-300 text-sm mb-4 leading-relaxed">{layer.description}</p>
              </div>

              <div className="bg-slate-950/60 border border-slate-800/80 rounded-xl p-4 space-y-2">
                <h4 className="text-xs font-semibold text-amber-400 uppercase tracking-wider">Aspectos Clave:</h4>
                <ul className="space-y-1.5 text-xs text-slate-300">
                  {layer.keyPoints.map((point, idx) => (
                    <li key={idx} className="flex items-start space-x-2">
                      <span className="text-amber-500">•</span>
                      <span>{point}</span>
                    </li>
                  ))}
                </ul>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Principles Tab */}
      {activeTab === 'principles' && (
        <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 sm:p-8 shadow-xl">
          <h2 className="text-xl font-bold text-white mb-6 flex items-center space-x-3">
            <ShieldCheck className="w-6 h-6 text-amber-500" />
            <span>Los 19 Principios Obligatorios del Protocolo V1.1</span>
          </h2>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {PRINCIPLES.map((principle) => (
              <div key={principle.number} className="bg-slate-950/60 border border-slate-800/80 rounded-xl p-4 flex items-start space-x-3">
                <span className="w-7 h-7 rounded-lg bg-amber-500/10 text-amber-400 font-mono text-xs font-bold flex items-center justify-center shrink-0">
                  {principle.number}
                </span>
                <p className="text-slate-200 text-sm leading-relaxed">{principle.text}</p>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Evaluations Tab */}
      {activeTab === 'evaluations' && (
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 shadow-xl">
            <div className="inline-block px-3 py-1 bg-amber-500/15 border border-amber-500/30 text-amber-300 font-mono text-xs rounded-lg mb-4">
              Evaluación A
            </div>
            <h3 className="text-lg font-bold text-white mb-3">Masterización Contextualizada</h3>
            <p className="text-slate-300 text-sm leading-relaxed mb-4">
              Compara rangos dinámicos, curvas tonales e intención artística documentada del ingeniero original (ej. Bruce Swedien), separando datos técnicos de juicios subjetivos.
            </p>
            <div className="text-xs text-slate-400 bg-slate-950/60 p-3 rounded-xl border border-slate-800">
              Incluye 4 ejes autónomos: intención artística, convención de época, universo de masterizaciones y soporte/origen del máster.
            </div>
          </div>

          <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 shadow-xl">
            <div className="inline-block px-3 py-1 bg-indigo-500/15 border border-indigo-500/30 text-indigo-300 font-mono text-xs rounded-lg mb-4">
              Evaluación B
            </div>
            <h3 className="text-lg font-bold text-white mb-3">Separación Estricta de Planos</h3>
            <p className="text-slate-300 text-sm leading-relaxed mb-4">
              Garantiza que la identidad de la edición, la cadena de transferencia declarada, la extracción en archivo y la autenticidad se evalúen de forma independiente sin mezclar inferencias.
            </p>
            <div className="text-xs text-slate-400 bg-slate-950/60 p-3 rounded-xl border border-slate-800">
              Impide transferir reputación de marca o sello a la autenticidad de un archivo digital concreto sin hash ni LOG.
            </div>
          </div>

          <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 shadow-xl">
            <div className="inline-block px-3 py-1 bg-emerald-500/15 border border-emerald-500/30 text-emerald-300 font-mono text-xs rounded-lg mb-4">
              Evaluación C
            </div>
            <h3 className="text-lg font-bold text-white mb-3">Localización y Adquisición</h3>
            <p className="text-slate-300 text-sm leading-relaxed mb-4">
              Examina la disponibilidad de la edición física, la existencia de archivos, las condiciones de adquisición y la situación jurídica/autorización de distribución.
            </p>
            <div className="text-xs text-slate-400 bg-slate-950/60 p-3 rounded-xl border border-slate-800">
              Distingue entre tiendas comerciales oficiales (ej. Qobuz) y coleccionismo de segunda mano o mercado secundario.
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
