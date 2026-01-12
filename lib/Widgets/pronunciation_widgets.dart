import 'package:flutter/material.dart';



/// 🔴 Highlight sai
class PronunciationResult extends StatelessWidget {
  final String expected;
  final String spoken;
  final List<String> wrongWords;

  const PronunciationResult({
    super.key,
    required this.expected,
    required this.spoken,
    required this.wrongWords,
  });

  @override
  Widget build(BuildContext context) {
    final words = expected.split(' ');

    return Wrap(
      alignment: WrapAlignment.center,
      children: words.map((w) {
        final isWrong = wrongWords.contains(w.toLowerCase());
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Text(
            w,
            style: TextStyle(
              fontSize: 16,
              color: isWrong ? Colors.red : Colors.black,
              fontWeight: isWrong ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        );
      }).toList(),
    );
  }
}
