import { useEffect, useState } from 'react';
import { AppShell } from '../components/AppShell';
import { SafeImage } from '../components/SafeImage';
import { useApp } from '../context/AppContext';

const CALL_CAPTIONS = [
  {
    mg: "« Hitako tsara ny tenin'ny tananao. Afaka manohy isika. »",
    fr: '« Je vois bien vos signes. Nous pouvons continuer. »',
  },
  {
    mg: '« Efa nandefa ny lisitra tao amin’ny resaka aho. »',
    fr: "« J'ai envoyé la liste dans la conversation écrite. »",
  },
  {
    mg: '« Azonao averina kely ve ny tarehimarika farany ? »',
    fr: '« Peux-tu répéter le dernier chiffre ? »',
  },
];

export function AppelScreen() {
  const { lang, toggleLang, navigate, speakText, triggerHaptic } = useApp();
  const isMg = lang === 'mg';

  const [seconds, setSeconds] = useState(252); // 04:12
  const [signVoiceActive, setSignVoiceActive] = useState(true);
  const [camOff, setCamOff] = useState(false);
  const [captionIdx, setCaptionIdx] = useState(0);

  useEffect(() => {
    const id = window.setInterval(() => {
      setSeconds((prev) => prev + 1);
    }, 1000);
    return () => window.clearInterval(id);
  }, []);

  const mm = String(Math.floor(seconds / 60)).padStart(2, '0');
  const ss = String(seconds % 60).padStart(2, '0');
  const timerStr = `${mm}:${ss}`;

  const handleToggleSignVoice = () => {
    const next = !signVoiceActive;
    setSignVoiceActive(next);
    if (next) {
      speakText(
        isMg
          ? 'Mandeha ny fandikana fihetsika ho feo'
          : 'Traduction des signes vers la voix activée'
      );
    } else {
      triggerHaptic(20);
    }
  };

  return (
    <AppShell darkSurface>
      <div className="min-h-screen flex flex-col justify-between">
        {/* Top Overlay: Network Quality & Self-view PiP */}
        <header className="p-page-margin flex items-start justify-between gap-2 z-20">
          <div className="flex flex-col gap-2">
            <span className="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-light-success-container text-light-on-success-container shadow-sm">
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                signal_cellular_alt
              </span>
              <span className="font-label text-label-sm tabular-nums">
                {isMg ? `Tambajotra tsara • ${timerStr}` : `Réseau bon • ${timerStr}`}
              </span>
            </span>

            <button
              type="button"
              onClick={toggleLang}
              className="self-start min-h-[48px] px-3 rounded-full bg-dark-surface-container-high text-dark-on-surface inline-flex items-center gap-1.5"
            >
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                translate
              </span>
              <span className="font-label text-label-sm">{lang.toUpperCase()}</span>
            </button>
          </div>

          {/* Self Thumbnail */}
          <div className="w-24 h-32 rounded-xl overflow-hidden border-2 border-dark-secondary shadow-lg bg-dark-surface-container shrink-0 flex items-center justify-center">
            {camOff ? (
              <div className="flex flex-col items-center justify-center gap-1 text-dark-on-surface-variant p-2 text-center">
                <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                  videocam_off
                </span>
                <span className="font-label text-[11px]">
                  {isMg ? 'Sary tapaka' : 'Cam off'}
                </span>
              </div>
            ) : (
              <SafeImage
                imageKey="sign_camera_person"
                alt={isMg ? 'Sary kelinao' : 'Votre aperçu caméra'}
                className="w-full h-full object-cover"
              />
            )}
          </div>
        </header>

        {/* Main Video Interlocutor */}
        <main className="flex-1 px-page-margin flex flex-col justify-end gap-4 pb-4">
          <div className="rounded-xl overflow-hidden shadow-lg relative min-h-[340px]">
            <SafeImage
              imageKey="video_call_colleague"
              alt={
                isMg
                  ? "Ny mpiara-miasa aminao eo amin'ny antso"
                  : 'Votre collègue en appel vidéo'
              }
              className="w-full h-[340px] object-cover"
            />

            {/* Live Subtitles Overlay */}
            <button
              type="button"
              onClick={() => {
                triggerHaptic(20);
                setCaptionIdx((prev) => (prev + 1) % CALL_CAPTIONS.length);
              }}
              className="absolute bottom-3 left-3 right-3 rounded-xl bg-dark-surface-container-lowest/90 p-4 border border-dark-outline-variant text-left"
              aria-live="polite"
            >
              <span className="font-label text-label-sm text-dark-secondary block mb-1">
                {isMg ? 'Koloina (Mivantana)' : 'Koloina (En direct)'}
              </span>
              <p className="font-caption text-caption-md text-dark-on-surface">
                {isMg
                  ? CALL_CAPTIONS[captionIdx].mg
                  : CALL_CAPTIONS[captionIdx].fr}
              </p>
            </button>
          </div>

          {/* Network Fallback Banner */}
          <div className="rounded-xl bg-dark-surface-container p-3 flex items-center justify-between gap-3">
            <div className="flex items-center gap-2">
              <span className="material-symbols-outlined text-xl text-dark-secondary" aria-hidden="true">
                text_fields
              </span>
              <span className="font-label text-label-sm text-dark-on-surface-variant">
                {isMg ? 'Raha mihena ny tambajotra :' : 'Connexion faible ?'}
              </span>
            </div>

            <button
              type="button"
              onClick={() => navigate('conversation')}
              className="min-h-[48px] px-3 rounded-lg bg-dark-secondary-container text-dark-on-secondary-container inline-flex items-center whitespace-nowrap"
            >
              <span className="font-label text-label-sm">
                {isMg ? 'Soratra ihany' : 'Mode texte seul'}
              </span>
            </button>
          </div>
        </main>

        {/* Call Controls */}
        <footer className="px-page-margin py-4 bg-dark-surface-container-low border-t border-dark-outline-variant flex flex-col gap-3">
          <button
            type="button"
            onClick={handleToggleSignVoice}
            className={`min-h-[56px] w-full px-5 py-3 rounded-xl font-headline font-bold inline-flex items-center justify-center gap-3 transition-colors duration-state-change ${
              signVoiceActive
                ? 'bg-dark-secondary text-dark-on-secondary'
                : 'bg-dark-surface-container-high text-dark-on-surface'
            }`}
          >
            <span className="material-symbols-outlined text-2xl" aria-hidden="true">
              sign_language
            </span>
            <span className="font-label text-label-lg">
              {signVoiceActive
                ? isMg
                  ? 'Fandikana Fihetsika → Feo (Mandeha)'
                  : 'Traduction Signes → Voix (Active)'
                : isMg
                ? 'Fandikana Fihetsika → Feo (Mijanona)'
                : 'Traduction Signes → Voix (Pause)'}
            </span>
          </button>

          <div className="grid grid-cols-3 gap-3">
            <button
              type="button"
              onClick={() => {
                triggerHaptic(25);
                setCamOff((prev) => !prev);
              }}
              className="min-h-[56px] rounded-xl bg-dark-surface-container-high text-dark-on-surface flex flex-col items-center justify-center gap-1 py-2"
            >
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                {camOff ? 'videocam' : 'videocam_off'}
              </span>
              <span className="font-label text-label-sm">
                {camOff
                  ? isMg
                    ? 'Sokafy sary'
                    : 'Activer cam'
                  : isMg
                  ? 'Tapaho sary'
                  : 'Couper cam'}
              </span>
            </button>

            <button
              type="button"
              onClick={() => navigate('conversation')}
              className="min-h-[56px] rounded-xl bg-dark-surface-container-high text-dark-on-surface flex flex-col items-center justify-center gap-1 py-2"
            >
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                chat
              </span>
              <span className="font-label text-label-sm">
                {isMg ? 'Soratra' : 'Texte seul'}
              </span>
            </button>

            <button
              type="button"
              onClick={() => navigate('accueil')}
              className="min-h-[56px] rounded-xl bg-emergency-red text-light-on-error flex flex-col items-center justify-center gap-1 py-2"
            >
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                call_end
              </span>
              <span className="font-label text-label-sm">
                {isMg ? 'Tapaho' : 'Raccrocher'}
              </span>
            </button>
          </div>
        </footer>
      </div>
    </AppShell>
  );
}
