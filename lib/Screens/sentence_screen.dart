import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

import '../Models/sentence.dart';
import '../Models/topic.dart';
import '../Services/practice_service.dart';
import 'recording_screen.dart';

class SentenceScreen extends StatefulWidget {
  final Topic topic;
  const SentenceScreen({super.key, required this.topic});

  @override
  State<SentenceScreen> createState() => _SentenceScreenState();
}

class _SentenceScreenState extends State<SentenceScreen> {
  final PracticeService _practiceService = PracticeService();
  final AudioPlayer _player = AudioPlayer();

  late Future<List<Sentence>> _sentencesFuture;

  @override
  void initState() {
    super.initState();
    _sentencesFuture = _practiceService.fetchSentences(widget.topic.id);
    _player.setReleaseMode(ReleaseMode.stop);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playSample(String url) async {
    try {
      await _player.stop();
      await _player.play(UrlSource(url));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không phát được audio')),
      );
    }
  }

  TextSpan _buildHighlightedText(String expected, List<String> wrongWords) {
    final words = expected.split(' ');
    return TextSpan(
      children: words.map((w) {
        final isWrong = wrongWords.contains(w);
        return TextSpan(
          text: '$w ',
          style: TextStyle(
            color: isWrong ? Colors.redAccent : Colors.white,
            fontWeight: isWrong ? FontWeight.bold : FontWeight.w500,
          ),
        );
      }).toList(),
    );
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
          child: Column(
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text(widget.topic.name, style: const TextStyle(color: Colors.white)),
                centerTitle: true,
                iconTheme: const IconThemeData(color: Colors.white),
              ),
              Expanded(
                child: FutureBuilder<List<Sentence>>(
                  future: _sentencesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      );
                    }

                    final sentences = snapshot.data ?? [];
                    if (sentences.isEmpty) {
                      return const Center(
                        child: Text(
                          'No sentences found',
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: sentences.length,
                      itemBuilder: (context, index) {
                        final s = sentences[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFFF1DC),
                                Color(0xFFFFE6C9),
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color.fromARGB(77, 0, 0, 0),
                                blurRadius: 8,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecordingScreen(sentence: s),
                                ),
                              );

                              if (result != null && mounted) {
                                setState(() {
                                  s.wrongWords = result.wrongWords;
                                });

                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    title: const Text('🎯 Your Score'),
                                    content: Text('Score: ${result.score}'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  /// 🔤 SENTENCE
                                  s.wrongWords == null || s.wrongWords!.isEmpty
                                      ? Text(
                                          s.text,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        )
                                      : RichText(
                                          text: _buildHighlightedText(
                                            s.text,
                                            s.wrongWords!,
                                          ),
                                        ),

                                  const SizedBox(height: 14),

                                  /// ACTION ROW
                                  Row(
                                    children: [
                                      /// 🔊 AUDIO
                                      IconButton(
                                        icon: const Icon(
                                          Icons.volume_up_rounded,
                                          color: Colors.deepOrange,
                                        ),
                                        onPressed: s.audioUrl == null
                                            ? null
                                            : () => _playSample(s.audioUrl!),
                                      ),

                                      const Spacer(),

                                      /// 🎤 PRACTICE BUTTON
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10, horizontal: 18),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20),
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFFFF5F6D),
                                              Color(0xFFFFC371),
                                            ],
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(Icons.mic, color: Colors.white, size: 18),
                                            SizedBox(width: 6),
                                            Text(
                                              'Practice',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
