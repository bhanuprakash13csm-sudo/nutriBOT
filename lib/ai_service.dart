import 'dart:convert';
import 'package:http/http.dart' as http;
import 'nutrition_model.dart';

class AIService {
  // lib/ai_service.dart
  // Instead of using a variable called _apiKey, use this:
static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

// Now your URL string will work:
static const String _url = "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$_apiKey";
  Future<NutritionInfo?> fetchNutrition(String foodInput) async {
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
                          "Return ONLY a clean JSON object. No markdown wrappers. No backticks. "
                          "Schema: {\"foodName\": \"string\", \"calories\": int, \"protein\": float, \"carbs\": float, \"fat\": float}"
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        
        String rawText = jsonResponse['candidates'][0]['content']['parts'][0]['text'].toString().trim();

        // Direct cleaning if markdown tags exist
        if (rawText.contains('```')) {
          rawText = rawText.replaceAll('```json', '').replaceAll('```', '').trim();
        }

        // Isolate JSON object contents
        int jsonStart = rawText.indexOf('{');
        int jsonEnd = rawText.lastIndexOf('}');
        if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
          rawText = rawText.substring(jsonStart, jsonEnd + 1);
        }

        final Map<String, dynamic> decodedData = jsonDecode(rawText);
        return NutritionInfo.fromJson(decodedData);
      } else {
        throw Exception("Server Response Error (${response.statusCode}):\n${response.body}");
      }
    } catch (e) {
      print("System processing exception: $e");
      throw Exception("Failed to pull metrics: $e");
    }
  }
}