import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'chat_models.dart';

/// Sohbet geçmişi yalnızca bu cihazda, her kullanıcı için ayrı anahtarda durur.
/// Şifrelenmez; çıkış yapınca silinir. Sunucuda saklanmaz.
class ChatStore {
  const ChatStore(this._preferences);

  final SharedPreferences _preferences;

  /// En yeni bu kadar sohbet saklanır.
  static const maxConversations = 30;

  static const _prefix = 'ai_chats_';

  static String keyFor(String userId) => '$_prefix$userId';

  /// Kullanıcının geçmişini siler; kimlik bilinmiyorsa hepsini siler.
  Future<void> clear(String? userId) async {
    final keys = userId == null
        ? _preferences.getKeys().where((key) => key.startsWith(_prefix))
        : [keyFor(userId)];
    for (final key in keys.toList()) {
      await _preferences.remove(key);
    }
  }

  /// En son konuşulan başta. Bozuk kayıt boş geçmiş sayılır.
  List<Conversation> load(String userId) {
    final raw = _preferences.getString(keyFor(userId));
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          Conversation.fromJson(item as Map<String, dynamic>),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> save(String userId, List<Conversation> conversations) =>
      _preferences.setString(
        keyFor(userId),
        jsonEncode([
          for (final conversation in conversations.take(maxConversations))
            conversation.toJson(),
        ]),
      );
}
