import { useState } from 'react';
import { AppShell } from '../components/AppShell';
import { useApp } from '../context/AppContext';
import type { ChatMessage } from '../types';

const INITIAL_MESSAGES: ChatMessage[] = [
  {
    id: 'm1',
    sender: 'other',
    mode: 'voice',
    textMg: 'Salama Hery, afaka jerena miaraka ve ny antontan-taratasy ?',
    textFr: 'Bonjour Hery, on peut regarder le dossier ensemble ?',
    time: '09:35',
  },
  {
    id: 'm2',
    sender: 'me',
    mode: 'sign',
    textMg: 'Eny, vonona aho izao. Andao atao.',
    textFr: 'Oui, je suis prêt maintenant. Allons-y.',
    time: '09:36',
  },
  {
    id: 'm3',
    sender: 'me',
    mode: 'text',
    textMg: "Ao amin'ny efitrano B isika no mihaona.",
    textFr: 'On se retrouve en salle B.',
    time: '09:37',
  },
];

const QUICK_PHRASES = [
  {
    icon: 'replay',
    colorClass: 'text-light-primary dark:text-dark-primary',
    mg: 'Azonao averina ve ?',
    fr: 'Pouvez-vous répéter ?',
  },
  {
    icon: 'support_agent',
    colorClass: 'text-light-secondary dark:text-dark-secondary',
    mg: 'Mila fanampiana aho',
    fr: "J'ai besoin d'aide",
  },
  {
    icon: 'thumb_up',
    colorClass: 'text-light-success dark:text-dark-success',
    mg: 'Mazava tsara, misaotra',
    fr: "C'est très clair, merci",
  },
];

export function ConversationScreen() {
  const { lang, toggleLang, navigate, triggerHaptic, triggerFlash } = useApp();
  const isMg = lang === 'mg';

  const [messages, setMessages] = useState<ChatMessage[]>(INITIAL_MESSAGES);
  const [input, setInput] = useState('');

  const appendMessage = (mgText: string, frText: string, isCustom = false) => {
    triggerHaptic(30);
    const now = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    const newMsg: ChatMessage = {
      id: `msg-${Date.now()}`,
      sender: 'me',
      mode: 'text',
      textMg: mgText,
      textFr: frText,
      customText: isCustom ? mgText : undefined,
      time: now,
    };
    setMessages((prev) => [...prev, newMsg]);

    // Realistic interlocutor voice-to-text acknowledgment
    window.setTimeout(() => {
      triggerHaptic(20);
      triggerFlash();
      const replyTime = new Date().toLocaleTimeString([], {
        hour: '2-digit',
        minute: '2-digit',
      });
      setMessages((prev) => [
        ...prev,
        {
          id: `reply-${Date.now()}`,
          sender: 'other',
          mode: 'voice',
          textMg: 'Voaray tsara Hery, mandeha any amin’ny efitrano B aho izao.',
          textFr: "Bien reçu Hery, je te rejoins en salle B tout de suite.",
          time: replyTime,
        },
      ]);
    }, 900);
  };

  const handleSendInput = () => {
    const trimmed = input.trim();
    if (!trimmed) return;
    appendMessage(trimmed, trimmed, true);
    setInput('');
  };

  return (
    <AppShell showBottomNav>
      {/* Top Header */}
      <header className="px-page-margin pt-3 pb-3 flex items-center justify-between gap-2 bg-light-surface-container-lowest dark:bg-dark-surface-container-low border-b border-light-outline-variant dark:border-dark-outline-variant">
        <div className="flex flex-col">
          <span className="font-label text-label-sm text-light-secondary dark:text-dark-secondary">
            {isMg ? 'Resaka mifangaro' : 'Conversation mixte'}
          </span>
          <h1 className="font-title text-title-lg">
            {isMg ? 'Rindra (Mpiara-miasa)' : 'Rindra (Collègue)'}
          </h1>
        </div>

        <div className="flex items-center gap-2 shrink-0">
          <button
            type="button"
            onClick={toggleLang}
            className="min-h-[48px] px-3 rounded-full bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container inline-flex items-center gap-1"
          >
            <span className="material-symbols-outlined text-lg" aria-hidden="true">
              translate
            </span>
            <span className="font-label text-label-sm">{lang.toUpperCase()}</span>
          </button>

          <button
            type="button"
            onClick={() => navigate('urgence')}
            className="min-h-[48px] px-3 rounded-xl bg-light-error dark:bg-dark-error text-light-on-error dark:text-dark-on-error inline-flex items-center gap-1"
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

      {/* Thread Messages */}
      <main className="flex-1 px-page-margin py-4 flex flex-col gap-4">
        {messages.map((msg) => {
          const isMe = msg.sender === 'me';
          const cardClasses =
            msg.mode === 'voice'
              ? 'self-start bg-light-surface-container-lowest dark:bg-dark-surface-container-low text-light-on-surface dark:text-dark-on-surface'
              : msg.mode === 'sign'
              ? 'self-end bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary'
              : 'self-end bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container';

          const metaIcon =
            msg.mode === 'voice'
              ? 'record_voice_over'
              : msg.mode === 'sign'
              ? 'sign_language'
              : 'keyboard';

          const metaLabel =
            msg.mode === 'voice'
              ? isMg
                ? `Feo nadika ho soratra • ${msg.time}`
                : `Voix transcrite • ${msg.time}`
              : msg.mode === 'sign'
              ? isMg
                ? `Fihetsika nadika • ${msg.time}`
                : `Signe traduit • ${msg.time}`
              : isMg
              ? `Soratra nampidirina • ${msg.time}`
              : `Texte saisi • ${msg.time}`;

          return (
            <article
              key={msg.id}
              className={`max-w-[85%] rounded-xl p-4 shadow-sm flex flex-col gap-2 ${
                isMe ? 'self-end' : 'self-start'
              } ${cardClasses}`}
            >
              <div
                className={`flex items-center gap-2 ${
                  msg.mode === 'voice'
                    ? 'text-light-secondary dark:text-dark-secondary'
                    : msg.mode === 'sign'
                    ? 'opacity-90'
                    : ''
                }`}
              >
                <span className="material-symbols-outlined text-lg" aria-hidden="true">
                  {metaIcon}
                </span>
                <span className="font-label text-label-sm">{metaLabel}</span>
              </div>
              <p className="font-body text-body-lg">
                {msg.customText ?? (isMg ? msg.textMg : msg.textFr)}
              </p>
            </article>
          );
        })}
      </main>

      {/* Quick Phrases + Input Bar */}
      <section className="px-page-margin py-3 bg-light-surface-container-low dark:bg-dark-surface-container flex flex-col gap-3">
        <div className="flex items-center gap-2 overflow-x-auto pb-1">
          {QUICK_PHRASES.map((phrase) => (
            <button
              key={phrase.fr}
              type="button"
              onClick={() => appendMessage(phrase.mg, phrase.fr)}
              className="min-h-[48px] px-4 py-2 rounded-full bg-light-surface-container-lowest dark:bg-dark-surface-container-high text-light-on-surface dark:text-dark-on-surface border border-light-outline-variant dark:border-dark-outline-variant shrink-0 inline-flex items-center gap-2 whitespace-nowrap"
            >
              <span
                className={`material-symbols-outlined text-lg ${phrase.colorClass}`}
                aria-hidden="true"
              >
                {phrase.icon}
              </span>
              <span className="font-label text-label-lg">
                {isMg ? phrase.mg : phrase.fr}
              </span>
            </button>
          ))}
        </div>

        <form
          onSubmit={(e) => {
            e.preventDefault();
            handleSendInput();
          }}
          className="flex items-center gap-2"
        >
          <button
            type="button"
            onClick={() => navigate('signes-texte')}
            aria-label={isMg ? 'Fihetsika ho soratra' : 'Signes vers texte'}
            className="min-w-[56px] min-h-[56px] rounded-xl bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container flex items-center justify-center shrink-0"
          >
            <span className="material-symbols-outlined text-2xl" aria-hidden="true">
              sign_language
            </span>
          </button>

          <input
            type="text"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            placeholder={isMg ? 'Hanoratra hafatra...' : 'Écrire un message...'}
            className="flex-1 min-h-[56px] px-4 rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-high border border-light-outline dark:border-dark-outline text-light-on-surface dark:text-dark-on-surface font-body text-body-lg"
          />

          <button
            type="submit"
            aria-label={isMg ? 'Alefa' : 'Envoyer'}
            className="min-w-[56px] min-h-[56px] px-4 rounded-xl bg-light-primary dark:bg-dark-primary text-light-on-primary dark:text-dark-on-primary flex items-center justify-center shrink-0"
          >
            <span className="material-symbols-outlined text-2xl" aria-hidden="true">
              send
            </span>
          </button>
        </form>
      </section>
    </AppShell>
  );
}
