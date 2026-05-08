import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/jogoDaMemoriaController/jogoDaMemoriaController.dart';
import 'package:idoso_ativo/model/jogosModel/jogoDaMemoriaModel/jogoDaMemoriaModel.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/jogos_view/faseConcluida.dart';
import 'package:idoso_ativo/view/jogos_view/jogo_da_memoria/futureJogoDaMemoria.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class JogoMemoria extends StatefulWidget {
  final JogoDaMemoriaController jogoDaMemoriaController;

  const JogoMemoria({
    super.key,
    required this.jogoDaMemoriaController,
  });

  @override
  JogoMemoriaState createState() => JogoMemoriaState();
}

class JogoMemoriaState extends State<JogoMemoria>
    with TickerProviderStateMixin {
  final List<AnimationController> _controllers = [];
  final List<Animation<double>> _animations = [];

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable(); // Mantém a tela ligada
    widget.jogoDaMemoriaController.gerarJogo();
    _initAnimations();
    _marcarDesafioComoConcluido();
  }

  String _corrigirAcento(String dificuldade) {
  switch (dificuldade.toLowerCase()) {
    case 'facil':
      return 'fácil';
    case 'medio':
      return 'médio';
    case 'dificil':
      return 'difícil';
    default:
      return dificuldade;
  }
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

    int index = desafios.indexWhere((d) => d['descricao'].contains('jogo da memória') && d['descricao'].contains(_corrigirAcento(widget.jogoDaMemoriaController.dificuldade)));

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


  void _initAnimations() {
    for (int i = 0; i < widget.jogoDaMemoriaController.cartas.length; i++) {
      final controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      );
      final animation = Tween<double>(begin: 0.0, end: 1.0).animate(controller);
      _controllers.add(controller);
      _animations.add(animation);
    }
  }

  void _verificarPar(int index) {
    widget.jogoDaMemoriaController.verificarSegundaCarta(index)
        ? widget.jogoDaMemoriaController.verificarPar(index)
            ? widget.jogoDaMemoriaController.verificarFimDeJogo()
                ? showDialog(
                    context: context,
                    barrierDismissible:
                        false, // Impede que o usuário feche a caixa clicando fora dela
                    builder: (BuildContext context) {
                      return FaseConcluida(FutureJogoDaMemoria(
                        jogoDaMemoriaController: JogoDaMemoriaController(
                            JogoDaMemoriaModel(
                                numPares: widget.jogoDaMemoriaController
                                            .dificuldade ==
                                        'facil'
                                    ? 4
                                    : widget.jogoDaMemoriaController
                                                .dificuldade ==
                                            'medio'
                                        ? 6
                                        : 8,
                                dificuldade:
                                    widget.jogoDaMemoriaController.dificuldade,
                                // dificuldade: 'facil',
                                // numPares: 4,
                                listaEmmojis: [])),
                      ));
                    },
                  )
                : null
            : Future.delayed(const Duration(seconds: 1), () {
                widget.jogoDaMemoriaController.visibilidade[
                    widget.jogoDaMemoriaController.primeiraCartaIndex!] = false;
                widget.jogoDaMemoriaController.visibilidade[index] = false;
                _controllers[widget.jogoDaMemoriaController.primeiraCartaIndex!]
                    .reverse();
                _controllers[index].reverse();
                widget.jogoDaMemoriaController.primeiraCartaIndex = null;
                widget.jogoDaMemoriaController.bloqueio = false;
              })
        : null;
    widget.jogoDaMemoriaController.podeClicar = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Jogo da Memória',
          'assets/images/cerebro.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      backgroundColor: AppColors.corCinzaClaro,
      body: Align(
        alignment: Alignment.center,
        child: SizedBox(
          child: GridView.builder(
            shrinkWrap:
                true, // Faz com que o Grid ocupe apenas o espaço necessário
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: widget.jogoDaMemoriaController.cartas.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  if (widget.jogoDaMemoriaController.podeClicar) {
                    if (widget.jogoDaMemoriaController.bloqueio ||
                        widget.jogoDaMemoriaController.visibilidade[index]) {
                      return;
                    } else {
                      widget.jogoDaMemoriaController.podeClicar = false;
                      _controllers[index].forward().then((_) {
                        _verificarPar(index);
                      });
                    }
                  }
                },
                child: AnimatedBuilder(
                  animation: _animations[index],
                  builder: (context, child) {
                    final isFlipped = _animations[index].value >= 0.5;
                    final angle = _animations[index].value * 3.14159265359;
                    return Transform(
                      transform: Matrix4.rotationY(angle),
                      alignment: Alignment.center,
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              isFlipped ? Colors.white : AppColors.corAzulClaro,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: isFlipped
                              ? _cartaVirada(index)
                              : _cartaEncoberta(index),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _cartaVirada(int index) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.corBranco,
      ),
      child: Center(
        child: Text(
          widget.jogoDaMemoriaController.cartas[index],
          style: const TextStyle(fontSize: 50, color: AppColors.corAzul),
        ),
      ),
    );
  }

  Widget _cartaEncoberta(int index) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.corAzulClaro,
      ),
      child: const Center(
        child: Text(
          '?',
          style: TextStyle(fontSize: 50, color: AppColors.corBranco),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    WakelockPlus.disable(); // Desativa o wakelock
    super.dispose();
  }
}
