import { useEffect, useRef, useState } from 'react';
import { AppShell } from '../components/AppShell';
import { useApp } from '../context/AppContext';
import type { TranscriptEntry } from '../types';

const INITIAL_HISTORY: TranscriptEntry[] = [
  {
    id: 't1',
    speaker: 'Miaro',
    roleMg: 'Mpandray',
    roleFr: 'Accueil',
    time: '09:38',
    textMg: 'Efa vonona ve ny fitaovana rehetra ?',
    textFr: 'Est-ce que tout le matériel est prêt ?',
  },
  {
    id: 't2',
    speaker: 'Fanja',
    roleMg: 'Mpikarakara',
    roleFr: 'Organisatrice',
    time: '09:39',
    textMg: 'Eny, efa voapetraka ny efijery sy ny dikanteny.',
    textFr: "Oui, l'écran et le sous-titrage sont prêts.",
  },
];

const SIMULATED_LINES = [
  {
    speaker: 'Miaro',
    mg: "« Tongasoa amin'ny fivoriana maraina. Afaka manomboka amin'ny fandaharam-potoana isika izao. »",
    fr: "« Bienvenue à la réunion de ce matin. Nous pouvons commencer l'ordre du jour. »",
  },
  {
    speaker: 'Fanja',
    mg: '« Misokatra ho an’ny fanontaniana rehetra ny sehatra ankehitriny. »',
    fr: '« La parole est maintenant ouverte à toutes vos questions. »',
  },
  {
    speaker: 'Miaro',
    mg: '« Hizara ny tatitra amin’ny endrika soratra izahay aorian’ny fivoriana. »',
    fr: '« Nous partagerons le compte-rendu écrit juste après la réunion. »',
  },
];

interface SpeechRecognitionInstance {
  continuous: boolean;
  interimResults: boolean;
  lang: string;
  onresult: ((event: { results: ArrayLike<ArrayLike<{ transcript: string }> & { isFinal?: boolean }> }) => void) | null;
  onerror: (() => void) | null;
  onend: (() => void) | null;
  start: () => void;
  stop: () => void;
}

export function VoixTexteScreen() {
  const { lang, toggleLang, navigate, triggerHaptic, triggerFlash } = useApp();
  const isMg = lang === 'mg';

  const [listening, setListening] = useState(true);
  const [liveIdx, setLiveIdx] = useState(0);
  const [liveSpeechText, setLiveSpeechText] = useState<string | null>(null);
  const [history, setHistory] = useState<TranscriptEntry[]>(INITIAL_HISTORY);
  const [saveToast, setSaveToast] = useState(false);
  const recognitionRef = useRef<SpeechRecognitionInstance | null>(null);

  const currentLine = SIMULATED_LINES[liveIdx];

  useEffect(() => {
    if (!listening) {
      if (recognitionRef.current) {
        try {
          recognitionRef.current.stop();
        } catch {
          // ignore
        }
      }
      return;
    }

    const win = window as unknown as {
      SpeechRecognition?: new () => SpeechRecognitionInstance;
      webkitSpeechRecognition?: new () => SpeechRecognitionInstance;
    };
    const SpeechRec = win.SpeechRecognition || win.webkitSpeechRecognition;

    if (SpeechRec) {
      try {
        const rec = new SpeechRec();
        rec.continuous = true;
        rec.interimResults = true;
        rec.lang = lang === 'fr' ? 'fr-FR' : 'fr-FR';
        rec.onresult = (event) => {
          const lastIdx = event.results.length - 1;
          const result = event.results[lastIdx];
          if (result && result[0]) {
            const transcript = result[0].transcript.trim();
            if (transcript) {
              setLiveSpeechText(`« ${transcript} »`);
              if (result.isFinal) {
                const now = new Date().toLocaleTimeString([], {
                  hour: '2-digit',
                  minute: '2-digit',
                });
                setHistory((prev) => [
                  ...prev,
                  {
                    id: `live-${Date.now()}`,
                    speaker: 'Miaro',
                    roleMg: 'Mivantana',
                    roleFr: 'En direct',
                    time: now,
                    textMg: transcript,
                    textFr: transcript,
                    customText: transcript,
                  },
                ]);
              }
            }
          }
        };
        rec.onerror = () => {
          // keep simulated display smoothly if mic permission isn't granted
        };
        rec.start();
        recognitionRef.current = rec;
      } catch {
        // fallback cleanly
      }
    }

    return () => {
      if (recognitionRef.current) {
        try {
          recognitionRef.current.stop();
        } catch {
          // ignore
        }
      }
    };
  }, [listening, lang]);

  const toggleMic = () => {
    triggerHaptic(30);
    setListening((prev) => !prev);
  };

  const simulateNextCaption = () => {
    triggerHaptic(25);
    triggerFlash();
    const prevLine = SIMULATED_LINES[liveIdx];
    const now = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    setHistory((prev) => [
      ...prev,
      {
        id: `sim-${Date.now()}`,
        speaker: prevLine.speaker,
        roleMg: 'Mpandahateny',
        roleFr: 'Locuteur',
        time: now,
        textMg: prevLine.mg.replace(/[«»]/g, '').trim(),
        textFr: prevLine.fr.replace(/[«»]/g, '').trim(),
      },
    ]);
    setLiveSpeechText(null);
    setLiveIdx((prev) => (prev + 1) % SIMULATED_LINES.length);
  };

  const handleSaveTranscript = () => {
    triggerHaptic([35, 25, 35]);
    const fullText = [
      `Rising Star — ${isMg ? 'Soratra voatahiry' : 'Transcription'}`,
      `Live: ${liveSpeechText ?? (isMg ? currentLine.mg : currentLine.fr)}`,
      '',
      ...history.map(
        (item) =>
          `[${item.time}] ${item.speaker}: ${
            item.customText ?? (isMg ? item.textMg : item.textFr)
          }`
      ),
    ].join('\n');

    try {
      localStorage.setItem('rs_saved_transcript', fullText);
    } catch {
      // ignore storage errors
    }

    setSaveToast(true);
    window.setTimeout(() => setSaveToast(false), 3500);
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
          {isMg ? 'Feo → Soratra' : 'Voix → Texte'}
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
        {/* Live Giant Caption Card */}
        <section
          className="rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary p-5 shadow-md flex flex-col gap-3"
          aria-live="polite"
        >
          <div className="flex items-center justify-between gap-2 flex-wrap">
            <span className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-light-secondary-container text-light-on-secondary-container">
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                person
              </span>
              <span className="font-label text-label-sm">
                {isMg
                  ? `Mpandahateny 1 • ${currentLine.speaker}`
                  : `Locuteur 1 • ${currentLine.speaker}`}
              </span>
            </span>

            <button
              type="button"
              onClick={simulateNextCaption}
              className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg bg-white/15 hover:bg-white/25 transition-colors"
              title={isMg ? 'Ohatra manaraka' : 'Phrase suivante'}
            >
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                graphic_eq
              </span>
              <span className="font-label text-label-sm">
                {listening
                  ? isMg
                    ? 'Mivantana'
                    : 'En direct'
                  : isMg
                  ? 'Najanona'
                  : 'En pause'}
              </span>
            </button>
          </div>

          <p className="font-caption text-caption-lg text-pretty">
            {liveSpeechText ?? (isMg ? currentLine.mg : currentLine.fr)}
          </p>
        </section>

        {/* Scrollable Transcript History */}
        <section className="flex-1 flex flex-col gap-3">
          <div className="flex items-center justify-between gap-2">
            <h2 className="font-label text-label-lg text-light-on-surface-variant dark:text-dark-on-surface-variant">
              {isMg ? 'Tantara mifanarakaraka' : 'Historique défilant'}
            </h2>
            <button
              type="button"
              onClick={simulateNextCaption}
              className="min-h-[40px] px-3 rounded-lg bg-light-surface-container dark:bg-dark-surface-container-high font-label text-label-sm text-light-primary dark:text-dark-primary inline-flex items-center gap-1"
            >
              <span className="material-symbols-outlined text-base" aria-hidden="true">
                subtitles
              </span>
              <span>{isMg ? 'Feo manaraka' : 'Simuler voix'}</span>
            </button>
          </div>

          <div className="flex flex-col gap-3">
            {history.map((entry, idx) => (
              <article
                key={entry.id}
                className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-sm flex flex-col gap-1.5"
              >
                <div className="flex items-center justify-between">
                  <span
                    className={`font-label text-label-sm ${
                      idx % 2 === 0
                        ? 'text-light-primary dark:text-dark-primary'
                        : 'text-light-secondary dark:text-dark-secondary'
                    }`}
                  >
                    {entry.speaker} ({isMg ? entry.roleMg : entry.roleFr})
                  </span>
                  <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums">
                    {entry.time}
                  </span>
                </div>
                <p className="font-body text-body-lg">
                  {entry.customText ?? (isMg ? entry.textMg : entry.textFr)}
                </p>
              </article>
            ))}
          </div>
        </section>
      </main>

      {/* Bottom Mic & Save Controls */}
      <footer className="px-page-margin py-4 bg-light-surface-container-lowest dark:bg-dark-surface-container-low border-t border-light-outline-variant dark:border-dark-outline-variant flex flex-col gap-3">
        <button
          type="button"
          onClick={toggleMic}
          className={`min-h-[60px] w-full px-6 py-3 rounded-xl font-headline font-bold inline-flex items-center justify-center gap-3 shadow-sm transition-colors duration-state-change ${
            listening
              ? 'bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container'
              : 'bg-light-surface-container-high dark:bg-dark-surface-container-high text-light-on-surface dark:text-dark-on-surface'
          }`}
        >
          <span className="material-symbols-outlined text-3xl" aria-hidden="true">
            {listening ? 'mic' : 'mic_off'}
          </span>
          <span className="font-label text-label-lg">
            {listening
              ? isMg
                ? 'Mihaino (Tsindrio raha hajanona)'
                : 'Écoute active (Appuyer pour pause)'
              : isMg
              ? 'Mikrô mijanona • Avereno'
              : 'Micro en pause • Reprendre'}
          </span>
        </button>

        <button
          type="button"
          onClick={handleSaveTranscript}
          className="min-h-[56px] w-full px-6 py-3 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary font-headline font-semibold inline-flex items-center justify-center gap-3"
        >
          <span className="material-symbols-outlined text-2xl" aria-hidden="true">
            save
          </span>
          <span className="font-label text-label-lg">
            {isMg ? 'Tehirizo ny soratra' : 'Enregistrer la transcription'}
          </span>
        </button>

        {saveToast && (
          <div
            role="status"
            className="rounded-lg bg-light-success-container dark:bg-dark-success-container text-light-on-success-container dark:text-dark-on-success-container px-4 py-2 flex items-center gap-2"
          >
            <span className="material-symbols-outlined text-xl" aria-hidden="true">
              check_circle
            </span>
            <span className="font-label text-label-sm">
              {isMg ? 'Voatahiry soa aman-tsara!' : 'Transcription enregistrée !'}
            </span>
          </div>
        )}
      </footer>
    </AppShell>
  );
}
