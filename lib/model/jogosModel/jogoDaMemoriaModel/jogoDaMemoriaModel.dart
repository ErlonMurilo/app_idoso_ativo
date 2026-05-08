import 'dart:convert';
import 'package:flutter/services.dart';

class JogoDaMemoriaModel {
  late String dificuldade;
  late int numPares;
  late List<List<String>> listaEmmojis;

  JogoDaMemoriaModel({
    required this.dificuldade,
    required this.numPares,
    required this.listaEmmojis,
  });

  List<String> cartas = [];
  List<bool> visibilidade = [];
  // final List<AnimationController> _controllers = [];
  // final List<Animation<double>> _animations = [];
  int? primeiraCartaIndex;
  bool bloqueio = false;
  bool podeClicar = true;

  void gerarJogo() {
    cartas = gerarCartas(numPares);
    visibilidade = List.filled(cartas.length, false);
  }

  List<String> gerarCartas(int numPares) {
    List<String> categoriaAleatoria = (listaEmmojis..shuffle()).first;
    List<String> iconesEmbaralhados = List.from(categoriaAleatoria)..shuffle();
    List<String> iconesSelecionados =
        iconesEmbaralhados.take(numPares).toList();
    List<String> icones = List.from(iconesSelecionados)
      ..addAll(iconesSelecionados);
    icones.shuffle();
    return icones;
  }

  bool verificarFimDeJogo() {
    if (visibilidade.every((v) => v)) {
      return true;
    }
    return false;
  }

  bool verificarPar(int index) {
    if (cartas[primeiraCartaIndex!] == cartas[index]) {
      primeiraCartaIndex = null;
      bloqueio = false;
      return true;
    } else {
      return false;
    }
  }

  bool verificarSegundaCarta(int index) {
    if (primeiraCartaIndex == null) {
      primeiraCartaIndex = index;
      visibilidade[index] = true;
      return false;
    } else {
      bloqueio = true;
      visibilidade[index] = true;
      return true;

      //   if (cartas[primeiraCartaIndex!] == cartas[index]) {
      //     primeiraCartaIndex = null;

      //     bloqueio = false;

      //     if (visibilidade.every((v) => v)) {
      //       showDialog(
      //         context: context,
      //         barrierDismissible:
      //             false, // Impede que o usuário feche a caixa clicando fora dela
      //         builder: (BuildContext context) {
      //           return FaseConcluida(FutureJogoDaMemoria(
      //             jogoDaMemoriaController: JogoDaMemoriaController(
      //                 JogoDaMemoriaModel(
      //                     dificuldade: 'facil', numPares: 4, listaEmmojis: [])),
      //           ));
      //         },
      //       );
      //       //  FaseConcluida(FutureJogoDaMemoria(jogoDaMemoriaController: JogoDaMemoriaController(JogoDaMemoriaModel()),));
      //       // _mostrarMensagemFinal(); // Chamada quando todas as cartas são encontradas
      //     }
      //   } else {
      //     Future.delayed(const Duration(seconds: 1), () {
      //       widget.jogoDaMemoriaController.visibilidade[primeiraCartaIndex!] =
      //           false;
      //       widget.jogoDaMemoriaController.visibilidade[index] = false;
      //       _controllers[primeiraCartaIndex!].reverse();
      //       _controllers[index].reverse();
      //       primeiraCartaIndex = null;
      //       bloqueio = false;
      //     });
      //   }
    }
    // podeClicar = true;
  }

  Future<List<List<String>>> retornarLista() async {
    // Caminho do arquivo JSON
    String caminhoArquivo = 'assets/doc/jogoDaMemoria.json';

    // Ler o arquivo
    String conteudo = await rootBundle.loadString(caminhoArquivo);

    // Parse o conteúdo do arquivo JSON
    Map<String, dynamic> jsonData = jsonDecode(conteudo);

    List<List<String>> emojiCategorias = jsonData['categoria_emojis']
        .values
        .map<List<String>>((value) => List<String>.from(value))
        .toList();

    // retorna a lista de emojis
    return emojiCategorias;
  }
}
