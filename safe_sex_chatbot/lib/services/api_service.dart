import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // ตรวจสอบ IP เครื่องคอมฯ ด้วยคำสั่ง ipconfig ใน Command Prompt
  static const String baseUrl = "http://192.168.56.1:8000";

  Future<String> sendChatMessage(String message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'message': message}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes))['reply'];
    }
    return "เกิดข้อผิดพลาด: ${response.statusCode}";
  }
}