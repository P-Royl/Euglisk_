class WordResult {
  final String word;
  final bool correct;
  final int similarity;
  

  WordResult({
    required this.word,
    required this.correct,
    required this.similarity,
  });

  factory WordResult.fromJson(Map<String, dynamic> json) => WordResult(
        word: json['word'] ?? '',
        correct: json['correct'] ?? false,
        similarity: json['similarity'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'word': word,
        'correct': correct,
        'similarity': similarity,
      };
}

class Score {
  final int score;
  final String spokenText;
  final List<WordResult> words;
  

  Score({
    required this.score,
    required this.spokenText,
    required this.words,
    

  });

  factory Score.fromJson(Map<String, dynamic> json) => Score(
        score: json['score'] ?? 0,
        spokenText: json['spoken_text'] ?? '',
        words: (json['words'] as List<dynamic>? ?? [])
            .map((w) => WordResult.fromJson(w))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'score': score,
        'spoken_text': spokenText,
        'words': words.map((w) => w.toJson()).toList(),
      };
}
