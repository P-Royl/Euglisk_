import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../Models/topic.dart';

class ApiService {
  // ================= CONFIG =================
  static const String baseUrl = 'http://192.168.88.153:5093/api';

  // ================= SINGLETON =================
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;
  int? _userId;

  // ================= INIT =================
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token ??= prefs.getString('token');
    _userId ??= prefs.getInt('userId');
  }

  bool get hasToken => _token != null && _token!.isNotEmpty;

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // ================= AUTH =================
  Future<Map<String, dynamic>> login(
      String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/Account/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = jsonDecode(res.body);
      _token = data['token'];
      _userId = data['user']?['id'];

      final prefs = await SharedPreferences.getInstance();
      if (_token != null) await prefs.setString('token', _token!);
      if (_userId != null) await prefs.setInt('userId', _userId!);

      return {'success': true};
    }

    return {'success': false, 'message': res.body};
  }

  Future<void> logout() async {
    _token = null;
    _userId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ================= TOPIC =================
  /// GET /api/Topic
  Future<List<Topic>> getTopics() async {
    await init();

    final res = await http.get(
      Uri.parse('$baseUrl/Topic'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Topic.fromJson(e)).toList();
    }

    throw Exception('Failed to load topics');
  }

  // ================= SENTENCE =================
  /// GET /api/Sentence?topicId=1
  Future<List<dynamic>> getSentencesByTopic(int topicId) async {
    await init();

    final res = await http.get(
      Uri.parse('$baseUrl/Sentence?topicId=$topicId'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    throw Exception('Failed to load sentences');
  }

  // ================= PRACTICE HISTORY =================
  /// GET /api/PracticeHistory/me
  Future<List<DateTime>> getPracticeDays() async {
    await init();

    final res = await http.get(
      Uri.parse('$baseUrl/PracticeHistory/me'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data
          .map<DateTime>((e) => DateTime.parse(e['practicedAt']))
          .toList();
    }

    throw Exception('Failed to load practice history');
  }

  // ================= RECORD & SCORE =================
  Future<int> submitRecording(String audioPath, int sentenceId) async {
    await init();

    if (_token == null || _userId == null) {
      throw Exception('User not logged in');
    }

    // -------- Upload audio --------
    final uploadReq = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/FileUpload/audio'),
    );

    uploadReq.headers['Authorization'] = 'Bearer $_token';
    uploadReq.files.add(
      await http.MultipartFile.fromPath('file', audioPath),
    );

    final uploadStream = await uploadReq.send();
    final uploadRes =
        await http.Response.fromStream(uploadStream);

    if (uploadRes.statusCode != 200 &&
        uploadRes.statusCode != 201) {
      throw Exception('Upload audio failed');
    }

    final audioUrl =
        jsonDecode(uploadRes.body)['fileUrl'];

    // -------- Save record --------
    final recordRes = await http.post(
      Uri.parse('$baseUrl/AudioRecord'),
      headers: headers,
      body: jsonEncode({
        'userId': _userId,
        'sentenceId': sentenceId,
        'audioUrl': audioUrl,
      }),
    );

    if (recordRes.statusCode != 200 &&
        recordRes.statusCode != 201) {
      throw Exception('Create record failed');
    }

    // Fake score (backend chưa trả)
    return 85;
  }
  // ================= EXTRA AUTH (FOR UI) =================

// -------- REGISTER --------
Future<Map<String, dynamic>> register(
  String name,
  String email,
  String password,
) async {
  final res = await http.post(
    Uri.parse('$baseUrl/Account/register'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'name': name,
      'email': email,
      'password': password,
    }),
  );

  if (res.statusCode == 200 || res.statusCode == 201) {
    return {'success': true};
  }

  return {'success': false, 'message': res.body};
}

// -------- SEND OTP --------
Future<Map<String, dynamic>> sendOtp(String email) async {
  final res = await http.post(
    Uri.parse('$baseUrl/Account/send-otp'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email}),
  );

  if (res.statusCode == 200) {
    return {'success': true};
  }

  return {'success': false, 'message': res.body};
}

// -------- VERIFY OTP --------
Future<Map<String, dynamic>> verifyOtp(
  String email,
  String otp,
) async {
  final res = await http.post(
    Uri.parse('$baseUrl/Account/verify-otp'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'email': email,
      'otp': otp,
    }),
  );

  if (res.statusCode == 200 || res.statusCode == 201) {
    return {'success': true};
  }

  return {'success': false, 'message': res.body};
}

// -------- FORGOT PASSWORD --------
Future<void> forgotPassword(String email) async {
  await http.post(
    Uri.parse('$baseUrl/Account/forgot-password'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email}),
  );
}

// -------- RESET PASSWORD --------
Future<Map<String, dynamic>> resetPassword(
  String email,
  String otp,
  String password,
) async {
  final res = await http.post(
    Uri.parse('$baseUrl/Account/reset-password'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'email': email,
      'otp': otp,
      'newPassword': password,
    }),
  );

  if (res.statusCode == 200) {
    return {'success': true};
  }

  return {'success': false, 'message': res.body};
}

// -------- USER NAME (HOME SCREEN) --------
String? get userName {
  if (_token == null) return null;

  final parts = _token!.split('.');
  if (parts.length != 3) return null;

  final payload = jsonDecode(
    utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
  );

  return payload['name'] ?? payload['email'];
}

}
