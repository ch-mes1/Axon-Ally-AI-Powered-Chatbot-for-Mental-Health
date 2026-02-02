import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Your live ngrok URL
  final String _baseUrl = "https://34c12d03d336.ngrok-free.app/api/chat";

  // The function now accepts a simpler history format
  Future<String> getChatbotResponse(
      String message, List<Map<String, String>> history) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("User is not authenticated.");

    final idToken = await user.getIdToken();

    try {
      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'message': message,
              'history': history, // Pass the history directly
            }),
          )
          .timeout(const Duration(seconds: 90));

      if (response.statusCode == 200) {
        return jsonDecode(response.body)['response'];
      } else {
        final errorBody = jsonDecode(response.body);
        throw Exception(
            "API Error ${response.statusCode}: ${errorBody['detail'] ?? 'Please try again later.'}");
      }
    } catch (e) {
      throw Exception(
          "Could not connect to Axon Ally. Please check your internet connection.");
    }
  }
}
