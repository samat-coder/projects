import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/ai_recommendation.dart';

class AiRecommendationService {
  static const String _apiKey = String.fromEnvironment(
    'GROK_API_KEY',
  );

  // Grok model
  // static const String _model = 'llama-3.3-70b-versatile';
  static const String _model = 'openai/gpt-oss-120b';

  Future<List<AiRecommendation>> fetchRecommendations({
    required String businessType,
    required String location,
    required num revenue,
    required num expenses,
    required num growthRate,
  }) async {
    try {
      final prompt = '''
You are a business advisor for Indian small businesses.

Business: $businessType
Location: $location
Revenue: ₹$revenue
Expenses: ₹$expenses
Growth: $growthRate%

Give exactly 3 smart actionable insights.

Return ONLY valid JSON:
[
  {
    "insight":"...",
    "action":"...",
    "priority":"high"
  }
]
''';

      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "model": _model,
          "messages": [
            {
              "role": "system",
              "content":
              "You are a helpful business advisor. Return only JSON."
            },
            {
              "role": "user",
              "content": prompt
            }
          ],
          "temperature": 0.7,
          "max_tokens": 500,
        }),
      );

      print('STATUS CODE: ${response.statusCode}');
      print('RAW RESPONSE: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Grok request failed: ${response.statusCode}\n${response.body}',
        );
      }

      final data = jsonDecode(response.body);

      final String rawText =
          data['choices'][0]['message']['content']?.toString() ?? '[]';

      final String jsonText = _extractJsonArray(rawText);

      print('JSON TEXT: $jsonText');

      final List<dynamic> decoded = jsonDecode(jsonText);

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(AiRecommendation.fromJson)
          .toList();
    } catch (e) {
      print('AI ERROR: $e');
      return <AiRecommendation>[];
    }
  }

  String _extractJsonArray(String input) {
    final cleaned =
    input.replaceAll('```json', '').replaceAll('```', '');

    final start = cleaned.indexOf('[');
    final end = cleaned.lastIndexOf(']');

    if (start == -1 || end == -1 || end < start) {
      return '[]';
    }

    return cleaned.substring(start, end + 1);
  }
}