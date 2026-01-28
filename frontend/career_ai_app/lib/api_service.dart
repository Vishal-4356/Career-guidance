import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Use your local IP for physical devices or 10.0.2.2 for Android Emulator
  static const String baseUrl = "http://10.212.34.34:8000";

  /// 🔑 LOGIN CALL
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      );
      return jsonDecode(res.body);
    } catch (e) {
      return {"status": "error", "message": "Connection failed"};
    }
  }

  /// 🧠 CAREER ANALYSIS CALL
  static Future<Map<String, dynamic>> analyze(
    int userId,
    String role,
    String location,
    double cgpa,
    List<String> skills,
  ) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/role-path-and-jobs"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "role": role,
          "location": location,
          "cgpa": cgpa,
          "user_skills": skills,
          "user_id": userId,
        }),
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        return {"error": "Server error: ${res.statusCode}"};
      }
    } catch (e) {
      return {"error": "Network connection failed"};
    }
  }
}