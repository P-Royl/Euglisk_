class PracticeHistory {
  final int id;
  final int userId;
  final int sentenceId;
  final double score;
  final DateTime practicedAt;

  PracticeHistory({
    required this.id,
    required this.userId,
    required this.sentenceId,
    required this.score,
    required this.practicedAt,
  });

  factory PracticeHistory.fromJson(Map<String, dynamic> json) {
    return PracticeHistory(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      sentenceId: json['sentenceId'] ?? 0,
      score: (json['score'] ?? 0).toDouble(),
      practicedAt: DateTime.parse(json['practicedAt']),
    );
  }
}
