import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:med_lembrete_app/widgets/med_form.dart';

class EditMedicinePage extends StatefulWidget {
  const EditMedicinePage({super.key});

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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Medicamento atualizado com sucesso!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> dadosIniciais = {
      'nome': 'Paracetamol',
      'dosagem': '500',
      'tipo': 'Comprimido',
      'dataInicio': '01/08/2025',
      'dataFim': '10/08/2025',
      'usoContinuo': false,
      'horarios': ['08:00', '20:00'],
    };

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
                  dadosIniciais: dadosIniciais,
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
