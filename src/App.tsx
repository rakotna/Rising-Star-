import { AppProvider, useApp } from './context/AppContext';
import { AccueilScreen } from './screens/AccueilScreen';
import { AppelScreen } from './screens/AppelScreen';
import { ContribuerScreen } from './screens/ContribuerScreen';
import { ConversationScreen } from './screens/ConversationScreen';
import { DictionnaireScreen } from './screens/DictionnaireScreen';
import { EntretienScreen } from './screens/EntretienScreen';
import { OnboardingScreen } from './screens/OnboardingScreen';
import { ParametresScreen } from './screens/ParametresScreen';
import { ReunionScreen } from './screens/ReunionScreen';
import { SignesTexteScreen } from './screens/SignesTexteScreen';
import { UrgenceScreen } from './screens/UrgenceScreen';
import { VoixTexteScreen } from './screens/VoixTexteScreen';

function ScreenRouter() {
  const { screen } = useApp();

  switch (screen) {
    case 'onboarding':
      return <OnboardingScreen />;
    case 'accueil':
      return <AccueilScreen />;
    case 'signes-texte':
      return <SignesTexteScreen />;
    case 'voix-texte':
      return <VoixTexteScreen />;
    case 'conversation':
      return <ConversationScreen />;
    case 'appel':
      return <AppelScreen />;
    case 'dictionnaire':
      return <DictionnaireScreen />;
    case 'urgence':
      return <UrgenceScreen />;
    case 'reunion':
      return <ReunionScreen />;
    case 'entretien':
      return <EntretienScreen />;
    case 'contribuer':
      return <ContribuerScreen />;
    case 'parametres':
      return <ParametresScreen />;
    default:
      return <AccueilScreen />;
  }
}

export default function App() {
  return (
    <AppProvider>
      <ScreenRouter />
    </AppProvider>
  );
}
