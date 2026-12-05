import { useEffect, useState } from 'react';
import { AppShell } from '../components/AppShell';
import { useApp } from '../context/AppContext';

type AlertType = 'fire' | 'medical';

export function UrgenceScreen() {
  const { lang, toggleLang, navigate, settings, triggerHaptic } = useApp();
  const isMg = lang === 'mg';
  const [alertType, setAlertType] = useState<AlertType>('fire');

  useEffect(() => {
    triggerHaptic([200, 100, 200, 100, 300]);
  }, []);

  const isFire = alertType === 'fire';

  return (
    <AppShell fullBleedEmergency>
      <div
        className={`min-h-screen flex flex-col justify-between px-page-margin py-6 ${
          settings.flashAlert ? 'rs-flash-pulse' : ''
        }`}
        role="alertdialog"
        aria-modal="true"
        aria-labelledby="alert-title"
      >
        {/* Top Flash & Vibration Status */}
        <header className="flex items-center justify-between gap-2">
          <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-light-surface-container-lowest text-light-error">
            <span className="material-symbols-outlined text-xl" aria-hidden="true">
              flashlight_on
            </span>
            <span className="font-label text-label-sm">
              {isMg ? 'Jiro & Hovotra mandeha' : 'Flash & Vibration actifs'}
            </span>
          </div>

          <button
            type="button"
            onClick={toggleLang}
            className="min-h-[48px] px-3 rounded-full bg-light-surface-container-lowest text-light-on-surface inline-flex items-center gap-1"
          >
            <span className="material-symbols-outlined text-lg" aria-hidden="true">
              translate
            </span>
            <span className="font-label text-label-sm">{lang.toUpperCase()}</span>
          </button>
        </header>

        {/* Giant Alert Icon & Message */}
        <main className="flex flex-col items-center text-center gap-5 py-4">
          <div className="w-28 h-28 rounded-full bg-light-surface-container-lowest text-emergency-red flex items-center justify-center shadow-lg">
            <span className="material-symbols-outlined text-6xl" aria-hidden="true">
              {isFire ? 'local_fire_department' : 'medical_services'}
            </span>
          </div>

          <h1 id="alert-title" className="font-display text-display-lg-mobile tracking-tight text-balance">
            {isFire
              ? isMg
                ? 'AFO — MIVOAKA!'
                : 'AFO — SORTEZ !'
              : isMg
              ? 'VONJY ARA-PAHASALAMANA!'
              : 'URGENCE MÉDICALE !'}
          </h1>

          <p className="font-body text-body-lg max-w-xs text-pretty">
            {isFire
              ? isMg
                ? "Fanairana voamarina ao amin'ny rihana. Aza mampiasa ascenseur."
                : "Alarme incendie détectée à l'étage. N'utilisez pas l'ascenseur."
              : isMg
              ? 'Mila dokotera na mpamonjy voina eo no ho eo. Asehoy ity efijery ity.'
              : "Besoin d'une assistance médicale immédiate. Montrez cet écran aux secours."}
          </p>

          {/* Quick Scenario Switcher */}
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => {
                triggerHaptic(30);
                setAlertType('fire');
              }}
              className={`min-h-[44px] px-4 rounded-full font-label text-label-sm transition-colors ${
                isFire
                  ? 'bg-light-surface-container-lowest text-emergency-red font-bold'
                  : 'bg-black/25 text-white'
              }`}
            >
              {isMg ? 'Afo / Evakio' : 'Incendie'}
            </button>
            <button
              type="button"
              onClick={() => {
                triggerHaptic(30);
                setAlertType('medical');
              }}
              className={`min-h-[44px] px-4 rounded-full font-label text-label-sm transition-colors ${
                !isFire
                  ? 'bg-light-surface-container-lowest text-emergency-red font-bold'
                  : 'bg-black/25 text-white'
              }`}
            >
              {isMg ? 'Fahasalamana' : 'Médical'}
            </button>
          </div>

          {/* Simplified Exit Route Card */}
          <section className="w-full rounded-xl bg-light-surface-container-lowest text-light-on-surface p-4 shadow-md flex flex-col gap-3 text-left">
            <div className="flex items-center gap-2 text-emergency-red">
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                {isFire ? 'directions_run' : 'local_hospital'}
              </span>
              <h2 className="font-title text-title-lg">
                {isFire
                  ? isMg
                    ? 'Lalana fivoahana'
                    : 'Itinéraire de sortie'
                  : isMg
                  ? 'Fampahafantarana haingana'
                  : 'Message aux secours'}
              </h2>
            </div>

            <div className="flex items-center justify-between gap-2 bg-light-surface-container-low p-3 rounded-lg">
              <span className="font-body text-body-md font-semibold">
                {isFire
                  ? isMg
                    ? '1. Tohatra ankavia → 2. Vavahady A'
                    : '1. Escalier gauche → 2. Sortie A'
                  : isMg
                  ? 'Marenina aho • Miresaha amin’ny soratra azafady'
                  : 'Je suis sourd(e) • Écrivez ou montrez vos gestes svp'}
              </span>
              <span
                className="material-symbols-outlined text-3xl text-light-primary shrink-0"
                aria-hidden="true"
              >
                {isFire ? 'turn_left' : 'edit_note'}
              </span>
            </div>
          </section>
        </main>

        {/* Acknowledge Button */}
        <footer className="pt-2">
          <button
            type="button"
            onClick={() => navigate('accueil')}
            className="min-h-[64px] w-full px-6 py-4 rounded-xl bg-light-surface-container-lowest text-emergency-red font-headline font-bold shadow-lg inline-flex items-center justify-center gap-3"
          >
            <span className="material-symbols-outlined text-3xl" aria-hidden="true">
              check_circle
            </span>
            <span className="font-title text-title-lg">
              {isMg ? "Azoko tsara (J'ai compris)" : "J'ai compris"}
            </span>
          </button>
        </footer>
      </div>
    </AppShell>
  );
}
