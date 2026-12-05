import { AppShell } from '../components/AppShell';
import { useApp } from '../context/AppContext';

export function AccueilScreen() {
  const { lang, toggleLang, navigate, contributionsCount } = useApp();
  const isMg = lang === 'mg';

  return (
    <AppShell showBottomNav>
      {/* Header */}
      <header className="px-page-margin pt-4 pb-4 flex items-center justify-between gap-2">
        <div className="flex flex-col">
          <span className="font-label text-label-sm text-light-secondary dark:text-dark-secondary">
            {isMg ? 'Rising Star • Madagasikara' : 'Rising Star • Madagascar'}
          </span>
          <h1 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
            {isMg ? 'Salama, Hery!' : 'Bonjour, Hery !'}
          </h1>
        </div>

        <div className="flex items-center gap-2 shrink-0">
          <button
            type="button"
            onClick={toggleLang}
            className="min-h-[48px] px-3 rounded-full bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container inline-flex items-center gap-1.5 whitespace-nowrap"
          >
            <span className="material-symbols-outlined text-lg" aria-hidden="true">
              translate
            </span>
            <span className="font-label text-label-sm">{lang.toUpperCase()}</span>
          </button>

          <button
            type="button"
            onClick={() => navigate('urgence')}
            className="min-h-[48px] px-3.5 rounded-xl bg-light-error dark:bg-dark-error text-light-on-error dark:text-dark-on-error font-headline font-bold inline-flex items-center gap-1.5 shadow-sm whitespace-nowrap"
          >
            <span className="material-symbols-outlined text-xl" aria-hidden="true">
              warning
            </span>
            <span className="font-label text-label-sm">
              {isMg ? 'VONJY' : 'URGENCE'}
            </span>
          </button>
        </div>
      </header>

      {/* Main Action Grid */}
      <main className="px-page-margin flex flex-col gap-5">
        {/* Primary Communication Actions */}
        <section className="grid grid-cols-1 gap-4" aria-label={isMg ? 'Fifandraisana fototra' : 'Communication principale'}>
          <button
            type="button"
            onClick={() => navigate('signes-texte')}
            className="rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary p-5 shadow-md flex items-center justify-between gap-4 min-h-[88px] text-left transition-transform duration-state-change active:scale-[0.99]"
          >
            <div className="flex items-center gap-4">
              <span className="w-14 h-14 rounded-lg bg-light-primary-container text-light-on-primary-container flex items-center justify-center shrink-0">
                <span className="material-symbols-outlined text-3xl" aria-hidden="true">
                  sign_language
                </span>
              </span>
              <div className="flex flex-col">
                <span className="font-title text-title-lg">
                  {isMg ? 'Fihetsika → Soratra / Feo' : 'Signes → Texte / Voix'}
                </span>
                <span className="font-label text-label-sm opacity-90">
                  {isMg ? 'Fakan-tsary mandika teny' : 'Caméra de traduction directe'}
                </span>
              </div>
            </div>
            <span className="material-symbols-outlined text-2xl shrink-0" aria-hidden="true">
              arrow_forward
            </span>
          </button>

          <button
            type="button"
            onClick={() => navigate('voix-texte')}
            className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low text-light-on-surface dark:text-dark-on-surface p-5 shadow-md flex items-center justify-between gap-4 min-h-[88px] text-left transition-transform duration-state-change active:scale-[0.99]"
          >
            <div className="flex items-center gap-4">
              <span className="w-14 h-14 rounded-lg bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container flex items-center justify-center shrink-0">
                <span className="material-symbols-outlined text-3xl" aria-hidden="true">
                  record_voice_over
                </span>
              </span>
              <div className="flex flex-col">
                <span className="font-title text-title-lg">
                  {isMg ? 'Feo → Soratra lehibe' : 'Voix → Texte'}
                </span>
                <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
                  {isMg ? 'Dikanteny mivantana 28 px' : 'Sous-titres géants en direct'}
                </span>
              </div>
            </div>
            <span
              className="material-symbols-outlined text-2xl text-light-primary dark:text-dark-primary shrink-0"
              aria-hidden="true"
            >
              arrow_forward
            </span>
          </button>
        </section>

        {/* Secondary 2-Col Actions: Appel & Dictionnaire */}
        <section className="grid grid-cols-2 gap-4 items-stretch">
          <button
            type="button"
            onClick={() => navigate('appel')}
            className="h-full rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-sm flex flex-col justify-between gap-3 min-h-[112px] text-left transition-transform duration-state-change active:scale-[0.99]"
          >
            <span className="w-12 h-12 rounded-lg bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container flex items-center justify-center">
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                video_call
              </span>
            </span>
            <div className="flex flex-col">
              <span className="font-title text-title-lg">{isMg ? 'Antso' : 'Appel'}</span>
              <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
                {isMg ? 'Horonan-tsary + soratra' : 'Vidéo sous-titrée'}
              </span>
            </div>
          </button>

          <button
            type="button"
            onClick={() => navigate('dictionnaire')}
            className="h-full rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-sm flex flex-col justify-between gap-3 min-h-[112px] text-left transition-transform duration-state-change active:scale-[0.99]"
          >
            <span className="w-12 h-12 rounded-lg bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container flex items-center justify-center">
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                menu_book
              </span>
            </span>
            <div className="flex flex-col">
              <span className="font-title text-title-lg">
                {isMg ? 'Rakibolana' : 'Dictionnaire'}
              </span>
              <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
                {isMg ? "Tenin'ny tanana" : 'Signes MG / FR'}
              </span>
            </div>
          </button>
        </section>

        {/* Context Modes: Réunion, Entretien, Contribuer */}
        <section className="flex flex-col gap-3">
          <h2 className="font-label text-label-lg text-light-on-surface-variant dark:text-dark-on-surface-variant">
            {isMg ? 'Fomba manokana' : 'Modes spécialisés'}
          </h2>
          <div className="grid grid-cols-1 gap-3">
            <button
              type="button"
              onClick={() => navigate('reunion')}
              className="min-h-[64px] rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low px-4 py-3 shadow-sm flex items-center justify-between gap-3 text-left transition-transform duration-state-change active:scale-[0.99]"
            >
              <div className="flex items-center gap-3">
                <span className="w-10 h-10 rounded-lg bg-light-surface-container dark:bg-dark-surface-container text-light-primary dark:text-dark-primary flex items-center justify-center shrink-0">
                  <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                    groups
                  </span>
                </span>
                <span className="font-body text-body-md">
                  {isMg ? 'Fivoriana & Hetsika' : 'Mode Réunion / Événement'}
                </span>
              </div>
              <span
                className="material-symbols-outlined text-xl text-light-on-surface-variant dark:text-dark-on-surface-variant"
                aria-hidden="true"
              >
                chevron_right
              </span>
            </button>

            <button
              type="button"
              onClick={() => navigate('entretien')}
              className="min-h-[64px] rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low px-4 py-3 shadow-sm flex items-center justify-between gap-3 text-left transition-transform duration-state-change active:scale-[0.99]"
            >
              <div className="flex items-center gap-3">
                <span className="w-10 h-10 rounded-lg bg-light-surface-container dark:bg-dark-surface-container text-light-secondary dark:text-dark-secondary flex items-center justify-center shrink-0">
                  <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                    work
                  </span>
                </span>
                <span className="font-body text-body-md">
                  {isMg ? 'Resadresaka asa / Entretien' : 'Mode Entretien'}
                </span>
              </div>
              <span
                className="material-symbols-outlined text-xl text-light-on-surface-variant dark:text-dark-on-surface-variant"
                aria-hidden="true"
              >
                chevron_right
              </span>
            </button>

            <button
              type="button"
              onClick={() => navigate('contribuer')}
              className="min-h-[64px] rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low px-4 py-3 shadow-sm flex items-center justify-between gap-3 text-left transition-transform duration-state-change active:scale-[0.99]"
            >
              <div className="flex items-center gap-3">
                <span className="w-10 h-10 rounded-lg bg-light-success-container dark:bg-dark-success-container text-light-on-success-container dark:text-dark-on-success-container flex items-center justify-center shrink-0">
                  <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                    volunteer_activism
                  </span>
                </span>
                <span className="font-body text-body-md tabular-nums">
                  {isMg
                    ? `Mandray anjara (${contributionsCount}/200)`
                    : `Contribuer un signe (${contributionsCount}/200)`}
                </span>
              </div>
              <span
                className="material-symbols-outlined text-xl text-light-on-surface-variant dark:text-dark-on-surface-variant"
                aria-hidden="true"
              >
                chevron_right
              </span>
            </button>
          </div>
        </section>
      </main>
    </AppShell>
  );
}
