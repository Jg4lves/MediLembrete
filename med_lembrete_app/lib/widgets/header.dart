import 'package:flutter/material.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';
import 'package:med_lembrete_app/pages/home_page.dart';

class Header extends StatelessWidget {
  final VoidCallback onMenuPressed;
  final int icon;
  final bool searchVisible;
  final VoidCallback? onSearchPressed;

  const Header({
    super.key,
    required this.onMenuPressed,
    this.icon = 0,
    this.searchVisible = true,
    this.onSearchPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 30),
        Row(
          children: [
            if (icon == 0)
              IconButton(
                icon: Icon(Icons.menu, color: Colors.black, size: 25),
                onPressed: onMenuPressed,
              )
            else
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HomePage()),
                  );
                },
                icon: Icon(Icons.arrow_back, color: Colors.black, size: 25),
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
            if (searchVisible)
              IconButton(
                icon: Icon(Icons.search, size: 30, color: Colors.black),
                onPressed: onSearchPressed,
              ),
          ],
        ),
        SizedBox(height: 10),
      ],
    );
  }
}
