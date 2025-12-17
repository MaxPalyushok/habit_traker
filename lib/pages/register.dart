import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

// Імпорти ваших нових файлів
import 'package:habit_traker/pages/main_layout.dart';
import 'package:habit_traker/pages/login.dart';
import 'package:habit_traker/services/firestore_service.dart'; // <--- Сервіс
import 'package:habit_traker/models/user_model.dart';       // <--- Модель

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Контролери для зчитування тексту з полів
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  
  // Екземпляр нашого сервісу бази даних
  final FirestoreService _firestoreService = FirestoreService();

  // Стан завантаження для індикаторів
  bool _isLoading = false;

  // Існуючі змінні стану
  bool _agreedToTerms = false;
  bool _wantsNews = false;
  bool _isOver16 = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Помилка'),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          )
        ],
      ),
    );
  }

  // Реєстрація за допомогою Email та Пароля
  Future<void> _registerWithEmailAndPassword() async {
    // Валідація чекбоксів
    if (!_agreedToTerms || !_isOver16) {
      await _analytics.logEvent(
        name: 'registration_validation_failed',
        parameters: {
          'reason': 'terms_or_age_not_accepted',
          'agreed_terms': _agreedToTerms.toString(),
          'is_over_16': _isOver16.toString(),
        }
      );
      _showErrorDialog(
          "Будь ласка, погодьтеся з Умовами використання та підтвердьте, що вам виповнилося 16 років.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Створюємо користувача в Firebase Auth
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        // 1. Оновлюємо профіль користувача в Auth (Display Name)
        await user.updateDisplayName(_nameController.text.trim());
        await user.reload(); 

        // 2. Створюємо об'єкт UserModel для бази даних
        // ДОДАНО: bio та photoUrl як порожні рядки
        UserModel newUser = UserModel(
          uid: user.uid,
          email: _emailController.text.trim(),
          displayName: _nameController.text.trim(),
          bio: "", // <--- Виправлено
          photoUrl: "", // <--- Виправлено
          registrationDate: DateTime.now(),
          wantsNews: _wantsNews,
        );

        // 3. Зберігаємо користувача у Firestore
        await _firestoreService.saveUser(newUser);

        // Логування аналітики
        await _analytics.logSignUp(signUpMethod: 'email_password');
        await _analytics.setUserId(id: user.uid);
        await _analytics.setUserProperty(
            name: 'wants_news', value: _wantsNews.toString());

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainLayout()),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      String message;
      if (e.code == 'weak-password') {
        message = 'Пароль занадто слабкий.';
      } else if (e.code == 'email-already-in-use') {
        message = 'Акаунт з такою поштою вже існує.';
      } else if (e.code == 'invalid-email') {
        message = 'Некоректна електронна пошта.';
      } else {
        message = 'Помилка реєстрації. Будь ласка, спробуйте ще раз.';
        debugPrint(e.toString());
      }
      
      await _analytics.logEvent(name: 'registration_failed', parameters: {
        'method': 'email_password',
        'error_code': e.code,
        'error_message': e.message ?? 'Unknown FirebaseAuth error'
      });
      
      _showErrorDialog(message);
    } catch (e) {
      await _analytics.logEvent(name: 'registration_failed', parameters: {
        'method': 'email_password',
        'error_code': 'unknown',
        'error_message': e.toString()
      });

      _showErrorDialog("Сталася невідома помилка: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Вхід за допомогою Google
  Future<void> _signInWithGoogle() async {
    // Валідація чекбоксів
    if (!_agreedToTerms || !_isOver16) {
      await _analytics.logEvent(
        name: 'registration_validation_failed',
        parameters: {
          'reason': 'google_terms_or_age_not_accepted',
          'agreed_terms': _agreedToTerms.toString(),
          'is_over_16': _isOver16.toString(),
        }
      );
      _showErrorDialog(
          "Будь ласка, погодьтеся з Умовами використання та підтвердьте, що вам виповнилося 16 років, перш ніж продовжити.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        if (mounted) setState(() { _isLoading = false; });
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        final bool isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;

        if (isNewUser) {
          // Якщо це новий користувач Google - зберігаємо його в базу
          // ДОДАНО: bio та photoUrl як порожні рядки або дані з Google
          UserModel newUser = UserModel(
            uid: user.uid,
            email: user.email ?? '',
            displayName: user.displayName ?? 'Google User',
            bio: "", // <--- Виправлено
            photoUrl: user.photoURL ?? "", // <--- Виправлено (можна взяти з Google)
            registrationDate: DateTime.now(),
            wantsNews: _wantsNews,
          );

          await _firestoreService.saveUser(newUser);

          await _analytics.logSignUp(signUpMethod: 'google');
          await _analytics.setUserProperty(
              name: 'wants_news', value: _wantsNews.toString());
        } else {
          await _analytics.logLogin(loginMethod: 'google');
        }
        
        await _analytics.setUserId(id: user.uid);
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainLayout()),
        );
      }
    } catch (e) {
      await _analytics.logEvent(name: 'registration_failed', parameters: {
        'method': 'google',
        'error_message': e.toString()
      });

      _showErrorDialog("Помилка входу через Google: ${e.toString()}");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Color(0xFF6B72E4);

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 50.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Іконка + текст
              Icon(
                Icons.track_changes,
                size: 70,
                color: Colors.black,
              ),
              const SizedBox(height: 8),

              Text(
                'Habit Tracker',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),
              const SizedBox(height: 4),

              Text(
                'Будуйте кращі звички кожен день',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const SizedBox(height: 40),

              Text(
                'Створити акаунт',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),
              const SizedBox(height: 4),

              Text(
                'Почніть свій шлях до кращих звичок',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const SizedBox(height: 30),

              // Поле Ім'я
              Text("Ім'я", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Ваше ім\'я',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Поле Пошта
              Text("Електронна пошта",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Введіть вашу електронну пошту',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Поле Пароль
              Text("Пароль", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Створіть надійний пароль',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Умови використання
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _agreedToTerms,
                    onChanged: (value) {
                      setState(() {
                        _agreedToTerms = value!;
                      });
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Я погоджуюся з Умовами використання та Політикою конфіденційності',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),

              // Новини
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _wantsNews,
                    onChanged: (value) {
                      setState(() {
                        _wantsNews = value!;
                      });
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Я хочу отримувати новини та оновлення про продукт на електронну пошту',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),

              // Підтвердження віку
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _isOver16,
                    onChanged: (value) {
                      setState(() {
                        _isOver16 = value!;
                      });
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Я підтверджую, що мені виповнилося 16 років',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Кнопка реєстрації
              ElevatedButton(
                onPressed: _isLoading ? null : _registerWithEmailAndPassword,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Створити акаунт'),
              ),
              const SizedBox(height: 24),

              // Розділювач "або"
              Row(
                children: <Widget>[
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text('або', style: TextStyle(color: Colors.grey[600])),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 24),

              // Кнопка Google
              OutlinedButton(
                onPressed: _isLoading ? null : _signInWithGoogle,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  foregroundColor: primaryColor,
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: _isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: primaryColor,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Google'),
              ),
              const SizedBox(height: 24),

              // Перехід на Login
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Вже маєте акаунт? ',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  TextButton(
                    onPressed: () async {
                      await _analytics.logEvent(name: 'navigate_to_login');

                      if (!mounted) return;
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LoginPage()));
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size(50, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Увійти',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


