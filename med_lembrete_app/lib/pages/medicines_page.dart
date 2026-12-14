import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:med_lembrete_app/pages/edit_medicine.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/add_med_button.dart';
import 'package:med_lembrete_app/pages/register_medicine.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:med_lembrete_app/services/notification_service.dart';
import 'package:med_lembrete_app/data/repositories/medicine_repository.dart';

class MedicinesPage extends StatefulWidget {
  const MedicinesPage({super.key});

  @override
  MedicinesPageState createState() => MedicinesPageState();
}

class MedicinesPageState extends State<MedicinesPage> {
  bool _isSidebarVisible = false;
  Box? medicinesBox;
  bool _loading = true;
  bool mostrandoBusca = false;
  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _abrirHiveDoUsuario();
  }

  Future<void> _abrirHiveDoUsuario() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    final box = await MedicineRepository.openForUser(user.uid);

    setState(() {
      medicinesBox = box;
      _loading = false;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _toggleSidebar() {
    setState(() {
      _isSidebarVisible = !_isSidebarVisible;
    });
  }

  int _calcularDosesPorDia(dynamic horarios) {
    if (horarios == null) return 0;
    if (horarios is String) return 1;
    if (horarios is List) return horarios.length;
    return 0;
  }

  DateTime? parseDate(String? data) {
    if (data == null || data.trim().isEmpty) return null;
    try {
      final partes = data.split('/');
      if (partes.length != 3) return null;
      final dia = int.parse(partes[0]);
      final mes = int.parse(partes[1]);
      final ano = int.parse(partes[2]);
      return DateTime(ano, mes, dia);
    } catch (_) {
      return null;
    }
  }

  String diasRestantes(dynamic med) {
    final fim = parseDate(med['dataFim']);
    final usoContinuo = med['usoContinuo'] == true;

    if (usoContinuo || fim == null) {
      return "Uso Contínuo";
    }

    final hoje = DateTime.now();
    final diff = fim
        .difference(DateTime(hoje.year, hoje.month, hoje.day))
        .inDays;

    if (diff < 0) return "Finalizado";
    if (diff == 0) return "Último dia";

    return "Falta $diff dias";
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (medicinesBox == null) {
      return const Scaffold(
        body: Center(child: Text("Erro: usuário não autenticado")),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Header(
                onMenuPressed: _toggleSidebar,
                onSearchPressed: () {
                  setState(() {
                    mostrandoBusca = !mostrandoBusca;
                    if (!mostrandoBusca) {
                      searchQuery = "";
                      searchController.clear();
                    }
                  });
                },
              ),
              if (mostrandoBusca)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "Buscar medicamento...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => searchQuery = value.toLowerCase());
                    },
                  ),
                ),

              const Padding(
                padding: EdgeInsets.only(left: 16, right: 16, top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Meus Medicamentos',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: medicinesBox!.listenable(),
                  builder: (context, Box box, _) {
                    if (box.isEmpty) {
                      return const Center(
                        child: Text(
                          'Nenhum medicamento cadastrado.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      );
                    }
                    final listaMedicamentos = box.values.where((med) {
                      final nome = (med["nome"] ?? "").toString().toLowerCase();
                      return nome.contains(searchQuery);
                    }).toList();

                    if (listaMedicamentos.isEmpty) {
                      return const Center(
                        child: Text(
                          "Nenhum medicamento encontrado",
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: listaMedicamentos.length,
                      itemBuilder: (context, i) {
                        final med = listaMedicamentos[i];
                        final indexOriginal = medicinesBox!.values
                            .toList()
                            .indexOf(med);

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditMedicinePage(
                                  index: indexOriginal,
                                  dados: med,
                                ),
                              ),
                            );
                          },
                          child: Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    children: [
                                      const Icon(
                                        Icons.medication_liquid_rounded,
                                        size: 40,
                                        color: Colors.blue,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.access_time,
                                            size: 15,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${_calcularDosesPorDia(med['horarios'])}x ao dia',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  const SizedBox(width: 16),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          med['nome'] ?? 'Sem nome',
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          med['dosagem'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const SizedBox(height: 40),
                                      Text(
                                        diasRestantes(med),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.deepOrange,
                                        ),
                                      ),
                                    ],
                                  ),

                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () async {
                                      final med = listaMedicamentos[i];

                                      final List<int> notifIds = List<int>.from(
                                        med['notificationIds'] ?? [],
                                      );

                                      await NotificationService.cancelMultipleTasks(
                                        notifIds,
                                      );

                                      final user =
                                          FirebaseAuth.instance.currentUser;
                                      if (user == null) return;
                                      await MedicineRepository.delete(
                                        user.uid,
                                        indexOriginal,
                                        Map<String, dynamic>.from(med),
                                      );

                                      if (!mounted || !context.mounted) return;

                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Medicamento excluído e notificações canceladas.",
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 50),
                child: AddMedButton(
                  text: 'Adicionar Medicamento',
                  icon: Icons.add_circle_outline,
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterMedicinePage(),
                      ),
                    );
                    setState(() {});
                  },
                ),
              ),
            ],
          ),

          Sidebar(
            visible: _isSidebarVisible,
            onClose: () {
              setState(() => _isSidebarVisible = false);
            },
          ),
        ],
      ),
    );
  }
}
