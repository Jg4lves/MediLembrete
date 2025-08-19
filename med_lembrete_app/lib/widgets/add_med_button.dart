import 'package:flutter/material.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';

class AddMedButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const AddMedButton({
    super.key,
    this.text = 'Entrar',
    this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorsDesign.button,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 25),
            SizedBox(width: 8),
          ],
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }
}
