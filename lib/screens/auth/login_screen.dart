import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart'; // Перевірте шлях до провайдера

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // 1. Прибираємо клавіатуру
    FocusScope.of(context).unfocus();

    // 2. Валідація форми
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // 3. Спроба входу через Провайдер
    try {
      await Provider.of<AuthProvider>(context, listen: false).login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      // Якщо вхід успішний, main.dart сам перекине на HomeScreen завдяки StreamBuilder/Consumer
    } catch (error) {
      // 4. Якщо помилка - показуємо її
      if (!mounted) return;
      final errorMessage = error.toString().replaceAll('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Отримуємо стан завантаження з провайдера
    final isLoading = Provider.of<AuthProvider>(context).isLoading;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Логотип або іконка
                Image.asset(
                  'assets/icon/app_icon.png',
                  width: 100,
                  height: 100,
                ),
                const SizedBox(height: 20),
                Text(
                  'MedNotes',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),

                // Поле Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty || !value.contains('@')) {
                      return 'Введіть коректний email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Поле Пароль
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Пароль',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Пароль має бути не менше 6 символів';
                    }
                    return null;
                  },
                ),

                // Кнопка "Забули пароль?"
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      // Тут можна додати логіку переходу на відновлення пароля
                      // Navigator.of(context).pushNamed('/reset-password');
                      _showResetPasswordDialog();
                    },
                    child: const Text('Забули пароль?'),
                  ),
                ),

                const SizedBox(height: 20),

                // Кнопка "Увійти"
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submit, // Якщо вантажиться - кнопка неактивна
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text('УВІЙТИ'),
                  ),
                ),
                const SizedBox(height: 20),

                // Кнопка реєстрації
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Немає акаунту? ', style: TextStyle(color: Colors.grey)),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed('/register');
                      },
                      child: Text(
                        'Зареєструватися',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Додатковий діалог для швидкого скидання пароля (опціонально)
  void _showResetPasswordDialog() {
    final resetEmailController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Відновлення пароля'),
        content: TextField(
          controller: resetEmailController,
          decoration: const InputDecoration(labelText: 'Введіть ваш Email'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () async {
              if (resetEmailController.text.isNotEmpty) {
                Navigator.of(ctx).pop();
                try {
                  await Provider.of<AuthProvider>(context, listen: false)
                      .resetPassword(resetEmailController.text.trim());
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Лінк для скидання надіслано на пошту')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Помилка: $e')),
                  );
                }
              }
            },
            child: const Text('Надіслати'),
          ),
        ],
      ),
    );
  }
}