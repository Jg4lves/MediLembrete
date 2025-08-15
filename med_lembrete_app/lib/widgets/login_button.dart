import 'package:flutter/material.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';

class LoginButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const LoginButton({
    super.key,
    this.text = 'Entrar',
    this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorsDesign.txt,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
          if (icon != null) ...[
            const SizedBox(width: 8),
            Icon(icon, color: Colors.white, size: 25),
          ],
        ],
      ),
    );
  }
}
