import 'dart:typed_data';

enum MessageType { text, image, video, voice, deleted }

class ChatMessage {
  ChatMessage({
    required this.isMe,
    required this.time,
    required this.type,
    this.text,
    this.mediaBytes,
    this.fileName,
    this.replyText,
    this.voiceDuration,
  });

  final bool isMe;
  final String time;
  MessageType type;
  String? text;
  final Uint8List? mediaBytes;
  final String? fileName;
  final String? replyText;
  final String? voiceDuration;
}

class ChatData {
  static final Map<String, List<ChatMessage>> chats = {};

  static List<ChatMessage> getMessages(String chatId) {
    if (!chats.containsKey(chatId)) {
      chats[chatId] = [
        ChatMessage(
          isMe: false,
          time: '9:40 ص',
          type: MessageType.text,
          text: 'السلام عليكم',
        ),
        ChatMessage(
          isMe: true,
          time: '9:41 ص',
          type: MessageType.text,
          text: 'وعليكم السلام، كيف حالك؟',
        ),
        ChatMessage(
          isMe: false,
          time: '9:42 ص',
          type: MessageType.text,
          text: 'وين وصلت في المشروع؟',
        ),
      ];
    }

    return chats[chatId]!;
  }

  static String messagePreview(ChatMessage message) {
    if (message.type == MessageType.deleted) return 'تم حذف هذه الرسالة';
    if (message.type == MessageType.image) return '📷 صورة';
    if (message.type == MessageType.video) return '🎥 فيديو';
    if (message.type == MessageType.voice) return '🎤 رسالة صوتية';
    return message.text ?? '';
  }

  static String getLastMessage(String chatId) {
    final messages = getMessages(chatId);
    if (messages.isEmpty) return '';
    return messagePreview(messages.last);
  }

  static String getLastTime(String chatId) {
    final messages = getMessages(chatId);
    if (messages.isEmpty) return '';
    return messages.last.time;
  }
}