import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/header.dart';
import 'package:med_lembrete_app/widgets/med_form.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:med_lembrete_app/services/notification_service.dart';
import 'package:med_lembrete_app/data/repositories/medicine_repository.dart';

class EditMedicinePage extends StatefulWidget {
  final int index;
  final Map<String, dynamic> dados;

  const EditMedicinePage({super.key, required this.index, required this.dados});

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

  void _salvarAlteracoes(Map<String, dynamic> dados) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final antigo = widget.dados;

    final oldNotifIds = List<int>.from(antigo['notificationIds'] ?? []);
    await NotificationService.cancelMultipleTasks(oldNotifIds);

    final List<String> horariosList = (dados['horarios'] as List)
        .map((h) => h.toString())
        .toList();

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final int baseId = timestamp % 100000000;

    final List<int> newNotificationIds = [];

    for (var i = 0; antigo['ativo'] != false && i < horariosList.length; i++) {
      try {
        final partes = horariosList[i].split(":");
        final hour = int.parse(partes[0]);
        final minute = int.parse(partes[1]);

        final notifId = baseId + i;
        newNotificationIds.add(notifId);

        await NotificationService.scheduleDaily(
          id: notifId,
          title: "💊 Hora do Remédio: ${dados['nome']}",
          body: "Dosagem: ${dados['dosagem']}",
          horario: TimeOfDay(hour: hour, minute: minute),
        );
      } catch (e) {
        debugPrint("❌ Erro ao reagendar notificação: $e");
      }
    }

    final Map<String, dynamic> objetoParaSalvar = {
      ...antigo,
      ...dados,
      'horarios': horariosList,
      'notificationIds': newNotificationIds,
      'baseId': baseId,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    await MedicineRepository.update(user.uid, widget.index, objetoParaSalvar);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Medicamento atualizado e notificações reprogramadas!'),
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
                  dadosIniciais: {
                    ...widget.dados,
                    'horarios':
                        widget.dados['horarios'] ??
                        widget.dados['horario'] ??
                        [],
                  },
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
