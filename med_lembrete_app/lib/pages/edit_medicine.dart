import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:med_lembrete_app/widgets/med_form.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditMedicinePage extends StatefulWidget {
  final int index;
  final Map<String, dynamic> dados;

  const EditMedicinePage({super.key, required this.index, required this.dados});

  @override
  EditMedicinePageState createState() => EditMedicinePageState();
}

class EditMedicinePageState extends State<EditMedicinePage> {
  bool _isSidebarVisible = false;

  void _toggleSidebar() {
    setState(() {
      _isSidebarVisible = !_isSidebarVisible;
    });
  }

  void _salvarAlteracoes(Map<String, dynamic> dados) {
    final user = FirebaseAuth.instance.currentUser;
    final box = Hive.box('medicines_${user!.uid}');

    final List horariosList = List.from(dados['horarios'] ?? []);

    final Map<String, dynamic> objetoParaSalvar = {
      ...dados,
      'horario': horariosList,
      'horarios': horariosList,
    };

    box.putAt(widget.index, objetoParaSalvar);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Medicamento atualizado com sucesso!'),
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            padding: EdgeInsets.only(top: 100, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Edição de Medicamento',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                ),
                MedForm(
                  buttonText: 'Salvar alterações',
                  dadosIniciais: {
                    ...widget.dados,
                    'horarios':
                        widget.dados['horarios'] ??
                        widget.dados['horario'] ??
                        [],
                  },
                  onSubmit: _salvarAlteracoes,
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
