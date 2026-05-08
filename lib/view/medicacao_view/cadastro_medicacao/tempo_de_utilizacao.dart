import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/medicacao_view/cadastro_medicacao/selecao_periodo.dart';

class TempoUtilizacaoScreen extends StatefulWidget {
  final String nomeMedicacao;
  final File imagemMedicacao;
  final String tipoMedicacao;
  final String quantidade;
  final int numeroAplicacoes;
  final List<String> horarios;

  const TempoUtilizacaoScreen({
    super.key,
    required this.nomeMedicacao,
    required this.imagemMedicacao,
    required this.tipoMedicacao,
    required this.quantidade,
    required this.numeroAplicacoes,
    required this.horarios,
  });

  @override
  State<TempoUtilizacaoScreen> createState() => _TempoUtilizacaoScreenState();
}

class _TempoUtilizacaoScreenState extends State<TempoUtilizacaoScreen> {
  String? _selectedOption = "Todos os dias"; // Definindo opção padrão
  final List<String> _selectedDays = [
    "Domingo",
    "Segunda",
    "Terça",
    "Quarta",
    "Quinta",
    "Sexta",
    "Sábado"
  ];

  final List<String> _weekDays = [
    "Domingo",
    "Segunda",
    "Terça",
    "Quarta",
    "Quinta",
    "Sexta",
    "Sábado"
  ];

  bool _validateSelection() {
    if (_selectedOption == null) {
      return false;
    }
    if (_selectedOption == "Outro" && _selectedDays.isEmpty) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Medicação',
          'assets/images/medicacoes.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Tempo de utilização:",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Divider(color: AppColors.corPreto),
            ListTile(
              leading: Radio<String>(
                value: "Todos os dias",
                groupValue: _selectedOption,
                onChanged: (value) {
                  setState(() {
                    _selectedOption = value;
                    _selectedDays.clear();
                    for (String day in _weekDays) {
                      _selectedDays.add(day);
                    }
                  });
                },
              ),
              title: const Text(
                "Todos os dias",
                style: TextStyle(fontSize: 24),
              ),
            ),
            ListTile(
              leading: Radio<String>(
                value: "Outro",
                groupValue: _selectedOption,
                onChanged: (value) {
                  setState(() {
                    _selectedOption = value;
                    _selectedDays.clear();
                  });
                },
              ),
              title: const Text(
                "Outro, selecione:",
                style: TextStyle(fontSize: 24),
              ),
            ),
            if (_selectedOption == "Outro") ...[
              const SizedBox(height: 16),
              Center(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _weekDays.map((day) {
                    final isSelected = _selectedDays.contains(day);
                    return SizedBox(
                      width: 120, // Largura fixa para alinhamento
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Center(
                          child: Text(
                            day,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedDays.add(day);
                            } else {
                              _selectedDays.remove(day);
                            }
                          });
                        },
                        selectedColor: AppColors.corAzul,
                        backgroundColor: AppColors.corCinzaVariacao1,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.corBranco
                              : AppColors.corPreto,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const Spacer(),
            const Divider(color: AppColors.corPreto),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BotaoPersonalizado(
                  "Cancelar",
                  AppColors.corBranco,
                  AppColors.corVermelha,
                  null,
                  Icons.cancel,
                  160,
                  () {},
                ),
                BotaoPersonalizado(
                  "Avançar",
                  AppColors.corBranco,
                  AppColors.corAzulClaro,
                  null,
                  Icons.arrow_forward,
                  160,
                  () {
                    if (_validateSelection()) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SelecaoPeriodoScreen(
                            nomeMedicacao: widget.nomeMedicacao,
                            imagemMedicacao: widget.imagemMedicacao,
                            tipoMedicacao: widget.tipoMedicacao,
                            quantidade: widget.quantidade,
                            numeroAplicacoes: widget.numeroAplicacoes,
                            horarios: widget.horarios,
                            selectedOption: _selectedOption!,
                            selectedDays: _selectedDays,
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text("Selecione uma opção antes de avançar."),
                          backgroundColor: AppColors.corVermelha,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
