import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/button.dart';

class CadastroMedicacaoScreen extends StatefulWidget {
  final Map<String, dynamic>? medicacao;
  final bool isEditing;

  const CadastroMedicacaoScreen({
    super.key,
    this.medicacao,
    this.isEditing = false,
  });

  @override
  State<CadastroMedicacaoScreen> createState() => _CadastroMedicacaoScreenState();
}

class _CadastroMedicacaoScreenState extends State<CadastroMedicacaoScreen> {
  late TextEditingController _nomeController;
  late TextEditingController _quantidadeController;
  late TextEditingController _numeroAplicacoesController;
  late List<String> _horarios;
  String _selectedOption = 'Selecionar dias';
  List<String> _selectedDays = [];
  String? _imagemPath;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.medicacao != null) {
      _nomeController = TextEditingController(text: widget.medicacao!['nomeMedicacao']);
      _quantidadeController = TextEditingController(text: widget.medicacao!['quantidade']);
      _numeroAplicacoesController =
          TextEditingController(text: widget.medicacao!['numeroAplicacoes'].toString());
      _horarios = List<String>.from(widget.medicacao!['horarios']);
      _selectedOption = widget.medicacao!['selectedOption'];
      _selectedDays = List<String>.from(widget.medicacao!['selectedDays']);
      _imagemPath = widget.medicacao!['imagemPath'];
    } else {
      _nomeController = TextEditingController();
      _quantidadeController = TextEditingController();
      _numeroAplicacoesController = TextEditingController();
      _horarios = [];
      _selectedDays = [];
    }
  }

  void _salvarMedicacao() {
    final novaMedicacao = {
      'nomeMedicacao': _nomeController.text,
      'quantidade': _quantidadeController.text,
      'numeroAplicacoes': int.tryParse(_numeroAplicacoesController.text) ?? 1,
      'horarios': _horarios,
      'selectedOption': _selectedOption,
      'selectedDays': _selectedDays,
      'imagemPath': _imagemPath ?? '',
    };

    Navigator.pop(context, novaMedicacao);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.corCinzaClaro,
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar Medicação' : 'Cadastrar Medicação'),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: 'Nome da Medicação'),
            ),
            TextField(
              controller: _quantidadeController,
              decoration: const InputDecoration(labelText: 'Quantidade'),
            ),
            TextField(
              controller: _numeroAplicacoesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Número de Aplicações por Dia'),
            ),
            const SizedBox(height: 20),
            const Text('Horários:'),
            for (int i = 0; i < _horarios.length; i++)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: _horarios[i],
                      decoration: const InputDecoration(labelText: 'Horário (ex: 08:00)'),
                      onChanged: (value) {
                        _horarios[i] = value;
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        _horarios.removeAt(i);
                      });
                    },
                  ),
                ],
              ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _horarios.add('');
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Adicionar Horário'),
            ),
            const SizedBox(height: 30),
            BotaoPersonalizado(
              widget.isEditing ? 'Atualizar' : 'Cadastrar',
              AppColors.corBranco,
              AppColors.corAzulClaro,
              Icons.save,
              null,
              300,
              _salvarMedicacao,
            ),
          ],
        ),
      ),
    );
  }
}
