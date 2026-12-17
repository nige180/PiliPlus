import 'dart:convert' show jsonDecode, jsonEncode;

import 'package:PiliPlus/utils/storage.dart';

/// 本地草稿存储：发布面板、投票等场景共享，统一带版本前缀并自动清理过期数据。
class DraftService {
  DraftService._();

  static const _prefix = 'atlas_draft_v1_';

  static String key(String raw) => '$_prefix$raw';

  static Map<String, dynamic>? load(String raw) {
    try {
      final value = GStorage.localCache.get(key(raw));
      if (value is String && value.isNotEmpty) {
        final decoded = jsonDecode(value);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<void> save(String raw, Map<String, dynamic> data) async {
    try {
      data['_savedAt'] = DateTime.now().millisecondsSinceEpoch;
      await GStorage.localCache.put(key(raw), jsonEncode(data));
    } catch (_) {}
  }

  static Future<void> clear(String raw) async {
    try {
      await GStorage.localCache.delete(key(raw));
    } catch (_) {}
  }
}
