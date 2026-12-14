

import 'package:firebase_ai/firebase_ai.dart';

class GeminiService {
  final GenerativeModel modelo =
  FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
    systemInstruction: Content.system(
        'Eres un asistente virtual de Soporte UVM. '
            'Ayudas a los estudiantes a resolver dudas sobre '
            'servicios escolares, plataformas y soporte técnico. '
            'Responde en español de forma clara y sencilla. '
            'No inventes trámites ni información institucional.'
    ),
  );

  Future<String> enviarMensaje(String mensaje) async {
    try {
      final respuesta = await modelo.generateContent([
        Content.text(mensaje),
      ]);

      return respuesta.text ??
          'No se obtuvo una respuesta. Intenta nuevamente.';
    } catch (e) {
      return 'No fue posible conectar con el asistente: $e';
    }
  }
}
