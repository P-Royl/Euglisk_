import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../Models/sentence.dart';
import '../Models/score.dart';

class PracticeService {
  final String dataApiBase = 'http://192.168.88.153:5093/api';
  final String aiApiBase   = 'http://192.168.88.153:8000';

  // =========================
  // LẤY SENTENCE
  // =========================
  Future<List<Sentence>> fetchSentences(int topicId) async {
    final url = Uri.parse('$dataApiBase/Sentence?topicId=$topicId');
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Sentence.fromJson(e)).toList();
    }

    throw Exception('Failed to load sentences');
  }

  // =========================
  // GỬI AUDIO CHẤM ĐIỂM
  // =========================
  Future<Score> practiceSentence(
    Sentence sentence,
    String audioPath,
  ) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$aiApiBase/practice/score'),
    );

    request.fields['sentence'] = sentence.text;

    request.files.add(
      await http.MultipartFile.fromPath(
        'audio',
        audioPath,
        filename: 'record_${DateTime.now().millisecondsSinceEpoch}.wav',
        contentType: MediaType('audio', 'wav'),
      ),
    );

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode != 200) {
      throw Exception('AI error: $body');
    }

    return Score.fromJson(jsonDecode(body));
  }
}
