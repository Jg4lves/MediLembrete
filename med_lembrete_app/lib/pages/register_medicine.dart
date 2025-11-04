import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/med_form.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:hive_flutter/hive_flutter.dart';

class RegisterMedicinePage extends StatefulWidget {
  const RegisterMedicinePage({super.key});

  @override
  RegisterMedicinePageState createState() => RegisterMedicinePageState();
}

class RegisterMedicinePageState extends State<RegisterMedicinePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dosagemController = TextEditingController();
  final TextEditingController _dateBeginController = TextEditingController();
  final TextEditingController _dateEndController = TextEditingController();
  final TextEditingController _horarioController = TextEditingController();

  bool _isSidebarVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _dosagemController.dispose();
    _dateBeginController.dispose();
    _dateEndController.dispose();
    _horarioController.dispose();
    super.dispose();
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
                    final box = Hive.box('medicines');

                    final horariosInput =
                        dados['horarios'] ?? _horarioController.text;
                    List<String> horariosList = [];

                    if (horariosInput is String) {
                      horariosList = horariosInput
                          .split(',')
                          .map((h) => h.trim())
                          .where((h) => h.isNotEmpty)
                          .toList();
                    } else if (horariosInput is List) {
                      horariosList = horariosInput
                          .map((h) => h.toString().trim())
                          .where((h) => h.isNotEmpty)
                          .toList();
                    }

                    print('>>> Salvando horários: $horariosList');

                    await box.add({
                      'nome': dados['nome'] ?? _nameController.text,
                      'dosagem': dados['dosagem'] ?? _dosagemController.text,
                      'inicio':
                          dados['dataInicio'] ?? _dateBeginController.text,
                      'fim': dados['dataFim'] ?? _dateEndController.text,
                      'horario': horariosList,
                    });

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
