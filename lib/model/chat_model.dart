class ChatModel {
  final String senderName;
  final String lastMessage;
  final int unreadCount;

  ChatModel({
    required this.senderName,
    required this.lastMessage,
    this.unreadCount = 0,
  });
}