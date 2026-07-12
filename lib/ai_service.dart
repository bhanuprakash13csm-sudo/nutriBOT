import 'dart:convert';
import 'dart:math'; // Required for the pow() function
import 'package:http/http.dart' as http;
import 'nutrition_model.dart';

class AIService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _url =
      "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$_apiKey";

  // Added 'attempt' parameter to track retries
  Future<NutritionInfo?> fetchNutrition(String foodInput, {int attempt = 0}) async {
    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Client': 'genai-js',
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": "Analyze food: '$foodInput'. Calculate calories, protein, carbs, fat. "
                      "Return ONLY a clean JSON object. Schema: {\"foodName\": \"string\", \"calories\": int, \"protein\": float, \"carbs\": float, \"fat\": float}"
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        String rawText = jsonResponse['candidates'][0]['content']['parts'][0]['text'].toString().trim();

        // Cleaning logic
        if (rawText.contains('```')) {
          rawText = rawText.replaceAll('```json', '').replaceAll('```', '').trim();
        }
        int jsonStart = rawText.indexOf('{');
        int jsonEnd = rawText.lastIndexOf('}');
        if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
          rawText = rawText.substring(jsonStart, jsonEnd + 1);
        }

        final Map<String, dynamic> decodedData = jsonDecode(rawText);
        return NutritionInfo.fromJson(decodedData);

      } else if (response.statusCode == 429) {
        // If we get a 429, wait and retry
        if (attempt < 3) {
          int waitTime = pow(2, attempt + 1).toInt(); // 2s, 4s, 8s backoff
          await Future.delayed(Duration(seconds: waitTime));
          return fetchNutrition(foodInput, attempt: attempt + 1);
        }
        throw Exception("Rate limit hit. Please try again later.");
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Processing error: $e");
    }
  }
}