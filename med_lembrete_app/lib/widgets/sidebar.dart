import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';
import 'package:med_lembrete_app/pages/home_page.dart';
import 'package:med_lembrete_app/pages/medicines_page.dart';
import 'package:med_lembrete_app/pages/profile_page.dart';
import 'dart:io';
import 'package:hive/hive.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Sidebar extends StatefulWidget {
  final bool visible;
  final VoidCallback? onClose;

  const Sidebar({super.key, required this.visible, this.onClose});

  @override
  State<Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<Sidebar> {
  final double maxWidth = 275;
  int _selectedIndex = 0;
  File? _image;
  late Box userBox;
  String name = "Carregando...";
  String email = "Carregando...";

  Future _loadUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    final uid = currentUser.uid;

    userBox = await Hive.openBox('user_$uid');

    name = userBox.get(
      'name',
      defaultValue: currentUser.displayName ?? "Sem nome",
    );
    email = userBox.get(
      'email',
      defaultValue: currentUser.email ?? "sem@email",
    );

    final photoPath = userBox.get('photo');
    if (photoPath != null) {
      setState(() {
        _image = File(photoPath);
      });
    }

    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _loadUserData();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return widget.visible
        ? Stack(
            children: [
              GestureDetector(
                onTap: widget.onClose,
                child: Container(
                  color: Colors.black54,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                child:
                    Material(
                          elevation: 8,
                          child: Container(
                            width: maxWidth,
                            color: ColorsDesign.sidebar,
                            child: ListView(
                              children: [
                                _buildProfileItem(_image?.path, name, email),
                                const SizedBox(height: 5),
                                Divider(color: Colors.grey[300], thickness: 1),
                                const SizedBox(height: 5),
                                _buildItem(
                                  Icons.access_alarm,
                                  "Programação de hoje",
                                  1,
                                ),
                                _buildItem(
                                  Icons.medication_rounded,
                                  "Meus medicamentos",
                                  2,
                                ),
                                _buildItem(Icons.person_outlined, "Perfil", 3),
                              ],
                            ),
                          ),
                        )
                        .animate(target: widget.visible ? 1 : 0)
                        .slideX(
                          begin: -1,
                          end: 0,
                          curve: Curves.easeInOut,
                          duration: 300.ms,
                        ),
              ),
            ],
          )
        : const SizedBox.shrink();
  }

  Widget _buildItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;

    return ListTile(
      leading: Icon(icon, color: Colors.white, size: 26),
      title: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 18),
      ),
      tileColor: isSelected
          ? Colors.white.withValues(alpha: 0.2)
          : Colors.transparent,
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });

        widget.onClose?.call();

        switch (index) {
          case 1:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
            break;
          case 2:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MedicinesPage()),
            );
            break;
          case 3:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            );
            break;
        }
      },
    );
  }

  Widget _buildProfileItem(String? imagePath, String name, String email) {
    ImageProvider imageProvider;

    if (imagePath != null) {
      imageProvider = FileImage(File(imagePath));
    } else {
      imageProvider = const AssetImage('assets/images/user.png');
    }

    return ListTile(
      leading: CircleAvatar(radius: 30, backgroundImage: imageProvider),
      title: Text(
        name,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      subtitle: Text(email, style: const TextStyle(color: Colors.white70)),
      onTap: () {},
    );
  }
}
