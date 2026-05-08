import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/medicacao_view/cadastro_medicacao/tempo_de_utilizacao.dart';

class HorarioAplicacaoScreen extends StatefulWidget {
  final String nomeMedicacao;
  final File imagemMedicacao;
  final String tipoMedicacao;
  final String quantidade;
  final int numeroAplicacoes;

  const HorarioAplicacaoScreen(
      {super.key,
      required this.nomeMedicacao,
      required this.imagemMedicacao,
      required this.tipoMedicacao,
      required this.quantidade,
      required this.numeroAplicacoes});

  @override
  State<HorarioAplicacaoScreen> createState() => _HorarioAplicacaoScreenState();
}

class _HorarioAplicacaoScreenState extends State<HorarioAplicacaoScreen> {
  final TextEditingController _horaController = TextEditingController();
  final TextEditingController _minutoController = TextEditingController();
  String _horaError = "";
  String _minutoError = "";
  List<String> horarios = [];

  @override
  void dispose() {
    _horaController.dispose();
    _minutoController.dispose();
    super.dispose();
  }

  void _calculateSchedules() {
    int hora = int.parse(_horaController.text);
    int minuto = int.parse(_minutoController.text);
    int intervalo = (24 ~/ widget.numeroAplicacoes);

    horarios.clear();
    for (int i = 0; i < widget.numeroAplicacoes; i++) {
      horarios.add("${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}");
      hora = (hora + intervalo) % 24;
    }
  }

  void _validateAndSubmit() {
    bool isValid = true;

    if (_horaController.text.isEmpty ||
        int.tryParse(_horaController.text) == null ||
        int.parse(_horaController.text) < 0 ||
        int.parse(_horaController.text) > 23) {
      setState(() {
        _horaError = "Hora inválida. Deve ser entre 00 e 23.";
      });
      isValid = false;
    } else {
      setState(() {
        _horaError = "";
      });
    }

    if (_minutoController.text.isEmpty ||
        int.tryParse(_minutoController.text) == null ||
        int.parse(_minutoController.text) < 0 ||
        int.parse(_minutoController.text) > 59) {
      setState(() {
        _minutoError = "Minuto inválido. Deve ser entre 00 e 59.";
      });
      isValid = false;
    } else {
      setState(() {
        _minutoError = "";
      });
    }

    if (isValid) {
      _calculateSchedules();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TempoUtilizacaoScreen(nomeMedicacao: widget.nomeMedicacao,
                              imagemMedicacao: widget.imagemMedicacao,
                              tipoMedicacao: widget.tipoMedicacao,
                              quantidade: widget.quantidade,
                              numeroAplicacoes: widget.numeroAplicacoes,
                              horarios: horarios),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Horário da primeira aplicação:",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Divider(color: AppColors.corPreto),
            const SizedBox(height: 20),
            Row(
              children: [
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _horaController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Hora",
                      border: const OutlineInputBorder(),
                      errorText: _horaError.isEmpty ? null : _horaError,
                    ),
                    maxLength: 2,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _minutoController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Minuto",
                      border: const OutlineInputBorder(),
                      errorText: _minutoError.isEmpty ? null : _minutoError,
                    ),
                    maxLength: 2,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Divider(
              color: AppColors.corPreto,
            ),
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
                const SizedBox(width: 10),
                BotaoPersonalizado(
                  "Avançar",
                  AppColors.corBranco,
                  AppColors.corAzulClaro,
                  null,
                  Icons.arrow_forward,
                  160,
                  () {
                    _validateAndSubmit();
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
