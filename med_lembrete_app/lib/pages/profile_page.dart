import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/edit_profile.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:med_lembrete_app/pages/login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  File? _image;
  bool _isSidebarVisible = false;

  late Box userBox;
  late String name;
  late String email;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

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

  void _editField({
    required String title,
    required String currentValue,
    required Function(String) onSave,
  }) {
    showDialog(
      context: context,
      builder: (_) => EditProfileDialog(
        title: title,
        initialValue: currentValue,
        onSave: onSave,
      ),
    );
  }

  Future pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile == null) return;

    final directory = await getApplicationDocumentsDirectory();
    final savedImage = await File(pickedFile.path).copy(
      '${directory.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    userBox.put('photo', savedImage.path);

    setState(() => _image = savedImage);
  }

  void _toggleSidebar() {
    setState(() => _isSidebarVisible = !_isSidebarVisible);
  }

  Future _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Header(onMenuPressed: _toggleSidebar, searchVisible: false),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),

                      GestureDetector(
                        onTap: pickImage,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 60,
                              backgroundImage: _image != null
                                  ? FileImage(_image!)
                                  : const AssetImage('assets/images/user.png')
                                        as ImageProvider,
                            ),

                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(6),
                                child: const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        email,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 40),

                      _editableCard(
                        icon: Icons.person,
                        title: "Nome",
                        value: name,
                      ),

                      const SizedBox(height: 12),

                      _editableCard(
                        icon: Icons.email,
                        title: "E-mail",
                        value: email,
                      ),

                      const SizedBox(height: 12),

                      _editableCard(
                        icon: Icons.lock,
                        title: "Senha",
                        value: "********",
                      ),

                      const SizedBox(height: 40),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _logout,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Sair",
                            style: TextStyle(fontSize: 16, color: Colors.red),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Sidebar(
            visible: _isSidebarVisible,
            onClose: () => setState(() => _isSidebarVisible = false),
          ),
        ],
      ),
    );
  }

  Widget _editableCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
        trailing: const Icon(Icons.edit, color: Colors.blue),
        onTap: () {
          if (title == "Nome") {
            _editField(
              title: "Nome",
              currentValue: name,
              onSave: (novoNome) async {
                setState(() => name = novoNome);
                userBox.put('name', novoNome);

                final user = FirebaseAuth.instance.currentUser;
                await user?.updateDisplayName(novoNome);
              },
            );
          }

          if (title == "E-mail") {
            _editField(
              title: "E-mail",
              currentValue: email,
              onSave: (novoEmail) async {
                setState(() => email = novoEmail);
                userBox.put('email', novoEmail);

                final user = FirebaseAuth.instance.currentUser;
                try {
                  await user?.updateEmail(novoEmail);
                } catch (e) {
                  debugPrint("Erro ao atualizar email: $e");
                }
              },
            );
          }

          if (title == "Senha") {
            _editField(
              title: "Senha",
              currentValue: "",
              onSave: (novaSenha) async {
                final user = FirebaseAuth.instance.currentUser;
                try {
                  await user?.updatePassword(novaSenha);
                } catch (e) {
                  debugPrint("Erro ao atualizar senha: $e");
                }
              },
            );
          }
        },
      ),
    );
  }
}
