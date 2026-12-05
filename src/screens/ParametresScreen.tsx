import { useState } from 'react';
import { AppShell } from '../components/AppShell';
import { useApp } from '../context/AppContext';
import { downloadFlutterProjectZip } from '../utils/flutterZipExport';

export function ParametresScreen() {
  const { lang, toggleLang, navigate, settings, updateSetting, toggleTheme, triggerHaptic } =
    useApp();
  const [exportedToast, setExportedToast] = useState(false);
  const isMg = lang === 'mg';

  const handleExportFlutter = () => {
    triggerHaptic(35);
    downloadFlutterProjectZip();
    setExportedToast(true);
    window.setTimeout(() => setExportedToast(false), 3500);
  };

  return (
    <AppShell showBottomNav>
      {/* Header */}
      <header className="px-page-margin pt-4 pb-3 flex items-center justify-between gap-2">
        <div className="flex flex-col">
          <span className="font-label text-label-sm text-light-secondary dark:text-dark-secondary">
            {isMg ? 'Fampifanarahana' : 'Accessibilité & Profil'}
          </span>
          <h1 className="font-headline text-headline-md">
            {isMg ? 'Fandrindrana' : 'Paramètres'}
          </h1>
        </div>

        <button
          type="button"
          onClick={toggleLang}
          className="min-h-[48px] px-3 rounded-full bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container inline-flex items-center gap-1 shrink-0"
        >
          <span className="material-symbols-outlined text-lg" aria-hidden="true">
            translate
          </span>
          <span className="font-label text-label-sm">{lang.toUpperCase()}</span>
        </button>
      </header>

      <main className="px-page-margin flex flex-col gap-4">
        {/* Accessibility Section */}
        <section className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-sm flex flex-col gap-3">
          <h2 className="font-title text-title-lg">
            {isMg ? 'Fijerena sy fahatsapana' : 'Accessibilité visuelle & haptique'}
          </h2>

          <label className="flex items-center justify-between gap-3 min-h-[56px] cursor-pointer">
            <span className="font-body text-body-md">
              {isMg ? 'Soratra lehibe (18-32 px)' : 'Grande taille du texte'}
            </span>
            <input
              type="checkbox"
              checked={settings.largeText}
              onChange={(e) => updateSetting('largeText', e.target.checked)}
              className="w-6 h-6 rounded text-light-primary focus:ring-light-primary"
            />
          </label>

          <label className="flex items-center justify-between gap-3 min-h-[56px] cursor-pointer">
            <span className="font-body text-body-md">
              {isMg
                ? 'Fampitomboana ny hazavana (Contraste)'
                : 'Contraste élevé (WCAG AA+)'}
            </span>
            <input
              type="checkbox"
              checked={settings.highContrast}
              onChange={(e) => updateSetting('highContrast', e.target.checked)}
              className="w-6 h-6 rounded text-light-primary focus:ring-light-primary"
            />
          </label>

          <label className="flex items-center justify-between gap-3 min-h-[56px] cursor-pointer">
            <span className="font-body text-body-md">
              {isMg ? 'Hovotra isaky ny hetsika' : 'Vibrations haptiques'}
            </span>
            <input
              type="checkbox"
              checked={settings.haptics}
              onChange={(e) => updateSetting('haptics', e.target.checked)}
              className="w-6 h-6 rounded text-light-primary focus:ring-light-primary"
            />
          </label>

          <label className="flex items-center justify-between gap-3 min-h-[56px] cursor-pointer">
            <span className="font-body text-body-md">
              {isMg ? "Jiro fanairana (Flash d'alerte)" : "Flash lumineux d'alerte"}
            </span>
            <input
              type="checkbox"
              checked={settings.flashAlert}
              onChange={(e) => updateSetting('flashAlert', e.target.checked)}
              className="w-6 h-6 rounded text-light-primary focus:ring-light-primary"
            />
          </label>

          <button
            type="button"
            onClick={toggleTheme}
            className="min-h-[56px] w-full px-4 rounded-xl bg-light-surface-container dark:bg-dark-surface-container text-light-on-surface dark:text-dark-on-surface flex items-center justify-between"
          >
            <span className="font-body text-body-md">
              {isMg ? 'Fomba maizina / mazava' : 'Mode clair / sombre'}
            </span>
            <span className="material-symbols-outlined text-2xl" aria-hidden="true">
              {settings.darkMode ? 'light_mode' : 'dark_mode'}
            </span>
          </button>
        </section>

        {/* Privacy & Consent Section */}
        <section className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-sm flex flex-col gap-3">
          <div className="flex items-center gap-2 text-light-success dark:text-dark-success">
            <span className="material-symbols-outlined text-2xl" aria-hidden="true">
              verified_user
            </span>
            <h2 className="font-title text-title-lg">
              {isMg ? 'Tsiambaratelo' : 'Confidentialité'}
            </h2>
          </div>

          <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
            {isMg
              ? "Eo amin'ny findainao ihany no karakaraina ny sary sy feo. Tsy misy alefa any ivelany."
              : "Traitement local sur l'appareil : aucune vidéo ou voix n'est envoyée sans votre accord."}
          </p>

          <button
            type="button"
            onClick={() => navigate('contribuer')}
            className="min-h-[56px] px-4 rounded-xl bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container inline-flex items-center justify-between"
          >
            <span className="font-label text-label-lg">
              {isMg ? 'Fitantanana ny fanekena' : 'Gérer mes consentements'}
            </span>
            <span className="material-symbols-outlined text-xl" aria-hidden="true">
              chevron_right
            </span>
          </button>

          <button
            type="button"
            onClick={() => navigate('onboarding')}
            className="min-h-[52px] px-4 rounded-xl bg-light-surface-container dark:bg-dark-surface-container text-light-on-surface dark:text-dark-on-surface inline-flex items-center justify-between"
          >
            <span className="font-label text-label-lg">
              {isMg ? 'Hijery ny fampidirana indray' : "Revoir l'introduction (3 étapes)"}
            </span>
            <span className="material-symbols-outlined text-xl" aria-hidden="true">
              slideshow
            </span>
          </button>

          <button
            type="button"
            onClick={handleExportFlutter}
            className="min-h-[56px] px-4 rounded-xl bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container inline-flex items-center justify-between"
          >
            <span className="font-label text-label-lg">
              {isMg ? 'Alaina ny kaody Flutter / Dart (.zip)' : 'Exporter en Flutter / Dart (.zip)'}
            </span>
            <span className="material-symbols-outlined text-xl" aria-hidden="true">
              download
            </span>
          </button>

          {exportedToast && (
            <div
              role="status"
              className="rounded-lg bg-light-success-container dark:bg-dark-success-container text-light-on-success-container dark:text-dark-on-success-container px-4 py-2.5 flex items-center gap-2"
            >
              <span className="material-symbols-outlined text-xl" aria-hidden="true">
                check_circle
              </span>
              <span className="font-label text-label-sm">
                {isMg
                  ? 'Voaray ny tetikasa Flutter / Dart (22 fichiers)!'
                  : 'Projet Flutter / Dart téléchargé (22 fichiers) !'}
              </span>
            </div>
          )}
        </section>
      </main>
    </AppShell>
  );
}
