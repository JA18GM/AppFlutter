import 'package:flutter/material.dart';
import '../helper/db_helper.dart';
import '../login_form.dart';

class VerificationScreen extends StatefulWidget {
  final String email;

  const VerificationScreen({Key? key, required this.email}) : super(key: key);

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final _verificationCodeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _verificationCodeController.dispose();
    super.dispose();
  }

  void _verifyCode() async {
    if (_formKey.currentState!.validate()) {
      final enteredCode = _verificationCodeController.text;
      final user = await SQHelper.getUserByEmail(widget.email); // ✅ acceso correcto

      if (user != null && user['verification_code'] == enteredCode) {
        await SQHelper.verifyUser(widget.email); // ✅ acceso correcto

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Correo verificado exitosamente! Ya puedes iniciar sesión.')),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginForm()),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Código de verificación incorrecto. Intenta de nuevo.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar Correo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Se ha enviado un código a ${widget.email}. Ingresa el código a continuación para verificar tu cuenta.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _verificationCodeController,
                decoration: const InputDecoration(labelText: 'Código de Verificación'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Por favor ingresa el código' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _verifyCode,
                child: const Text('Verificar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
