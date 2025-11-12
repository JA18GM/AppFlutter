import 'dart:math';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static final String _username = 'jesusandrew108@gmail.com';
  static final String _password = 'vamb negh putc zwrb'; // contraseña de aplicación

  static final smtpServer = gmail(_username, _password);

  // Código de verificación
  static String generateCode() {
    final random = Random();
    return (random.nextInt(900000) + 100000).toString();
  }

  // Enviar correo de verificación
  static Future<void> sendVerificationEmail({
    required String email,
    required String code,
  }) async {
    final message = Message()
      ..from = Address(_username, 'Mi Tiendita')
      ..recipients.add(email)
      ..subject = 'Verifica tu correo electrónico'
      ..html = '''
        <html>
          <body>
            <h2>Verifica tu dirección de correo electrónico</h2>
            <p>Gracias por registrarte. Usa el siguiente código:</p>
            <h1>$code</h1>
            <p>Si no solicitaste esto, ignora el mensaje.</p>
          </body>
        </html>
      ''';

    try {
      await send(message, smtpServer);
      print('Correo de verificación enviado a $email');
    } catch (e) {
      print('Error al enviar correo: $e');
    }
  }

  // Enviar correo de recuperación
  static Future<void> sendPasswordResetEmail({
    required String email,
    required String code,
  }) async {
    final message = Message()
      ..from = Address(_username, 'Mi Tiendita')
      ..recipients.add(email)
      ..subject = 'Recuperación de contraseña'
      ..html = '''
        <html>
          <body>
            <h2>Recuperación de contraseña</h2>
            <p>Usa el siguiente código para restablecer tu contraseña:</p>
            <h1>$code</h1>
            <p>Si no solicitaste esto, ignora el mensaje.</p>
          </body>
        </html>
      ''';

    try {
      await send(message, smtpServer);
      print('Correo de recuperación enviado a $email');
    } catch (e) {
      print('Error al enviar correo: $e');
    }
  }

  // Enviar resumen de compra
  static Future<void> sendPurchaseSummaryEmail({
    required String toEmail,
    required List<Map<String, dynamic>> cart,
    required double total,
  }) async {
    final items = cart.map((item) {
      return "- ${item['nombre_product']} x${item['cantidad']} @ \$${item['precio']}";
    }).join('\n');

    final message = Message()
      ..from = Address(_username, 'Mi Tiendita')
      ..recipients.add(toEmail)
      ..subject = 'Resumen de tu compra 🛒'
      ..text = '''
Gracias por tu compra en Mi Tiendita.

Resumen de productos:
$items

Total pagado: \$${total.toStringAsFixed(2)}

Esperamos que disfrutes tu pedido.
''';

    try {
      await send(message, smtpServer);
      print('Resumen de compra enviado a $toEmail');
    } catch (e) {
      print('Error al enviar resumen: $e');
    }
  }

  Future<void> login(String email, String password) async {
  final response = await http.post(
    Uri.parse('http://10.0.2.2:8080/api/usuarios/login'),
    headers: {'Content-Type': 'application/json'},
    body: '{"email": "$email", "password": "$password"}',
  );

  print(response.statusCode);
  print(response.body);
}

}
