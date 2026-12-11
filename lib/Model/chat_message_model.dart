class ChatMessageModel {
  final int id;
  final String apiInput;
  final String userFeedback;
  final int customerId;
  final int horoscopeId;
  final int? chatId;
  final String userQuestion;
  final String apiResponse;
  final DateTime? queryDate;

  ChatMessageModel({
    required this.id,
    required this.apiInput,
    required this.userFeedback,
    required this.customerId,
    required this.horoscopeId,
    this.chatId,
    required this.userQuestion,
    required this.apiResponse,
    this.queryDate,
  });

  /// `/chat-history` returns a slim payload: user_question, api_response, query_date.
  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    final rawDate = json['query_date'];
    if (rawDate is String && rawDate.trim().isNotEmpty) {
      parsedDate = DateTime.tryParse(rawDate);
    }

    return ChatMessageModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      apiInput: (json['api_input'] ?? json['user_question'] ?? '').toString(),
      userFeedback: (json['user_feedback'] ?? '').toString(),
      customerId: (json['customer_id'] as num?)?.toInt() ?? 0,
      horoscopeId: (json['horoscope_id'] as num?)?.toInt() ?? 0,
      chatId: (json['chat_id'] as num?)?.toInt(),
      userQuestion: (json['user_question'] ?? '').toString(),
      apiResponse: (json['api_response'] ?? '').toString(),
      queryDate: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'api_input': apiInput,
      'user_feedback': userFeedback,
      'customer_id': customerId,
      'horoscope_id': horoscopeId,
      'chat_id': chatId,
      'user_question': userQuestion,
      'api_response': apiResponse,
      'query_date': queryDate?.toIso8601String(),
    };
  }
}
