import 'dart:io';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/medicacao_view/cadastro_medicacao/dosagem_medicacao.dart';

class TipoMedicacaoScreen extends StatefulWidget {
  final String nomeMedicacao;
  final File imagemMedicacao;
  
  const TipoMedicacaoScreen({super.key, required this.nomeMedicacao, required this.imagemMedicacao});

  @override
  State<TipoMedicacaoScreen> createState() => _TipoMedicacaoScreenState();
}

class _TipoMedicacaoScreenState extends State<TipoMedicacaoScreen> {
  String? _selectedMedicacao = "Comprimido";  // Definindo a primeira opção como padrão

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
              "Tipo da medicação:",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Divider(color: AppColors.corPreto),
            _buildMedicacaoOption(
              "Comprimido",
              "assets/images/icons/comprimido.png",
              "Comprimido",
            ),
            _buildMedicacaoOption(
              "Injetável",
              "assets/images/icons/injetavel.png",
              "Injetável",
            ),
            _buildMedicacaoOption(
              "Xarope",
              "assets/images/icons/xarope.png",
              "Xarope",
            ),
            _buildMedicacaoOption(
              "Creme",
              "assets/images/icons/creme.png",
              "Creme",
            ),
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
                  () {
                    Navigator.pop(context);
                  },
                ),
                BotaoPersonalizado(
                  "Avançar",
                  AppColors.corBranco,
                  AppColors.corAzulClaro,
                  null,
                  Icons.arrow_forward,
                  160,
                  _avancarParaProximaTela,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicacaoOption(String label, String iconPath, String value) {
    return ListTile(
      leading: Radio<String>(
        value: value,
        groupValue: _selectedMedicacao,
        onChanged: (newValue) {
          setState(() {
            _selectedMedicacao = newValue;
          });
        },
      ),
      title: Row(
        children: [
          Image.asset(
            iconPath,
            height: 32,
            width: 32,
          ),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(fontSize: 28)),
        ],
      ),
    );
  }

  void _avancarParaProximaTela() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EscolhaMedicacaoScreen(
          nomeMedicacao: widget.nomeMedicacao,
          imagemMedicacao: widget.imagemMedicacao,
          tipoMedicacao: _selectedMedicacao!,
        ),
      ),
    );
  }
}
