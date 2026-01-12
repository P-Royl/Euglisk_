import 'package:flutter/material.dart';

class RecordButton extends StatefulWidget {
  final VoidCallback onStop;

  const RecordButton({
    super.key,
    required this.onStop,
  });

  @override
  State<RecordButton> createState() => _RecordButtonState();
}

class _RecordButtonState extends State<RecordButton>
    with SingleTickerProviderStateMixin {
  bool isRecording = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => isRecording = !isRecording);
        if (!isRecording) widget.onStop();
      },
      child: ScaleTransition(
        scale: Tween(begin: 1.0, end: 1.2).animate(_controller),
        child: CircleAvatar(
          radius: 36,
          backgroundColor: isRecording ? Colors.red : Colors.blue,
          child: const Icon(Icons.mic, color: Colors.white, size: 32),
        ),
      ),
    );
  }
}
