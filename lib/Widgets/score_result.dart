import 'package:flutter/material.dart';
import '../Models/score.dart';

class ScoreResult extends StatelessWidget {
  final Score score;
  const ScoreResult({super.key, required this.score});

  Color _wordColor(bool correct, int similarity) {
    if (correct) return Colors.green;
    if (similarity >= 60) return Colors.orange;
    return Colors.red;
  }

  String get level {
    if (score.score >= 90) return '🔥 Excellent';
    if (score.score >= 70) return '👍 Good';
    if (score.score >= 50) return '⚠️ Needs Practice';
    return '❌ Try Again';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        /// SCORE
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: score.score >= 70 ? Colors.green : Colors.orange,
              width: 8,
            ),
          ),
          child: Text(
            '${score.score}',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 20),

        /// WORD HIGHLIGHT
        Wrap(
          alignment: WrapAlignment.center,
          children: score.words.map((w) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                w.word,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _wordColor(w.correct, w.similarity),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        /// SPOKEN
        Text(
          'You said: "${score.spokenText}"',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),

        const SizedBox(height: 20),

        /// LEVEL
        Text(
          level,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: score.score >= 70 ? Colors.green : Colors.orange,
          ),
        ),
      ],
    );
  }
}
