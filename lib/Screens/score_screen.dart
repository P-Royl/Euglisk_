import 'package:flutter/material.dart';
import '../Models/score.dart';
import '../Widgets/animated_score.dart';

class ScoreScreen extends StatelessWidget {
  final Score score;
  const ScoreScreen({super.key, required this.score});

  // Chọn màu cho từ
  Color _wordColor(bool correct, int similarity) {
    if (correct) return Colors.green; // đúng
    if (similarity >= 60) return Colors.orange; // gần đúng
    return Colors.red; // sai
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4B0082), Color(0xFF8A2BE2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /// 🎯 Animated Score
                  AnimatedScore(score: score.score),
                  const SizedBox(height: 32),

                  /// 🧠 Highlight từ
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: score.words.map((w) {
                      return Text(
                        w.word,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight:
                              w.correct ? FontWeight.normal : FontWeight.bold,
                          color: _wordColor(w.correct, w.similarity),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  /// 🗣 Spoken Text
                  Text(
                    score.spokenText.isNotEmpty
                        ? 'You said: "${score.spokenText}"'
                        : 'No audio recognized',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 32),

                  /// 🚦 Level / Feedback
                  Text(
                    score.score >= 90
                        ? '🔥 Excellent'
                        : score.score >= 70
                            ? '👍 Good'
                            : score.score >= 50
                                ? '⚠️ Needs Practice'
                                : '❌ Nói cái gì vậy trời😅',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: score.score >= 70 ? Colors.green : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
