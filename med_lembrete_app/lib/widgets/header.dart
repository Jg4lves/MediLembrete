import 'package:flutter/material.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
        
        children: [
            SizedBox(height: 15),
    Row(
      children: [
        Icon(
          Icons.menu,
          color: Colors.black,
          size: 25,
        ),
        SizedBox(width: 5),
        Text(
          'MediLembrete',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: ColorsDesign.txt,
          ),
        ),
        Spacer(),
        Icon(
          Icons.search,
          color: Colors.black,
          size: 30,
        ),
      ],
    ),
    SizedBox(height: 10),
    Divider(
      color: Colors.grey[300], // cor clarinha
      thickness: 1, // altura da linha
    ),
        ],
    );
  }
}
