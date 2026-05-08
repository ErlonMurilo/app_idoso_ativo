import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/jogoDasImagens/jogoDasImagensController.dart';
import 'package:idoso_ativo/controller/jogosController/quizController/quizController.dart';
import 'package:idoso_ativo/model/jogosModel/jogoDasImagens/jogoDasImagensModel.dart';
import 'package:idoso_ativo/model/jogosModel/quiz/quizModel.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/jogos_view/dificuladade.dart';
import 'package:idoso_ativo/view/jogos_view/jogo_das_imagens/futureQuiz.dart';
import 'package:idoso_ativo/view/jogos_view/painel_de_jogo.dart';
import 'package:idoso_ativo/view/jogos_view/quiz/futureQuiz.dart';

class MenuJogos extends StatelessWidget {
  const MenuJogos({super.key});

  @override
  Widget build(BuildContext context) {
    void abrirMenuDificuldades(String categoriasJogos) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) =>
                DificuldadeView(categoriasJogos: categoriasJogos)),
      );
    }

    return MaterialApp(
        home: Scaffold(
      backgroundColor: AppColors.corCinzaClaro,
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Jogos',
          'assets/images/jogos.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PainelDeJogo('Caça Palavras', 'assets/images/lupa.png', () {
            abrirMenuDificuldades('cacaPalavras');
          }),
          PainelDeJogo('Jogo da Memória', 'assets/images/cerebro.png', () {
            abrirMenuDificuldades('jogoDaMemoria');
          }),
          PainelDeJogo('Quiz', 'assets/images/interrogacao.png', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => FutureQuiz(
                      quizController:
                          QuizController(model: QuizModel(listaFases: [])))),
            );
          }),
          PainelDeJogo('Identificar Imagens', 'assets/images/relacionar.png',
              () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => FutureJogoDasImagens(
                        jogoDasImagensController: JogoDasImagensController(
                            model: JogoDasImagensModel(listaFases: [])),
                      )),
            );
          }),
        ],
      ),
    ));
  }
}
