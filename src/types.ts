export type Lang = 'mg' | 'fr';

export type ScreenId =
  | 'onboarding'
  | 'accueil'
  | 'signes-texte'
  | 'voix-texte'
  | 'conversation'
  | 'appel'
  | 'dictionnaire'
  | 'urgence'
  | 'reunion'
  | 'entretien'
  | 'contribuer'
  | 'parametres';

export type ImageKey =
  | 'onboarding_hands'
  | 'sign_camera_person'
  | 'video_call_colleague'
  | 'dict_sign_thumb'
  | 'meeting_speaker';

export interface AccessibilitySettings {
  largeText: boolean;
  highContrast: boolean;
  haptics: boolean;
  flashAlert: boolean;
  darkMode: boolean;
}

export type SignCategory = 'salutations' | 'urgence' | 'travail' | 'sante' | 'chiffres';

export interface SignEntry {
  id: string;
  titleMg: string;
  titleFr: string;
  descMg: string;
  descFr: string;
  category: SignCategory;
  duration: string;
  imageKey: ImageKey;
  tipsMg: string;
  tipsFr: string;
  gestureStepsMg: string[];
  gestureStepsFr: string[];
}

export interface ChatMessage {
  id: string;
  sender: 'other' | 'me';
  mode: 'voice' | 'sign' | 'text';
  textMg: string;
  textFr: string;
  customText?: string;
  time: string;
}

export interface TranscriptEntry {
  id: string;
  speaker: string;
  roleMg: string;
  roleFr: string;
  time: string;
  textMg: string;
  textFr: string;
  customText?: string;
}
