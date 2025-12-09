import 'package:flutter/material.dart';
import 'package:med_lembrete_app/core/constants/colors.dart';
import 'package:med_lembrete_app/core/formatters/hour_format.dart';
import 'package:flutter/services.dart';
import 'package:med_lembrete_app/widgets/login_button.dart';

class MedForm extends StatefulWidget {
  final String buttonText;
  final Map<String, dynamic>? dadosIniciais;
  final Function(Map<String, dynamic>) onSubmit;

  const MedForm({
    super.key,
    required this.buttonText,
    required this.onSubmit,
    this.dadosIniciais,
  });

  @override
  MedFormState createState() => MedFormState();
}

class MedFormState extends State<MedForm> {
  late TextEditingController _nameController;
  late TextEditingController _dosagemController;
  late TextEditingController _dateBeginController;
  late TextEditingController _dateEndController;
  late TextEditingController _horarioController;

  final List<String> _horarios = [];
  bool _isChecked = false;
  String? _selectedType;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.dadosIniciais?['nome'],
    );
    _dosagemController = TextEditingController(
      text: widget.dadosIniciais?['dosagem']?.split(" ").first,
    );
    _dateBeginController = TextEditingController(
      text: widget.dadosIniciais?['dataInicio'],
    );
    _dateEndController = TextEditingController(
      text: widget.dadosIniciais?['dataFim'],
    );
    _horarioController = TextEditingController();
    _selectedType = widget.dadosIniciais?['tipo'];
    if (widget.dadosIniciais?['horarios'] != null) {
      _horarios.addAll(List<String>.from(widget.dadosIniciais!['horarios']));
    }
    _isChecked = widget.dadosIniciais?['usoContinuo'] ?? false;
  }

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

  bool _isFormValid() {
    if (_nameController.text.trim().isEmpty) return false;
    if (_selectedType == null) return false;
    if (_dosagemController.text.trim().isEmpty) return false;

    if (!_isChecked) {
      if (_dateBeginController.text.trim().isEmpty) return false;
      if (_dateEndController.text.trim().isEmpty) return false;
    }

    if (_horarios.isEmpty) return false;

    return true;
  }

  void _submitForm() {
    if (!_isFormValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Preencha todos os campos obrigatórios"),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final textoHorario = _horarioController.text.trim();
    if (textoHorario.isNotEmpty) {
      _adicionarHorario(textoHorario);
    }
    final unidade = _getDosageUnit();
    final dosagemComUnidade = _dosagemController.text.isNotEmpty
        ? "${_dosagemController.text} $unidade"
        : "";
    widget.onSubmit({
      'nome': _nameController.text,
      'tipo': _selectedType,
      'dosagem': dosagemComUnidade,
      'dataInicio': _dateBeginController.text,
      'dataFim': _dateEndController.text,
      'usoContinuo': _isChecked,
      'horarios': _horarios,
    });
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: ColorsDesign.txt),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: ColorsDesign.txt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 20, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nome',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameController,
                  decoration: _inputDecoration(hint: 'Nome do medicamento'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Forma de administração',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: _selectedType,
                  hint: Text(
                    "Selecione a forma",
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  decoration: _inputDecoration(),
                  items:
                      [
                            'Comprimido',
                            'Líquido',
                            'Injeção',
                            'Pomada',
                            'Spray nasal',
                          ]
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(e, style: TextStyle(fontSize: 13)),
                            ),
                          )
                          .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedType = val;
                      _dosagemController.clear();
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dosagem',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dosagemController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(hint: '0'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: ColorsDesign.txt),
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

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Período',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dateBeginController,
                        readOnly: true,
                        enabled: !_isChecked,
                        decoration: _inputDecoration(hint: 'Data de início'),
                        onTap: () async {
                          DateTime? date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (date != null) {
                            _dateBeginController.text =
                                "${date.day}/${date.month}/${date.year}";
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
                        decoration: _inputDecoration(hint: 'Data de término'),
                        onTap: () async {
                          DateTime? date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (date != null) {
                            _dateEndController.text =
                                "${date.day}/${date.month}/${date.year}";
                          }
                        },
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Checkbox(
                      value: _isChecked,
                      onChanged: (val) => setState(() {
                        _isChecked = val!;
                        if (_isChecked) {
                          _dateBeginController.clear();
                          _dateEndController.clear();
                        }
                      }),
                      activeColor: ColorsDesign.txt,
                    ),
                    const Text("Uso contínuo", style: TextStyle(fontSize: 14)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Horários para tomar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _horarioController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          HorarioInputFormatter(),
                        ],
                        decoration: _inputDecoration(hint: 'HH:MM'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () =>
                          _adicionarHorario(_horarioController.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorsDesign.txt,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        minimumSize: Size(0, 48),
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _horarios
                      .map(
                        (h) => Chip(
                          label: Text(h),
                          deleteIcon: Icon(Icons.close, size: 18),
                          onDeleted: () => setState(() => _horarios.remove(h)),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
          Center(
            child: LoginButton(text: widget.buttonText, onPressed: _submitForm),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
