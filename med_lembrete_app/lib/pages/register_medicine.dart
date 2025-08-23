import 'package:flutter/material.dart';
import 'package:med_lembrete_app/widgets/login_button.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';
import 'package:med_lembrete_app/core/formatters/hour_format.dart';
import 'package:flutter/services.dart';

import 'package:med_lembrete_app/widgets/sidebar.dart';
import 'package:med_lembrete_app/widgets/header.dart';

class RegisterMedicinePage extends StatefulWidget {
  const RegisterMedicinePage({super.key});

  @override
  RegisterMedicinePageState createState() => RegisterMedicinePageState();
}

class RegisterMedicinePageState extends State<RegisterMedicinePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dosagemController = TextEditingController();
  final TextEditingController _dateBeginController = TextEditingController();
  final TextEditingController _dateEndController = TextEditingController();
  final TextEditingController _horarioController = TextEditingController();

  final List<String> _horarios = [];
  bool _isSidebarVisible = false;
  bool _isChecked = false;
  String? _selectedType;

  @override
  void dispose() {
    _nameController.dispose();
    _dosagemController.dispose();
    _dateBeginController.dispose();
    _dateEndController.dispose();
    _horarioController.dispose();
    super.dispose();
  }

  void _adicionarHorario(String horario) {
    final regexHorario = RegExp(r'^([01]?[0-9]|2[0-3]):[0-5][0-9]$');

    if (horario.isEmpty) return;

    if (!regexHorario.hasMatch(horario)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Horário inválido.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _horarios.add(horario);
      _horarioController.clear();
    });
  }

  void _toggleSidebar() {
    setState(() {
      _isSidebarVisible = !_isSidebarVisible;
    });
  }

  String _getDosageUnit() {
    switch (_selectedType) {
      case 'Comprimido':
      case 'Pomada':
        return 'mg';
      case 'Líquido':
      case 'Injeção':
        return 'ml';
      case 'Spray nasal':
        return 'dose';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Header(onMenuPressed: _toggleSidebar),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 100),
                        Padding(
                          padding: EdgeInsets.only(left: 20),
                          child: Text(
                            'Cadastro de Medicamento',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 30),

                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Nome',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _nameController,
                                decoration: InputDecoration(
                                  hintText: 'Nome do medicamento',
                                  hintStyle: TextStyle(fontSize: 13),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: ColorsDesign.txt,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: ColorsDesign.txt,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Forma de administração',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: _selectedType,
                                hint: Text(
                                  "Selecione a forma",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.normal,
                                    color: Colors.grey,
                                  ),
                                ),
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: ColorsDesign.txt,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: ColorsDesign.txt,
                                    ),
                                  ),
                                ),
                                items:
                                    [
                                          'Comprimido',
                                          'Líquido',
                                          'Injeção',
                                          'Pomada',
                                          'Spray nasal',
                                        ]
                                        .map(
                                          (value) => DropdownMenuItem<String>(
                                            value: value,
                                            child: Text(
                                              value,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.normal,
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedType = value;
                                    _dosagemController.clear();
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dosagem',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _dosagemController,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        hintText: '0',
                                        hintStyle: TextStyle(fontSize: 13),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              vertical: 10,
                                              horizontal: 12,
                                            ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorsDesign.txt,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorsDesign.txt,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: ColorsDesign.txt,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _getDosageUnit(),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Período',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _dateBeginController,
                                      readOnly: true,
                                      enabled: !_isChecked,
                                      decoration: InputDecoration(
                                        hintText: 'Data de início',
                                        hintStyle: const TextStyle(
                                          fontSize: 13,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              vertical: 10,
                                              horizontal: 12,
                                            ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorsDesign.txt,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorsDesign.txt,
                                          ),
                                        ),
                                      ),
                                      onTap: () async {
                                        DateTime? pickedDate =
                                            await showDatePicker(
                                              context: context,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime(2000),
                                              lastDate: DateTime(2100),
                                            );
                                        if (pickedDate != null) {
                                          _dateBeginController.text =
                                              "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _dateEndController,
                                      readOnly: true,
                                      enabled: !_isChecked,
                                      decoration: InputDecoration(
                                        hintText: 'Data de término',
                                        hintStyle: const TextStyle(
                                          fontSize: 13,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              vertical: 10,
                                              horizontal: 12,
                                            ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorsDesign.txt,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: ColorsDesign.txt,
                                          ),
                                        ),
                                      ),
                                      onTap: () async {
                                        DateTime? pickedDate =
                                            await showDatePicker(
                                              context: context,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime(2000),
                                              lastDate: DateTime(2100),
                                            );
                                        if (pickedDate != null) {
                                          _dateEndController.text =
                                              "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Checkbox(
                                    value: _isChecked,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        _isChecked = value ?? false;
                                        if (_isChecked) {
                                          _dateBeginController.clear();
                                          _dateEndController.clear();
                                        }
                                      });
                                    },
                                    activeColor: ColorsDesign.txt,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    "Uso contínuo",
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Horários para tomar',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _horarioController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  HorarioInputFormatter(),
                                ],
                                decoration: InputDecoration(
                                  hintText: 'HH:MM',
                                  hintStyle: TextStyle(fontSize: 13),
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: ColorsDesign.txt,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color: ColorsDesign.txt,
                                    ),
                                  ),
                                ),
                                onSubmitted: _adicionarHorario,
                              ),

                              const SizedBox(height: 10),

                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _horarios.map((horario) {
                                  return Chip(
                                    label: Text(horario),
                                    deleteIcon: Icon(Icons.close, size: 18),
                                    onDeleted: () {
                                      setState(() {
                                        _horarios.remove(horario);
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 40),
                        Center(
                          child: LoginButton(
                            text: 'Cadastrar medicamento',
                            onPressed: () {},
                          ),
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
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
