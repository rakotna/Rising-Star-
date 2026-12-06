enum AppLang { mg, fr }

enum AppScreen {
  onboarding,
  accueil,
  signesTexte,
  voixSignes,
  voixTexte,
  conversation,
  appel,
  dictionnaire,
  urgence,
  reunion,
  entretien,
  contribuer,
  parametres,
}

enum SignCategory { salutations, urgence, travail, sante, chiffres, nature }

enum ImageAssetKey {
  onboardingHands,
  signCameraPerson,
  videoCallColleague,
  dictSignThumb,
  meetingSpeaker,
}

class SignEntry {
  final String id;
  final String titleMg;
  final String titleFr;
  final String descMg;
  final String descFr;
  final SignCategory category;
  final String duration;
  final ImageAssetKey imageKey;
  final String tipsMg;
  final String tipsFr;
  final List<String> gestureStepsMg;
  final List<String> gestureStepsFr;
  final String levelMg;
  final String levelFr;
  final bool validated;
  final String language;
  final String? avatarFile;

  const SignEntry({
    required this.id,
    required this.titleMg,
    required this.titleFr,
    required this.descMg,
    required this.descFr,
    required this.category,
    required this.duration,
    required this.imageKey,
    required this.tipsMg,
    required this.tipsFr,
    required this.gestureStepsMg,
    required this.gestureStepsFr,
    this.levelMg = 'Ambaratonga voalohany',
    this.levelFr = 'Niveau débutant',
    this.validated = true,
    this.language = 'Malagasy',
    this.avatarFile,
  });

  SignEntry copyWith({String? avatarFile}) {
    return SignEntry(
      id: id,
      titleMg: titleMg,
      titleFr: titleFr,
      descMg: descMg,
      descFr: descFr,
      category: category,
      duration: duration,
      imageKey: imageKey,
      tipsMg: tipsMg,
      tipsFr: tipsFr,
      gestureStepsMg: gestureStepsMg,
      gestureStepsFr: gestureStepsFr,
      levelMg: levelMg,
      levelFr: levelFr,
      validated: validated,
      language: language,
      avatarFile: avatarFile ?? this.avatarFile,
    );
  }

  String get displayTitle =>
      titleFr == titleMg ? titleMg : '$titleFr / $titleMg';
}

enum ChatMessageMode { voice, sign, text }

class ChatMessage {
  final String id;
  final bool isMe;
  final ChatMessageMode mode;
  final String textMg;
  final String textFr;
  final String? customText;
  final String time;

  const ChatMessage({
    required this.id,
    required this.isMe,
    required this.mode,
    required this.textMg,
    required this.textFr,
    this.customText,
    required this.time,
  });
}

class TranscriptEntry {
  final String id;
  final String speaker;
  final String roleMg;
  final String roleFr;
  final String time;
  final String textMg;
  final String textFr;

  const TranscriptEntry({
    required this.id,
    required this.speaker,
    required this.roleMg,
    required this.roleFr,
    required this.time,
    required this.textMg,
    required this.textFr,
  });
}
