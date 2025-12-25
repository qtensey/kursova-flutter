import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  bool _isInitializing = true;
  bool _isLoading = false;

  bool get isAuthenticated => _user != null;
  String? get userId => _user?.uid;
  String? get userEmail => _user?.email;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      _isInitializing = false;
      notifyListeners();
    });
  }

  Future<void> register(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- МЕТОД, ЯКИЙ ВИКЛИКАВ ПОМИЛКУ (ПОВЕРНУТО) ---
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  // --- МЕТОД ВИДАЛЕННЯ З ВИПРАВЛЕНОЮ ЗМІННОЮ _auth ---
  Future<void> deleteAccountWithPassword(String password) async {
    try {
      User? user = _auth.currentUser; // Тут було _firebaseAuth, виправлено на _auth

      if (user != null && user.email != null) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: password,
        );

        await user.reauthenticateWithCredential(credential);
        await user.delete();

        _user = null;
        notifyListeners();
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        throw Exception('Введено невірний пароль!');
      } else if (e.code == 'requires-recent-login') {
        throw Exception('Потрібно вийти і зайти знову перед видаленням.');
      } else {
        throw Exception('Помилка видалення: ${e.message}');
      }
    } catch (e) {
      throw Exception('Сталася помилка: $e');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use': return 'Цей email вже зайнятий.';
      case 'invalid-email': return 'Некоректний email.';
      case 'weak-password': return 'Пароль надто простий.';
      case 'user-not-found': return 'Користувача не знайдено.';
      case 'wrong-password': return 'Невірний пароль.';
      case 'invalid-credential': return 'Невірний email або пароль.';
      case 'requires-recent-login': return 'Потрібна повторна авторизація.';
      default: return 'Помилка: ${e.message}';
    }
  }
}