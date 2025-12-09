import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/login_background.dart';
import 'package:med_lembrete_app/widgets/login_button.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:med_lembrete_app/pages/home_page.dart';
import 'package:med_lembrete_app/core/models/user.dart';
import 'package:med_lembrete_app/pages/register_page.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  LoginPageState createState() => LoginPageState();
}

class LoginPageState extends State<LoginPage> {
  bool _obscurePassword = true;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final user = UserModel(
      name: '',
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!user.isValidEmail()) {
      Fluttertoast.showToast(
        msg: "E-mail inválido",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    if (!user.isValidPassword()) {
      Fluttertoast.showToast(
        msg: "Senha inválida. Mínimo 8 caracteres",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: user.email,
        password: user.password,
      );

      final uid = credential.user!.uid;

      await Hive.openBox('user_$uid');

      if (!mounted) return;

      Fluttertoast.showToast(
        msg: "Login realizado com sucesso!",
        backgroundColor: ColorsDesign.button,
        textColor: Colors.white,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Erro ao fazer login: $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          LoginBackground(),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 60),
                        Center(
                          child: Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Não tem uma conta?',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(width: 5),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => RegisterPage(),
                                  ),
                                );
                              },
                              child: Text(
                                'Cadastre-se',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: ColorsDesign.txt,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 35),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: TextField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              labelText: 'E-mail',
                              labelStyle: TextStyle(fontSize: 14),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: ColorsDesign.txt),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: ColorsDesign.txt),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              labelStyle: TextStyle(fontSize: 14),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: ColorsDesign.txt),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: ColorsDesign.txt),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: ColorsDesign.txt,
                                  size: 18,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 70),
                        LoginButton(
                          text: 'Entrar',
                          icon: Icons.login,
                          onPressed: _login,
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
