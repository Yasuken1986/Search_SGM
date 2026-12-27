export interface Edition {
  id: string;
  name: string;
  label: string;
  catalog: string;
  country: string;
  year: string;
  format: string;
  dr: string;
  status: 'CONSERVAR' | 'EN OBSERVACIÓN' | 'NO RECOMENDADO';
  categoryV13: string;
  masterSource: string;
  engineer: string;
  notes: string;
  evidence: string;
  limitations: string;
}

export interface OperationalLayer {
  number: number;
  title: string;
  description: string;
  keyPoints: string[];
}

export interface Principle {
  number: number;
  text: string;
}
