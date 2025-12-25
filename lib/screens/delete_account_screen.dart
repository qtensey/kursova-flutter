import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Цей імпорт обов'язковий для Provider.of
import '../../providers/auth_provider.dart'; // Імпорт вашого класу AuthProvider

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _confirmDelete() async {
    if (_formKey.currentState!.validate()) {

      // Тут Provider.of тепер буде працювати, бо ми додали імпорти зверху
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Перевірка чи email співпадає
      if (_emailController.text.trim() != authProvider.userEmail) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Введений Email не співпадає з вашим!')),
        );
        return;
      }

      try {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Перевірка пароля та видалення...')),
        );

        // Викликаємо метод видалення
        await authProvider.deleteAccountWithPassword(_passwordController.text.trim());

        if (!mounted) return;

        // Діалог успіху
        showDialog(
          barrierDismissible: false,
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Акаунт видалено'),
            content: Text(
              'Користувача ${_emailController.text} було назавжди видалено.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  // Повернення на екран логіну
                  Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );

      } catch (error) {
        if (!mounted) return;

        // Очищення тексту помилки від слова "Exception:"
        final errorMessage = error.toString().replaceAll('Exception: ', '');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Видалення акаунту'),
        backgroundColor: Colors.red[100],
        foregroundColor: Colors.red[900],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(Icons.warning_amber_rounded, size: 80, color: Colors.red),
              const SizedBox(height: 20),
              const Text(
                'Увага! Ця дія незворотна. Для підтвердження введіть свої дані.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Підтвердіть Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введіть Email';
                  }
                  if (!value.contains('@')) {
                    return 'Некоректний Email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Підтвердіть пароль',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Введіть пароль';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: _confirmDelete,
                  child: const Text('НАЗАВЖДИ ВИДАЛИТИ АКАУНТ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}