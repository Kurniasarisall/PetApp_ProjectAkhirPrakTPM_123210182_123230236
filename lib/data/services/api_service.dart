import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String apiKey = 'AIzaSyAe7xKnAsW3sORd_l0uUVTcvo3pGOqFoEc';
  static const String url =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static Future<String> ask(String prompt) async {
    if (apiKey.trim().isEmpty) {
      return 'API key Gemini belum diisi.';
    }

    try {
      final response = await http
          .post(
            Uri.parse('$url?key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "contents": [
                {
                  "parts": [
                    {"text": prompt},
                  ],
                },
              ],
              "generationConfig": {"temperature": 0.7, "maxOutputTokens": 1000},
            }),
          )
          .timeout(const Duration(seconds: 12));

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return body["candidates"][0]["content"]["parts"][0]["text"]
            .toString()
            .trim();
      }

      if (response.statusCode == 429) {
        return "Quota Gemini habis. Coba lagi nanti.";
      }

      if (body["error"] != null) {
        return body["error"]["message"].toString();
      }

      return "AI error ${response.statusCode}";
    } catch (e) {
      return "Koneksi gagal.";
    }
  }
}
