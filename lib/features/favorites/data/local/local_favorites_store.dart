import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalFavoritesStore {
  static const String _storageKey = 'guest_favorite_product_ids_v1';
  final SharedPreferences? _prefs;
  final Set<String> _memoryFallback = <String>{};

  LocalFavoritesStore([this._prefs]);

  Set<String> readIds() {
    final prefs = _prefs;
    if (prefs == null) return Set<String>.from(_memoryFallback);

    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => e.toString()).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> writeIds(Set<String> ids) async {
    final prefs = _prefs;
    if (prefs == null) {
      _memoryFallback
        ..clear()
        ..addAll(ids);
      return;
    }
    final saved = await prefs.setString(_storageKey, jsonEncode(ids.toList()));
    if (!saved) {
      throw StateError('FAVORITES_PERSIST_FAILED');
    }
  }
}
