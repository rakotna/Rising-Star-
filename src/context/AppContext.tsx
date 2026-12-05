import React, { createContext, useContext, useEffect, useState } from 'react';
import type { AccessibilitySettings, Lang, ScreenId } from '../types';

interface AppContextValue {
  lang: Lang;
  setLang: (lang: Lang) => void;
  toggleLang: () => void;
  screen: ScreenId;
  navigate: (screen: ScreenId) => void;
  goBack: () => void;
  settings: AccessibilitySettings;
  updateSetting: <K extends keyof AccessibilitySettings>(key: K, value: AccessibilitySettings[K]) => void;
  toggleTheme: () => void;
  favorites: string[];
  toggleFavorite: (id: string) => void;
  contributionsCount: number;
  incrementContributions: () => void;
  triggerHaptic: (pattern?: number | number[]) => void;
  speakText: (text: string) => void;
  flashActive: boolean;
  triggerFlash: () => void;
  completeOnboarding: () => void;
}

const DEFAULT_SETTINGS: AccessibilitySettings = {
  largeText: true,
  highContrast: true,
  haptics: true,
  flashAlert: true,
  darkMode: false,
};

const AppContext = createContext<AppContextValue | null>(null);

function readStorage<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    if (!raw) return fallback;
    return JSON.parse(raw) as T;
  } catch {
    return fallback;
  }
}

export function AppProvider({ children }: { children: React.ReactNode }) {
  const [lang, setLangState] = useState<Lang>(() => {
    try {
      const saved = localStorage.getItem('rs_lang');
      return saved === 'fr' ? 'fr' : 'mg';
    } catch {
      return 'mg';
    }
  });

  const [screen, setScreen] = useState<ScreenId>(() => {
    try {
      const done = localStorage.getItem('rs_onboarded');
      return done === 'true' ? 'accueil' : 'onboarding';
    } catch {
      return 'onboarding';
    }
  });

  const [history, setHistory] = useState<ScreenId[]>(['accueil']);

  const [settings, setSettings] = useState<AccessibilitySettings>(() =>
    readStorage<AccessibilitySettings>('rs_settings', DEFAULT_SETTINGS)
  );

  const [favorites, setFavorites] = useState<string[]>(() =>
    readStorage<string[]>('rs_favorites', ['salama'])
  );

  const [contributionsCount, setContributionsCount] = useState<number>(() =>
    readStorage<number>('rs_contributions_count', 12)
  );

  const [flashActive, setFlashActive] = useState(false);

  useEffect(() => {
    document.documentElement.lang = lang;
    try {
      localStorage.setItem('rs_lang', lang);
    } catch {
      // ignore storage errors
    }
  }, [lang]);

  useEffect(() => {
    const root = document.documentElement;
    root.classList.toggle('dark', settings.darkMode);
    root.classList.toggle('rs-large-text', settings.largeText);
    root.classList.toggle('rs-high-contrast', settings.highContrast);
    try {
      localStorage.setItem('rs_settings', JSON.stringify(settings));
    } catch {
      // ignore storage errors
    }
  }, [settings]);

  useEffect(() => {
    try {
      localStorage.setItem('rs_favorites', JSON.stringify(favorites));
    } catch {
      // ignore storage errors
    }
  }, [favorites]);

  useEffect(() => {
    try {
      localStorage.setItem('rs_contributions_count', JSON.stringify(contributionsCount));
    } catch {
      // ignore storage errors
    }
  }, [contributionsCount]);

  const triggerHaptic = (pattern: number | number[] = 35) => {
    if (!settings.haptics) return;
    try {
      if (typeof navigator !== 'undefined' && typeof navigator.vibrate === 'function') {
        navigator.vibrate(pattern);
      }
    } catch {
      // ignore unsupported browsers
    }
  };

  const triggerFlash = () => {
    if (!settings.flashAlert) return;
    setFlashActive(true);
    window.setTimeout(() => setFlashActive(false), 380);
  };

  const setLang = (next: Lang) => {
    triggerHaptic(20);
    setLangState(next);
  };

  const toggleLang = () => {
    setLang(lang === 'mg' ? 'fr' : 'mg');
  };

  const navigate = (next: ScreenId) => {
    triggerHaptic(25);
    if (next !== screen) {
      setHistory((prev) => [...prev.slice(-10), screen]);
      setScreen(next);
      window.scrollTo({ top: 0, behavior: 'auto' });
    }
  };

  const goBack = () => {
    triggerHaptic(20);
    setHistory((prev) => {
      const nextHistory = [...prev];
      const target = nextHistory.pop() || 'accueil';
      setScreen(target === screen ? 'accueil' : target);
      return nextHistory;
    });
  };

  const updateSetting = <K extends keyof AccessibilitySettings>(
    key: K,
    value: AccessibilitySettings[K]
  ) => {
    triggerHaptic(25);
    setSettings((prev) => ({ ...prev, [key]: value }));
  };

  const toggleTheme = () => {
    triggerHaptic(25);
    setSettings((prev) => ({ ...prev, darkMode: !prev.darkMode }));
  };

  const toggleFavorite = (id: string) => {
    triggerHaptic(30);
    setFavorites((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]
    );
  };

  const incrementContributions = () => {
    triggerHaptic([40, 30, 40]);
    setContributionsCount((prev) => Math.min(200, prev + 1));
  };

  const speakText = (text: string) => {
    triggerHaptic([40, 25, 40]);
    triggerFlash();
    try {
      if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
        window.speechSynthesis.cancel();
        const utterance = new SpeechSynthesisUtterance(text);
        utterance.lang = lang === 'fr' ? 'fr-FR' : 'fr-FR';
        utterance.rate = 0.95;
        window.speechSynthesis.speak(utterance);
      }
    } catch {
      // graceful fallback when speechSynthesis is unavailable
    }
  };

  const completeOnboarding = () => {
    triggerHaptic(35);
    try {
      localStorage.setItem('rs_onboarded', 'true');
    } catch {
      // ignore storage errors
    }
    navigate('accueil');
  };

  return (
    <AppContext.Provider
      value={{
        lang,
        setLang,
        toggleLang,
        screen,
        navigate,
        goBack,
        settings,
        updateSetting,
        toggleTheme,
        favorites,
        toggleFavorite,
        contributionsCount,
        incrementContributions,
        triggerHaptic,
        speakText,
        flashActive,
        triggerFlash,
        completeOnboarding,
      }}
    >
      {children}
    </AppContext.Provider>
  );
}

export function useApp() {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used inside AppProvider');
  return ctx;
}
