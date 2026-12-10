import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

class FirebaseAiService implements AiService {
  FirebaseAiService({String modelName = 'gemini-2.5-flash'})
      : _model = FirebaseAI.googleAI().generativeModel(model: modelName);

  final GenerativeModel _model;

  @override
  Future<String> ask(String prompt) async {
    try {
      final response = await _model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 20));
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) {
        throw AiException('No answer returned from Gemini.');
      }
      return text;
    } on TimeoutException {
      throw AiException('Timed out. Please try again.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(e.message);
    }
  }
}
