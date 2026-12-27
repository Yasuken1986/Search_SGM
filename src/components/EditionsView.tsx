import React, { useState, useMemo } from 'react';
import { Disc, Search, Filter, ShieldCheck, AlertTriangle, ExternalLink, Calendar, Tag, Globe, Sliders } from 'lucide-react';
import { EDITIONS_DATA } from '../data';
import { Edition } from '../types';

export const EditionsView: React.FC = () => {
  const [searchTerm, setSearchTerm] = useState('');
  const [statusFilter, setStatusFilter] = useState<string>('ALL');
  const [selectedEdition, setSelectedEdition] = useState<Edition | null>(null);

  const filteredEditions = useMemo(() => {
    return EDITIONS_DATA.filter((edition) => {
      const matchesSearch =
        edition.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        edition.catalog.toLowerCase().includes(searchTerm.toLowerCase()) ||
        edition.label.toLowerCase().includes(searchTerm.toLowerCase()) ||
        edition.notes.toLowerCase().includes(searchTerm.toLowerCase());
      
      const matchesStatus = statusFilter === 'ALL' || edition.status === statusFilter;

      return matchesSearch && matchesStatus;
    });
  }, [searchTerm, statusFilter]);

  return (
    <div className="space-y-6 pb-16">
      {/* Header */}
      <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-4 bg-slate-900/80 border border-slate-800 rounded-2xl p-6 shadow-xl">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold text-white flex items-center space-x-3">
            <Disc className="w-8 h-8 text-amber-500" />
            <span>Catálogo de Ediciones Analizadas</span>
          </h1>
          <p className="text-sm text-slate-400 mt-1">
            Fichas independientes de las 7 familias de ediciones de Michael Jackson: Thriller (1982).
          </p>
        </div>

        {/* Search & Filters */}
        <div className="flex flex-wrap gap-3 w-full md:w-auto">
          <div className="relative flex-1 md:w-72">
            <Search className="absolute left-3.5 top-3 w-4 h-4 text-slate-400" />
            <input
              type="text"
              placeholder="Buscar por título, catálogo, sello..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full pl-10 pr-4 py-2 bg-slate-950 border border-slate-800 rounded-xl text-sm text-white placeholder-slate-500 focus:outline-none focus:border-amber-500/50 transition-colors"
            />
          </div>

          <div className="relative">
            <select
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
              className="px-4 py-2 bg-slate-950 border border-slate-800 rounded-xl text-sm text-white focus:outline-none focus:border-amber-500/50 transition-colors cursor-pointer"
            >
              <option value="ALL">Todos los Estados</option>
              <option value="CONSERVAR">Conservar</option>
              <option value="EN OBSERVACIÓN">En Observación</option>
              <option value="NO RECOMENDADO">No Recomendado</option>
            </select>
          </div>
        </div>
      </div>

      {/* Editions Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {filteredEditions.map((edition) => (
          <div
            key={edition.id}
            onClick={() => setSelectedEdition(edition)}
            className="bg-slate-900/80 border border-slate-800 hover:border-amber-500/40 rounded-2xl p-6 shadow-lg hover:shadow-2xl transition-all duration-300 cursor-pointer flex flex-col justify-between group"
          >
            <div>
              <div className="flex justify-between items-start mb-3">
                <span className="px-3 py-1 bg-amber-500/10 border border-amber-500/30 text-amber-300 font-mono text-xs rounded-lg">
                  {edition.catalog}
                </span>
                <span className={`px-2.5 py-0.5 rounded-full text-xs font-semibold ${
                  edition.status === 'CONSERVAR'
                    ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                    : edition.status === 'EN OBSERVACIÓN'
                    ? 'bg-amber-500/15 text-amber-300 border border-amber-500/30'
                    : 'bg-rose-500/15 text-rose-300 border border-rose-500/30'
                }`}>
                  {edition.status}
                </span>
              </div>

              <h3 className="text-lg font-bold text-white group-hover:text-amber-400 transition-colors mb-2">
                {edition.name}
              </h3>

              <p className="text-slate-300 text-xs line-clamp-3 mb-4 leading-relaxed">
                {edition.notes}
              </p>
            </div>

            <div className="border-t border-slate-800 pt-4 space-y-2 text-xs text-slate-400">
              <div className="flex justify-between">
                <span>Formato:</span>
                <span className="text-slate-200 font-medium">{edition.format}</span>
              </div>
              <div className="flex justify-between">
                <span>Rango Dinámico (DR):</span>
                <span className="font-mono text-indigo-300 font-semibold">{edition.dr}</span>
              </div>
              <div className="flex justify-between">
                <span>Sello / Año:</span>
                <span className="text-slate-200">{edition.label} ({edition.year})</span>
              </div>
            </div>
          </div>
        ))}
      </div>

      {filteredEditions.length === 0 && (
        <div className="text-center py-16 bg-slate-900/40 border border-slate-800 rounded-2xl">
          <AlertTriangle className="w-12 h-12 text-amber-500 mx-auto mb-3 opacity-60" />
          <h3 className="text-lg font-bold text-white">No se encontraron ediciones</h3>
          <p className="text-slate-400 text-sm mt-1">Intenta ajustando los filtros o término de búsqueda.</p>
        </div>
      )}

      {/* Edition Detail Modal */}
      {selectedEdition && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-slate-950/80 backdrop-blur-sm animate-fadeIn">
          <div className="bg-slate-900 border border-slate-800 rounded-2xl max-w-2xl w-full p-6 sm:p-8 shadow-2xl relative max-h-[90vh] overflow-y-auto">
            <button
              onClick={() => setSelectedEdition(null)}
              className="absolute top-4 right-4 text-slate-400 hover:text-white bg-slate-800 hover:bg-slate-700 w-8 h-8 rounded-full flex items-center justify-center transition-colors"
            >
              ✕
            </button>

            <div className="flex items-center space-x-3 mb-4">
              <span className="px-3 py-1 bg-amber-500/15 border border-amber-500/30 text-amber-300 font-mono text-sm rounded-lg">
                {selectedEdition.catalog}
              </span>
              <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                selectedEdition.status === 'CONSERVAR'
                  ? 'bg-emerald-500/15 text-emerald-300 border border-emerald-500/30'
                  : selectedEdition.status === 'EN OBSERVACIÓN'
                  ? 'bg-amber-500/15 text-amber-300 border border-amber-500/30'
                  : 'bg-rose-500/15 text-rose-300 border border-rose-500/30'
              }`}>
                {selectedEdition.status}
              </span>
            </div>

            <h2 className="text-2xl font-bold text-white mb-2">{selectedEdition.name}</h2>
            <p className="text-slate-400 text-sm mb-6">{selectedEdition.categoryV13}</p>

            <div className="space-y-4 text-sm text-slate-300">
              <div className="bg-slate-950/60 border border-slate-800/80 rounded-xl p-4 space-y-3">
                <h4 className="font-semibold text-amber-400 text-xs uppercase tracking-wider">Ficha Técnica</h4>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <div>
                    <span className="text-slate-400 text-xs block">Sello Discográfico:</span>
                    <span className="font-medium text-white">{selectedEdition.label}</span>
                  </div>
                  <div>
                    <span className="text-slate-400 text-xs block">País y Año:</span>
                    <span className="font-medium text-white">{selectedEdition.country} ({selectedEdition.year})</span>
                  </div>
                  <div>
                    <span className="text-slate-400 text-xs block">Formato:</span>
                    <span className="font-medium text-white">{selectedEdition.format}</span>
                  </div>
                  <div>
                    <span className="text-slate-400 text-xs block">Rango Dinámico (DR):</span>
                    <span className="font-mono font-semibold text-indigo-300">{selectedEdition.dr}</span>
                  </div>
                </div>
              </div>

              <div className="bg-slate-950/60 border border-slate-800/80 rounded-xl p-4 space-y-2">
                <h4 className="font-semibold text-amber-400 text-xs uppercase tracking-wider">Origen y Máster</h4>
                <p className="text-slate-200">{selectedEdition.masterSource}</p>
                <div className="text-xs text-slate-400 pt-1">Ingeniería / Crédito: {selectedEdition.engineer}</div>
              </div>

              <div className="bg-slate-950/60 border border-slate-800/80 rounded-xl p-4 space-y-2">
                <h4 className="font-semibold text-amber-400 text-xs uppercase tracking-wider">Diferencias Documentadas</h4>
                <p className="text-slate-200 leading-relaxed">{selectedEdition.notes}</p>
              </div>

              <div className="bg-slate-950/60 border border-slate-800/80 rounded-xl p-4 space-y-2">
                <h4 className="font-semibold text-indigo-400 text-xs uppercase tracking-wider">Evidencia y Limitaciones</h4>
                <div className="text-xs space-y-1">
                  <div><strong className="text-slate-300">Evidencia:</strong> {selectedEdition.evidence}</div>
                  <div><strong className="text-slate-300">Limitación:</strong> {selectedEdition.limitations}</div>
                </div>
              </div>
            </div>

            <div className="mt-6 flex justify-end">
              <button
                onClick={() => setSelectedEdition(null)}
                className="px-6 py-2.5 rounded-xl bg-slate-800 hover:bg-slate-700 text-white font-semibold transition-colors text-sm"
              >
                Cerrar Ficha
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
