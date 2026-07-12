import 'dart:convert';
import 'package:http/http.dart' as http;
import 'nutrition_model.dart';

class AIService {
  // Uses the GEMINI_API_KEY injected during the build process
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static const String _url =
      "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$_apiKey";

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

        String rawText = jsonResponse['candidates'][0]['content']['parts'][0]['text']
            .toString()
            .trim();

        // Remove markdown tags if present
        if (rawText.contains('```')) {
          rawText = rawText.replaceAll('```json', '').replaceAll('```', '').trim();
        }

        // Isolate JSON object
        int jsonStart = rawText.indexOf('{');
        int jsonEnd = rawText.lastIndexOf('}');
        if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
          rawText = rawText.substring(jsonStart, jsonEnd + 1);
        }

        final Map<String, dynamic> decodedData = jsonDecode(rawText);
        return NutritionInfo.fromJson(decodedData);
      } else if (response.statusCode == 429) {
        // User-friendly message for rate limiting
        throw Exception("Too many requests! Please wait 30 seconds and try again.");
      } else {
        // Handle other server errors gracefully
        throw Exception("Server Error: Unable to process request (Code: ${response.statusCode})");
      }
    } catch (e) {
      // Clean up the error message by removing the "Exception: " prefix
      String errorMessage = e.toString().replaceAll("Exception: ", "");
      print("System processing exception: $errorMessage");
      throw Exception(errorMessage);
    }
  }
}