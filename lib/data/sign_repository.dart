import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'dictionary_data.dart';

class SignRepository extends ChangeNotifier {
  SignRepository._();

  static final SignRepository instance = SignRepository._();
  static const _favoritesKey = 'signmada_favorite_sign_ids';

  final List<SignEntry> _signs = List.of(kSignDictionary);
  final Set<String> _favorites = {};
  bool _loaded = false;

  List<SignEntry> get all => List.unmodifiable(_signs);

  SignEntry get signOfTheDay => byId('mila-fanampiana');

  SignEntry byId(String id) => _signs.firstWhere((sign) => sign.id == id);

  List<SignEntry> search({String query = '', SignCategory? category}) {
    final normalizedQuery = query.trim().toLowerCase();
    return _signs.where((sign) {
      final matchesCategory = category == null || sign.category == category;
      final matchesQuery = normalizedQuery.isEmpty ||
          sign.titleMg.toLowerCase().contains(normalizedQuery) ||
          sign.titleFr.toLowerCase().contains(normalizedQuery) ||
          sign.descMg.toLowerCase().contains(normalizedQuery) ||
          sign.descFr.toLowerCase().contains(normalizedQuery);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  bool isFavorite(String id) => _favorites.contains(id);

  Future<void> load() async {
    if (_loaded) return;
    await _loadAvatarDictionary();
    final preferences = await SharedPreferences.getInstance();
    _favorites
      ..clear()
      ..addAll(preferences.getStringList(_favoritesKey) ?? const []);
    _loaded = true;
    notifyListeners();
  }

  Future<void> _loadAvatarDictionary() async {
    final contents = await rootBundle.loadString(
      'signmada_avatar_kit/signs/index.json',
    );
    final index = jsonDecode(contents);
    if (index is! List) {
      throw const FormatException('The avatar sign index must be a list.');
    }

    final signIndexes = <String, int>{};
    for (var index = 0; index < _signs.length; index++) {
      final sign = _signs[index];
      signIndexes.putIfAbsent(_normalize(sign.titleMg), () => index);
      signIndexes.putIfAbsent(_normalize(sign.titleFr), () => index);
    }

    for (final item in index) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid entry in the avatar sign index.');
      }
      final word = item['word'];
      final file = item['file'];
      final frames = item['frames'];
      if (word is! String || file is! String || frames is! int) {
        throw const FormatException(
            'Invalid sign metadata in the avatar index.');
      }

      final normalizedWord = _normalize(word);
      final existingIndex = signIndexes[normalizedWord];
      if (existingIndex != null) {
        _signs[existingIndex] = _signs[existingIndex].copyWith(
          avatarFile: file,
        );
        continue;
      }

      final seconds = (frames / 30).ceil();
      final displayWord =
          word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}';
      signIndexes[normalizedWord] = _signs.length;
      _signs.add(
        SignEntry(
          id: file.replaceFirst(RegExp(r'\.sgn$'), ''),
          titleMg: displayWord,
          titleFr: displayWord,
          descMg: 'Famantarana voarakitra ao amin’ny rakibolana .sgn.',
          descFr: 'Signe disponible dans le dictionnaire de l’avatar.',
          category: SignCategory.nature,
          duration: '0:${seconds.toString().padLeft(2, '0')}',
          imageKey: ImageAssetKey.dictSignThumb,
          tipsMg: 'Jereo ny fihetsika asehon’ny avatar 3D.',
          tipsFr: 'Observez le mouvement dans l’avatar 3D.',
          gestureStepsMg: ['Alefaso amin’ny avatar 3D ny famantarana.'],
          gestureStepsFr: ['Lancez le signe dans l’avatar 3D.'],
          validated: false,
          avatarFile: file,
        ),
      );
    }
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('_', ' ')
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

  Future<void> toggleFavorite(String id) async {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_favoritesKey, _favorites.toList());
  }
}
