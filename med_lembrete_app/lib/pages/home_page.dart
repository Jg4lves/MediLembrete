import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:med_lembrete_app/widgets/add_med_button.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Header()),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
            child: Center(
                child: Text(
                'Você ainda não cadastrou nenhum\nmedicamento.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
                ),
            ),
            ),
            Padding(
            padding: const EdgeInsets.only(bottom: 20), // espaço da borda inferior
            child: AddMedButton(
                text: 'Adicionar Medicamento',
                icon: Icons.add_circle_outline,
                onPressed: () {},
            ),
            ),
        ],
        ),
      ),
    );
  }
}
