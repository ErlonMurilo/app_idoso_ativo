import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/jogoDasImagens/jogoDasImagensController.dart';
import 'package:idoso_ativo/model/jogosModel/jogoDasImagens/imagens.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:path_provider/path_provider.dart';

class JogoDasImagensView extends StatefulWidget {
  final int indexListaQuestao;
  final JogoDasImagensController jogoDasImagensController;

  const JogoDasImagensView(
      {required this.indexListaQuestao,
      required this.jogoDasImagensController,
      super.key});

  @override
  State<JogoDasImagensView> createState() => _JogoDasImagensViewState();
}

class _JogoDasImagensViewState extends State<JogoDasImagensView> {
  List<QuestaoImagens> questaoSelecionada = [];
  int _indiceAtual = 0;
  int _pontuacao = 0;
  List<int> _indicesEmbaralhados = [];
  int? _indiceSelecionado;
  bool _mostrarFeedback = false;

  @override
  void initState() {
    super.initState();
    selecionarQuestao();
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

    int index = desafios.indexWhere((d) => d['descricao'].contains('jogo de relacionar imagens'));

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
  

  void selecionarQuestao() {
    final random = Random();
    List<QuestaoImagens> todasQuestoes = widget
        .jogoDasImagensController.listaFases[widget.indexListaQuestao].imagens;
    questaoSelecionada = (todasQuestoes..shuffle(random)).take(10).toList();
    _embaralharOpcoes();
  }

  void _embaralharOpcoes() {
    QuestaoImagens questaoAtual = questaoSelecionada[_indiceAtual];
    _indicesEmbaralhados = List.generate(questaoAtual.opcoes.length, (i) => i);
    _indicesEmbaralhados.shuffle();
  }

  void _responder(int indiceSelecionado) {
    setState(() {
      _indiceSelecionado = indiceSelecionado;
      _mostrarFeedback = true;
    });

    bool respostaCorreta = _indicesEmbaralhados[indiceSelecionado] ==
        questaoSelecionada[_indiceAtual].respostaCorreta;

    if (respostaCorreta) {
      _pontuacao++;
    }

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _mostrarFeedback = false;
        _indiceSelecionado = null;
        if (_indiceAtual < questaoSelecionada.length - 1) {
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
    int totalQuestoes = questaoSelecionada.length;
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
    int pontuacaoAtual = widget.jogoDasImagensController
        .listaFases[widget.indexListaQuestao].pontuacao;

    if (pontuacaoFase > pontuacaoAtual) {
      // Atualiza a pontuação na fase apenas se for maior
      widget.jogoDasImagensController.listaFases[widget.indexListaQuestao]
          .pontuacao = pontuacaoFase;

      widget.jogoDasImagensController.atualizarPontuacao(
          widget.jogoDasImagensController.listaFases[widget.indexListaQuestao]
              .numeroFase,
          pontuacaoFase);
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
                Navigator.pop(context); // Fecha o diálogo
                Navigator.pop(context); // Volta para a tela anterior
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
    if (questaoSelecionada.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leadingWidth: double.infinity,
          leading: AppbarCustomizado(
            'Jogo das Imagens',
            'assets/images/relacionar.png',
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

    QuestaoImagens questaoAtual = questaoSelecionada[_indiceAtual];

    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Jogo das Imagens',
          'assets/images/relacionar.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Associe a imagem correta',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: questaoAtual.enunciado.length > 1
                    ? Wrap(
                        spacing: 8.0, // Espaço horizontal entre as imagens
                        runSpacing:
                            8.0, // Espaço vertical entre as linhas de imagens
                        alignment: WrapAlignment.center,
                        children: questaoAtual.enunciado.map((imagem) {
                          return Image.asset(
                            imagem,
                            width:
                                150, // Ajuste para exibir imagens de tamanho consistente
                            height: 150,
                            fit: BoxFit.contain,
                          );
                        }).toList(),
                      )
                    : Image.asset(
                        questaoAtual.enunciado[0],
                        fit: BoxFit.contain,
                      ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              flex: 2,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Define duas colunas para as opções
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1, // Mantém o quadrado para as imagens
                ),
                itemCount: questaoAtual.opcoes.length,
                itemBuilder: (context, index) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: _mostrarFeedback
                          ? (_indiceSelecionado == index
                              ? (_indicesEmbaralhados[index] ==
                                      questaoAtual.respostaCorreta
                                  ? AppColors.corVerde
                                  : AppColors.corVermelha) // Vermelho se errada
                              : (_indicesEmbaralhados[index] ==
                                      questaoAtual.respostaCorreta
                                  ? AppColors.corVerde // Verde se correta
                                  : AppColors
                                      .corCinza)) // Cinza se não foi nem correta nem selecionada
                          : AppColors.corAzul, // Cor padrão antes de qualquer interação
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => _responder(index),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        questaoAtual.opcoes[_indicesEmbaralhados[index]],
                        width:
                                150, // Ajuste para exibir imagens de tamanho consistente
                            height: 150,
                        fit: BoxFit.cover, // Ajuste para preencher completamente o botão
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
