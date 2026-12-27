import { Edition, OperationalLayer, Principle } from './types';

export const EDITIONS_DATA: Edition[] = [
  {
    id: 'e1',
    name: 'Vinilo original EE. UU. (1982)',
    label: 'Epic',
    catalog: 'QE 38112',
    country: 'Estados Unidos',
    year: '1982',
    format: 'LP vinilo 12", estéreo',
    dr: 'N/A (Vinilo)',
    status: 'EN OBSERVACIÓN',
    categoryV13: 'Candidato SGM (provisional, ref. secundaria vinilo)',
    masterSource: 'Cinta analógica original / corte Bernie Grundman',
    engineer: 'Bernie Grundman (Corte) / Bruce Swedien (Ingeniería)',
    notes: 'Primeros tirajes sin crédito Co-producer Michael Jackson; tirajes posteriores con crédito añadido. Asociado a la mezcla temprana de Billie Jean.',
    evidence: 'Discogs / The Lead-In',
    limitations: 'Sin ejemplar físico auditado en esta sesión. DR en vinilo no comparable directamente con CD.'
  },
  {
    id: 'e2',
    name: 'CD Japón primera publicación (1983) / Europa (DI8P-11)',
    label: 'Epic / Sony / CBS',
    catalog: '35·8P-11 (Japón) / CDEPC 85930',
    country: 'Japón / Europa',
    year: '1983',
    format: 'CD Red Book (con Pre-emphasis)',
    dr: '~DR15',
    status: 'CONSERVAR',
    categoryV13: 'Candidato SGM (provisional)',
    masterSource: 'Primer transfer digital desde cinta máster',
    engineer: 'Sony / Epic',
    notes: 'Incluye pre-emphasis (requiere de-emphasis en reproducción/ripeo). Conserva la mezcla temprana de Billie Jean.',
    evidence: 'Discogs / DR Database / Foros comunitarios',
    limitations: 'Discrepancia menor en una entrada de DR Database sobre ausencia de pre-emphasis en variante europea sin confirmar.'
  },
  {
    id: 'e3',
    name: 'CD temprano EE. UU. / Japón-para-EE. UU. (EK 38112)',
    label: 'Epic',
    catalog: 'EK 38112 (Matrices DIDP 50011 / DIDP 20022)',
    country: 'EE. UU. / Japón para EE. UU.',
    year: '1982-1983+',
    format: 'CD Red Book',
    dr: '~DR12 – ~DR13',
    status: 'CONSERVAR',
    categoryV13: 'Candidato SGM (provisional)',
    masterSource: 'Transfer temprano (Mastering #1 con pre-emphasis y Mastering #2 DIDP 20022 sin pre-emphasis)',
    engineer: 'Epic / DADC',
    notes: 'Múltiples tirajes bajo el mismo catálogo. DIDP 20022 citada sin pre-emphasis y con graves más llenos.',
    evidence: 'MusicBrainz / Roon Labs / DR Database',
    limitations: 'Imposible distinguir lote exacto sin inspeccionar matriz física runout.'
  },
  {
    id: 'e4',
    name: 'SACD Sony/Epic temprano y Hi-Res PCM (1999-2000)',
    label: 'Epic / Sony Music / Qobuz',
    catalog: 'ES 38112 (EE. UU.) / ESGA 503 (Japón) / Qobuz 24/176.4',
    country: 'EE. UU. / Japón / Digital internacional',
    year: '1999-2000',
    format: 'SACD estéreo / FLAC 24-bit / 176.4 kHz',
    dr: '~DR10 – ~DR13',
    status: 'CONSERVAR',
    categoryV13: 'Candidato SGM / Fuente de interés',
    masterSource: 'DSD64 desde máster (Bernie Grundman) / Derivado Qobuz PCM',
    engineer: 'Bernie Grundman',
    notes: 'Valorado por amplitud y disponibilidad en Qobuz. Derivado digital PCM 24/176.4 citado de conversión DSD64.',
    evidence: 'Discogs / LDDB / Qobuz / MagicVinylDigital',
    limitations: 'Reseñas señalan agudos algo realzados respecto a MoFi. Falta confirmación directa de cadena Qobuz.'
  },
  {
    id: 'e5',
    name: 'Thriller: Special Edition (2001)',
    label: 'Epic',
    catalog: 'Catálogos regionales múltiples',
    country: 'Internacional',
    year: '2001',
    format: 'CD / Digital (9 pistas + extras)',
    dr: '~DR9',
    status: 'EN OBSERVACIÓN',
    categoryV13: 'Fuente de interés (material histórico/extras)',
    masterSource: 'Remasterización Bernie Grundman',
    engineer: 'Bernie Grundman',
    notes: 'Incluye entrevistas y temas extra. Mayor nivel medio y menor rango dinámico que las ediciones de los años 80.',
    evidence: 'Wikipedia / DR Database',
    limitations: 'Compresión dinámica notable (~DR9) frente a ediciones originales.'
  },
  {
    id: 'e6',
    name: 'Thriller 25 (2008) y Thriller 40 (2022)',
    label: 'Epic / Legacy / MJJ Productions',
    catalog: 'Catálogos regionales estándar',
    country: 'Internacional',
    year: '2008 / 2022',
    format: 'CD / Digital estándar con remixes y bonus',
    dr: '~DR6 – ~DR8',
    status: 'NO RECOMENDADO',
    categoryV13: 'No recomendado (para las 9 pistas originales)',
    masterSource: 'Tom Coyne / Chris Athens (T25) / Remasterización 40 aniversario',
    engineer: 'Tom Coyne, Chris Athens y otros',
    notes: 'Fuerte compresión dinámica en el disco principal (hasta DR6 en ciertas variantes digitales). Conservar solo por bonus inéditos.',
    evidence: 'DR Database / MagicVinylDigital',
    limitations: 'No recomendado para escucha audiófila de las pistas originales debido a loudness war.'
  },
  {
    id: 'e7',
    name: 'Mobile Fidelity Sound Lab (MoFi) (2022)',
    label: 'Mobile Fidelity Sound Lab',
    catalog: 'UDSACD 2251 (Hybrid SACD) / UD1S 1-042 (One-Step LP)',
    country: 'Estados Unidos',
    year: '2022',
    format: 'Hybrid SACD estéreo / Vinilo 180 g SuperVinyl One-Step',
    dr: '~DR13 (SACD) / ~DR14 (LP)',
    status: 'CONSERVAR',
    categoryV13: 'Candidato SGM (provisional)',
    masterSource: 'Cintas analógicas de 1/2" a DSD256 (GAIN 2 / Ultradisc UHR)',
    engineer: 'Shawn R. Britton (SACD) / Krieg Wunderlich (LP)',
    notes: 'Agotados en MoFi.com. Destacan por separación instrumental y fidelidad analógica, con paso digital DSD256 documentado.',
    evidence: 'MoFi.com / Discogs / MagicVinylDigital',
    limitations: 'Agotados en origen (solo mercado secundario). Alteración tonal leve en extremos agudos según reseñadores.'
  }
];

export const OPERATIONAL_LAYERS: OperationalLayer[] = [
  {
    number: 1,
    title: 'Identidad de la Edición',
    description: 'Investigación de artista, álbum, sello, catálogo, país, año, formato, identificadores y matrices/SID/IFPI.',
    keyPoints: [
      'Distingue primera publicación en CD, primer prensado y primer lote.',
      'No deduce superioridad sonora del orden cronológico.',
      'Requiere verificación de ejemplar físico o fichas contrastadas.'
    ]
  },
  {
    number: 2,
    title: 'Integridad de Extracción',
    description: 'Evaluación de archivos procedentes de CD mediante informes de extracción y verificación digital.',
    keyPoints: [
      'Análisis de LOG de EAC o XLD, AccurateRip, CTDB y CUE.',
      'Revisión de offsets, errores de lectura y hashes.',
      'No exige LOG/CUE de forma universal si el formato tiene otros medios de validación.'
    ]
  },
  {
    number: 3,
    title: 'Calidad de Masterización',
    description: 'Caracterización del máster, rango dinámico, niveles, compresión y procesos de remasterización.',
    keyPoints: [
      'Análisis de Dynamic Range (DR) sin convertirlo en puntuación absoluta.',
      'Estudio de clipping, picos reales y ecualización.',
      'Revisión del estudio, ingeniero y cadena de transferencia.'
    ]
  },
  {
    number: 4,
    title: 'Autenticidad y Procedencia del Archivo',
    description: 'Inspección del archivo digital concreto más allá de la edición teórica.',
    keyPoints: [
      'Verificación de códec real, frecuencia de muestreo y profundidad de bits.',
      'Análisis espectral y duración exacta.',
      'Detección de falsos Hi-Res o reescalados.'
    ]
  },
  {
    number: 5,
    title: 'Disponibilidad y Adquisición',
    description: 'Estado de acceso, canales oficiales y situación legal de los candidatos.',
    keyPoints: [
      'Diferenciación entre disponibilidad comercial y segunda mano.',
      'Verificación de tiendas autorizadas (ej. Qobuz) frente a mercados de coleccionismo.',
      'Claridad sobre restricciones territoriales.'
    ]
  }
];

export const PRINCIPLES: Principle[] = [
  { number: 1, text: 'La evidencia prevalece sobre la reputación.' },
  { number: 2, text: 'Cada edición debe evaluarse individualmente.' },
  { number: 3, text: 'La resolución nominal no demuestra por sí sola la calidad de una fuente.' },
  { number: 4, text: 'Un primer prensado no es automáticamente superior.' },
  { number: 5, text: 'Una edición japonesa no es automáticamente superior.' },
  { number: 6, text: 'MFSL y otras ediciones premium deben evaluarse por título y edición concretos.' },
  { number: 7, text: 'Una remasterización moderna no es automáticamente inferior.' },
  { number: 8, text: 'Un valor DR no constituye por sí solo un veredicto de calidad.' },
  { number: 9, text: 'La ausencia de LOG, CUE o documentación no demuestra que una edición sea deficiente.' },
  { number: 10, text: 'La integridad de una extracción no demuestra la calidad de su masterización.' },
  { number: 11, text: 'La reputación de quien publica un archivo no demuestra su autenticidad.' },
  { number: 12, text: 'No confundas afirmaciones de terceros con hechos verificados.' },
  { number: 13, text: 'No inventes ediciones, matrices, catálogos, mediciones, procedencias ni enlaces.' },
  { number: 14, text: 'No declares autenticidad o procedencia demostrada cuando la evidencia sea insuficiente.' },
  { number: 15, text: 'No confundas disponibilidad en Internet con autorización de adquisición.' },
  { number: 16, text: 'El contexto histórico y técnico ayuda a interpretar la evidencia, pero no demuestra calidad sonora.' },
  { number: 17, text: 'La ausencia de una alternativa localizada no demuestra que una edición sea única.' },
  { number: 18, text: 'La independencia y calidad de las fuentes importan más que el número de referencias repetidas.' },
  { number: 19, text: 'Mantén separados los hechos, las hipótesis, las inferencias y los asuntos pendientes.' }
];
