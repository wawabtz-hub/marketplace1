import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/utils/currency_formatter.dart';
import 'package:weafrica_marketplace/src/features/marketplace/auth/presentation/providers/auth_provider.dart';
import 'package:weafrica_marketplace/src/features/marketplace/product/domain/entities/chat_entities.dart';
import 'package:weafrica_marketplace/src/features/marketplace/product/presentation/providers/chat_provider.dart';
import 'package:weafrica_marketplace/src/shared_widgets/trust_score_badge.dart';

/// Chat screen with voice notes as primary input
class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  const ChatScreen({super.key, required this.chatId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _textCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) {
        final notifier = ref.read(chatNotifierProvider(user.uid).notifier);
        notifier.loadConversations();
        notifier.setActiveChat(widget.chatId);
      }
    });
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();

    final chatState = ref.watch(chatNotifierProvider(user.uid));
    final notifier = ref.read(chatNotifierProvider(user.uid).notifier);
    final theme = Theme.of(context);
    final messages = chatState.currentMessages;

    return Scaffold(
      appBar: _buildAppBar(theme, chatState),
      body: Column(
        children: [
          // Product info banner
          if (chatState.currentChat != null) _buildProductBanner(theme, chatState.currentChat!),
          // Messages
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 48, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text('No messages yet',
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey)),
                        const SizedBox(height: 4),
                        Text('Send a voice note — it\'s faster!',
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (context, i) => _buildMessageBubble(theme, messages[i], user.uid),
                  ),
          ),
          // Voice recording indicator
          if (chatState.isRecording) _buildRecordingBar(theme, chatState.recordingSeconds, notifier),
          // Input bar
          _buildInputBar(theme, chatState, notifier),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme, ChatState state) {
    final chat = state.currentChat;
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      ),
      title: chat != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(chat.sellerName, style: theme.textTheme.titleSmall),
                Row(
                  children: [
                    Text(chat.productName,
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                    const SizedBox(width: 8),
                    if (chat.isActive) ...[
                      Container(width: 6, height: 6,
                          decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      Text('Online', style: TextStyle(fontSize: 11, color: Colors.green)),
                    ],
                  ],
                ),
              ],
            )
          : const Text('Chat'),
      actions: [
        IconButton(icon: const Icon(Icons.phone), onPressed: () {}),
        IconButton(icon: const Icon(Icons.videocam), onPressed: () {}),
        IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
      ],
    );
  }

  Widget _buildProductBanner(ThemeData theme, chat) {
    return GestureDetector(
      onTap: () => context.push('/product/${chat.productId}'),
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            if (chat.productImage != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(chat.productImage!, width: 48, height: 48, fit: BoxFit.cover),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(chat.productName,
                      style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                  Text('Tap to view listing',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ThemeData theme, message, String currentUserId) {
    final isMe = message.senderId == currentUserId;
    final alignment = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final color = isMe ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16).copyWith(
                bottomRight: isMe ? const Radius.circular(4) : null,
                bottomLeft: !isMe ? const Radius.circular(4) : null,
              ),
            ),
            child: _buildMessageContent(theme, message),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isMe ? 0 : 4),
            child: Text(
              _formatTime(message.createdAt),
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageContent(ThemeData theme, ChatMessage message) {
    switch (message.messageType) {
      case MessageType.voice:
        return _voiceBubble(theme, message);
      case MessageType.priceOffer:
        return _priceOfferBubble(theme, message);
      case MessageType.location:
        return _locationBubble(theme, message);
      case MessageType.image:
        return _imageBubble(theme, message);
      case MessageType.text:
      case MessageType.system:
        return Text(message.textContent ?? '',
            style: theme.textTheme.bodyMedium);
    }
  }

  Widget _voiceBubble(ThemeData theme, message) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.play_arrow, color: theme.colorScheme.primary, size: 24),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🎤 Voice note ${message.voiceDurationLabel}',
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
            if (message.voiceTranscription != null) ...[
              const SizedBox(height: 4),
              Text(message.voiceTranscription!,
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant, fontStyle: FontStyle.italic)),
            ],
          ],
        ),
      ],
    );
  }

  Widget _priceOfferBubble(ThemeData theme, message) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('💰 Price Offer',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('MWK ${(message.priceOffer ?? 0).toStringAsFixed(0)}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        if (message.textContent != null && message.textContent!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(message.textContent!, style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: 6),
        SizedBox(
          height: 32,
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            child: const Text('Accept'),
          ),
        ),
      ],
    );
  }

  Widget _locationBubble(ThemeData theme, message) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on, color: Colors.red, size: 18),
            const SizedBox(width: 4),
            Text('📍 ${message.textContent ?? 'Location shared'}',
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 80,
          width: 180,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map, size: 32, color: Colors.grey),
                SizedBox(height: 4),
                Text('Tap to view map', style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _imageBubble(ThemeData theme, message) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: message.imageUrl != null && message.imageUrl!.isNotEmpty
              ? Image.network(message.imageUrl!, width: 200, height: 200, fit: BoxFit.cover)
              : Container(width: 200, height: 200, color: Colors.grey.shade200,
                  child: const Icon(Icons.image, size: 48, color: Colors.grey)),
        ),
        if (message.textContent != null && message.textContent!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(message.textContent!, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }

  /// Recording indicator bar
  Widget _buildRecordingBar(ThemeData theme, int seconds, ChatNotifier notifier) {
    final min = seconds ~/ 60;
    final sec = seconds % 60;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.red.withOpacity(0.1),
      child: Row(
        children: [
          Container(
            width: 12, height: 12,
            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Text('Recording... ${min}:${sec.toString().padLeft(2, '0')}',
              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
          const Spacer(),
          TextButton(
            onPressed: () => notifier.cancelRecording(),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => notifier.stopRecording(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Send', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Input bar with voice note as primary
  Widget _buildInputBar(ThemeData theme, ChatState state, ChatNotifier notifier) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              // Attach
              IconButton(
                icon: const Icon(Icons.attach_file, size: 22),
                onPressed: () {},
              ),
              // Text input
              Expanded(
                child: TextField(
                  controller: _textCtrl,
                  decoration: InputDecoration(
                    hintText: 'Type or use voice...',
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    isDense: true,
                  ),
                  onSubmitted: (text) {
                    notifier.sendTextMessage(text);
                    _textCtrl.clear();
                  },
                ),
              ),
              const SizedBox(width: 4),
              // Voice record button (PRIMARY)
              GestureDetector(
                onLongPressStart: (_) => notifier.startRecording(),
                onLongPressEnd: (_) => notifier.stopRecording(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withOpacity(0.8),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mic, color: Colors.white, size: 24),
                ),
              ),
              const SizedBox(width: 4),
              // Send text
              IconButton(
                icon: Icon(Icons.send, color: theme.colorScheme.primary, size: 22),
                onPressed: () {
                  if (_textCtrl.text.trim().isNotEmpty) {
                    notifier.sendTextMessage(_textCtrl.text);
                    _textCtrl.clear();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.day == now.day) {
      return '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

/// Chat list screen — shows all conversations
class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(chatNotifierProvider(user.uid).notifier).loadConversations();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();

    final chatState = ref.watch(chatNotifierProvider(user.uid));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(leading: BackButton(), 
        title: const Text('Messages'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: chatState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : chatState.conversations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('No messages yet',
                          style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text('Your chats with sellers and buyers will appear here',
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: chatState.conversations.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final chat = chatState.conversations[i];
                    const currency = 'MWK';
                    final unreadCount = chat.buyerUnread + chat.sellerUnread;

                    return ListTile(
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Text(chat.sellerName.isNotEmpty
                                ? chat.sellerName[0].toUpperCase()
                                : 'S'),
                          ),
                          if (chat.isActive)
                            Positioned(
                              right: 0, bottom: 0,
                              child: Container(
                                width: 12, height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                              ),
                            ),
                        ],
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(chat.sellerName,
                                style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
                          ),
                          Text(_formatTime(chat.lastMessageAt),
                              style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(chat.productName,
                              style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          const SizedBox(height: 2),
                          Text(chat.lastMessage,
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: unreadCount > 0 ? Colors.black87 : Colors.grey,
                                  fontWeight: unreadCount > 0 ? FontWeight.w600 : FontWeight.w400)),
                        ],
                      ),
                      trailing: unreadCount > 0
                          ? Container(
                              width: 24, height: 24,
                              decoration: const BoxDecoration(
                                  color: Colors.green, shape: BoxShape.circle),
                              child: Center(
                                child: Text('$unreadCount',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            )
                          : null,
                      onTap: () => context.push('/chat/${chat.id}'),
                    );
                  },
                ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.day == now.day) return '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    if (dt.day == now.day - 1) return 'Yesterday';
    return '${dt.day}/${dt.month}';
  }
}