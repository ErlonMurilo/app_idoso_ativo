import 'dart:io';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/medicacao_view/cadastro_medicacao/tela_aplicacao_diaria.dart';

class EscolhaMedicacaoScreen extends StatefulWidget {
  final String nomeMedicacao;
  final File imagemMedicacao;
  final String tipoMedicacao;

  const EscolhaMedicacaoScreen({
    super.key,
    required this.nomeMedicacao,
    required this.imagemMedicacao,
    required this.tipoMedicacao,
  });

  @override
  EscolhaMedicacaoScreenState createState() => EscolhaMedicacaoScreenState();
}

class EscolhaMedicacaoScreenState extends State<EscolhaMedicacaoScreen> {
  String? _opcaoSelecionada;
  final TextEditingController _mlController = TextEditingController();

  // Definição das opções de medicação com base no tipo
  List<String> opcoes = [];
  bool permiteEntradaManual = false;

  @override
  void initState() {
    super.initState();

    switch (widget.tipoMedicacao) {
      case "Comprimido":
        opcoes = [
          "½ Comprimido",
          "1 Comprimido",
          "2 Comprimidos",
          "3 Comprimidos"
        ];
        break;
      case "Xarope":
        opcoes = ["5 mL", "10 mL", "15 mL", "Outro"];
        permiteEntradaManual = true;
        break;
      case "Injetável":
        opcoes = ["0,5 mL", "1 mL", "2 mL", "Outro"];
        permiteEntradaManual = true;
        break;
      case "Creme":
        opcoes = [
          "1 cm de aplicação",
          "2 cm de aplicação",
          "5 cm de aplicação"
        ];
        break;
    }

    // Seleciona a primeira opção por padrão
    _opcaoSelecionada = opcoes.isNotEmpty ? opcoes.first : null;
  }

  @override
  void dispose() {
    _mlController.dispose();
    super.dispose();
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Quantidade da aplicação:",
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const Divider(color: AppColors.corPreto),
            const SizedBox(height: 20),
            ...opcoes.map((opcao) => RadioListTile(
                  title: Text(opcao, style: const TextStyle(fontSize: 20)),
                  value: opcao,
                  groupValue: _opcaoSelecionada,
                  onChanged: (value) {
                    setState(() {
                      _opcaoSelecionada = value.toString();
                    });
                  },
                )),
            if (permiteEntradaManual && _opcaoSelecionada == "Outro")
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Digite a quantidade em mL:",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _mlController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "mL",
                    ),
                  ),
                ],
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
                const SizedBox(width: 10), // Espaço entre os botões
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

  void _avancarParaProximaTela() {
    // Validação caso a opção "Outro" esteja selecionada e o campo esteja vazio
    if (_opcaoSelecionada == "Outro" && _mlController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, informe a quantidade em mL")),
      );
      return;
    }

    // Define a quantidade final a ser passada para a próxima tela
    String quantidadeFinal =
        _opcaoSelecionada == "Outro" ? "${_mlController.text} mL" : _opcaoSelecionada!;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CadastroAplicacaoDiaria(
          nomeMedicacao: widget.nomeMedicacao,
          imagemMedicacao: widget.imagemMedicacao,
          tipoMedicacao: widget.tipoMedicacao,
          quantidade: quantidadeFinal,
        ),
      ),
    );
  }
}
