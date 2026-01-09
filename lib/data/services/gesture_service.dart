import 'dart:convert';
import 'package:http/http.dart' as http;

class GestureService {
  static Future<String> getGesture() async {
    try {
      final res = await http.get(Uri.parse('http://127.0.0.1:5000/gesture'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['gesture'];
      }
      return 'error';
    } catch (e) {
      return 'server_error';
    }
  }
}
