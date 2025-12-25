import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  // Метод для затримки та переходу
  _navigateToLogin() async {
    await Future.delayed(const Duration(seconds: 2)); // Затримка 2 секунди
    if (mounted) {
      // pushReplacementNamed замінює екран, щоб не можна було повернутися назад кнопкою "Back"
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple, // Колір фону
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.health_and_safety, // Ваша "унікальна" іконка
              size: 100,
              color: Colors.white,
            ),
            SizedBox(height: 20),
            Text(
              'MedNotes',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(
              color: Colors.white,
            )
          ],
        ),
      ),
    );
  }
}