import 'package:flutter/material.dart';


class SentenceCard extends StatelessWidget {
final String text;
final VoidCallback onTap;


const SentenceCard({super.key, required this.text, required this.onTap});


@override
Widget build(BuildContext context) {
return InkWell(
onTap: onTap,
borderRadius: BorderRadius.circular(16),
child: Container(
margin: const EdgeInsets.only(bottom: 12),
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(16),
boxShadow: [
BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 10),
],
),
child: Row(
children: [
const Icon(Icons.chat_bubble_outline),
const SizedBox(width: 12),
Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
],
),
),
);
}
}