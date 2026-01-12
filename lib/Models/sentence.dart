class Sentence {
  final int id;
  final String text;
  final String? audioUrl; //  nullable
  List<String>? wrongWords;
  String? spokenText;
  int? score;

  Sentence({
    required this.id,
    required this.text,
    this.audioUrl,
  });

  factory Sentence.fromJson(Map<String, dynamic> json) {
    return Sentence(
      id: json['id'],
      text: json['text'] ?? '',
      audioUrl: json['audioUrl'],
    );
  }
}
