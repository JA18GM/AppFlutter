import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helper/db_helper.dart';
import 'login_form.dart';
import 'services/auth_service.dart';
import 'screens/verification_screen.dart';

class UserForm extends StatefulWidget {
  const UserForm({super.key});

  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apPController = TextEditingController();
  final _apMController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final nombre = _nombreController.text.trim();
      final apP = _apPController.text.trim();
      final apM = _apMController.text.trim();
      final email = _emailController.text.trim();
      final pass = _passController.text.trim();

      try {
        final existingUser = await SQHelper.getUserByEmail(email); // ✅ acceso correcto
        if (existingUser != null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Este correo ya está registrado.')),
            );
          }
          return;
        }

        // ✅ Determinar el rol
        String role;
        if (pass == 'AndresAdmin') {
          role = 'administrador';
        } else {
          final allUsers = await SQHelper.getUsers(); // ✅ acceso correcto
          role = allUsers.isEmpty ? 'administrador' : 'cliente';
        }

        final verificationCode = AuthService.generateCode();

        final userId = await SQHelper.createUser( // ✅ acceso correcto
          nombre,
          apP,
          apM,
          email,
          pass,
          verificationCode,
          role,
        );

        if (userId > 0) {
          await AuthService.sendVerificationEmail(email: email, code: verificationCode);

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('currentUserEmail', email);
          await prefs.setString('currentUserRole', role);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Usuario creado como $role. Revisa tu correo para verificar tu cuenta.')),
            );

            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => VerificationScreen(email: email)),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Error al crear el usuario.')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ocurrió un error inesperado: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear Usuario')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Por favor ingresa el nombre' : null,
              ),
              TextFormField(
                controller: _apPController,
                decoration: const InputDecoration(labelText: 'Apellido Paterno'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Por favor ingresa el apellido paterno' : null,
              ),
              TextFormField(
                controller: _apMController,
                decoration: const InputDecoration(labelText: 'Apellido Materno (opcional)'),
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Correo Electrónico'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Por favor ingresa un correo' : null,
              ),
              TextFormField(
                controller: _passController,
                decoration: const InputDecoration(labelText: 'Contraseña'),
                obscureText: true,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Por favor ingresa la contraseña' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Crear'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginForm()),
                  );
                },
                child: const Text('¿Ya tienes una cuenta? Inicia sesión aquí'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apPController.dispose();
    _apMController.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }
}
