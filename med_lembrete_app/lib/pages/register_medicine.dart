import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/med_form.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterMedicinePage extends StatefulWidget {
  const RegisterMedicinePage({super.key});

  @override
  RegisterMedicinePageState createState() => RegisterMedicinePageState();
}

class RegisterMedicinePageState extends State<RegisterMedicinePage> {
  bool _isSidebarVisible = false;

  @override
  void initState() {
    super.initState();
    _abrirHiveDoUsuario();
  }

  Future<void> _abrirHiveDoUsuario() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      await Hive.openBox("medicines_${user.uid}");
    }
  }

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
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(top: 100, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Cadastro de Medicamento',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                ),

                MedForm(
                  buttonText: 'Cadastrar medicamento',
                  onSubmit: (dados) async {
                    final user = FirebaseAuth.instance.currentUser;

                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Erro: usuário não autenticado"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final box = Hive.box("medicines_${user.uid}");

                    final List<String> horariosList =
                        (dados['horarios'] as List)
                            .map((h) => h.toString())
                            .toList();

                    final medicamento = {
                      'nome': dados['nome'],
                      'tipo': dados['tipo'],
                      'dosagem': dados['dosagem'],
                      'dataInicio': dados['dataInicio'],
                      'dataFim': dados['dataFim'],
                      'usoContinuo': dados['usoContinuo'],
                      'horarios': horariosList,
                      'createdAt': DateTime.now().toIso8601String(),
                    };

                    await box.add(medicamento);

                    await FirebaseFirestore.instance
                        .collection("users")
                        .doc(user.uid)
                        .collection("medicines")
                        .add(medicamento);

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Medicamento cadastrado com sucesso!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white,
              child: Header(
                onMenuPressed: _toggleSidebar,
                icon: 1,
                searchVisible: false,
              ),
            ),
          ),

          Sidebar(
            visible: _isSidebarVisible,
            onClose: () {
              setState(() => _isSidebarVisible = false);
            },
          ),
        ],
      ),
    );
  }
}
