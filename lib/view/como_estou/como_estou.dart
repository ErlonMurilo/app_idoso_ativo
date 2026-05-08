import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/model/como_estou/pergunta.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';

class QuestionarioView extends StatefulWidget {
  final List<PerguntaQuestionario> listaQuestionario;

  const QuestionarioView({required this.listaQuestionario, super.key});

  @override
  QuestionarioViewState createState() => QuestionarioViewState();
}

class QuestionarioViewState extends State<QuestionarioView> {
  int _paginaAtual = 0;

  Map<int, String?> respostas = {}; // Armazenar as respostas
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    // Inicializando o PageController
    _pageController = PageController();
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

    int index = desafios.indexWhere((d) => d['descricao'].contains('Responda'));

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

  @override
  void dispose() {
    // Dispose do PageController quando a tela for removida
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Como estou?',
          'assets/images/estetoscopio.png',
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
            Text(
              'Questão ${_paginaAtual + 1}/${widget.listaQuestionario.length}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
            const Divider(color: AppColors.corPreto),
            Expanded(
              child: PageView.builder(
                itemCount: widget.listaQuestionario.length,
                controller: _pageController,
                physics:
                    const NeverScrollableScrollPhysics(), // Desabilitar o scroll
                onPageChanged: (index) {
                  setState(() {
                    _paginaAtual = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildPergunta(widget.listaQuestionario[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _paginaAtual > 0
                      ? BotaoPersonalizado(
                          'Anterior',
                          AppColors.corBranco,
                          AppColors.corAzulClaro,
                          (Icons.arrow_back_outlined),
                          null,
                          150,
                          () {
                            setState(() {
                              _paginaAtual--;
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.ease,
                              );
                            });
                          },
                        )
                      : Container(),
                  BotaoPersonalizado(
                    _paginaAtual < widget.listaQuestionario.length - 1
                        ? 'Próxima'
                        : 'Finalizar',
                    _paginaAtual < widget.listaQuestionario.length - 1
                        ? AppColors.corBranco
                        : AppColors.corAzul,
                    _paginaAtual < widget.listaQuestionario.length - 1
                        ? AppColors.corAzulClaro
                        : AppColors.corAmarelo,
                    null,
                    _paginaAtual < widget.listaQuestionario.length - 1
                        ? Icons.arrow_forward_outlined
                        : null,
                    150,
                    () {
                      // Verificar se a pergunta foi respondida antes de passar
                      if (_paginaAtual < widget.listaQuestionario.length - 1) {
                        if (respostas[
                                widget.listaQuestionario[_paginaAtual].id] !=
                            null) {
                          setState(() {
                            _paginaAtual++;
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.ease,
                            );
                          });
                        } else {
                          // Exibir alerta se a pergunta não foi respondida
                          _mostrarAlerta('Por favor, responda a pergunta.');
                        }
                      } else {
                        // Finalizar questionário
                        _finalizarQuestionario();
                        _marcarDesafioComoConcluido();
                      }
                    },
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPergunta(PerguntaQuestionario pergunta) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.corCinzaVariacao1,) ,
          
            child: Text(
              pergunta.pergunta,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.justify,
            ),
          ),
          const SizedBox(height: 16),
          ...pergunta.opcoes.map((opcao) {
            return RadioListTile<String>(
              title: Text(opcao,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              value: opcao,
              groupValue: respostas[pergunta.id],
              onChanged: (valor) {
                setState(() {
                  respostas[pergunta.id] = valor;
                });
              },
            );
          }),
          const Spacer(),
        ],
      ),
    );
  }

  Future<void> _finalizarQuestionario() async {
    // Estrutura do JSON para armazenar as respostas
    final respostasJson = {
      'dataHora': DateTime.now().toIso8601String(),
      'respostas': [
        for (var pergunta in widget.listaQuestionario)
          {
            'pergunta': pergunta.pergunta,
            'resposta': respostas[pergunta.id],
          }
      ],
    };

    try {
      // Obtém o diretório de armazenamento externo
      final directory = await getExternalStorageDirectory();
      if (directory == null) return;

      // Caminho completo para a pasta "relatorios/questionariosComoEstou"
      final relatoriosDirectory = Directory('${directory.path}/relatorios/questionariosComoEstou');
      
      // Verifica se a pasta existe, se não, cria
      if (!await relatoriosDirectory.exists()) {
        await relatoriosDirectory.create(recursive: true);
      }

      // Caminho para o arquivo JSON único (vai manter todos os dados)
      final file = File('${relatoriosDirectory.path}/respostas_questionario.json');
      
      // Se o arquivo já existir, lê os dados anteriores
      List<dynamic> dadosExistentes = [];
      if (await file.exists()) {
        final conteudo = await file.readAsString();
        dadosExistentes = jsonDecode(conteudo);
      }
      
      // Adiciona os novos dados às respostas existentes
      dadosExistentes.add(respostasJson);
      
      // Salva todos os dados (antigos + novos)
      await file.writeAsString(jsonEncode(dadosExistentes), mode: FileMode.write);

      // Exibe uma mensagem de sucesso
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Questionário finalizado e salvo com sucesso!")),
      );
      
      print('Arquivo salvo em: ${file.path}');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao salvar o questionário: $e")),
      );
    }

    // Exibir uma mensagem ou redirecionar para outra tela
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Questionário Finalizado'),
          content: const Text('Obrigado por responder ao questionário!'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _mostrarAlerta(String mensagem) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Aviso'),
          content: Text(mensagem),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
