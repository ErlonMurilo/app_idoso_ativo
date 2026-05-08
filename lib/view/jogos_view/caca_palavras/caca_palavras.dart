import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/cacaPalavraController/cacaPalavrasController.dart';
import 'package:idoso_ativo/model/jogosModel/cacaPalavrasModel/cacaPalavrasModel.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/jogos_view/caca_palavras/futureCacaPalavras.dart';
import 'package:idoso_ativo/view/jogos_view/faseConcluida.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';


class CacaPalavras extends StatefulWidget {
  final CacaPalavrasController cacaPalavrasController;

  const CacaPalavras(this.cacaPalavrasController, {super.key});

  @override
  CacaPalavrasState createState() => CacaPalavrasState();
}

class CacaPalavrasState extends State<CacaPalavras> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable(); // Mantém a tela ligada
    widget.cacaPalavrasController.gerarJogo();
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

    int index = desafios.indexWhere((d) => d['descricao'].contains('caça-palavras') && d['descricao'].contains(_corrigirAcento(widget.cacaPalavrasController.dificuldade)));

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
    WakelockPlus.disable();  // Desativa o wakelock
    super.dispose();
  }

  //SELECAO E CORES
  void onPanStart(DragStartDetails details) {
    setState(() {
      widget.cacaPalavrasController.onPanStart(details);
    });
  }

  void onPanUpdate(DragUpdateDetails details) {
    setState(() {
      widget.cacaPalavrasController.onPanUpdate(details);
    });
  }

  void onPanEnd(DragEndDetails details) {
    setState(() {
      widget.cacaPalavrasController.onPanEnd(details);

      if (widget.cacaPalavrasController.verificarFimDeJogo()) {
        showDialog(
          context: context,
          barrierDismissible:
              false, // Impede que o usuário feche a caixa clicando fora dela
          builder: (BuildContext context) {
            return FaseConcluida(FutureCacaPalavras(
                cacaPalavrasController: CacaPalavrasController(
                    CacaPalavrasModel(
                        widget.cacaPalavrasController.dificuldade == 'facil'
                            ? 4
                            : widget.cacaPalavrasController.dificuldade ==
                                    'medio'
                                ? 6
                                : 8,
                        widget.cacaPalavrasController.dificuldade == 'facil'
                            ? 3
                            : widget.cacaPalavrasController.dificuldade ==
                                    'medio'
                                ? 4
                                : 6,
                        widget.cacaPalavrasController.dificuldade,
                        []))));
          },
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    widget.cacaPalavrasController.cellSize = MediaQuery.of(context).size.width /
        widget.cacaPalavrasController.grid.length;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Caça Palavras',
          'assets/images/jogos.png',
          () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Caça Palavras'),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Centraliza verticalmente
          children: [
            GestureDetector(
              onPanStart: widget.cacaPalavrasController.onPanStart,
              onPanUpdate: onPanUpdate,
              onPanEnd: onPanEnd,
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: widget.cacaPalavrasController.grid.length,
                  childAspectRatio: 1,
                ),
                itemCount: widget.cacaPalavrasController.grid.length *
                    widget.cacaPalavrasController.grid[0].length,
                itemBuilder: (context, index) {
                  int row =
                      index ~/ widget.cacaPalavrasController.grid[0].length;
                  int col =
                      index % widget.cacaPalavrasController.grid[0].length;

                  return GestureDetector(
                    onTap: () {},
                    child: Container(
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: widget.cacaPalavrasController.selectedColor[row]
                                [col] ??
                            Colors.white,
                        border: Border.all(color: Colors.black),
                      ),
                      child: Center(
                        child: Text(
                          widget.cacaPalavrasController.grid[row][col],
                          style: TextStyle(
                            fontSize: 20,
                            color: widget.cacaPalavrasController
                                    .celulasSelecionadas[row][col]
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 50,),
            Container(
                margin: const EdgeInsets.all(20),
                child: Column(
                  children: widget.cacaPalavrasController.linhas.map((linha) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: linha.map((palavra) {
                        bool encontrada = widget
                            .cacaPalavrasController.palavrasEncontradas
                            .contains(palavra);
                        return Expanded(
                          child: Text(
                            palavra,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              letterSpacing: 2.0, 
                              color: encontrada
                                  ? Colors.grey
                                  : AppColors
                                      .corAzul, // Muda a cor se a palavra for encontrada.
                              decoration: encontrada
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  }).toList(),
                ))
          ],
        ),
      ),
    );
  }
}
