import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_message.dart';
import '../data/mock_chats.dart';

class ChatNotifier extends FamilyNotifier<List<ChatMessage>, String> {
  static const _uuid = Uuid();
  static final _random = Random();

  @override
  List<ChatMessage> build(String conversationId) {
    return List.from(mockChats[conversationId] ?? []);
  }

  void sendMessage(String text) {
    final msg = ChatMessage(
      id: _uuid.v4(),
      senderId: 'user-001',
      text: text,
      timestamp: DateTime.now(),
      isRead: false,
    );
    state = [...state, msg];
    _scheduleAutoReply();
  }

  void _scheduleAutoReply() {
    final delay = Duration(milliseconds: 1500 + _random.nextInt(1500));
    Future.delayed(delay, () {
      final reply = ChatMessage(
        id: _uuid.v4(),
        senderId: arg,
        text: mockAutoReplies[_random.nextInt(mockAutoReplies.length)],
        timestamp: DateTime.now(),
        isRead: false,
      );
      state = [...state, reply];
    });
  }

  void markAllRead() {
    state = state.map((m) => m.copyWith(isRead: true)).toList();
  }
}

final chatProvider =
    NotifierProviderFamily<ChatNotifier, List<ChatMessage>, String>(
  ChatNotifier.new,
);
