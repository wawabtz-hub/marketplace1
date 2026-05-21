import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weafrica_marketplace/src/features/marketplace/product/domain/entities/chat_entities.dart';

/// Chat state
class ChatState {
  final List<ChatConversation> conversations;
  final Map<String, List<ChatMessage>> messages;
  final String? activeChatId;
  final bool isLoading;
  final bool isSending;
  final bool isRecording;
  final int recordingSeconds;
  final String? error;

  const ChatState({
    this.conversations = const [],
    this.messages = const {},
    this.activeChatId,
    this.isLoading = false,
    this.isSending = false,
    this.isRecording = false,
    this.recordingSeconds = 0,
    this.error,
  });

  ChatState copyWith({
    List<ChatConversation>? conversations,
    Map<String, List<ChatMessage>>? messages,
    String? activeChatId,
    bool? isLoading,
    bool? isSending,
    bool? isRecording,
    int? recordingSeconds,
    String? error,
    bool clearError = false,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      messages: messages ?? this.messages,
      activeChatId: activeChatId ?? this.activeChatId,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      isRecording: isRecording ?? this.isRecording,
      recordingSeconds: recordingSeconds ?? this.recordingSeconds,
      error: clearError ? null : (error ?? this.error),
    );
  }

  List<ChatMessage> get currentMessages =>
      activeChatId != null ? messages[activeChatId] ?? [] : [];

  ChatConversation? get currentChat =>
      activeChatId != null
          ? conversations.where((c) => c.id == activeChatId).firstOrNull
          : null;

  int get totalUnread {
    int count = 0;
    for (final c in conversations) {
      count += c.buyerUnread + c.sellerUnread;
    }
    return count;
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final String currentUserId;
  Timer? _recordingTimer;

  ChatNotifier({required this.currentUserId}) : super(const ChatState());

  void loadConversations() {
    state = state.copyWith(isLoading: true);
    final now = DateTime.now();

    final conversations = [
      ChatConversation(
        id: 'chat_1',
        productId: 'urgent_1',
        productName: 'iPhone 12',
        productImage: 'https://picsum.photos/200/200?random=1',
        buyerId: 'buyer_1',
        buyerName: 'You',
        sellerId: 'seller_1',
        sellerName: 'James B.',
        lastMessage: '🎤 Voice note 0:24',
        lastMessageAt: now.subtract(const Duration(minutes: 2)),
        buyerUnread: 0,
        sellerUnread: 1,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      ChatConversation(
        id: 'chat_2',
        productId: 'avail_1',
        productName: 'Samsung Galaxy A54',
        productImage: 'https://picsum.photos/200/200?random=3',
        buyerId: 'buyer_1',
        buyerName: 'You',
        sellerId: 'seller_3',
        sellerName: 'Peter M.',
        lastMessage: 'I can do MWK 240k if you pick up today',
        lastMessageAt: now.subtract(const Duration(hours: 1)),
        buyerUnread: 2,
        sellerUnread: 0,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      ChatConversation(
        id: 'chat_3',
        productId: 'nearby_1',
        productName: 'Smartphone 1',
        buyerId: 'buyer_1',
        buyerName: 'You',
        sellerId: 'seller_5',
        sellerName: 'Grace T.',
        lastMessage: '🎤 Voice note 0:12',
        lastMessageAt: now.subtract(const Duration(days: 2)),
        buyerUnread: 0,
        sellerUnread: 0,
        isActive: false,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];

    // Messages for chat_1 (voice-note-heavy)
    final chat1Messages = [
      ChatMessage(
        id: 'msg_1_1',
        chatId: 'chat_1',
        senderId: 'buyer_1',
        senderName: 'You',
        messageType: MessageType.text,
        textContent: 'Hi, is the iPhone 12 still available?',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      ChatMessage(
        id: 'msg_1_2',
        chatId: 'chat_1',
        senderId: 'seller_1',
        senderName: 'James B.',
        messageType: MessageType.voice,
        voiceUrl: '',
        voiceDurationSeconds: 15,
        voiceTranscription: 'Yes it is! I can meet you at Gateway Mall today.',
        createdAt: now.subtract(const Duration(hours: 2, minutes: 58)),
      ),
      ChatMessage(
        id: 'msg_1_3',
        chatId: 'chat_1',
        senderId: 'buyer_1',
        senderName: 'You',
        messageType: MessageType.priceOffer,
        priceOffer: 280000,
        textContent: 'Can you do MWK 280,000?',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      ChatMessage(
        id: 'msg_1_4',
        chatId: 'chat_1',
        senderId: 'seller_1',
        senderName: 'James B.',
        messageType: MessageType.voice,
        voiceUrl: '',
        voiceDurationSeconds: 24,
        voiceTranscription: 'I can do MWK 290k final price. Pick up today at Gateway Mall. I\'ll be there at 4pm.',
        createdAt: now.subtract(const Duration(minutes: 2)),
      ),
    ];

    // Messages for chat_2
    final chat2Messages = [
      ChatMessage(
        id: 'msg_2_1',
        chatId: 'chat_2',
        senderId: 'buyer_1',
        senderName: 'You',
        messageType: MessageType.text,
        textContent: 'Is the Samsung still available?',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      ChatMessage(
        id: 'msg_2_2',
        chatId: 'chat_2',
        senderId: 'seller_3',
        senderName: 'Peter M.',
        messageType: MessageType.text,
        textContent: 'Yes! Like new condition. I can meet at Lilongwe Police Station.',
        createdAt: now.subtract(const Duration(hours: 23)),
      ),
      ChatMessage(
        id: 'msg_2_3',
        chatId: 'chat_2',
        senderId: 'seller_3',
        senderName: 'Peter M.',
        messageType: MessageType.text,
        textContent: 'I can do MWK 240k if you pick up today',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      ChatMessage(
        id: 'msg_2_4',
        chatId: 'chat_2',
        senderId: 'seller_3',
        senderName: 'Peter M.',
        messageType: MessageType.voice,
        voiceUrl: '',
        voiceDurationSeconds: 8,
        voiceTranscription: 'Let me know if you\'re interested!',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    ];

    state = state.copyWith(
      conversations: conversations,
      messages: {
        'chat_1': chat1Messages,
        'chat_2': chat2Messages,
      },
      isLoading: false,
    );
  }

  void setActiveChat(String chatId) {
    state = state.copyWith(activeChatId: chatId);
    // Mark messages as read
    final chatMessages = state.messages[chatId];
    if (chatMessages != null) {
      final updated = chatMessages.map((m) {
        if (m.senderId != currentUserId && !m.isRead) {
          return ChatMessage(
            id: m.id,
            chatId: m.chatId,
            senderId: m.senderId,
            senderName: m.senderName,
            messageType: m.messageType,
            textContent: m.textContent,
            voiceUrl: m.voiceUrl,
            voiceDurationSeconds: m.voiceDurationSeconds,
            voiceTranscription: m.voiceTranscription,
            imageUrl: m.imageUrl,
            priceOffer: m.priceOffer,
            locationData: m.locationData,
            isRead: true,
            createdAt: m.createdAt,
          );
        }
        return m;
      }).toList();
      state = state.copyWith(
        messages: {...state.messages, chatId: updated},
      );
    }
  }

  Future<void> sendTextMessage(String text) async {
    if (state.activeChatId == null || text.trim().isEmpty) return;
    state = state.copyWith(isSending: true);

    final message = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: state.activeChatId!,
      senderId: currentUserId,
      senderName: 'You',
      messageType: MessageType.text,
      textContent: text.trim(),
      createdAt: DateTime.now(),
    );

      final updated = <ChatMessage>[...(state.messages[state.activeChatId] ?? []), message];
    state = state.copyWith(
      messages: {...state.messages, state.activeChatId!: updated},
      isSending: false,
    );
  }

  Future<void> sendVoiceNote({required int durationSeconds, required String transcription}) async {
    if (state.activeChatId == null) return;
    state = state.copyWith(isSending: true);

    final message = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: state.activeChatId!,
      senderId: currentUserId,
      senderName: 'You',
      messageType: MessageType.voice,
      voiceUrl: '',
      voiceDurationSeconds: durationSeconds,
      voiceTranscription: transcription,
      createdAt: DateTime.now(),
    );

      final updated = <ChatMessage>[...(state.messages[state.activeChatId] ?? []), message];
    state = state.copyWith(
      messages: {...state.messages, state.activeChatId!: updated},
      isSending: false,
    );
  }

  Future<void> sendPriceOffer(double amount) async {
    if (state.activeChatId == null) return;
    state = state.copyWith(isSending: true);

    final message = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: state.activeChatId!,
      senderId: currentUserId,
      senderName: 'You',
      messageType: MessageType.priceOffer,
      priceOffer: amount,
      textContent: 'Offer: MWK ${amount.toStringAsFixed(0)}',
      createdAt: DateTime.now(),
    );

      final updated = <ChatMessage>[...(state.messages[state.activeChatId] ?? []), message];
    state = state.copyWith(
      messages: {...state.messages, state.activeChatId!: updated},
      isSending: false,
    );
  }

  void startRecording() {
    state = state.copyWith(isRecording: true, recordingSeconds: 0);
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.isRecording) {
        final newSeconds = state.recordingSeconds + 1;
        if (newSeconds >= 120) {
          stopRecording();
        } else {
          state = state.copyWith(recordingSeconds: newSeconds);
        }
      }
    });
  }

  Future<void> stopRecording() async {
    _recordingTimer?.cancel();
    final duration = state.recordingSeconds;
    state = state.copyWith(isRecording: false, recordingSeconds: 0);
    if (duration > 0) {
      await sendVoiceNote(
        durationSeconds: duration,
        transcription: 'Voice note ($duration seconds)',
      );
    }
  }

  void cancelRecording() {
    _recordingTimer?.cancel();
    state = state.copyWith(isRecording: false, recordingSeconds: 0);
  }

  void sendLocation(double lat, double lng, String label) async {
    if (state.activeChatId == null) return;
    final message = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      chatId: state.activeChatId!,
      senderId: currentUserId,
      senderName: 'You',
      messageType: MessageType.location,
      textContent: label,
      locationData: {'latitude': lat, 'longitude': lng, 'label': label},
      createdAt: DateTime.now(),
    );

      final updated = <ChatMessage>[...(state.messages[state.activeChatId] ?? []), message];
    state = state.copyWith(
      messages: {...state.messages, state.activeChatId!: updated},
    );
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    super.dispose();
  }
}

final chatNotifierProvider =
    StateNotifierProvider.autoDispose.family<ChatNotifier, ChatState, String>(
  (ref, userId) => ChatNotifier(currentUserId: userId),
);