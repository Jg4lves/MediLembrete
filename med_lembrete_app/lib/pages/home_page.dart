import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:med_lembrete_app/pages/register_medicine.dart';
import 'package:med_lembrete_app/pages/edit_medicine.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:med_lembrete_app/widgets/add_med_button.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:med_lembrete_app/services/notification_service.dart';
import 'package:med_lembrete_app/data/repositories/medicine_repository.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  bool _isSidebarVisible = false;
  bool mostrandoBusca = false;
  String searchQuery = '';
  final TextEditingController searchController = TextEditingController();
  late final Future<Box> _boxFuture;

  @override
  void initState() {
    super.initState();
    _boxFuture = _abrirBox();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<Box> _abrirBox() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("Usuário não logado");
    }

    return MedicineRepository.openForUser(user.uid);
  }

  void _toggleSidebar() {
    setState(() {
      _isSidebarVisible = !_isSidebarVisible;
    });
  }

  String? _getProximoHorario(dynamic horarios) {
    if (horarios == null) return null;

    List<String> listaHorarios = [];

    if (horarios is String) {
      listaHorarios = [horarios];
    } else if (horarios is List) {
      listaHorarios = horarios.map((h) => h.toString()).toList();
    }

    if (listaHorarios.isEmpty) return null;

    final now = TimeOfDay.now();

    TimeOfDay? proximo;
    int? menorDiferenca;

    for (final h in listaHorarios) {
      final partes = h.split(':');
      if (partes.length != 2) continue;

      final horas = int.tryParse(partes[0]);
      final minutos = int.tryParse(partes[1]);
      if (horas == null ||
          minutos == null ||
          horas < 0 ||
          horas > 23 ||
          minutos < 0 ||
          minutos > 59) {
        continue;
      }

      final horario = TimeOfDay(hour: horas, minute: minutos);

      final diff = _diferencaEmMinutos(now, horario);

      if (diff >= 0 && (menorDiferenca == null || diff < menorDiferenca)) {
        menorDiferenca = diff;
        proximo = horario;
      }
    }

    if (proximo == null && listaHorarios.isNotEmpty) {
      final partes = listaHorarios.first.split(':');
      if (partes.length != 2) return null;
      final horas = int.tryParse(partes[0]);
      final minutos = int.tryParse(partes[1]);
      if (horas == null ||
          minutos == null ||
          horas < 0 ||
          horas > 23 ||
          minutos < 0 ||
          minutos > 59) {
        return null;
      }
      return '${partes[0].padLeft(2, '0')}:${partes[1].padLeft(2, '0')}';
    }

    if (proximo == null) return null;

    final h = proximo.hour.toString().padLeft(2, '0');
    final m = proximo.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  int _diferencaEmMinutos(TimeOfDay a, TimeOfDay b) {
    return (b.hour * 60 + b.minute) - (a.hour * 60 + a.minute);
  }

  DateTime? parseDate(String? data) {
    if (data == null || data.trim().isEmpty) return null;

    try {
      final partes = data.split('/');
      if (partes.length != 3) return null;

      final dia = int.parse(partes[0]);
      final mes = int.parse(partes[1]);
      final ano = int.parse(partes[2]);

      final result = DateTime(ano, mes, dia);
      if (result.year != ano || result.month != mes || result.day != dia) {
        return null;
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  Future<void> _desativarNotificacoes(Map<String, dynamic> med) async {
    final ids = List<int>.from(med['notificationIds'] ?? []);
    await NotificationService.cancelMultipleTasks(ids);
  }

  Future<void> _reativarNotificacoes(
    Map<String, dynamic> med, {
    required int index,
  }) async {
    final horarios = List<String>.from(med['horarios'] ?? []);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final int baseId = timestamp % 100000000;

    List<int> novosIds = [];

    for (var i = 0; i < horarios.length; i++) {
      final partes = horarios[i].split(":");
      if (partes.length != 2) continue;
      final h = int.tryParse(partes[0]);
      final m = int.tryParse(partes[1]);
      if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
        continue;
      }
      final notifId = baseId + i;

      novosIds.add(notifId);

      await NotificationService.scheduleDaily(
        id: notifId,
        title: "💊 Hora do Remédio: ${med['nome']}",
        body: "Dosagem: ${med['dosagem']}",
        horario: TimeOfDay(hour: h, minute: m),
      );
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (index < 0) return;

    med['notificationIds'] = novosIds;
    med['baseId'] = baseId;

    await MedicineRepository.update(user.uid, index, med);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _boxFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final medicinesBox = snapshot.data as Box;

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
                          searchQuery = '';
                          searchController.clear();
                        }
                      });
                    },
                  ),

                  if (mostrandoBusca)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: "Buscar medicamento...",
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value.toLowerCase();
                          });
                        },
                      ),
                    ),

                  Expanded(
                    child: ValueListenableBuilder(
                      valueListenable: medicinesBox.listenable(),
                      builder: (context, Box box, _) {
                        final medicamentosValidos = box.values.where((med) {
                          final nome = (med['nome'] ?? '')
                              .toString()
                              .toLowerCase();

                          if (searchQuery.isNotEmpty &&
                              !nome.contains(searchQuery)) {
                            return false;
                          }

                          final hoje = DateTime.now();
                          final horarios = med['horarios'];

                          final inicio = parseDate(med['dataInicio']);
                          final fim = parseDate(med['dataFim']);
                          final usoContinuo = med['usoContinuo'] == true;

                          final hojeSemHora = DateTime(
                            hoje.year,
                            hoje.month,
                            hoje.day,
                          );
                          if (!usoContinuo) {
                            if (inicio != null &&
                                hojeSemHora.isBefore(inicio)) {
                              return false;
                            }
                            if (fim != null && hojeSemHora.isAfter(fim)) {
                              return false;
                            }
                          }

                          return horarios is String || horarios is List;
                        }).toList();

                        if (box.isEmpty) {
                          return const Center(
                            child: Text(
                              'Você ainda não cadastrou nenhum\nmedicamento.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: medicamentosValidos.length,
                          itemBuilder: (context, i) {
                            final med = medicamentosValidos[i];
                            final proximoHorario = _getProximoHorario(
                              med['horarios'],
                            );

                            return Card(
                              color: (med['ativo'] == true)
                                  ? Colors.blue.shade50
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                title: Text(
                                  med['nome'] ?? 'Sem nome',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),

                                subtitle: Text(
                                  proximoHorario != null
                                      ? '$proximoHorario - ${med['dosagem'] ?? ''}'
                                      : 'Sem horário definido',
                                ),
                                trailing: GestureDetector(
                                  onTap: () async {
                                    final user =
                                        FirebaseAuth.instance.currentUser;
                                    if (user == null) return;
                                    final box = Hive.box(
                                      'medicines_${user.uid}',
                                    );
                                    final index = box.values.toList().indexOf(
                                      med,
                                    );

                                    final medicamento =
                                        Map<String, dynamic>.from(med)
                                          ..['ativo'] = !(med['ativo'] == true);

                                    if (medicamento['ativo'] == true) {
                                      await _reativarNotificacoes(
                                        medicamento,
                                        index: index,
                                      );
                                    } else {
                                      await _desativarNotificacoes(medicamento);
                                      if (index >= 0) {
                                        await MedicineRepository.update(
                                          user.uid,
                                          index,
                                          medicamento,
                                        );
                                      }
                                    }
                                    if (mounted) setState(() {});
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: (med['ativo'] == true)
                                          ? Colors.blue
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: Colors.blue,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      (med['ativo'] == true)
                                          ? Icons.notifications_active
                                          : Icons.notifications_off,
                                      size: 20,
                                      color: (med['ativo'] == true)
                                          ? Colors.white
                                          : Colors.blue,
                                    ),
                                  ),
                                ),

                                onTap: () {
                                  final index = box.values.toList().indexOf(
                                    med,
                                  );
                                  if (index != -1) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => EditMedicinePage(
                                          index: index,
                                          dados: Map<String, dynamic>.from(med),
                                        ),
                                      ),
                                    );
                                  }
                                },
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
                  setState(() {
                    _isSidebarVisible = false;
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
