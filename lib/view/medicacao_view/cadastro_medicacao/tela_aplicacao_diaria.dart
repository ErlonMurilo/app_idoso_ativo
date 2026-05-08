import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/medicacao_view/cadastro_medicacao/horario_aplicacao.dart';

class CadastroAplicacaoDiaria extends StatefulWidget {
  final String nomeMedicacao;
  final File imagemMedicacao;
  final String tipoMedicacao;
  final String quantidade;

  const CadastroAplicacaoDiaria({
    super.key,
    required this.nomeMedicacao,
    required this.imagemMedicacao,
    required this.tipoMedicacao,
    required this.quantidade,
  });

  @override
  CadastroAplicacaoDiariaState createState() => CadastroAplicacaoDiariaState();
}

class CadastroAplicacaoDiariaState extends State<CadastroAplicacaoDiaria> {
  int? _selectedOption = 1;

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
              "Aplicação diária:",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Divider(
              color: AppColors.corPreto,
            ),
            const SizedBox(height: 16),
            RadioListTile<int>(
              value: 1,
              groupValue: _selectedOption,
              onChanged: (value) {
                setState(() {
                  _selectedOption = value;
                });
              },
              title: const Text("1 vez ao dia", style: TextStyle(fontSize: 28)),
            ),
            RadioListTile<int>(
              value: 2,
              groupValue: _selectedOption,
              onChanged: (value) {
                setState(() {
                  _selectedOption = value;
                });
              },
              title:
                  const Text("2 vezes ao dia", style: TextStyle(fontSize: 28)),
            ),
            RadioListTile<int>(
              value: 3,
              groupValue: _selectedOption,
              onChanged: (value) {
                setState(() {
                  _selectedOption = value;
                });
              },
              title:
                  const Text("3 vezes ao dia", style: TextStyle(fontSize: 28)),
            ),
            RadioListTile<int>(
              value: 4,
              groupValue: _selectedOption,
              onChanged: (value) {
                setState(() {
                  _selectedOption = value;
                });
              },
              title:
                  const Text("4 vezes ao dia", style: TextStyle(fontSize: 28)),
            ),
            const Spacer(),
            const Divider(
              color: AppColors.corPreto,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BotaoPersonalizado("Cancelar ", AppColors.corBranco,
                    AppColors.corVermelha, null, Icons.cancel, 160, () {}),
                BotaoPersonalizado("Avançar ", AppColors.corBranco,
                    AppColors.corAzulClaro, null, Icons.arrow_forward, 160, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => HorarioAplicacaoScreen(
                              nomeMedicacao: widget.nomeMedicacao,
                              imagemMedicacao: widget.imagemMedicacao,
                              tipoMedicacao: widget.tipoMedicacao,
                              quantidade: widget.quantidade,
                              numeroAplicacoes: _selectedOption!,
                            )),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
