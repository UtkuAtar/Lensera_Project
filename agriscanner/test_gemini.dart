import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';

void main() async {
  final apiKey = 'AIzaSyAwLb2HcQHtsmxRjIvynKxAT7tSGire1SU';
  
  try {
    final model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );
    final chat = model.startChat();
    final response = await chat.sendMessage(Content.text('Merhaba'));
    print('SUCCESS: ' + (response.text ?? 'null'));
  } catch (e) {
    print('ERROR: ' + e.toString());
  }
}
