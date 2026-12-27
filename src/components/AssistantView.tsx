import React, { useState } from 'react';
import { Sparkles, Send, Bot, User, HelpCircle, ShieldCheck, RefreshCw } from 'lucide-react';
import { EDITIONS_DATA } from '../data';

interface Message {
  sender: 'user' | 'assistant';
  text: string;
}

export const AssistantView: React.FC = () => {
  const [messages, setMessages] = useState<Message[]>([
    {
      sender: 'assistant',
      text: 'Hola. Soy el Asistente SGM especializado en bibliotecas musicales y en el informe de Michael Jackson: Thriller (1982). ¿Qué consulta deseas realizar sobre pre-emphasis, rangos dinámicos, matrices o el protocolo V1.1?'
    }
  ]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);

  const presetQueries = [
    '¿Qué es el pre-emphasis en el CD 35·8P-11 de Thriller?',
    '¿Por qué las ediciones Special Edition (2001) y T40 tienen menor DR?',
    '¿Qué diferencias hay entre EK 38112 (DIDP 20022) y el vinilo 1982?',
    '¿Cómo funciona la Evaluación A en la metodología V1.3?'
  ];

  const handleSend = (textToSend?: string) => {
    const query = textToSend || input;
    if (!query.trim()) return;

    const newMessages: Message[] = [...messages, { sender: 'user', text: query }];
    setMessages(newMessages);
    if (!textToSend) setInput('');
    setLoading(true);

    setTimeout(() => {
      let reply = 'He registrado tu consulta dentro del marco metodológico SGM V1.3 y el expediente Thriller.';
      
      const lower = query.toLowerCase();
      if (lower.includes('pre-emphasis') || lower.includes('35·8p-11')) {
        reply = 'El CD japonés 35·8P-11 (1983) incluye bandera de pre-emphasis. Si se reproduce o ripea sin aplicar el filtro de-emphasis correspondiente, las altas frecuencias sonarán excesivamente brillantes y estridentes. Por ello, requiere desénfasis en el procesamiento digital.';
      } else if (lower.includes('special edition') || lower.includes('t40') || lower.includes('dr') || lower.includes('dinámico') || lower.includes('2001')) {
        reply = 'Las ediciones Special Edition (2001) y Thriller 40 (2022) presentan rangos dinámicos más comprimidos (~DR9 a ~DR8/6) como resultado de la "Loudness War" comercial, priorizando volumen medio elevado frente al rango dinámico natural (~DR12-15) preservado en los transfers de los años 80 y en MoFi 2022.';
      } else if (lower.includes('ek 38112') || lower.includes('didp') || lower.includes('vinilo')) {
        reply = 'Bajo el catálogo EK 38112 coexisten distintas matrices (como DIDP 50011 con pre-emphasis y DIDP 20022 sin pre-emphasis). Es indispensable inspeccionar el código runout o la matriz física para determinar la masterización exacta, ya que no comparten idéntica cadena.';
      } else if (lower.includes('evaluación a') || lower.includes('v1.3') || lower.includes('metodología')) {
        reply = 'La Evaluación A de la metodología V1.3 aborda la masterización contextualizada mediante 4 ejes autónomos: (1) Intención artística documentada de Bruce Swedien, (2) Convención de época y género, (3) Universo de masterizaciones (al menos 5-6 generaciones confirmadas), y (4) Soporte y origen del máster.';
      } else {
        reply = `En relación con "${query}", el expediente SGM indica que toda afirmación requiere evidencia documental (matrículas, matrices, LOGs o fichas contrastadas) y mantener separados los hechos de las inferencias. Consulta el Visor Documental para revisar los detalles completos.`;
      }

      setMessages([...newMessages, { sender: 'assistant', text: reply }]);
      setLoading(false);
    }, 600);
  };

  return (
    <div className="space-y-6 pb-16 max-w-4xl mx-auto">
      {/* Header */}
      <div className="bg-slate-900/80 border border-slate-800 rounded-2xl p-6 shadow-xl">
        <h1 className="text-2xl font-bold text-white flex items-center space-x-3">
          <Sparkles className="w-7 h-7 text-amber-400" />
          <span>Asistente de Consulta SGM & IA</span>
        </h1>
        <p className="text-sm text-slate-400 mt-1">
          Realiza preguntas sobre masterizaciones, catálogos, matrices y criterios metodológicos SGM.
        </p>
      </div>

      {/* Preset Queries */}
      <div className="bg-slate-900/60 border border-slate-800 rounded-2xl p-4 shadow-lg">
        <h3 className="text-xs font-semibold text-slate-400 uppercase tracking-wider mb-3">Consultas Sugeridas:</h3>
        <div className="flex flex-wrap gap-2">
          {presetQueries.map((pq, idx) => (
            <button
              key={idx}
              onClick={() => handleSend(pq)}
              className="px-3 py-1.5 bg-slate-800 hover:bg-slate-700/80 border border-slate-700 text-slate-200 rounded-xl text-xs font-medium transition-all text-left"
            >
              {pq}
            </button>
          ))}
        </div>
      </div>

      {/* Chat Box */}
      <div className="bg-slate-900/90 border border-slate-800 rounded-2xl shadow-2xl flex flex-col h-[500px]">
        <div className="flex-1 p-6 overflow-y-auto space-y-4">
          {messages.map((msg, idx) => (
            <div
              key={idx}
              className={`flex items-start space-x-3 ${msg.sender === 'user' ? 'flex-row-reverse space-x-reverse' : ''}`}
            >
              <div className={`w-8 h-8 rounded-full flex items-center justify-center shrink-0 ${
                msg.sender === 'user' ? 'bg-indigo-600 text-white' : 'bg-amber-500 text-slate-950 font-bold'
              }`}>
                {msg.sender === 'user' ? <User className="w-4 h-4" /> : <Bot className="w-4 h-4" />}
              </div>
              <div className={`max-w-xl rounded-2xl px-4 py-3 text-sm leading-relaxed ${
                msg.sender === 'user'
                  ? 'bg-indigo-600 text-white rounded-tr-none'
                  : 'bg-slate-800 border border-slate-700 text-slate-200 rounded-tl-none'
              }`}>
                {msg.text}
              </div>
            </div>
          ))}

          {loading && (
            <div className="flex items-start space-x-3">
              <div className="w-8 h-8 rounded-full bg-amber-500 text-slate-950 flex items-center justify-center font-bold">
                <Bot className="w-4 h-4" />
              </div>
              <div className="bg-slate-800 border border-slate-700 text-slate-400 rounded-2xl rounded-tl-none px-4 py-3 text-sm flex items-center space-x-2">
                <RefreshCw className="w-4 h-4 animate-spin text-amber-400" />
                <span>Analizando expedientes SGM...</span>
              </div>
            </div>
          )}
        </div>

        {/* Input Bar */}
        <div className="p-4 bg-slate-950 border-t border-slate-800 flex items-center space-x-3">
          <input
            type="text"
            placeholder="Pregunta sobre Thriller, pre-emphasis, DR o metodología..."
            value={input}
            onChange={(e) => setInput(e.target.value)}
            onKeyDown={(e) => e.key === 'Enter' && handleSend()}
            className="flex-1 bg-slate-900 border border-slate-800 rounded-xl px-4 py-3 text-sm text-white placeholder-slate-500 focus:outline-none focus:border-amber-500/50 transition-colors"
          />
          <button
            onClick={() => handleSend()}
            disabled={loading || !input.trim()}
            className="px-5 py-3 rounded-xl bg-amber-500 hover:bg-amber-400 disabled:opacity-50 text-slate-950 font-bold transition-colors flex items-center space-x-2 shrink-0"
          >
            <Send className="w-4 h-4" />
            <span className="hidden sm:inline">Enviar</span>
          </button>
        </div>
      </div>
    </div>
  );
};
