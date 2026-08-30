class ChatMessage {
  final int id;
  final int visitId;
  final String senderType; // 'user' or 'account'
  final int senderId;
  final String message;
  final bool isRead;
  final bool isFlagged;
  final DateTime createdAt;
  final String senderName;
  final String? senderPhoto;

  ChatMessage({
    required this.id,
    required this.visitId,
    required this.senderType,
    required this.senderId,
    required this.message,
    required this.isRead,
    required this.isFlagged,
    required this.createdAt,
    required this.senderName,
    this.senderPhoto,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? 0,
      visitId: json['visit_id'] ?? 0,
      senderType: json['sender_type'] ?? '',
      senderId: json['sender_id'] ?? 0,
      message: json['message'] ?? '',
      isRead: json['is_read'] == 1 || json['is_read'] == true,
      isFlagged: json['is_flagged'] == 1 || json['is_flagged'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      senderName: json['sender_name'] ?? 'Utilisateur',
      senderPhoto: json['sender_photo'],
    );
  }

  bool isMe(int currentId, String currentType) {
    return senderId == currentId && senderType == currentType;
  }
}
