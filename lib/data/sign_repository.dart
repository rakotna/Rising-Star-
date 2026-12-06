import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'dictionary_data.dart';

class SignRepository extends ChangeNotifier {
  SignRepository._();

  static final SignRepository instance = SignRepository._();
  static const _favoritesKey = 'signmada_favorite_sign_ids';

  final List<SignEntry> _signs = kSignDictionary;
  final Set<String> _favorites = {};
  bool _loaded = false;

  List<SignEntry> get all => List.unmodifiable(_signs);

  SignEntry get signOfTheDay =>
      byId('mila-fanampiana');

  SignEntry byId(String id) =>
      _signs.firstWhere((sign) => sign.id == id);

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
    final preferences = await SharedPreferences.getInstance();
    _favorites
      ..clear()
      ..addAll(preferences.getStringList(_favoritesKey) ?? const []);
    _loaded = true;
    notifyListeners();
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
