class PracticeResult {
  final double score;
  final String expected;
  final String spoken;
  final List<String> wrongWords;

  PracticeResult({
    required this.score,
    required this.expected,
    required this.spoken,
    required this.wrongWords,
  });

  factory PracticeResult.fromJson(Map<String, dynamic> json) {
    return PracticeResult(
      score: (json['score'] as num).toDouble(),
      expected: json['expected'],
      spoken: json['spoken'],
      wrongWords: List<String>.from(json['wrong_words']),
    );
  }
}
