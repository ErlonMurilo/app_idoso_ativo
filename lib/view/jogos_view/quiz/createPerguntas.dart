import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/telaMicrofone.dart';
import 'package:speech_to_text/speech_to_text.dart';

class CriarPerguntaIndividualScreen extends StatefulWidget {
  final int numeroDePerguntas;
  final String tipoResposta;

  const CriarPerguntaIndividualScreen({
    super.key,
    required this.numeroDePerguntas,
    required this.tipoResposta,
  });

  @override
  CriarPerguntaIndividualScreenState createState() =>
      CriarPerguntaIndividualScreenState();
}

class CriarPerguntaIndividualScreenState
    extends State<CriarPerguntaIndividualScreen> {
  List<Map<String, dynamic>> perguntasCriadas = [];
  int perguntaAtual = 0;
  bool _isListening = false;
  SpeechToText speechToText = SpeechToText();

  bool _overlayShown = false; // Controle de estado da tela de sobreposição

  final TextEditingController _perguntaController = TextEditingController();
  final List<TextEditingController> _opcaoControllers =
      List.generate(4, (_) => TextEditingController());

  @override
  void initState() {
    super.initState();
    perguntasCriadas = List.generate(
      widget.numeroDePerguntas,
      (index) => {
        'pergunta': '',
        'opcoes': [],
        'respostaCorreta': null,
      },
    );
    _atualizarCampos();
  }

  void _startListening() async {
    bool available = await speechToText.initialize();

    if (available) {
      setState(() {
        _isListening = true;
        _overlayShown = true; // Marca que a tela de sobreposição será exibida
      });

      // Abre a nova tela de sobreposição
      Navigator.push(
        context,
        PageRouteBuilder(
          opaque: false,
          barrierDismissible: false,
          pageBuilder: (_, __, ___) => const TelaMicrofone(),
        ),
      );

      speechToText.listen(
        localeId: 'pt_BR',
        onResult: (result) {
          if (mounted) {
            setState(() {
              _perguntaController.text = result.recognizedWords;
              perguntasCriadas[perguntaAtual]['pergunta'] =
                  result.recognizedWords;
              _isListening = false;
            });
          }

          // Fecha a tela de sobreposição apenas se ainda estiver aberta
          if (_overlayShown && Navigator.canPop(context)) {
            Navigator.of(context).pop();
            _overlayShown = false; // Atualiza o estado
          }
        },
      );

      // Limita o tempo de escuta
      Future.delayed(const Duration(seconds: 6), () {
        if (_isListening) {
          if (mounted) {
            setState(() {
              _isListening = false;
              speechToText.stop();
            });
          }

          // Fecha a tela de sobreposição apenas se ainda estiver aberta
          if (_overlayShown && Navigator.canPop(context)) {
            Navigator.of(context).pop();
            _overlayShown = false; // Atualiza o estado
          }
        }
      });
    } else {
      if (mounted) {
        setState(() {
          _isListening = false;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reconhecimento de voz não disponível.')),
      );
    }
  }

  void _stopListening() async {
    if (_isListening) {
      if (mounted) {
        setState(() {
          speechToText.stop();
          _isListening = false;
        });
      }

      // Fecha a tela de sobreposição, se ainda estiver aberta
      if (_overlayShown && Navigator.canPop(context)) {
        Navigator.of(context).pop();
        _overlayShown = false; // Atualiza o estado
      }
    }
  }

  void _atualizarCampos() {
    _perguntaController.text =
        perguntasCriadas[perguntaAtual]['pergunta'] ?? '';
    for (int i = 0; i < 4; i++) {
      _opcaoControllers[i].text =
          perguntasCriadas[perguntaAtual]['opcoes'].length > i
              ? perguntasCriadas[perguntaAtual]['opcoes'][i]
              : '';
    }
  }

  void _salvarPergunta() {
    perguntasCriadas[perguntaAtual]['pergunta'] = _perguntaController.text;
    perguntasCriadas[perguntaAtual]['opcoes'] =
        _opcaoControllers.map((controller) => controller.text).toList();

    if (perguntasCriadas[perguntaAtual]['pergunta'].isEmpty ||
        (widget.tipoResposta == 'Múltipla Escolha' &&
            (perguntasCriadas[perguntaAtual]['opcoes'].length < 4 ||
                perguntasCriadas[perguntaAtual]['respostaCorreta'] == null)) ||
        (widget.tipoResposta == 'Verdadeiro ou Falso' &&
            perguntasCriadas[perguntaAtual]['respostaCorreta'] == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Preencha todos os campos antes de salvar.')),
      );
      return;
    }

    if (perguntaAtual < widget.numeroDePerguntas - 1) {
      setState(() {
        perguntaAtual++;
        _atualizarCampos();
      });
    } else {
      print('Fase criada: $perguntasCriadas');
      Navigator.pop(context);
    }
  }

  void _continuarPergunta() {
    if (perguntasCriadas[perguntaAtual]['pergunta'].isEmpty ||
        (widget.tipoResposta == 'Múltipla Escolha' &&
            (perguntasCriadas[perguntaAtual]['opcoes'].length < 4 ||
                perguntasCriadas[perguntaAtual]['respostaCorreta'] == null)) ||
        (widget.tipoResposta == 'Verdadeiro ou Falso' &&
            perguntasCriadas[perguntaAtual]['respostaCorreta'] == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Preencha todos os campos antes de salvar.')),
      );
      return;
    }

    if (perguntaAtual < widget.numeroDePerguntas - 1) {
      setState(() {
        perguntaAtual++;
        _atualizarCampos();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> pergunta = perguntasCriadas[perguntaAtual];

    void startListeningForOption(int optionIndex) async {
      bool available = await speechToText.initialize();
      bool overlayShown = false; // Variável local para controlar a sobreposição

      if (available) {
        setState(() {
          _isListening = true;
          overlayShown = true; // Marca que a sobreposição será exibida
        });

        // Exibe a sobreposição
        Navigator.push(
          context,
          PageRouteBuilder(
            opaque: false,
            barrierDismissible: false,
            pageBuilder: (_, __, ___) => const TelaMicrofone(),
          ),
        );

        speechToText.listen(
          localeId: 'pt_BR',
          onResult: (result) {
            if (mounted) {
              setState(() {
                _opcaoControllers[optionIndex].text = result.recognizedWords;

                if (pergunta['opcoes'].length <= optionIndex) {
                  pergunta['opcoes'].add(result.recognizedWords);
                } else {
                  pergunta['opcoes'][optionIndex] = result.recognizedWords;
                }

                _isListening = false;
              });
            }

            // Fecha a sobreposição, se ainda estiver aberta
            if (overlayShown && Navigator.canPop(context)) {
              Navigator.of(context).pop();
              overlayShown = false; // Atualiza o estado
            }
          },
        );

        // Limita o tempo de escuta
        Future.delayed(const Duration(seconds: 6), () {
          if (_isListening) {
            setState(() {
              _isListening = false;
              speechToText.stop();
            });

            // Fecha a sobreposição, se ainda estiver aberta
            if (overlayShown && Navigator.canPop(context)) {
              Navigator.of(context).pop();
              overlayShown = false; // Atualiza o estado
            }
          }
        });
      } else {
        if (mounted) {
          setState(() {
            _isListening = false;
            speechToText.stop();
          });
        }
        print('Reconhecimento de voz não disponível');
      }
    }

    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Criar Nova Fase',
          'assets/images/jogos.png',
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
              'Questão ${perguntaAtual + 1}/${widget.numeroDePerguntas}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
            const Spacer(),

            // Aqui você exibe o campo de pergunta e o botão do microfone
            Container(
              padding: const EdgeInsets.all(
                  10),
              decoration: BoxDecoration(
                color: AppColors.corAmarelo, // Cor de fundo suave
                // borderRadius:
                //     BorderRadius.circular(10), // Bordas arredondadas
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1), // Sombra leve
                    blurRadius: 6,
                    offset: const Offset(0, 3), // Posição da sombra
                  ),
                ],
              ),
              child: const Text(
                'Digite a pergunta:',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.corAzul),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _perguntaController,
                    onChanged: (value) {
                      pergunta['pergunta'] = value;
                    },
                    style: const TextStyle(fontSize: 22),
                    decoration: InputDecoration(
                      hintText: 'Pergunta ${perguntaAtual + 1}...',
                      hintStyle: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _isListening ? _stopListening : _startListening,
                  icon: const Icon(Icons.mic, size: 30),
                ),
              ],
            ),
            const Spacer(),

            // Aqui mostra as opções de resposta se o tipo for múltipla escolha

            if (widget.tipoResposta == 'Múltipla Escolha') ...[
              // const Spacer(),

              // Aqui você exibe o campo de pergunta e o botão do microfone
              Container(
                padding: const EdgeInsets.all(
                    10), // Espaçamento interno ao redor do texto
                decoration: BoxDecoration(
                  color: AppColors.corAmarelo, // Cor de fundo suave
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1), // Sombra leve
                      blurRadius: 6,
                      offset: const Offset(0, 3), // Posição da sombra
                    ),
                  ],
                ),
                child: const Text(
                  'Digite as opções:',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.corAzul),
                ),
              ),
              for (int i = 0; i < 4; i++)
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _opcaoControllers[i],
                        onChanged: (value) {
                          if (pergunta['opcoes'].length <= i) {
                            pergunta['opcoes'].add(value);
                          } else {
                            pergunta['opcoes'][i] = value;
                          }
                        },
                        style: const TextStyle(fontSize: 22),
                        decoration: InputDecoration(
                          hintText: 'Opção ${i + 1}',
                          hintStyle: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isListening
                          ? null
                          : () => startListeningForOption(i),
                      icon:
                          // _isListening
                          //     ? Lottie.asset('assets/animations/animation.json',
                          //         width: 40)
                          //     :
                          const Icon(Icons.mic, size: 30),
                    ),
                  ],
                ),
              const Spacer(),

              // Aqui você exibe o campo de pergunta e o botão do microfone
              Container(
                padding: const EdgeInsets.all(
                    10), // Espaçamento interno ao redor do texto
                decoration: BoxDecoration(
                  color: AppColors.corAmarelo,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1), // Sombra leve
                      blurRadius: 6,
                      offset: const Offset(0, 3), // Posição da sombra
                    ),
                  ],
                ),
                child: const Text(
                  'Escolha a resposta correta:',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.corAzul),
                ),
              ),
              const Spacer(),

              Container(
                child: Center(
                  child: Wrap(
                    spacing: 10, // Espaçamento horizontal entre os botões
                    runSpacing:
                        10, // Espaçamento vertical entre as linhas de botões
                    children: List.generate(4, (index) {
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: pergunta['respostaCorreta'] == index
                              ? AppColors
                                  .corAzul // Cor de fundo quando a opção for selecionada
                              : AppColors
                                  .corCinzaVariacao1, // Cor de fundo para opções não selecionadas
                          foregroundColor: pergunta['respostaCorreta'] == index
                              ? AppColors
                                  .corBranco // Cor do texto quando selecionado
                              : AppColors
                                  .corPreto, // Cor do texto para opções não selecionadas
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          fixedSize: const Size(140, 50), // Tamanho ajustado
                        ),
                        onPressed: () {
                          setState(() {
                            pergunta['respostaCorreta'] =
                                index; // Atualiza a resposta correta
                          });
                        },
                        child: Text(
                          'Opção ${index + 1}',
                          style:
                              const TextStyle(fontSize: 20), // Tamanho ajustado
                          softWrap: false, // Impede quebra de linha
                          overflow: TextOverflow
                              .clip, // Garante que o texto não ultrapasse os limites
                        ),
                      );
                    }),
                  ),
                ),
              )
            ] else ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(
                        10), // Espaçamento interno ao redor do texto
                    decoration: BoxDecoration(
                      color: AppColors.corAmarelo,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1), // Sombra leve
                          blurRadius: 6,
                          offset: const Offset(0, 3), // Posição da sombra
                        ),
                      ],
                    ),
                    child: const Text(
                      'Escolha a resposta correta:',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.corAzul),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Opção Verdadeiro
                  RadioListTile<bool>(
                    title: const Text('Verdadeiro',
                        style: TextStyle(fontSize: 22)),
                    value: true,
                    groupValue: pergunta['respostaCorreta'],
                    onChanged: (value) {
                      setState(() {
                        pergunta['respostaCorreta'] = value;
                      });
                    },
                  ),

                  // Opção Falso
                  RadioListTile<bool>(
                    title: const Text('Falso', style: TextStyle(fontSize: 22)),
                    value: false,
                    groupValue: pergunta['respostaCorreta'],
                    onChanged: (value) {
                      setState(() {
                        pergunta['respostaCorreta'] = value;
                      });
                    },
                  ),
                ],
              ),
            ],
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (perguntaAtual < widget.numeroDePerguntas - 1)
                  BotaoPersonalizado(
                    'Continuar',
                    AppColors.corBranco,
                    AppColors.corAzulClaro,
                    null,
                    Icons.arrow_forward,
                    200,
                    _continuarPergunta, // Desabilita o botão na última pergunta
                  ),
                if (perguntaAtual == widget.numeroDePerguntas - 1)
                  BotaoPersonalizado(
                    'Salvar',
                    AppColors.corBranco,
                    AppColors.corVerde,
                    null,
                    Icons.save,
                    150,
                    _salvarPergunta,
                  ),
              ],
            ),
            // Center(
            //   child: BotaoPersonalizado(
            //     'Salvar e Continuar',
            //     AppColors.corBranco,
            //     AppColors.corAzul,
            //     null,
            //     Icons.save,
            //     300,
            //     _salvarPergunta,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
