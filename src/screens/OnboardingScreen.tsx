import { useState } from 'react';
import { AppShell } from '../components/AppShell';
import { SafeImage } from '../components/SafeImage';
import { useApp } from '../context/AppContext';

export function OnboardingScreen() {
  const { lang, setLang, toggleLang, completeOnboarding, triggerHaptic } = useApp();
  const [step, setStep] = useState<1 | 2 | 3>(1);
  const [permStatus, setPermStatus] = useState<'idle' | 'granted' | 'fallback'>('idle');
  const isMg = lang === 'mg';

  const handleRequestPermissions = async () => {
    triggerHaptic(35);
    try {
      if (navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
        const stream = await navigator.mediaDevices.getUserMedia({ video: true, audio: true });
        stream.getTracks().forEach((track) => track.stop());
        setPermStatus('granted');
      } else {
        setPermStatus('fallback');
      }
    } catch {
      setPermStatus('fallback');
    }
    window.setTimeout(() => {
      completeOnboarding();
    }, 350);
  };

  return (
    <AppShell>
      <div className="min-h-screen flex flex-col justify-between px-page-margin pb-6 pt-5">
        {/* Top Stepper & Language Toggle */}
        <div className="flex items-center justify-between gap-3 py-2">
          <div className="flex items-center gap-1" role="tablist" aria-label={isMg ? 'Dingana' : 'Étapes'}>
            {([1, 2, 3] as const).map((idx) => (
              <button
                key={idx}
                type="button"
                onClick={() => {
                  triggerHaptic(20);
                  setStep(idx);
                }}
                aria-label={`${isMg ? 'Dingana' : 'Étape'} ${idx}`}
                aria-selected={step === idx}
                role="tab"
                className="min-w-[44px] min-h-[44px] flex items-center justify-center rounded-full"
              >
                <span
                  className={`h-2.5 rounded-full transition-all duration-state-change ${
                    step === idx
                      ? 'w-8 bg-light-primary dark:bg-dark-primary'
                      : 'w-2.5 bg-light-outline-variant dark:bg-dark-outline-variant'
                  }`}
                />
              </button>
            ))}
          </div>

          <div className="flex items-center gap-2 shrink-0">
            <button
              type="button"
              onClick={toggleLang}
              className="min-h-[48px] px-3 rounded-full bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container inline-flex items-center gap-1.5 shrink-0 whitespace-nowrap"
            >
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                translate
              </span>
              <span className="font-label text-label-sm">
                {isMg ? 'MG / fr' : 'FR / mg'}
              </span>
            </button>

            <button
              type="button"
              onClick={completeOnboarding}
              className="min-h-[48px] px-3 rounded-full text-light-on-surface-variant dark:text-dark-on-surface-variant inline-flex items-center whitespace-nowrap"
            >
              <span className="font-label text-label-lg">
                {isMg ? 'Handingana' : 'Passer'}
              </span>
            </button>
          </div>
        </div>

        {/* Step 1: Welcome */}
        {step === 1 && (
          <main className="flex-1 flex flex-col justify-center gap-6 py-4">
            <div className="rounded-xl overflow-hidden bg-light-surface-container-lowest dark:bg-dark-surface-container-low shadow-md p-3">
              <SafeImage
                imageKey="onboarding_hands"
                alt={
                  isMg
                    ? "Tanana roa mifandray amin'ny tenin'ny tanana"
                    : 'Deux personnes communiquant en langue des signes'
                }
                className="w-full h-56 sm:h-64 object-cover rounded-lg"
              />
            </div>

            <div className="flex flex-col gap-3">
              <div className="inline-flex items-center gap-2 self-start px-3 py-1.5 rounded-full bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container">
                <span className="material-symbols-outlined text-lg" aria-hidden="true">
                  vibration
                </span>
                <span className="font-label text-label-sm">
                  {isMg ? '100% Hita maso & Mihovotra' : '100% Visuel & Haptique'}
                </span>
              </div>

              <h1 className="font-headline text-headline-lg text-light-on-surface dark:text-dark-on-surface text-balance">
                {isMg ? "Tongasoa eto amin'ny Rising Star" : 'Bienvenue sur Rising Star'}
              </h1>

              <p className="font-body text-body-lg text-light-on-surface-variant dark:text-dark-on-surface-variant text-pretty">
                {isMg
                  ? "Mifandraisa mora foana eo amin'ny olona marenina sy ny olona mandre eto Madagasikara. Tsy mila feo na oviana na oviana."
                  : 'Communiquez librement entre personnes sourdes et entendantes à Madagascar. Tout est visuel, écrit et tactile.'}
              </p>
            </div>
          </main>
        )}

        {/* Step 2: Language Choice */}
        {step === 2 && (
          <main className="flex-1 flex flex-col justify-center gap-5 py-4">
            <div className="flex flex-col gap-2">
              <span className="font-label text-label-sm text-light-secondary dark:text-dark-secondary">
                {isMg ? "Dingana 2 amin'ny 3" : 'Étape 2 sur 3'}
              </span>
              <h1 className="font-headline text-headline-lg text-light-on-surface dark:text-dark-on-surface text-balance">
                {isMg ? 'Fidio ny fiteninao' : 'Choisissez votre langue'}
              </h1>
              <p className="font-body text-body-lg text-light-on-surface-variant dark:text-dark-on-surface-variant">
                {isMg
                  ? "Azonao ovaina amin'ny tsindry iray foana ny fiteny."
                  : 'Vous pouvez basculer entre le malagasy et le français en un tap.'}
              </p>
            </div>

            <div className="grid grid-cols-1 gap-4">
              <button
                type="button"
                onClick={() => setLang('mg')}
                className={`min-h-[72px] p-5 rounded-xl flex items-center justify-between gap-4 text-left transition-colors duration-state-change ${
                  lang === 'mg'
                    ? 'bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container border-2 border-light-primary dark:border-dark-primary'
                    : 'bg-light-surface-container-lowest dark:bg-dark-surface-container-low text-light-on-surface dark:text-dark-on-surface border border-light-outline-variant dark:border-dark-outline-variant'
                }`}
              >
                <div className="flex items-center gap-4">
                  <span
                    className={`w-12 h-12 rounded-lg flex items-center justify-center shrink-0 ${
                      lang === 'mg'
                        ? 'bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary'
                        : 'bg-light-surface-container dark:bg-dark-surface-container text-light-on-surface dark:text-dark-on-surface'
                    }`}
                  >
                    <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                      language
                    </span>
                  </span>
                  <div className="flex flex-col">
                    <span className="font-title text-title-lg">Malagasy</span>
                    <span className="font-label text-label-sm opacity-85">
                      Fiteny fototra (Par défaut)
                    </span>
                  </div>
                </div>
                <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                  {lang === 'mg' ? 'check_circle' : 'radio_button_unchecked'}
                </span>
              </button>

              <button
                type="button"
                onClick={() => setLang('fr')}
                className={`min-h-[72px] p-5 rounded-xl flex items-center justify-between gap-4 text-left transition-colors duration-state-change ${
                  lang === 'fr'
                    ? 'bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container border-2 border-light-primary dark:border-dark-primary'
                    : 'bg-light-surface-container-lowest dark:bg-dark-surface-container-low text-light-on-surface dark:text-dark-on-surface border border-light-outline-variant dark:border-dark-outline-variant'
                }`}
              >
                <div className="flex items-center gap-4">
                  <span
                    className={`w-12 h-12 rounded-lg flex items-center justify-center shrink-0 ${
                      lang === 'fr'
                        ? 'bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary'
                        : 'bg-light-surface-container dark:bg-dark-surface-container text-light-on-surface dark:text-dark-on-surface'
                    }`}
                  >
                    <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                      translate
                    </span>
                  </span>
                  <div className="flex flex-col">
                    <span className="font-title text-title-lg">Français</span>
                    <span className="font-label text-label-sm opacity-85">
                      Interface et sous-titres
                    </span>
                  </div>
                </div>
                <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                  {lang === 'fr' ? 'check_circle' : 'radio_button_unchecked'}
                </span>
              </button>
            </div>
          </main>
        )}

        {/* Step 3: Camera & Mic Permission */}
        {step === 3 && (
          <main className="flex-1 flex flex-col justify-center gap-5 py-4">
            <div className="flex flex-col gap-2">
              <span className="font-label text-label-sm text-light-secondary dark:text-dark-secondary">
                {isMg ? "Dingana 3 amin'ny 3" : 'Étape 3 sur 3'}
              </span>
              <h1 className="font-headline text-headline-lg text-light-on-surface dark:text-dark-on-surface text-balance">
                {isMg ? 'Alalana ilaina' : 'Autorisations simples'}
              </h1>
              <p className="font-body text-body-lg text-light-on-surface-variant dark:text-dark-on-surface-variant">
                {isMg
                  ? "Ampiasaina eo amin'ny findainao ihany ny sary sy ny feo."
                  : "Traitement sur l'appareil : vos vidéos restent privées."}
              </p>
            </div>

            <div className="grid grid-cols-1 gap-4">
              <article className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-5 shadow-sm flex items-start gap-4">
                <span className="w-12 h-12 rounded-lg bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container flex items-center justify-center shrink-0">
                  <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                    videocam
                  </span>
                </span>
                <div className="flex flex-col gap-1">
                  <h2 className="font-title text-title-lg">
                    {isMg ? 'Fakan-tsary (Caméra)' : 'Caméra'}
                  </h2>
                  <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                    {isMg
                      ? 'Mamaky ny fihetsiky ny tanana sy mandika izany ho soratra.'
                      : 'Détecte vos signes et les traduit en texte lisible.'}
                  </p>
                </div>
              </article>

              <article className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-5 shadow-sm flex items-start gap-4">
                <span className="w-12 h-12 rounded-lg bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container flex items-center justify-center shrink-0">
                  <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                    mic
                  </span>
                </span>
                <div className="flex flex-col gap-1">
                  <h2 className="font-title text-title-lg">
                    {isMg ? 'Mikrô (Microphone)' : 'Microphone'}
                  </h2>
                  <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                    {isMg
                      ? "Mandika ny feon'ny mpiteny ho soratra lehibe eo no ho eo."
                      : 'Transcrit la voix des interlocuteurs en grands sous-titres.'}
                  </p>
                </div>
              </article>

              {permStatus !== 'idle' && (
                <div
                  role="status"
                  className="rounded-xl bg-light-success-container dark:bg-dark-success-container text-light-on-success-container dark:text-dark-on-success-container px-4 py-3 flex items-center gap-2"
                >
                  <span className="material-symbols-outlined text-xl" aria-hidden="true">
                    check_circle
                  </span>
                  <span className="font-label text-label-sm">
                    {permStatus === 'granted'
                      ? isMg
                        ? 'Voaray ny alalana! Miditra...'
                        : 'Autorisations accordées ! Entrée...'
                      : isMg
                      ? 'Fomba fampiasa mivantana vonona! Miditra...'
                      : 'Mode visuel prêt ! Entrée...'}
                  </span>
                </div>
              )}
            </div>
          </main>
        )}

        {/* Bottom Action */}
        <footer className="flex flex-col gap-3 pt-4">
          {step < 3 ? (
            <button
              type="button"
              onClick={() => {
                triggerHaptic(30);
                setStep((prev) => (prev < 3 ? ((prev + 1) as 1 | 2 | 3) : prev));
              }}
              className="min-h-[56px] w-full px-6 py-3 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary font-headline font-semibold shadow-sm inline-flex items-center justify-center gap-3"
            >
              <span className="font-label text-label-lg">
                {step === 1
                  ? isMg
                    ? 'Manomboka'
                    : 'Commencer'
                  : isMg
                  ? 'Manaraka'
                  : 'Suivant'}
              </span>
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                arrow_forward
              </span>
            </button>
          ) : (
            <button
              type="button"
              onClick={handleRequestPermissions}
              className="min-h-[56px] w-full px-6 py-3 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary font-headline font-semibold shadow-sm inline-flex items-center justify-center gap-3"
            >
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                check_circle
              </span>
              <span className="font-label text-label-lg">
                {isMg ? 'Avela & Hiditra' : 'Autoriser et entrer'}
              </span>
            </button>
          )}
        </footer>
      </div>
    </AppShell>
  );
}
