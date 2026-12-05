import { useEffect, useRef, useState } from 'react';
import { AppShell } from '../components/AppShell';
import { SafeImage } from '../components/SafeImage';
import { useApp } from '../context/AppContext';

const SAMPLE_SIGNS = [
  {
    mg: "« Salama, mila fanampiana amin'ny taratasy aho. »",
    fr: "« Bonjour, j'ai besoin d'aide pour ce document. »",
    confidence: 92,
  },
  {
    mg: '« Misaotra betsaka amin’ny fandraisana tsara. »',
    fr: '« Merci beaucoup pour votre accueil chaleureux. »',
    confidence: 95,
  },
  {
    mg: '« Aiza ny biraon’ny fandraisana azafady ? »',
    fr: "« Où se trouve le bureau d'accueil s'il vous plaît ? »",
    confidence: 89,
  },
];

export function SignesTexteScreen() {
  const { lang, toggleLang, navigate, speakText, triggerHaptic } = useApp();
  const isMg = lang === 'mg';

  const [phraseIdx, setPhraseIdx] = useState(0);
  const [customOutput, setCustomOutput] = useState<string | null>(null);
  const [cleared, setCleared] = useState(false);
  const [editing, setEditing] = useState(false);
  const [editDraft, setEditDraft] = useState('');
  const [readingFeedback, setReadingFeedback] = useState(false);
  const [cameraActive, setCameraActive] = useState(false);
  const [cameraError, setCameraError] = useState(false);
  const videoRef = useRef<HTMLVideoElement | null>(null);
  const streamRef = useRef<MediaStream | null>(null);

  const activeSample = SAMPLE_SIGNS[phraseIdx];
  const displayOutput = cleared
    ? isMg
      ? 'Miandry fihetsika...'
      : 'En attente de signes...'
    : customOutput ?? (isMg ? activeSample.mg : activeSample.fr);

  const confidence = cleared ? 0 : activeSample.confidence;

  useEffect(() => {
    return () => {
      if (streamRef.current) {
        streamRef.current.getTracks().forEach((t) => t.stop());
      }
    };
  }, []);

  const toggleLiveCamera = async () => {
    triggerHaptic(30);
    if (cameraActive) {
      if (streamRef.current) {
        streamRef.current.getTracks().forEach((t) => t.stop());
        streamRef.current = null;
      }
      setCameraActive(false);
      return;
    }

    try {
      setCameraError(false);
      const stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: 'user' },
        audio: false,
      });
      streamRef.current = stream;
      setCameraActive(true);
      window.setTimeout(() => {
        if (videoRef.current) {
          videoRef.current.srcObject = stream;
        }
      }, 50);
    } catch {
      setCameraError(true);
      setCameraActive(false);
    }
  };

  const handleReadAloud = () => {
    if (cleared) return;
    const cleanText = displayOutput.replace(/[«»"]/g, '').trim();
    speakText(cleanText);
    setReadingFeedback(true);
    window.setTimeout(() => setReadingFeedback(false), 3000);
  };

  const handleStartEdit = () => {
    triggerHaptic(20);
    setEditDraft(cleared ? '' : displayOutput.replace(/^[«]\s*|\s*[»]$/g, ''));
    setEditing(true);
  };

  const handleSaveEdit = () => {
    triggerHaptic(30);
    const trimmed = editDraft.trim();
    if (trimmed) {
      setCustomOutput(`« ${trimmed} »`);
      setCleared(false);
    }
    setEditing(false);
  };

  const handleClear = () => {
    triggerHaptic(20);
    setCleared(true);
    setCustomOutput(null);
    setReadingFeedback(false);
    setEditing(false);
  };

  const handleNextSignDemo = () => {
    triggerHaptic(30);
    setCleared(false);
    setCustomOutput(null);
    setPhraseIdx((prev) => (prev + 1) % SAMPLE_SIGNS.length);
  };

  return (
    <AppShell>
      {/* Top Contextual Header */}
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
          {isMg ? 'Fihetsika → Soratra' : 'Signes → Texte'}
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

      {/* Full Camera Preview with Hand & Torso Landmarks */}
      <main className="flex-1 flex flex-col justify-between p-page-margin gap-4">
        <div className="relative rounded-xl overflow-hidden bg-dark-surface-container-lowest shadow-md min-h-[360px] flex-1">
          {cameraActive ? (
            <video
              ref={videoRef}
              autoPlay
              playsInline
              muted
              className="w-full h-full object-cover min-h-[360px] -scale-x-100"
            />
          ) : (
            <SafeImage
              imageKey="sign_camera_person"
              alt={
                isMg
                  ? "Olona manao tenin'ny tanana eo anoloan'ny fakan-tsary"
                  : 'Personne effectuant un signe devant la caméra'
              }
              className="w-full h-full object-cover min-h-[360px]"
            />
          )}

          {/* Detection Frame & Hand/Bust Landmarks Overlay */}
          <svg
            className="absolute inset-0 w-full h-full pointer-events-none"
            viewBox="0 0 360 400"
            fill="none"
            aria-hidden="true"
          >
            <rect
              x="28"
              y="24"
              width="304"
              height="340"
              rx="20"
              stroke="#19B5A5"
              strokeWidth="3"
              strokeDasharray="10 6"
            />
            {/* Torso & Shoulder Landmarks */}
            <circle cx="130" cy="240" r="6" fill="#19B5A5" stroke="#FFFFFF" strokeWidth="2" />
            <circle cx="230" cy="240" r="6" fill="#19B5A5" stroke="#FFFFFF" strokeWidth="2" />
            <line x1="130" y1="240" x2="230" y2="240" stroke="#19B5A5" strokeWidth="2.5" />
            {/* Left Hand Landmarks */}
            <circle cx="112" cy="195" r="5" fill="#19B5A5" stroke="#FFFFFF" strokeWidth="2" />
            <circle cx="102" cy="168" r="5" fill="#19B5A5" stroke="#FFFFFF" strokeWidth="2" />
            <circle cx="122" cy="164" r="5" fill="#19B5A5" stroke="#FFFFFF" strokeWidth="2" />
            <line x1="130" y1="240" x2="112" y2="195" stroke="#19B5A5" strokeWidth="2" />
            <line x1="112" y1="195" x2="102" y2="168" stroke="#19B5A5" strokeWidth="2" />
            <line x1="112" y1="195" x2="122" y2="164" stroke="#19B5A5" strokeWidth="2" />
            {/* Right Hand Landmarks */}
            <circle cx="248" cy="188" r="5" fill="#19B5A5" stroke="#FFFFFF" strokeWidth="2" />
            <circle cx="238" cy="158" r="5" fill="#19B5A5" stroke="#FFFFFF" strokeWidth="2" />
            <circle cx="258" cy="160" r="5" fill="#19B5A5" stroke="#FFFFFF" strokeWidth="2" />
            <line x1="230" y1="240" x2="248" y2="188" stroke="#19B5A5" strokeWidth="2" />
            <line x1="248" y1="188" x2="238" y2="158" stroke="#19B5A5" strokeWidth="2" />
            <line x1="248" y1="188" x2="258" y2="160" stroke="#19B5A5" strokeWidth="2" />
          </svg>

          {/* Top Camera Badges */}
          <div className="absolute top-3 left-3 right-3 flex items-center justify-between gap-2">
            <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-light-success-container text-light-on-success-container shadow-sm">
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                back_hand
              </span>
              <span className="font-label text-label-sm">
                {isMg ? 'Tanana hita tsara' : 'Mains détectées'}
              </span>
            </span>

            <span className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-light-surface-container-lowest text-light-on-surface shadow-sm">
              <span className="material-symbols-outlined text-lg text-light-primary" aria-hidden="true">
                vibration
              </span>
              <span className="font-label text-label-sm">Haptique OK</span>
            </span>
          </div>

          {/* Bottom Camera Controls Overlay */}
          <div className="absolute bottom-3 left-3 right-3 flex items-center justify-between gap-2">
            <button
              type="button"
              onClick={toggleLiveCamera}
              className="min-h-[44px] px-3.5 py-2 rounded-full bg-dark-surface-container-lowest/90 text-dark-on-surface inline-flex items-center gap-2 shadow-md"
            >
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                {cameraActive ? 'videocam_off' : 'videocam'}
              </span>
              <span className="font-label text-label-sm">
                {cameraActive
                  ? isMg
                    ? 'Ajanony ny fakantsary'
                    : 'Arrêter caméra'
                  : isMg
                  ? 'Fakan-tsary mivantana'
                  : 'Caméra en direct'}
              </span>
            </button>

            <button
              type="button"
              onClick={handleNextSignDemo}
              className="min-h-[44px] px-3.5 py-2 rounded-full bg-light-secondary-container text-light-on-secondary-container inline-flex items-center gap-1.5 shadow-md"
            >
              <span className="material-symbols-outlined text-lg" aria-hidden="true">
                autorenew
              </span>
              <span className="font-label text-label-sm">
                {isMg ? 'Fihetsika hafa' : 'Autre signe'}
              </span>
            </button>
          </div>
        </div>

        {cameraError && (
          <div className="rounded-xl bg-light-tertiary-container dark:bg-dark-tertiary-container text-light-on-tertiary-container dark:text-dark-on-tertiary-container px-4 py-2.5 flex items-center gap-2">
            <span className="material-symbols-outlined text-xl" aria-hidden="true">
              info
            </span>
            <span className="font-label text-label-sm">
              {isMg
                ? 'Tsy nahazo alalana ny fakantsary. Ampiasaina ny sary ohatra.'
                : 'Caméra indisponible dans ce navigateur. Aperçu de démonstration actif.'}
            </span>
          </div>
        )}

        {/* Translated Text Banner + Confidence Bar */}
        <section className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-5 shadow-md flex flex-col gap-3">
          <div className="flex items-center justify-between gap-2">
            <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
              {isMg ? 'Fandikana mivantana' : 'Traduction en direct'}
            </span>
            <span className="font-label text-label-sm text-light-success dark:text-dark-success tabular-nums">
              {isMg ? `Fahatokisana ${confidence}%` : `Confiance ${confidence}%`}
            </span>
          </div>

          {/* Colored Confidence Bar */}
          <div
            className="w-full h-2.5 rounded-full bg-light-surface-container-high dark:bg-dark-surface-container-high overflow-hidden"
            role="progressbar"
            aria-valuenow={confidence}
            aria-valuemin={0}
            aria-valuemax={100}
            aria-label={isMg ? 'Mari-pahatokisana' : 'Indicateur de confiance'}
          >
            <div
              className="h-full rounded-full bg-light-success dark:bg-dark-success transition-all duration-state-change"
              style={{ width: `${confidence}%` }}
            />
          </div>

          {editing ? (
            <div className="flex flex-col gap-2">
              <textarea
                value={editDraft}
                onChange={(e) => setEditDraft(e.target.value)}
                rows={2}
                className="w-full rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline dark:border-dark-outline px-3.5 py-2.5 font-body text-body-lg text-light-on-surface dark:text-dark-on-surface"
              />
              <div className="flex justify-end gap-2">
                <button
                  type="button"
                  onClick={() => setEditing(false)}
                  className="min-h-[44px] px-4 rounded-xl bg-light-surface-container dark:bg-dark-surface-container font-label text-label-sm"
                >
                  {isMg ? 'Aoka ihany' : 'Annuler'}
                </button>
                <button
                  type="button"
                  onClick={handleSaveEdit}
                  className="min-h-[44px] px-4 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary font-label text-label-sm"
                >
                  {isMg ? 'Tehirizo' : 'Enregistrer'}
                </button>
              </div>
            </div>
          ) : (
            <p className="font-caption text-caption-md text-light-on-surface dark:text-dark-on-surface">
              {displayOutput}
            </p>
          )}

          {/* Action Buttons: Lire à voix haute, Corriger, Effacer */}
          <div className="grid grid-cols-1 gap-3 pt-1">
            <button
              type="button"
              onClick={handleReadAloud}
              className="min-h-[56px] w-full px-5 py-3 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary font-headline font-semibold inline-flex items-center justify-center gap-3 shadow-sm"
            >
              <span className="material-symbols-outlined text-2xl" aria-hidden="true">
                volume_up
              </span>
              <span className="font-label text-label-lg">
                {isMg ? 'Vakiana mafy (Voix)' : 'Lire à voix haute'}
              </span>
            </button>

            <div className="grid grid-cols-2 gap-3">
              <button
                type="button"
                onClick={handleStartEdit}
                className="min-h-[56px] px-4 py-3 rounded-xl bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container font-label inline-flex items-center justify-center gap-2"
              >
                <span className="material-symbols-outlined text-xl" aria-hidden="true">
                  edit
                </span>
                <span className="font-label text-label-lg">
                  {isMg ? 'Ahitsy' : 'Corriger'}
                </span>
              </button>

              <button
                type="button"
                onClick={handleClear}
                className="min-h-[56px] px-4 py-3 rounded-xl bg-light-surface-container dark:bg-dark-surface-container text-light-on-surface dark:text-dark-on-surface font-label inline-flex items-center justify-center gap-2"
              >
                <span className="material-symbols-outlined text-xl" aria-hidden="true">
                  backspace
                </span>
                <span className="font-label text-label-lg">
                  {isMg ? 'Fafana' : 'Effacer'}
                </span>
              </button>
            </div>
          </div>

          {readingFeedback && (
            <div
              role="status"
              className="rounded-lg bg-light-success-container dark:bg-dark-success-container text-light-on-success-container dark:text-dark-on-success-container px-4 py-2.5 flex items-center gap-2"
            >
              <span className="material-symbols-outlined text-xl" aria-hidden="true">
                graphic_eq
              </span>
              <span className="font-label text-label-sm">
                {isMg
                  ? 'Eo am-pamakiana mafy + hovotra...'
                  : 'Lecture vocale en cours + retour haptique...'}
              </span>
            </div>
          )}
        </section>
      </main>
    </AppShell>
  );
}
