import 'package:flutter/material.dart';


class AnimatedScore extends StatelessWidget {
final int score;
const AnimatedScore({super.key, required this.score});


@override
Widget build(BuildContext context) {
return TweenAnimationBuilder<double>(
tween: Tween(begin: 0, end: score / 100),
duration: const Duration(seconds: 1),
builder: (context, value, _) {
return Stack(
alignment: Alignment.center,
children: [
SizedBox(
width: 160,
height: 160,
child: CircularProgressIndicator(
value: value,
strokeWidth: 10,
),
),
Text('${(value * 100).toInt()}',
style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold))
],
);
},
);
}
} 