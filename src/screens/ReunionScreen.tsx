import { useState } from 'react';
import { AppShell } from '../components/AppShell';
import { SafeImage } from '../components/SafeImage';
import { useApp } from '../context/AppContext';

const MEETING_CAPTIONS = [
  {
    speaker: 'Lanto',
    mg: "« Ny tanjona amin'ity volana ity dia ny fanatsarana ny fandraisana ny mpiara-miasa vaovao. »",
    fr: "« L'objectif ce mois-ci est d'améliorer l'accueil des nouveaux collègues. »",
  },
  {
    speaker: 'Koloina',
    mg: '« Hanomboka amin’ny Alatsinainy ny fiofanana momba ny fitaovana vaovao. »',
    fr: '« La formation sur les nouveaux outils démarrera dès lundi matin. »',
  },
  {
    speaker: 'Miaro',
    mg: '« Afaka manome sosokevitra ny tsirairay amin’ny alalan’ny fananganana tanana. »',
    fr: '« Chacun peut partager ses idées en utilisant le signal de main levée. »',
  },
];

export function ReunionScreen() {
  const { lang, toggleLang, navigate, triggerHaptic, triggerFlash } = useApp();
  const isMg = lang === 'mg';

  const [raised, setRaised] = useState(false);
  const [summarySaved, setSummarySaved] = useState(false);
  const [captionIdx, setCaptionIdx] = useState(0);

  const currentCaption = MEETING_CAPTIONS[captionIdx];

  const handleRaiseHand = () => {
    triggerHaptic([35, 30, 35]);
    triggerFlash();
    setRaised((prev) => !prev);
  };

  const handleShowSummary = () => {
    triggerHaptic(30);
    setSummarySaved(true);
    try {
      localStorage.setItem(
        'rs_meeting_summary',
        JSON.stringify({
          date: new Date().toISOString(),
          participants: ['Lanto', 'Hery', 'Koloina', 'Miaro'],
          notes: MEETING_CAPTIONS,
        })
      );
    } catch {
      // ignore storage errors
    }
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
          {isMg ? 'Fivoriana mivantana' : 'Mode Réunion'}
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
        {/* Speaker Visual & Live Captions */}
        <article className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-md flex flex-col gap-3">
          <div className="relative rounded-lg overflow-hidden">
            <SafeImage
              imageKey="meeting_speaker"
              alt={
                isMg
                  ? 'Mpandahateny mandritra ny fivoriana'
                  : 'Orateur pendant la réunion'
              }
              className="w-full h-36 sm:h-44 object-cover"
            />
            <span className="absolute top-2 left-2 px-3 py-1 rounded-full bg-light-primary text-light-on-primary inline-flex items-center gap-1.5">
              <span className="material-symbols-outlined text-base" aria-hidden="true">
                mic
              </span>
              <span className="font-label text-label-sm">
                {isMg
                  ? `Mpandahateny : ${currentCaption.speaker}`
                  : `Orateur : ${currentCaption.speaker}`}
              </span>
            </span>

            <button
              type="button"
              onClick={() => {
                triggerHaptic(20);
                setCaptionIdx((prev) => (prev + 1) % MEETING_CAPTIONS.length);
              }}
              className="absolute bottom-2 right-2 min-h-[36px] px-3 py-1 rounded-full bg-black/70 text-white font-label text-label-sm inline-flex items-center gap-1"
            >
              <span className="material-symbols-outlined text-base" aria-hidden="true">
                skip_next
              </span>
              <span>{isMg ? 'Manaraka' : 'Suivant'}</span>
            </button>
          </div>

          <div
            className="rounded-lg bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container p-4"
            aria-live="polite"
          >
            <p className="font-caption text-caption-md text-pretty">
              {isMg ? currentCaption.mg : currentCaption.fr}
            </p>
          </div>
        </article>

        {/* Participants List */}
        <section className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-sm flex flex-col gap-3">
          <div className="flex items-center justify-between">
            <h2 className="font-title text-title-lg">
              {isMg ? 'Mpandray anjara (4)' : 'Participants (4)'}
            </h2>
            <span className="font-label text-label-sm text-light-success dark:text-dark-success">
              {isMg ? 'Mandeha tsara' : 'Session active'}
            </span>
          </div>

          <div className="grid grid-cols-2 gap-2">
            <div className="p-2.5 rounded-lg bg-light-surface-container-low dark:bg-dark-surface-container flex items-center gap-2">
              <span className="material-symbols-outlined text-xl text-light-primary dark:text-dark-primary" aria-hidden="true">
                person
              </span>
              <span className="font-label text-label-sm">Lanto (Mpitondra)</span>
            </div>

            <div
              className={`p-2.5 rounded-lg flex items-center justify-between gap-2 transition-colors ${
                raised
                  ? 'bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container'
                  : 'bg-light-surface-container-low dark:bg-dark-surface-container'
              }`}
            >
              <div className="flex items-center gap-2">
                <span
                  className="material-symbols-outlined text-xl text-light-secondary dark:text-dark-secondary"
                  aria-hidden="true"
                >
                  {raised ? 'front_hand' : 'person'}
                </span>
                <span className="font-label text-label-sm">Hery (Ianao)</span>
              </div>
            </div>

            <div className="p-2.5 rounded-lg bg-light-surface-container-low dark:bg-dark-surface-container flex items-center gap-2">
              <span
                className="material-symbols-outlined text-xl text-light-on-surface-variant dark:text-dark-on-surface-variant"
                aria-hidden="true"
              >
                person
              </span>
              <span className="font-label text-label-sm">Koloina</span>
            </div>

            <div className="p-2.5 rounded-lg bg-light-surface-container-low dark:bg-dark-surface-container flex items-center gap-2">
              <span
                className="material-symbols-outlined text-xl text-light-on-surface-variant dark:text-dark-on-surface-variant"
                aria-hidden="true"
              >
                person
              </span>
              <span className="font-label text-label-sm">Miaro</span>
            </div>
          </div>
        </section>
      </main>

      {/* Bottom Controls: Raise Hand (Visual) & Summary */}
      <footer className="px-page-margin py-4 bg-light-surface-container-lowest dark:bg-dark-surface-container-low border-t border-light-outline-variant dark:border-dark-outline-variant flex flex-col gap-3">
        <button
          type="button"
          onClick={handleRaiseHand}
          className={`min-h-[56px] w-full px-5 py-3 rounded-xl font-headline font-bold inline-flex items-center justify-center gap-3 shadow-sm transition-colors duration-state-change ${
            raised
              ? 'bg-light-tertiary-container dark:bg-dark-tertiary-container text-light-on-tertiary-container dark:text-dark-on-tertiary-container'
              : 'bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container'
          }`}
        >
          <span className="material-symbols-outlined text-2xl" aria-hidden="true">
            front_hand
          </span>
          <span className="font-label text-label-lg">
            {raised
              ? isMg
                ? 'Tanana mitsangana • Miandry anjara'
                : 'Main levée envoyée • En attente'
              : isMg
              ? 'Mangataka fitenenana (Hita maso)'
              : 'Demander la parole (Signal visuel)'}
          </span>
        </button>

        <button
          type="button"
          onClick={handleShowSummary}
          className="min-h-[56px] w-full px-5 py-3 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary font-headline font-semibold inline-flex items-center justify-center gap-3"
        >
          <span className="material-symbols-outlined text-2xl" aria-hidden="true">
            description
          </span>
          <span className="font-label text-label-lg">
            {isMg ? "Famintinana amin'ny farany" : 'Résumé de fin de session'}
          </span>
        </button>

        {summarySaved && (
          <div
            role="status"
            className="rounded-lg bg-light-success-container dark:bg-dark-success-container text-light-on-success-container dark:text-dark-on-success-container px-4 py-2.5 flex items-center gap-2"
          >
            <span className="material-symbols-outlined text-xl" aria-hidden="true">
              check_circle
            </span>
            <span className="font-label text-label-sm">
              {isMg
                ? 'Voatahiry ny famintinana (MG/FR).'
                : 'Résumé enregistré dans vos documents.'}
            </span>
          </div>
        )}
      </footer>
    </AppShell>
  );
}
