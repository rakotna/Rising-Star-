import '../models/models.dart';
import 'sign_repository.dart';

abstract interface class VoiceToSignBackend {
  Future<List<SignEntry>> translate(String transcript, AppLang language);
}

class VoiceToSignFailure implements Exception {
  final String message;

  const VoiceToSignFailure(this.message);
}

class DictionaryVoiceToSignBackend implements VoiceToSignBackend {
  final SignRepository repository;

  const DictionaryVoiceToSignBackend(this.repository);

  @override
  Future<List<SignEntry>> translate(String transcript, AppLang language) async {
    await repository.load();
    final normalizedTranscript = _normalize(transcript);
    if (normalizedTranscript.isEmpty) return const [];
    final searchableTranscript = ' $normalizedTranscript ';

    return repository.all.where((sign) {
      final phrases = [sign.titleFr, sign.titleMg].map(_normalize);
      return phrases.any(
        (phrase) =>
            phrase.isNotEmpty && searchableTranscript.contains(' $phrase '),
      );
    }).toList();
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('’', "'")
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ô', 'o')
        .replaceAll('ù', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
