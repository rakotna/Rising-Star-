import { useEffect, useRef, useState } from 'react';
import { AppShell } from '../components/AppShell';
import { SafeImage } from '../components/SafeImage';
import { useApp } from '../context/AppContext';

const TARGET_SIGNS = [
  { mg: 'Teny : « Misaotra »', fr: 'Signe : « Merci »' },
  { mg: 'Teny : « Salama »', fr: 'Signe : « Bonjour »' },
  { mg: 'Teny : « Fanampiana »', fr: 'Signe : « Aide »' },
];

export function ContribuerScreen() {
  const { lang, toggleLang, navigate, contributionsCount, incrementContributions, triggerHaptic } =
    useApp();
  const isMg = lang === 'mg';

  const [targetIdx, setTargetIdx] = useState(0);
  const [badgeText, setBadgeText] = useState<'3' | '2' | '1' | 'REC' | 'OK'>('3');
  const [consent, setConsent] = useState(true);
  const [recorded, setRecorded] = useState(false);
  const [validatedToast, setValidatedToast] = useState(false);
  const [consentWarning, setConsentWarning] = useState(false);
  const timeoutsRef = useRef<number[]>([]);

  useEffect(() => {
    return () => {
      timeoutsRef.current.forEach((id) => window.clearTimeout(id));
    };
  }, []);

  const progressPct = Math.min(100, Math.round((contributionsCount / 200) * 100));
  const currentTarget = TARGET_SIGNS[targetIdx];

  const startCountdown = () => {
    triggerHaptic(30);
    setValidatedToast(false);
    timeoutsRef.current.forEach((id) => window.clearTimeout(id));
    timeoutsRef.current = [];
    setBadgeText('3');
    timeoutsRef.current.push(
      window.setTimeout(() => setBadgeText('2'), 350),
      window.setTimeout(() => setBadgeText('1'), 750),
      window.setTimeout(() => {
        setBadgeText('REC');
        setRecorded(true);
        triggerHaptic([40, 20, 40]);
      }, 1150)
    );
  };

  const validateContribution = () => {
    if (!consent) {
      triggerHaptic(40);
      setConsentWarning(true);
      return;
    }
    setConsentWarning(false);
    setBadgeText('OK');
    incrementContributions();
    setValidatedToast(true);
    setRecorded(false);
    window.setTimeout(() => {
      setTargetIdx((prev) => (prev + 1) % TARGET_SIGNS.length);
      setBadgeText('3');
    }, 1500);
  };

  return (
    <AppShell>
      {/* Top Header */}
      <header className="px-page-margin pt-3 pb-3 flex items-center justify-between gap-2 bg-light-surface-container-lowest dark:bg-dark-surface-container-low border-b border-light-outline-variant dark:border-dark-outline-variant">
        <button
          type="button"
          onClick={() => navigate('accueil')}
          className="min-h-[48px] px-3 rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container text-light-on-surface dark:text-dark-on-surface inline-flex items-center gap-2 shrink-0"
        >
          <span className="material-symbols-outlined text-2xl" aria-hidden="true">
            arrow_back
          </span>
          <span className="font-label text-label-lg">
            {isMg ? 'Hiverina' : 'Retour'}
          </span>
        </button>

        <h1 className="font-title text-title-lg truncate">
          {isMg ? 'Mandray anjara' : 'Contribuer'}
        </h1>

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

      <main className="flex-1 px-page-margin py-4 flex flex-col gap-4">
        {/* Progress Card: 12/200 signes */}
        <section className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-sm flex flex-col gap-2">
          <div className="flex items-center justify-between">
            <span className="font-label text-label-lg">
              {isMg ? 'Fandrosoana iombonana' : 'Progression communautaire'}
            </span>
            <span className="font-label text-label-lg text-light-primary dark:text-dark-primary tabular-nums">
              {isMg
                ? `${contributionsCount}/200 fihetsika`
                : `${contributionsCount}/200 signes`}
            </span>
          </div>

          <div
            className="w-full h-3 rounded-full bg-light-surface-container-high dark:bg-dark-surface-container-high overflow-hidden"
            role="progressbar"
            aria-valuenow={contributionsCount}
            aria-valuemin={0}
            aria-valuemax={200}
            aria-label={isMg ? 'Fandrosoana iombonana' : 'Progression communautaire'}
          >
            <div
              className="h-full rounded-full bg-light-secondary dark:bg-dark-secondary transition-all duration-state-change"
              style={{ width: `${Math.max(6, progressPct)}%` }}
            />
          </div>
        </section>

        {/* Target Sign & Guided Recording Frame with 3-2-1 Countdown */}
        <article className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-md flex flex-col gap-3">
          <div className="flex items-center justify-between gap-2">
            <h2 className="font-title text-title-lg">
              {isMg ? currentTarget.mg : currentTarget.fr}
            </h2>
            <button
              type="button"
              onClick={() => {
                triggerHaptic(20);
                setTargetIdx((prev) => (prev + 1) % TARGET_SIGNS.length);
              }}
              className="px-3 py-1 rounded-full bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container"
            >
              <span className="font-label text-label-sm">3-2-1</span>
            </button>
          </div>

          <div className="relative rounded-xl overflow-hidden bg-dark-surface-container-lowest h-60">
            <SafeImage
              imageKey="sign_camera_person"
              alt={isMg ? 'Fandraisana fihetsika' : "Aperçu d'enregistrement du signe"}
              className="w-full h-full object-cover"
            />
            <div className="absolute inset-3 border-2 border-dashed border-brand-teal rounded-lg pointer-events-none" />
            <div className="absolute inset-0 flex items-center justify-center pointer-events-none">
              <span
                className={`w-16 h-16 rounded-full font-display text-display-lg-mobile flex items-center justify-center shadow-lg transition-colors ${
                  badgeText === 'REC'
                    ? 'bg-emergency-red text-white'
                    : badgeText === 'OK'
                    ? 'bg-confirm-green text-white'
                    : 'bg-light-primary/90 text-light-on-primary'
                }`}
              >
                {badgeText}
              </span>
            </div>
          </div>

          {/* Clear Consent Checkbox */}
          <label className="min-h-[56px] p-3 rounded-lg bg-light-surface-container-low dark:bg-dark-surface-container flex items-center gap-3 cursor-pointer">
            <input
              type="checkbox"
              checked={consent}
              onChange={(e) => {
                triggerHaptic(20);
                setConsent(e.target.checked);
                if (e.target.checked) setConsentWarning(false);
              }}
              className="w-6 h-6 rounded text-light-primary focus:ring-light-primary shrink-0"
            />
            <span className="font-label text-label-sm text-light-on-surface dark:text-dark-on-surface">
              {isMg
                ? 'Manaiky aho fa ampiasaina hanatsarana ny rakibolana malagasy ity horonan-tsary ity.'
                : "J'accepte que cette vidéo contribue au dictionnaire public malagasy (révocable à tout moment)."}
            </span>
          </label>

          {consentWarning && (
            <div
              role="alert"
              className="rounded-lg bg-light-error-container dark:bg-dark-error-container text-light-on-error-container dark:text-dark-on-error-container px-4 py-2.5 font-label text-label-sm"
            >
              {isMg
                ? 'Mariho azafady ny fanekena alohan’ny hanamarinana.'
                : 'Veuillez cocher votre consentement avant de valider.'}
            </div>
          )}

          {validatedToast && (
            <div
              role="status"
              className="rounded-lg bg-light-success-container dark:bg-dark-success-container text-light-on-success-container dark:text-dark-on-success-container px-4 py-2.5 flex items-center gap-2"
            >
              <span className="material-symbols-outlined text-xl" aria-hidden="true">
                check_circle
              </span>
              <span className="font-label text-label-sm">
                {isMg
                  ? 'Misaotra! Voaray ny fandraisanao anjara.'
                  : 'Merci ! Votre contribution a été ajoutée.'}
              </span>
            </div>
          )}
        </article>
      </main>

      {/* Record & Validate Actions */}
      <footer className="px-page-margin py-4 bg-light-surface-container-lowest dark:bg-dark-surface-container-low border-t border-light-outline-variant dark:border-dark-outline-variant grid grid-cols-2 gap-3">
        <button
          type="button"
          onClick={startCountdown}
          className="min-h-[56px] px-4 py-3 rounded-xl bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container font-headline font-semibold inline-flex items-center justify-center gap-2"
        >
          <span className="material-symbols-outlined text-2xl" aria-hidden="true">
            fiber_manual_record
          </span>
          <span className="font-label text-label-lg">
            {recorded
              ? isMg
                ? 'Avereno'
                : 'Refaire'
              : isMg
              ? 'Horonana'
              : 'Enregistrer'}
          </span>
        </button>

        <button
          type="button"
          onClick={validateContribution}
          className="min-h-[56px] px-4 py-3 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary font-headline font-semibold inline-flex items-center justify-center gap-2"
        >
          <span className="material-symbols-outlined text-2xl" aria-hidden="true">
            check_circle
          </span>
          <span className="font-label text-label-lg">
            {isMg ? 'Hamarino' : 'Valider'}
          </span>
        </button>
      </footer>
    </AppShell>
  );
}
