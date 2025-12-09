import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import 'package:med_lembrete_app/widgets/login_background.dart';
import 'package:med_lembrete_app/widgets/login_button.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';
import 'package:med_lembrete_app/pages/login_page.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:med_lembrete_app/core/models/user.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  RegisterPageState createState() => RegisterPageState();
}

class RegisterPageState extends State<RegisterPage> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _confirmPasswordController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() async {
    final user = UserModel(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _nameController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: "Todos os campos são obrigatórios",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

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

    if (_passwordController.text != _confirmPasswordController.text) {
      Fluttertoast.showToast(
        msg: "As senhas não coincidem",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    if (!user.isValidName()) {
      Fluttertoast.showToast(
        msg: "Nome inválido. Mínimo 3 caracteres",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: user.email,
            password: user.password,
          );

      final String uid = credential.user!.uid;

      final box = await Hive.openBox('user_$uid');

      box.put('name', user.name);
      box.put('email', user.email);
      box.put('uid', uid);

      Fluttertoast.showToast(
        msg: "Cadastro realizado com sucesso!",
        backgroundColor: ColorsDesign.button,
        textColor: Colors.white,
      );
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    } on FirebaseAuthException catch (e) {
      String message = "Erro ao cadastrar";

      if (e.code == 'email-already-in-use') {
        message = 'E-mail já está em uso';
      } else if (e.code == 'weak-password') {
        message = 'Senha muito fraca';
      }

      Fluttertoast.showToast(
        msg: message,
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
                            'Cadastro',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(width: 5),
                              Text(
                                'Já tem uma conta?',
                                style: TextStyle(fontSize: 14),
                              ),
                              SizedBox(width: 5),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LoginPage(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Login',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: ColorsDesign.txt,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),

                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: TextField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: 'Nome',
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

                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: TextField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            decoration: InputDecoration(
                              labelText: 'Confirme sua senha',
                              labelStyle: TextStyle(fontSize: 14),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: ColorsDesign.txt),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: ColorsDesign.txt),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: ColorsDesign.txt,
                                  size: 18,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 40),

                        LoginButton(text: 'Cadastrar', onPressed: _register),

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
