import 'dart:convert';
import 'dart:io';
import 'package:intl/intl.dart';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:idoso_ativo/appColors.dart';

class RelatorioQuestionariosView extends StatefulWidget {
  const RelatorioQuestionariosView({super.key});

  @override
  RelatorioQuestionariosViewState createState() =>
      RelatorioQuestionariosViewState();
}

class RelatorioQuestionariosViewState
    extends State<RelatorioQuestionariosView> {
  List<Map<String, dynamic>> _questionarios = [];
  bool _nenhumQuestionario = false;

  @override
  void initState() {
    super.initState();
    _carregarQuestionarios();
  }

  Future<void> _carregarQuestionarios() async {
    try {
      final directory = await getExternalStorageDirectory();
      if (directory == null) return;

      final file = File(
          '${directory.path}/relatorios/questionariosComoEstou/respostas_questionario.json');
      if (!await file.exists()) {
        setState(() {
          _nenhumQuestionario = true;
        });
        return;
      }

      final conteudo = await file.readAsString();
      final List<dynamic> dados = jsonDecode(conteudo);

      if (dados.isEmpty) {
        setState(() {
          _nenhumQuestionario = true;
        });
        return;
      }

      List<Map<String, dynamic>> processados = [];
      for (var questionario in dados) {
        bool temProblema = false;
        String dataHora = questionario['dataHora'];
        List<dynamic> respostas = questionario['respostas'];

        for (var resposta in respostas) {
          String pergunta = resposta['pergunta'];
          String respostaDada = resposta['resposta'];

          if ((pergunta.contains("tristeza") ||
                  pergunta.contains("ansioso") ||
                  pergunta.contains("concentrar") ||
                  pergunta.contains("levantar") ||
                  pergunta.contains("tontura") ||
                  pergunta.contains("cansaço") ||
                  pergunta.contains("lembrar") ||
                  pergunta.contains("confuso") ||
                  pergunta.contains("falta de ar") ||
                  pergunta.contains("inchaço")) &&
              respostaDada == "Sim") {
            temProblema = true;
          }
          if ((pergunta.contains("alimentar") || pergunta.contains("água")) &&
              respostaDada == "Não") {
            temProblema = true;
          }
        }

        processados.add({
          'dataHora': DateTime.parse(dataHora),
          'respostas': respostas,
          'temProblema': temProblema,
        });
      }

      processados.sort((a, b) => b['dataHora'].compareTo(a['dataHora']));

      setState(() {
        _questionarios = processados;
        _nenhumQuestionario = _questionarios.isEmpty;
      });
    } catch (e) {
      print("Erro ao carregar questionários: $e");
      setState(() {
        _nenhumQuestionario = true;
      });
    }
  }

  void _exibirDetalhes(Map<String, dynamic> questionario) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Detalhes do Questionário"),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: questionario['respostas'].map<Widget>((resposta) {
                bool problema = (resposta['pergunta'].contains("tristeza") ||
                            resposta['pergunta'].contains("ansioso") ||
                            resposta['pergunta'].contains("concentrar") ||
                            resposta['pergunta'].contains("levantar") ||
                            resposta['pergunta'].contains("tontura") ||
                            resposta['pergunta'].contains("cansaço") ||
                            resposta['pergunta'].contains("lembrar") ||
                            resposta['pergunta'].contains("confuso") ||
                            resposta['pergunta'].contains("falta de ar") ||
                            resposta['pergunta'].contains("inchaço")) &&
                        resposta['resposta'] == "Sim" ||
                    (resposta['pergunta'].contains("alimentar") ||
                            resposta['pergunta'].contains("água")) &&
                        resposta['resposta'] == "Não" ||
                    (resposta['pergunta'].contains("noite") &&
                            resposta['resposta'] == "Ruim" ||
                        resposta['resposta'] == "Muito ruim") ||
                    (resposta['pergunta'].contains("dor") &&
                            resposta['resposta'] == "Cabeça" ||
                        resposta['resposta'] == "Costas" ||
                        resposta['resposta'] == "Pernas" ||
                        resposta['resposta'] == "Outra parte do corpo");
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(
                          color: problema ? Colors.red : Colors.black,
                          fontWeight: FontWeight.normal),
                      children: [
                        TextSpan(text: "${resposta['pergunta']}\nResposta: "),
                        TextSpan(
                          text: resposta['resposta'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Fechar"),
            ),
          ],
        );
      },
    );
  }

  String formatarData(DateTime dateTime) {
    try {
      return DateFormat("dd/MM/yyyy 'às' HH:mm").format(dateTime);
    } catch (e) {
      return "Data inválida";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Relatórios',
          'assets/images/estetoscopio.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _nenhumQuestionario
            ? const Center(
                child: Text(
                  "Nenhum questionário encontrado.",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExpansionTile(
                      initiallyExpanded: true,
                      title: const Text("Questionários com problemas",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      children: _questionarios
                              .where((q) => q['temProblema'])
                              .isEmpty
                          ? [
                              const Padding(
                                  padding: EdgeInsets.fromLTRB(0, 0, 0, 16.0),
                                  child: Text(
                                      "Nenhum questionário com problemas encontrado."))
                            ]
                          : _questionarios
                              .where((q) => q['temProblema'])
                              .map((q) => _buildQuestionarioTile(q, true))
                              .toList(),
                    ),
                    const SizedBox(height: 10),
                    ExpansionTile(
                      title: const Text("Todos os questionários",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      initiallyExpanded: false, // Mantém essa seção fechada
                      children: _questionarios
                          .map((q) => _buildQuestionarioTile(q, false))
                          .toList(),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildQuestionarioTile(
      Map<String, dynamic> questionario, bool destaque) {
    return GestureDetector(
      onTap: () => _exibirDetalhes(questionario),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: destaque ? Colors.red[200] : Colors.grey[300],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Data: ${formatarData(questionario['dataHora'])}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
                "Problemas detectados: ${questionario['temProblema'] ? 'Sim 🚨' : 'Não'}"),
          ],
        ),
      ),
    );
  }
}
