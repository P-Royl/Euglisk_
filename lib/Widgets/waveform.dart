import 'dart:math';
import 'package:flutter/material.dart';


class Waveform extends StatelessWidget {
const Waveform({super.key});


@override
Widget build(BuildContext context) {
return Row(
mainAxisAlignment: MainAxisAlignment.spaceEvenly,
children: List.generate(20, (index) {
final height = Random().nextInt(60) + 20.0;
return Container(
width: 4,
height: height,
			decoration: BoxDecoration(
				color: const Color.fromRGBO(33, 150, 243, 0.6),
				borderRadius: BorderRadius.circular(8),
			),
);
}),
);
}
}