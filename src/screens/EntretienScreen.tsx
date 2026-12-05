import { useState } from 'react';
import { AppShell } from '../components/AppShell';
import { useApp } from '../context/AppContext';

type PhraseCategory = 'presentation' | 'experience' | 'conditions';

const PHRASE_GROUPS: Record<
  PhraseCategory,
  { labelMg: string; labelFr: string; phrases: { mg: string; fr: string }[] }
> = {
  presentation: {
    labelMg: 'Fampahafantarana',
    labelFr: 'Présentation',
    phrases: [
      {
        mg: 'Vonona hanomboka avy hatrany aho.',
        fr: 'Je suis disponible immédiatement.',
      },
      {
        mg: "Afaka miresaka amin'ny soratra ve isika ?",
        fr: 'Pouvons-nous échanger par écrit ?',
      },
    ],
  },
  experience: {
    labelMg: 'Traikefa',
    labelFr: 'Expérience',
    phrases: [
      {
        mg: "Manana traikefa 3 taona amin'ny informatika aho.",
        fr: "J'ai 3 ans d'expérience en informatique.",
      },
      {
        mg: 'Efa niasa tamina ekipa maromaro aho teo aloha.',
        fr: "J'ai déjà travaillé au sein de plusieurs équipes.",
      },
    ],
  },
  conditions: {
    labelMg: 'Fepetra',
    labelFr: 'Conditions',
    phrases: [
      {
        mg: 'Inona ny ora fiasana isan’andro azafady ?',
        fr: 'Quels sont les horaires de travail quotidiens ?',
      },
      {
        mg: 'Misaotra betsaka tamin’ny fotoana natokana.',
        fr: 'Merci beaucoup pour le temps que vous m’avez accordé.',
      },
    ],
  },
};

export function EntretienScreen() {
  const { lang, toggleLang, navigate, triggerHaptic, speakText } = useApp();
  const isMg = lang === 'mg';

  const [category, setCategory] = useState<PhraseCategory>('presentation');
  const [customDisplay, setCustomDisplay] = useState<string | null>(null);
  const [quickInput, setQuickInput] = useState('');

  const defaultDisplay = isMg
    ? "« Manana traikefa 3 taona amin'ny informatika aho. »"
    : "« J'ai 3 ans d'expérience en informatique. »";

  const displayedText = customDisplay ?? defaultDisplay;

  const setDisplay = (txt: string) => {
    triggerHaptic(25);
    setCustomDisplay(`« ${txt.trim()} »`);
  };

  const handleQuickSend = () => {
    const trimmed = quickInput.trim();
    if (!trimmed) return;
    setDisplay(trimmed);
    setQuickInput('');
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
          {isMg ? 'Resadresaka asa' : 'Mode Entretien'}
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
        {/* Reminder Banner: Interlocutor Sees Text */}
        <div className="rounded-xl bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container p-4 flex items-center gap-3">
          <span className="material-symbols-outlined text-2xl shrink-0" aria-hidden="true">
            visibility
          </span>
          <span className="font-label text-label-lg">
            {isMg
              ? 'Mahita mivantana ny soratrao ny mpampiasa.'
              : "L'interlocuteur voit ce texte en grand format."}
          </span>
        </div>

        {/* Large Display Card for Interlocutor */}
        <section
          className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-5 shadow-md flex flex-col gap-3"
          aria-live="polite"
        >
          <div className="flex items-center justify-between gap-2">
            <span className="font-label text-label-sm text-light-secondary dark:text-dark-secondary">
              {isMg ? 'Hafatra aseho' : 'Message affiché'}
            </span>
            <button
              type="button"
              onClick={() => speakText(displayedText.replace(/[«»]/g, '').trim())}
              className="min-h-[40px] px-3 rounded-lg bg-light-surface-container dark:bg-dark-surface-container text-light-primary dark:text-dark-primary inline-flex items-center gap-1.5 font-label text-label-sm"
            >
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                volume_up
              </span>
              <span>{isMg ? 'Vakiana' : 'Vocaliser'}</span>
            </button>
          </div>
          <p className="font-caption text-caption-lg text-light-on-surface dark:text-dark-on-surface">
            {displayedText}
          </p>
        </section>

        {/* Yes / No Quick Buttons */}
        <section className="grid grid-cols-2 gap-3">
          <button
            type="button"
            onClick={() => setDisplay('Eny / Oui')}
            className="min-h-[60px] rounded-xl bg-light-success-container dark:bg-dark-success-container text-light-on-success-container dark:text-dark-on-success-container font-headline font-bold inline-flex items-center justify-center gap-2 shadow-sm"
          >
            <span className="material-symbols-outlined text-2xl" aria-hidden="true">
              check_circle
            </span>
            <span className="font-title text-title-lg">{isMg ? 'ENY' : 'OUI'}</span>
          </button>

          <button
            type="button"
            onClick={() => setDisplay('Tsia / Non')}
            className="min-h-[60px] rounded-xl bg-light-error-container dark:bg-dark-error-container text-light-on-error-container dark:text-dark-on-error-container font-headline font-bold inline-flex items-center justify-center gap-2 shadow-sm"
          >
            <span className="material-symbols-outlined text-2xl" aria-hidden="true">
              cancel
            </span>
            <span className="font-title text-title-lg">{isMg ? 'TSIA' : 'NON'}</span>
          </button>
        </section>

        {/* Guided Phrases by Category */}
        <section className="flex flex-col gap-3">
          <div className="flex items-center gap-2 overflow-x-auto pb-1">
            {(Object.keys(PHRASE_GROUPS) as PhraseCategory[]).map((key) => {
              const active = category === key;
              const group = PHRASE_GROUPS[key];
              return (
                <button
                  key={key}
                  type="button"
                  aria-pressed={active}
                  onClick={() => {
                    triggerHaptic(20);
                    setCategory(key);
                  }}
                  className={`min-h-[48px] px-4 rounded-full shrink-0 whitespace-nowrap transition-colors duration-state-change ${
                    active
                      ? 'bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container'
                      : 'bg-light-surface-container-lowest dark:bg-dark-surface-container-low border border-light-outline-variant dark:border-dark-outline-variant'
                  }`}
                >
                  <span className="font-label text-label-lg">
                    {isMg ? group.labelMg : group.labelFr}
                  </span>
                </button>
              );
            })}
          </div>

          <div className="grid grid-cols-1 gap-2.5">
            {PHRASE_GROUPS[category].phrases.map((phrase) => {
              const label = isMg ? phrase.mg : phrase.fr;
              return (
                <button
                  key={phrase.fr}
                  type="button"
                  onClick={() => setDisplay(label)}
                  className="min-h-[56px] p-4 rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low text-left shadow-sm hover:bg-light-surface-container dark:hover:bg-dark-surface-container transition-colors"
                >
                  <span className="font-body text-body-md">{label}</span>
                </button>
              );
            })}
          </div>
        </section>
      </main>

      {/* Quick Typing Footer */}
      <footer className="px-page-margin py-3 bg-light-surface-container-lowest dark:bg-dark-surface-container-low border-t border-light-outline-variant dark:border-dark-outline-variant">
        <form
          onSubmit={(e) => {
            e.preventDefault();
            handleQuickSend();
          }}
          className="flex items-center gap-2"
        >
          <input
            type="text"
            value={quickInput}
            onChange={(e) => setQuickInput(e.target.value)}
            placeholder={
              isMg ? 'Hanoratra valiny haingana...' : 'Écrire une réponse rapide...'
            }
            className="flex-1 min-h-[56px] px-4 rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline dark:border-dark-outline text-light-on-surface dark:text-dark-on-surface font-body text-body-lg"
          />
          <button
            type="submit"
            aria-label={isMg ? 'Aseho' : 'Afficher'}
            className="min-w-[56px] min-h-[56px] px-4 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary flex items-center justify-center shrink-0"
          >
            <span className="material-symbols-outlined text-2xl" aria-hidden="true">
              send
            </span>
          </button>
        </form>
      </footer>
    </AppShell>
  );
}
