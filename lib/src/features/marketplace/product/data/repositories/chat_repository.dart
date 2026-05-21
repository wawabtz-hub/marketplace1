import 'package:dio/dio.dart';

import '../../../../../core/network/supabase_database_datasource.dart';

class ChatRepository {
  final SupabaseDatabaseDataSource _db =
      SupabaseDatabaseDataSource(dio: Dio());

  Future<List<Map<String, dynamic>>> fetchConversations(String userId) async {
    return _db.fetch(
      'chat_conversations',
      filters: {
        'participant_ids': 'cs.["$userId"]',
      },
      orderBy: 'updated_at.desc',
      limit: 100,
    );
  }

  Future<List<Map<String, dynamic>>> fetchMessages(String chatId) async {
    return _db.fetch(
      'chat_messages',
      filters: {
        'chat_id': 'eq.$chatId',
      },
      orderBy: 'created_at.asc',
      limit: 500,
    );
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String messageType,
    String? text,
    String? imageUrl,
    String? voiceUrl,
    double? priceOffer,
  }) async {
    await _db.insert('chat_messages', {
      'chat_id': chatId,
      'sender_id': senderId,
      'message_type': messageType,
      'text_content': text,
      'image_url': imageUrl,
      'voice_url': voiceUrl,
      'price_offer': priceOffer,
      'created_at': DateTime.now().toIso8601String(),
    });

    await _db.update('chat_conversations', chatId, {
      'updated_at': DateTime.now().toIso8601String(),
      'last_message': text ?? messageType,
    });
  }
}
