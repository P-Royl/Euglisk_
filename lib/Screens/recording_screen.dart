import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Models/score.dart';
import '../Models/sentence.dart';
import '../Services/practice_service.dart';
import 'score_screen.dart';

class RecordingScreen extends StatefulWidget {
  final Sentence sentence;
  const RecordingScreen({super.key, required this.sentence});

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen>
    with SingleTickerProviderStateMixin {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final FlutterSoundPlayer _player = FlutterSoundPlayer();
  final PracticeService _service = PracticeService();

  bool _isRecording = false;
  bool _isScoring = false;
  bool _isPlayingSample = false;

  Score? _score;
  Timer? _karaokeTimer;
  int _highlightedWordIndex = -1;

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _initRecorder();
    _player.openPlayer();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  Future<void> _initRecorder() async {
    await Permission.microphone.request();
    await _recorder.openRecorder();
  }

  @override
  void dispose() {
    _recorder.closeRecorder();
    _player.closePlayer();
    _karaokeTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Color _wordColor(bool correct, int similarity, int index) {
    if (index == _highlightedWordIndex) return const Color(0xFFFF9800);
    if (correct) return const Color(0xFF2ECC71);
    if (similarity >= 60) return const Color(0xFFF39C12);
    return const Color(0xFFE74C3C);
  }

  void _startKaraoke() {
    _highlightedWordIndex = -1;
    _karaokeTimer?.cancel();
    if (_score == null || _score!.words.isEmpty) return;

    int i = 0;
    _karaokeTimer =
        Timer.periodic(const Duration(milliseconds: 450), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _highlightedWordIndex = i++);
      if (i >= _score!.words.length) {
        timer.cancel();
        if (mounted) setState(() => _highlightedWordIndex = -1);
      }
    });
  }

  Future<void> _toggleRecording() async {
    if (_isScoring) return;

    if (_isRecording) {
      final path = await _recorder.stopRecorder();
      if (!mounted) return;
      setState(() => _isRecording = false);
      if (path == null) return;

      setState(() => _isScoring = true);
      try {
        final score =
            await _service.practiceSentence(widget.sentence, path);
        if (!mounted) return;
        setState(() => _score = score);
        _startKaraoke();
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _score = Score(
            score: 0,
            spokenText: '',
            words: widget.sentence.text
                .split(' ')
                .map((w) =>
                    WordResult(word: w, correct: false, similarity: 0))
                .toList(),
          );
        });
        _startKaraoke();
      } finally {
        if (mounted) setState(() => _isScoring = false);
      }
    } else {
      setState(() => _score = null);
      await _recorder.startRecorder(
        toFile: 'record.wav',
        codec: Codec.pcm16WAV,
        sampleRate: 16000,
        numChannels: 1,
      );
      if (mounted) setState(() => _isRecording = true);
    }
  }

  Future<void> _playSample() async {
    if (_isPlayingSample) {
      await _player.stopPlayer();
      if (mounted) setState(() => _isPlayingSample = false);
      return;
    }
    if (widget.sentence.audioUrl == null) return;

    setState(() => _isPlayingSample = true);
    await _player.startPlayer(
      fromURI: widget.sentence.audioUrl!,
      whenFinished: () {
        if (mounted) setState(() => _isPlayingSample = false);
      },
    );
  }

  Future<void> _saveToHistory() async {
    if (_score == null) return;
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('practice_history') ?? [];
    history.add(jsonEncode(_score!.toJson()));
    await prefs.setStringList('practice_history', history);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to history ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'SPEAKING PRACTICE',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1.3,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1D2671), Color(0xFFC33764)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),

              /// ===== SENTENCE CARD (FULL NGANG) =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            widget.sentence.text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (widget.sentence.audioUrl != null) ...[
                            const SizedBox(height: 12),
                            IconButton(
                              iconSize: 42,
                              icon: Icon(
                                _isPlayingSample
                                    ? Icons.stop_circle
                                    : Icons.play_circle_fill,
                                color: Colors.blueAccent,
                              ),
                              onPressed: _playSample,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              /// ===== MIC =====
              Align(
                alignment: Alignment.center,
                child: ScaleTransition(
                  scale: _isRecording
                      ? Tween(begin: 1.0, end: 1.15)
                          .animate(_pulseController)
                      : const AlwaysStoppedAnimation(1),
                  child: GestureDetector(
                    onTap: _toggleRecording,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: _isRecording ? Colors.red : Colors.blue,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 30,
                            color: (_isRecording
                                    ? Colors.red
                                    : Colors.blue)
                                .withValues(alpha: 0.4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.mic,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// ===== SCORE AREA =====
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: _isScoring
                      ? const Center(
                          child:
                              CircularProgressIndicator(color: Colors.white),
                        )
                      : _score == null
                          ? const SizedBox()
                          : Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFAFAF8),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(28),
                                ),
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    Text(
                                      'Score: ${_score!.score}',
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blueAccent,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      children: _score!.words
                                          .asMap()
                                          .entries
                                          .map(
                                            (e) => Padding(
                                              padding:
                                                  const EdgeInsets.all(4),
                                              child: Text(
                                                e.value.word,
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w600,
                                                  color: _wordColor(
                                                    e.value.correct,
                                                    e.value.similarity,
                                                    e.key,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _score!.spokenText.isNotEmpty
                                          ? 'You said: "${_score!.spokenText}"'
                                          : 'No speech recognized',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        ElevatedButton.icon(
                                          icon:
                                              const Icon(Icons.bar_chart),
                                          label: const Text('Detail'),
                                          onPressed: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => ScoreScreen(
                                                score: _score!,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        ElevatedButton.icon(
                                          icon: const Icon(Icons.save),
                                          label: const Text('Save'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                          ),
                                          onPressed: _saveToHistory,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
