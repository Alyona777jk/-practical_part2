import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const String _key = 'search_history';
  static const int maxItems = 10;

  final SharedPreferences _prefs;

  SearchHistoryService(this._prefs);

  static Future<SearchHistoryService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SearchHistoryService(prefs);
  }

  List<String> getAll() {
    return List<String>.unmodifiable(_prefs.getStringList(_key) ?? []);
  }

  Future<void> add(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final list = List<String>.from(_prefs.getStringList(_key) ?? []);
    // Видаляємо дублікат (без урахування регістру) і піднімаємо вгору
    list.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
    list.insert(0, trimmed);

    if (list.length > maxItems) {
      list.removeRange(maxItems, list.length);
    }

    await _prefs.setStringList(_key, list);
  }

  Future<void> remove(String query) async {
    final list = List<String>.from(_prefs.getStringList(_key) ?? []);
    list.remove(query);
    await _prefs.setStringList(_key, list);
  }

  Future<void> clear() async {
    await _prefs.remove(_key);
  }
}
