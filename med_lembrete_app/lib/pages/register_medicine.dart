import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/login_button.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';
import 'package:med_lembrete_app/pages/login_page.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/header.dart';

class RegisterMedicinePage extends StatefulWidget {
  const RegisterMedicinePage({super.key});

  @override
  RegisterMedicinePageState createState() => RegisterMedicinePageState();
}

class RegisterMedicinePageState extends State<RegisterMedicinePage> {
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

bool _isSidebarVisible = false;

  void _toggleSidebar() {
    setState(() {
      _isSidebarVisible = !_isSidebarVisible;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
            Header(onMenuPressed: _toggleSidebar),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 100),
                            Padding(
                                padding: EdgeInsets.only(left: 20),
                                child: Text(
                                    'Cadastro de Medicamento',
                                    style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                    ),
                                ),
                            ),
                        SizedBox(height: 30),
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
                        Center(
                        child: LoginButton(
                          text: 'Cadastrar medicamento',
                          onPressed: () {
                          },
                        ),
                        ),
                        
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Sidebar(
            visible: _isSidebarVisible,
            onClose: () {
              setState(() {
                _isSidebarVisible = false;
              });
            },
          ),
        ],
      ),
    );
  }
}
