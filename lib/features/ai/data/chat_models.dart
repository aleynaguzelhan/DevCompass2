/// Sohbetteki tek mesaj.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.fromUser,
    this.studyPlan = false,
    this.continuation = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    text: json['text'] as String,
    fromUser: json['fromUser'] == true,
    studyPlan: json['studyPlan'] == true,
    continuation: json['continuation'] == true,
  );

  final String text;
  final bool fromUser;

  /// Kullanıcı mesajı çalışma planı isteğiyse tekrar denemede aynı uç kullanılır.
  final bool studyPlan;

  /// "Devamını iste": önceki yanıtın sonu bağlama eklenir.
  final bool continuation;

  Map<String, Object> toJson() => {
    'text': text,
    'fromUser': fromUser,
    if (studyPlan) 'studyPlan': true,
    if (continuation) 'continuation': true,
  };
}

/// Cihazda saklanan bir sohbet.
class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
    id: json['id'] as String,
    title: json['title'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    messages: [
      for (final message in json['messages'] as List)
        ChatMessage.fromJson(message as Map<String, dynamic>),
    ],
  );

  final String id;
  final String title;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  Conversation add(ChatMessage message, DateTime now) => Conversation(
    id: id,
    title: title,
    updatedAt: now,
    messages: [...messages, message],
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'updatedAt': updatedAt.toIso8601String(),
    'messages': [for (final message in messages) message.toJson()],
  };
}
