enum MessageRole { user, assistant }

class ChatMessage {
  final String content;
  final MessageRole role;

  ChatMessage({required this.content, required this.role});
}