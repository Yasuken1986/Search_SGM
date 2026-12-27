/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import React, { useState } from 'react';
import { Navbar } from './components/Navbar';
import { InformeView } from './components/InformeView';
import { EditionsView } from './components/EditionsView';
import { MethodologyView } from './components/MethodologyView';
import { DocumentViewer } from './components/DocumentViewer';
import { AssistantView } from './components/AssistantView';

export default function App() {
  const [activeTab, setActiveTab] = useState<string>('informe');

  return (
    <div className="min-h-screen bg-slate-950 text-slate-100 font-sans selection:bg-amber-500 selection:text-slate-950">
      <Navbar activeTab={activeTab} setActiveTab={setActiveTab} />

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-8">
        {activeTab === 'informe' && <InformeView setActiveTab={setActiveTab} />}
        {activeTab === 'ediciones' && <EditionsView />}
        {activeTab === 'metodologia' && <MethodologyView />}
        {activeTab === 'documentos' && <DocumentViewer />}
        {activeTab === 'asistente' && <AssistantView />}
      </main>

      <footer className="border-t border-slate-900 bg-slate-950 py-8 text-center text-xs text-slate-500">
        <p>Search SGM — Biblioteca de fuentes musicales & Santo Grial Musical.</p>
        <p className="mt-1">Aplicación migrada y optimizada para AI Studio (Runtime Node.js / Vite / React).</p>
      </footer>
    </div>
  );
}
