import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/quizController/quizController.dart';
import 'package:idoso_ativo/model/jogosModel/quiz/pergunta.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:path_provider/path_provider.dart';

class QuizView extends StatefulWidget {
  final int indexListaPerguntas;
  final QuizController quizController;

  const QuizView(
      {required this.indexListaPerguntas,
      required this.quizController,
      super.key});

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  List<Pergunta> _perguntasSelecionadas = [];
  int _indiceAtual = 0;
  int _pontuacao = 0;
  List<int> _indicesEmbaralhados = [];
  int? _indiceSelecionado;
  bool _mostrarFeedback = false;

  @override
  void initState() {
    super.initState();
    _selecionarPerguntas();
    _marcarDesafioComoConcluido();
  }

  Future<void> _marcarDesafioComoConcluido() async {
  final dir = await getExternalStorageDirectory();
  if (dir == null) return;

  final caminhoDesafios = File('${dir.path}/desafiosDiarios.json');
  final caminhoPerfil = File('${dir.path}/perfil_idoso/dados_perfil.json');

  if (await caminhoDesafios.exists()) {
    final desafiosJson = jsonDecode(await caminhoDesafios.readAsString());
    List<dynamic> desafios = desafiosJson['desafios'];
    String ultimaAtualizacao = desafiosJson['ultimaAtualizacao'] ?? DateTime.now().toString();

    int index = desafios.indexWhere((d) => d['descricao'].contains('quiz'));

    if (index != -1) {
      desafios.removeAt(index);
      await caminhoDesafios.writeAsString(jsonEncode({
        'ultimaAtualizacao': ultimaAtualizacao, // Mantém a data da última atualização
        'desafios': desafios
      }));

      if (await caminhoPerfil.exists()) {
        final perfilJson = jsonDecode(await caminhoPerfil.readAsString());
        perfilJson['pontuacao'] = (perfilJson['pontuacao'] ?? 0) + 10;
        await caminhoPerfil.writeAsString(jsonEncode(perfilJson));
      }
    }
  }
}

  void _selecionarPerguntas() {
    final random = Random();
    List<Pergunta> todasPerguntas =
        widget.quizController.listaFases[widget.indexListaPerguntas].perguntas;
    _perguntasSelecionadas =
        (todasPerguntas..shuffle(random)).take(10).toList();
    _embaralharOpcoes();
  }

  void _embaralharOpcoes() {
    Pergunta perguntaAtual = _perguntasSelecionadas[_indiceAtual];
    _indicesEmbaralhados = List.generate(perguntaAtual.opcoes.length, (i) => i);
    _indicesEmbaralhados.shuffle();
  }

  void _responder(int indiceSelecionado) {
    setState(() {
      _indiceSelecionado = indiceSelecionado;
      _mostrarFeedback = true;
    });

    bool respostaCorreta = _indicesEmbaralhados[indiceSelecionado] ==
        _perguntasSelecionadas[_indiceAtual].respostaCorreta;

    if (respostaCorreta) {
      _pontuacao++;
    }

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _mostrarFeedback = false;
        _indiceSelecionado = null;
        if (_indiceAtual < _perguntasSelecionadas.length - 1) {
          _indiceAtual++;
          _embaralharOpcoes();
        } else {
          _mostrarResultado();
        }
      });
    });
  }

  void _mostrarResultado() {
    // Calcula a pontuação da fase
    int totalQuestoes = _perguntasSelecionadas.length;
    int pontuacaoFase;

    if (_pontuacao == totalQuestoes) {
      pontuacaoFase = 3; // 100% de acertos
    } else if (_pontuacao > (totalQuestoes / 2).floor()) {
      pontuacaoFase = 2; // Mais de 50% de acertos
    } else if (_pontuacao > 0) {
      pontuacaoFase = 1; // Entre 1 e 50% de acertos
    } else {
      pontuacaoFase = 0; // Nenhum acerto
    }

    // Verifica se a nova pontuação é maior que a anterior
    int pontuacaoAtual =
        widget.quizController.listaFases[widget.indexListaPerguntas].pontuacao;
        
    if (pontuacaoFase > pontuacaoAtual) {
      // Atualiza a pontuação na fase apenas se for maior
      widget.quizController.listaFases[widget.indexListaPerguntas].pontuacao =
          pontuacaoFase;

      widget.quizController
          .atualizarPontuacao(widget.quizController.listaFases[widget.indexListaPerguntas].numeroFase, pontuacaoFase);
    }

    // Exibe o resultado
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Fim do Quiz!'),
          content: Text(
            'Você acertou $_pontuacao de $totalQuestoes questões.\n\n'
            'Pontuação da fase: $pontuacaoFase estrelas.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Fecha o diálogo
                Navigator.of(context).pop(); // Volta para a tela anterior
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_perguntasSelecionadas.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leadingWidth: double.infinity,
          leading: AppbarCustomizado(
            'Quiz',
            'assets/images/interrogacao.png',
            () {
              Navigator.pop(context);
            },
          ),
          backgroundColor: AppColors.corAzul,
        ),
        body: Container(
          margin: const EdgeInsets.all(20),
          color: AppColors.corCinzaClaro,
          child: const Center(
            child: Text(
              'Não foi possível iniciar o jogo',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.corAzul, fontSize: 22),
            ),
          ),
        ),
      );
    }

    Pergunta perguntaAtual = _perguntasSelecionadas[_indiceAtual];

    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading:
            AppbarCustomizado('Quiz', 'assets/images/interrogacao.png', () {
          Navigator.pop(context);
        }),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Text(
              'Questão ${_indiceAtual + 1}/${_perguntasSelecionadas.length}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
            const Spacer(),
            Text(
              perguntaAtual.enunciado,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ...List.generate(
              perguntaAtual.opcoes.length,
              (index) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: AppColors.corBranco,
                      backgroundColor: _mostrarFeedback
                          ? // Se for a questão selecionada
                          (_indiceSelecionado == index
                              ? (_indicesEmbaralhados[index] ==
                                      perguntaAtual.respostaCorreta
                                  ? AppColors.corVerde
                                  : AppColors.corVermelha) // Vermelho se errada
                              : (_indicesEmbaralhados[index] ==
                                      perguntaAtual.respostaCorreta
                                  ? AppColors.corVerde // Verde se correta
                                  : AppColors
                                      .corCinza)) // Cinza se não foi nem correta nem selecionada
                          : AppColors
                              .corAzul, // Cor padrão antes de qualquer interação
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () =>
                        _responder(index), // Botões continuam habilitados
                    child: Text(
                      perguntaAtual.opcoes[_indicesEmbaralhados[index]],
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
