import { useEffect, useState } from 'react';
import { AppShell } from '../components/AppShell';
import { SafeImage } from '../components/SafeImage';
import { useApp } from '../context/AppContext';
import { SIGN_DICTIONARY } from '../data/dictionary';
import type { SignCategory } from '../types';

const CATEGORIES: { id: SignCategory | 'all'; icon?: string; iconColor?: string; mg: string; fr: string }[] = [
  { id: 'salutations', icon: 'waving_hand', mg: 'Fiarahabana', fr: 'Salutations' },
  {
    id: 'urgence',
    icon: 'warning',
    iconColor: 'text-light-error dark:text-dark-error',
    mg: 'Vonjy',
    fr: 'Urgence',
  },
  { id: 'travail', mg: 'Asa', fr: 'Travail' },
  { id: 'sante', mg: 'Fahasalamana', fr: 'Santé' },
  { id: 'chiffres', mg: 'Isa', fr: 'Chiffres' },
  { id: 'all', mg: 'Rehetra', fr: 'Tous' },
];

export function DictionnaireScreen() {
  const { lang, toggleLang, favorites, toggleFavorite, triggerHaptic } = useApp();
  const isMg = lang === 'mg';

  const [query, setQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState<SignCategory | 'all'>('salutations');
  const [featuredId, setFeaturedId] = useState<string>('salama');
  const [speed, setSpeed] = useState<'0.5x' | '1x'>('0.5x');
  const [looping, setLooping] = useState(true);
  const [activeStepIdx, setActiveStepIdx] = useState(0);

  const featuredSign =
    SIGN_DICTIONARY.find((s) => s.id === featuredId) ?? SIGN_DICTIONARY[0];

  const isFav = favorites.includes(featuredSign.id);

  useEffect(() => {
    if (!looping) return;
    const intervalMs = speed === '0.5x' ? 1800 : 950;
    const id = window.setInterval(() => {
      setActiveStepIdx((prev) => (prev === 0 ? 1 : 0));
    }, intervalMs);
    return () => window.clearInterval(id);
  }, [looping, speed, featuredId]);

  const filteredSigns = SIGN_DICTIONARY.filter((item) => {
    const matchesCat =
      selectedCategory === 'all' || query.trim().length > 0
        ? true
        : item.category === selectedCategory;
    const q = query.trim().toLowerCase();
    const matchesQuery =
      !q ||
      item.titleMg.toLowerCase().includes(q) ||
      item.titleFr.toLowerCase().includes(q) ||
      item.descMg.toLowerCase().includes(q) ||
      item.descFr.toLowerCase().includes(q);
    return matchesCat && matchesQuery;
  });

  const gestureSteps = isMg
    ? featuredSign.gestureStepsMg
    : featuredSign.gestureStepsFr;

  return (
    <AppShell showBottomNav>
      {/* Header */}
      <header className="px-page-margin pt-4 pb-3 flex items-center justify-between gap-2">
        <div className="flex flex-col">
          <span className="font-label text-label-sm text-light-secondary dark:text-dark-secondary">
            Malagasy &amp; Français
          </span>
          <h1 className="font-headline text-headline-md">
            {isMg ? "Rakibolan'ny tanana" : 'Dictionnaire de signes'}
          </h1>
        </div>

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

      <main className="px-page-margin flex flex-col gap-4">
        {/* Search Bar */}
        <div className="relative flex items-center">
          <span
            aria-hidden="true"
            className="absolute left-4 text-light-on-surface-variant dark:text-dark-on-surface-variant material-symbols-outlined text-2xl"
          >
            search
          </span>
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder={
              isMg
                ? 'Hitady teny (ex. Salama, Vonjy)...'
                : 'Rechercher un signe (ex. Salama, Aide)...'
            }
            className="w-full min-h-[56px] pl-12 pr-4 py-3 rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low border border-light-outline dark:border-dark-outline text-light-on-surface dark:text-dark-on-surface font-body text-body-lg"
          />
        </div>

        {/* Category Chips */}
        <div className="flex items-center gap-2 overflow-x-auto pb-1">
          {CATEGORIES.map((cat) => {
            const active = selectedCategory === cat.id;
            return (
              <button
                key={cat.id}
                type="button"
                aria-pressed={active}
                onClick={() => {
                  triggerHaptic(20);
                  setSelectedCategory(cat.id);
                }}
                className={`min-h-[48px] px-4 rounded-full shrink-0 inline-flex items-center gap-1.5 whitespace-nowrap transition-colors duration-state-change ${
                  active
                    ? 'bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container'
                    : 'bg-light-surface-container-lowest dark:bg-dark-surface-container-low border border-light-outline-variant dark:border-dark-outline-variant text-light-on-surface dark:text-dark-on-surface'
                }`}
              >
                {cat.icon && (
                  <span
                    className={`material-symbols-outlined text-lg ${cat.iconColor ?? ''}`}
                    aria-hidden="true"
                  >
                    {cat.icon}
                  </span>
                )}
                <span className="font-label text-label-lg">
                  {isMg ? cat.mg : cat.fr}
                </span>
              </button>
            );
          })}
        </div>

        {/* Featured Sign Detail Card (Loop, 0.5x/1x, Favorite) */}
        <article className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-4 shadow-md flex flex-col gap-3">
          <div className="relative rounded-lg overflow-hidden">
            <SafeImage
              imageKey={featuredSign.imageKey}
              alt={isMg ? featuredSign.titleMg : featuredSign.titleFr}
              className={`w-full h-44 object-cover transition-transform duration-500 ${
                looping && activeStepIdx === 1 ? 'scale-[1.03]' : 'scale-100'
              }`}
            />

            <button
              type="button"
              onClick={() => {
                triggerHaptic(20);
                setLooping((prev) => !prev);
              }}
              className="absolute top-2 left-2 px-3 py-1 rounded-full bg-light-primary text-light-on-primary inline-flex items-center gap-1 shadow-sm"
            >
              <span className="material-symbols-outlined text-base" aria-hidden="true">
                {looping ? 'repeat' : 'pause'}
              </span>
              <span className="font-label text-label-sm">
                {looping
                  ? isMg
                    ? 'Miverina foana'
                    : 'Boucle'
                  : isMg
                  ? 'Najanona'
                  : 'Pause'}
              </span>
            </button>

            <div className="absolute bottom-2 left-2 right-2 rounded-lg bg-black/75 text-white px-3 py-2 flex items-center justify-between gap-2">
              <span className="font-label text-label-sm">
                {activeStepIdx + 1}/2 · {gestureSteps[activeStepIdx]}
              </span>
              <span className="font-label text-label-sm tabular-nums opacity-85">
                {speed}
              </span>
            </div>
          </div>

          <div className="flex items-center justify-between gap-2">
            <div className="flex flex-col">
              <h2 className="font-title text-title-lg">
                {isMg ? featuredSign.titleMg : featuredSign.titleFr}
              </h2>
              <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
                {isMg ? featuredSign.descMg : featuredSign.descFr}
              </span>
            </div>

            <button
              type="button"
              onClick={() => toggleFavorite(featuredSign.id)}
              aria-label={isMg ? 'Tiako' : 'Favori'}
              aria-pressed={isFav}
              className="min-w-[48px] min-h-[48px] rounded-full bg-light-surface-container dark:bg-dark-surface-container text-light-primary dark:text-dark-primary flex items-center justify-center shrink-0"
            >
              <span
                className="material-symbols-outlined text-2xl"
                style={{ fontVariationSettings: isFav ? "'FILL' 1" : "'FILL' 0" }}
                aria-hidden="true"
              >
                favorite
              </span>
            </button>
          </div>

          <p className="font-body text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant bg-light-surface-container-low dark:bg-dark-surface-container rounded-lg p-3">
            {isMg ? featuredSign.tipsMg : featuredSign.tipsFr}
          </p>

          <div className="grid grid-cols-2 gap-3">
            <button
              type="button"
              onClick={() => {
                triggerHaptic(20);
                setSpeed('0.5x');
              }}
              className={`min-h-[48px] rounded-lg font-label text-label-lg transition-colors duration-state-change ${
                speed === '0.5x'
                  ? 'bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container'
                  : 'bg-light-surface-container dark:bg-dark-surface-container text-light-on-surface dark:text-dark-on-surface'
              }`}
            >
              <span>0,5x (Miadana)</span>
            </button>

            <button
              type="button"
              onClick={() => {
                triggerHaptic(20);
                setSpeed('1x');
              }}
              className={`min-h-[48px] rounded-lg font-label text-label-lg transition-colors duration-state-change ${
                speed === '1x'
                  ? 'bg-light-secondary-container dark:bg-dark-secondary-container text-light-on-secondary-container dark:text-dark-on-secondary-container'
                  : 'bg-light-surface-container dark:bg-dark-surface-container text-light-on-surface dark:text-dark-on-surface'
              }`}
            >
              <span>1x (Ara-dalàna)</span>
            </button>
          </div>
        </article>

        {/* Sign List Cards */}
        <section className="grid grid-cols-1 gap-3">
          {filteredSigns.length === 0 ? (
            <div className="rounded-xl bg-light-surface-container-lowest dark:bg-dark-surface-container-low p-6 text-center text-light-on-surface-variant dark:text-dark-on-surface-variant">
              <p className="font-body text-body-md">
                {isMg ? 'Tsy hita izany teny izany.' : 'Aucun signe trouvé pour cette recherche.'}
              </p>
            </div>
          ) : (
            filteredSigns.map((sign) => {
              const isSelected = sign.id === featuredSign.id;
              const isUrgency = sign.category === 'urgence';
              const catLabel =
                CATEGORIES.find((c) => c.id === sign.category)?.[isMg ? 'mg' : 'fr'] ??
                sign.category;
              return (
                <button
                  key={sign.id}
                  type="button"
                  onClick={() => {
                    triggerHaptic(25);
                    setFeaturedId(sign.id);
                    setActiveStepIdx(0);
                    setLooping(true);
                  }}
                  className={`rounded-xl p-3 shadow-sm flex items-center justify-between gap-3 text-left transition-colors duration-state-change ${
                    isSelected
                      ? 'bg-light-primary-container/60 dark:bg-dark-primary-container/60 border border-light-primary dark:border-dark-primary'
                      : 'bg-light-surface-container-lowest dark:bg-dark-surface-container-low'
                  }`}
                >
                  <div className="flex items-center gap-3">
                    <SafeImage
                      imageKey={sign.imageKey}
                      alt={isMg ? sign.titleMg : sign.titleFr}
                      className="w-16 h-16 rounded-lg object-cover shrink-0"
                    />
                    <div className="flex flex-col">
                      <h3 className="font-body text-body-md font-semibold">
                        {isMg ? sign.titleMg : sign.titleFr}
                      </h3>
                      <span
                        className={`font-label text-label-sm tabular-nums ${
                          isUrgency
                            ? 'text-light-error dark:text-dark-error'
                            : 'text-light-on-surface-variant dark:text-dark-on-surface-variant'
                        }`}
                      >
                        {catLabel} • {sign.duration}
                      </span>
                    </div>
                  </div>
                  <span
                    className="material-symbols-outlined text-2xl text-light-primary dark:text-dark-primary shrink-0"
                    aria-hidden="true"
                  >
                    {isSelected ? 'pause_circle' : 'play_circle'}
                  </span>
                </button>
              );
            })
          )}
        </section>
      </main>
    </AppShell>
  );
}
