import React from 'react';
import { useApp } from '../context/AppContext';
import type { ScreenId } from '../types';

interface AppShellProps {
  children: React.ReactNode;
  showBottomNav?: boolean;
  darkSurface?: boolean;
  fullBleedEmergency?: boolean;
}

export function AppShell({
  children,
  showBottomNav = false,
  darkSurface = false,
  fullBleedEmergency = false,
}: AppShellProps) {
  const { lang, toggleLang, screen, navigate, settings, toggleTheme, flashActive } = useApp();
  const isMg = lang === 'mg';

  const primaryTabs: { id: ScreenId; icon: string; mg: string; fr: string }[] = [
    { id: 'accueil', icon: 'home', mg: 'Fandraisana', fr: 'Accueil' },
    { id: 'conversation', icon: 'chat', mg: 'Resaka', fr: 'Discussion' },
    { id: 'appel', icon: 'call', mg: 'Antso', fr: 'Appel' },
    { id: 'dictionnaire', icon: 'menu_book', mg: 'Rakibolana', fr: 'Dico' },
    { id: 'parametres', icon: 'person', mg: 'Kaonty', fr: 'Profil' },
  ];

  const modeLinks: { id: ScreenId; icon: string; mg: string; fr: string }[] = [
    { id: 'signes-texte', icon: 'sign_language', mg: 'Fihetsika → Soratra', fr: 'Signes → Texte' },
    { id: 'voix-texte', icon: 'record_voice_over', mg: 'Feo → Soratra', fr: 'Voix → Texte' },
    { id: 'reunion', icon: 'groups', mg: 'Fivoriana & Hetsika', fr: 'Mode Réunion' },
    { id: 'entretien', icon: 'work', mg: 'Resadresaka asa', fr: 'Mode Entretien' },
    { id: 'contribuer', icon: 'volunteer_activism', mg: 'Mandray anjara', fr: 'Contribuer' },
  ];

  if (fullBleedEmergency) {
    return (
      <div className="min-h-screen w-full bg-emergency-red text-light-on-error relative">
        {flashActive && (
          <div
            aria-hidden="true"
            className="fixed inset-0 bg-white/40 pointer-events-none z-50 transition-opacity duration-200"
          />
        )}
        <div className="min-h-screen max-w-md md:max-w-lg mx-auto flex flex-col justify-between">
          {children}
        </div>
      </div>
    );
  }

  return (
    <div
      className={`min-h-screen w-full ${
        darkSurface
          ? 'bg-dark-surface text-dark-on-surface'
          : 'bg-light-surface dark:bg-dark-surface text-light-on-surface dark:text-dark-on-surface'
      } relative`}
    >
      {flashActive && (
        <div
          aria-hidden="true"
          className="fixed inset-0 ring-8 ring-inset ring-brand-teal/80 bg-white/20 pointer-events-none z-50 transition-opacity duration-200"
        />
      )}

      <div className="min-h-screen lg:flex lg:max-w-7xl lg:mx-auto">
        {/* Desktop Navigation Rail (hidden on mobile to match exact mobile screens) */}
        {screen !== 'onboarding' && (
          <aside
            aria-label={isMg ? 'Fitetezana amin’ny solosaina' : 'Navigation bureau'}
            className={`hidden lg:flex lg:flex-col lg:justify-between lg:w-72 lg:shrink-0 lg:sticky lg:top-0 lg:h-screen lg:p-6 border-r ${
              darkSurface
                ? 'bg-dark-surface-container-low border-dark-outline-variant text-dark-on-surface'
                : 'bg-light-surface-container-lowest dark:bg-dark-surface-container-low border-light-outline-variant dark:border-dark-outline-variant'
            }`}
          >
            <div className="flex flex-col gap-6">
              <div className="flex items-center justify-between gap-2">
                <button
                  type="button"
                  onClick={() => navigate('accueil')}
                  className="text-left focus-visible:outline-2 focus-visible:outline-light-primary rounded-lg"
                >
                  <span className="font-label text-label-sm text-light-secondary dark:text-dark-secondary block">
                    {isMg ? 'Rising Star • Madagasikara' : 'Rising Star • Madagascar'}
                  </span>
                  <span className="font-headline text-headline-md block">Rising Star</span>
                </button>
              </div>

              <nav className="flex flex-col gap-1.5" aria-label="Navigation principale bureau">
                {primaryTabs.map((tab) => {
                  const active = screen === tab.id;
                  return (
                    <button
                      key={tab.id}
                      type="button"
                      onClick={() => navigate(tab.id)}
                      aria-current={active ? 'page' : undefined}
                      className={`min-h-[48px] px-3.5 py-2.5 rounded-xl flex items-center gap-3 text-left transition-colors duration-state-change whitespace-nowrap ${
                        active
                          ? 'bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container font-semibold'
                          : darkSurface
                          ? 'text-dark-on-surface-variant hover:bg-dark-surface-container-high'
                          : 'text-light-on-surface-variant dark:text-dark-on-surface-variant hover:bg-light-surface-container dark:hover:bg-dark-surface-container-high'
                      }`}
                    >
                      <span
                        className="material-symbols-outlined text-2xl shrink-0"
                        style={active ? { fontVariationSettings: "'FILL' 1" } : undefined}
                        aria-hidden="true"
                      >
                        {tab.icon}
                      </span>
                      <span className="font-label text-label-lg truncate">
                        {isMg ? tab.mg : tab.fr}
                      </span>
                    </button>
                  );
                })}
              </nav>

              <div className="flex flex-col gap-1.5 pt-4 border-t border-light-outline-variant/60 dark:border-dark-outline-variant/60">
                <span
                  className={`font-label text-label-sm px-2 mb-1 ${
                    darkSurface
                      ? 'text-dark-on-surface-variant'
                      : 'text-light-on-surface-variant dark:text-dark-on-surface-variant'
                  }`}
                >
                  {isMg ? 'Fomba manokana' : 'Modes spécialisés'}
                </span>
                {modeLinks.map((mode) => {
                  const active = screen === mode.id;
                  return (
                    <button
                      key={mode.id}
                      type="button"
                      onClick={() => navigate(mode.id)}
                      aria-current={active ? 'page' : undefined}
                      className={`min-h-[44px] px-3.5 py-2 rounded-xl flex items-center gap-3 text-left transition-colors duration-state-change whitespace-nowrap ${
                        active
                          ? 'bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container font-semibold'
                          : darkSurface
                          ? 'text-dark-on-surface-variant hover:bg-dark-surface-container-high'
                          : 'text-light-on-surface-variant dark:text-dark-on-surface-variant hover:bg-light-surface-container dark:hover:bg-dark-surface-container-high'
                      }`}
                    >
                      <span className="material-symbols-outlined text-xl shrink-0" aria-hidden="true">
                        {mode.icon}
                      </span>
                      <span className="font-label text-label-sm truncate">
                        {isMg ? mode.mg : mode.fr}
                      </span>
                    </button>
                  );
                })}
              </div>
            </div>

            <div className="flex flex-col gap-2.5 pt-4 border-t border-light-outline-variant/60 dark:border-dark-outline-variant/60">
              <div className="grid grid-cols-2 gap-2">
                <button
                  type="button"
                  onClick={toggleLang}
                  className="min-h-[44px] px-3 rounded-xl bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container inline-flex items-center justify-center gap-1.5 font-label text-label-sm whitespace-nowrap"
                >
                  <span className="material-symbols-outlined text-lg" aria-hidden="true">
                    translate
                  </span>
                  <span>{lang.toUpperCase()}</span>
                </button>
                <button
                  type="button"
                  onClick={toggleTheme}
                  className={`min-h-[44px] px-3 rounded-xl inline-flex items-center justify-center gap-1.5 font-label text-label-sm whitespace-nowrap ${
                    darkSurface
                      ? 'bg-dark-surface-container-high text-dark-on-surface'
                      : 'bg-light-surface-container dark:bg-dark-surface-container-high text-light-on-surface dark:text-dark-on-surface'
                  }`}
                >
                  <span className="material-symbols-outlined text-lg" aria-hidden="true">
                    {settings.darkMode ? 'light_mode' : 'dark_mode'}
                  </span>
                  <span>{settings.darkMode ? (isMg ? 'Mazava' : 'Clair') : (isMg ? 'Maizina' : 'Sombre')}</span>
                </button>
              </div>

              <button
                type="button"
                onClick={() => navigate('urgence')}
                className="min-h-[48px] px-4 rounded-xl bg-light-error dark:bg-dark-error text-light-on-error dark:text-dark-on-error font-headline font-bold inline-flex items-center justify-center gap-2 shadow-sm whitespace-nowrap"
              >
                <span className="material-symbols-outlined text-xl" aria-hidden="true">
                  warning
                </span>
                <span className="font-label text-label-sm">
                  {isMg ? 'VONJY / ALERTE' : 'URGENCE'}
                </span>
              </button>
            </div>
          </aside>
        )}

        {/* Main Screen Container */}
        <div
          className={`flex-1 min-h-screen flex flex-col max-w-md lg:max-w-xl w-full mx-auto relative ${
            showBottomNav ? 'pb-28 lg:pb-8' : ''
          }`}
        >
          {children}
        </div>
      </div>

      {/* Mobile Bottom Navigation Bar (5 items, exact Stitch reproduction) */}
      {showBottomNav && (
        <nav
          aria-label="Navigation principale"
          className="lg:hidden fixed bottom-0 left-0 right-0 max-w-md mx-auto bg-light-surface-container-lowest dark:bg-dark-surface-container-low border-t border-light-outline-variant dark:border-dark-outline-variant px-2 py-1.5 z-40"
        >
          <div className="grid grid-cols-5 gap-1">
            {primaryTabs.map((tab) => {
              const active = screen === tab.id;
              return (
                <button
                  key={tab.id}
                  type="button"
                  onClick={() => navigate(tab.id)}
                  aria-current={active ? 'page' : undefined}
                  className={`min-h-[56px] rounded-lg flex flex-col items-center justify-center gap-0.5 px-1 transition-colors duration-state-change ${
                    active
                      ? 'bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container'
                      : 'text-light-on-surface-variant dark:text-dark-on-surface-variant'
                  }`}
                >
                  <span
                    className="material-symbols-outlined text-2xl"
                    style={active ? { fontVariationSettings: "'FILL' 1" } : undefined}
                    aria-hidden="true"
                  >
                    {tab.icon}
                  </span>
                  <span className="font-label text-label-sm truncate max-w-full">
                    {isMg ? tab.mg : tab.fr}
                  </span>
                </button>
              );
            })}
          </div>
        </nav>
      )}
    </div>
  );
}
