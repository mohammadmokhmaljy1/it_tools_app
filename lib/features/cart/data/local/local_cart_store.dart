import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:it_tools_app/features/cart/data/local/catalog_variant_seeds.dart';

/// عنصر خفيف يُحفظ محلياً في ذاكرة الجهاز (معرّف المتغير والكمية)
class LocalCartEntry {
  final String variantId;
  final int quantity;

  const LocalCartEntry({required this.variantId, required this.quantity});

  Map<String, dynamic> toJson() => {
    'variantId': variantId,
    'quantity': quantity,
  };

  factory LocalCartEntry.fromJson(Map<String, dynamic> json) {
    return LocalCartEntry(
      variantId: (json['variantId'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

/// مخزن سلة الزائر المحلية عبر SharedPreferences بصيغة JSON
class LocalCartStore {
  static const String _storageKey = 'guest_local_cart_v1';
  static const String _seedsStorageKey = 'guest_local_cart_seeds_v1';
  final SharedPreferences? _prefs;
  String? _memoryFallback;
  String? _seedsMemoryFallback;

  LocalCartStore([this._prefs]);

  /// قراءة العناصر المحفوظة من ذاكرة الجهاز
  List<LocalCartEntry> readItems() {
    final raw = _prefs != null
        ? _prefs.getString(_storageKey)
        : _memoryFallback;
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(LocalCartEntry.fromJson)
          .where((e) => e.variantId.isNotEmpty && e.quantity > 0)
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// حفظ قائمة العناصر في ذاكرة الجهاز بصيغة JSON
  Future<void> writeItems(List<LocalCartEntry> items) async {
    final validItems = items
        .where((e) => e.variantId.isNotEmpty && e.quantity > 0)
        .map((e) => e.toJson())
        .toList();

    if (validItems.isEmpty) {
      if (_prefs != null) {
        await _prefs.remove(_storageKey);
      } else {
        _memoryFallback = null;
      }
    } else {
      final encoded = jsonEncode(validItems);
      if (_prefs != null) {
        await _prefs.setString(_storageKey, encoded);
      } else {
        _memoryFallback = encoded;
      }
    }
  }

  /// قراءة بيانات المتغيرات الحية المحفوظة لإعادة بناء سطور السلة بعد إعادة تشغيل التطبيق
  Map<String, CatalogVariantSeed> readVariantSeeds() {
    final raw = _prefs != null
        ? _prefs.getString(_seedsStorageKey)
        : _seedsMemoryFallback;
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, CatalogVariantSeed>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map<String, dynamic>) {
          final seed = CatalogVariantSeed.fromJson(
            entry.value as Map<String, dynamic>,
          );
          if (seed.variantId.isNotEmpty) {
            result[seed.variantId] = seed;
          }
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  /// حفظ بيانات متغير حي في ذاكرة الجهاز الدائمة
  Future<void> saveVariantSeed(CatalogVariantSeed seed) async {
    if (seed.variantId.isEmpty) return;
    final current = readVariantSeeds();
    current[seed.variantId] = seed;
    final encoded = jsonEncode({
      for (final entry in current.entries) entry.key: entry.value.toJson(),
    });
    if (_prefs != null) {
      await _prefs.setString(_seedsStorageKey, encoded);
    } else {
      _seedsMemoryFallback = encoded;
    }
  }

  /// تفريغ السلة المحلية بالكامل
  Future<void> clear() async {
    if (_prefs != null) {
      await _prefs.remove(_storageKey);
      await _prefs.remove(_seedsStorageKey);
    } else {
      _memoryFallback = null;
      _seedsMemoryFallback = null;
    }
  }
}
