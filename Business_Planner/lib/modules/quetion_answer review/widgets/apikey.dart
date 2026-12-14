// lib/features/wizard/providers/llama_provider.dart

import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class LlamaProvider {
  final String apiKey;

  LlamaProvider()
      : apiKey = dotenv.env['GROK_API_KEY'] ?? '';


  Future<String> generateReport(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          // "model": "llama-3.3-70b-versatile",
          "model": "openai/gpt-oss-120b",
          "messages": [
            {
              "role": "user",
              "content": prompt
            }
          ],
          "temperature": 0.2,
          "max_tokens": 2048
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data['choices'][0]['message']['content'];
      } else {
        return "Error: ${data.toString()}";
      }
    } catch (e) {
      return "Exception: $e";
    }
  }
}