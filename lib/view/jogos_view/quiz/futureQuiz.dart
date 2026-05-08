import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/quizController/quizController.dart';
import 'package:idoso_ativo/model/jogosModel/quiz/faseQuiz.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/jogos_view/fase_view.dart';

class FutureQuiz extends StatelessWidget {
  final QuizController quizController;

  const FutureQuiz({required this.quizController, super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FaseQuiz>>(
      // Passando o Future para o FutureBuilder
      future: quizController.retornarPerguntasQuiz(),
      builder: (context, snapshot) {
        // Se o Future ainda está carregando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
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
              body: Container(
                color: AppColors.corCinzaClaro,
                child: const Center(
                  child: CircularProgressIndicator(
                    backgroundColor: AppColors.corAzul,
                    color: AppColors.corAmarelo,
                  ),
                ),
              ));
        }
        // Se houve um erro
        else if (snapshot.hasError) {
          return Text(
            'Erro: ${snapshot.error}',
            style: const TextStyle(color: AppColors.corAzul),
          );
        }
        // Se o Future foi resolvido com sucesso
        else if (snapshot.hasData) {
          // A lista de palavras resolvida
          List<FaseQuiz> listaFases= snapshot.data ?? [];
          
          // Passa a lista para o widget CacaPalavras
          quizController.listaFases = listaFases;
          
          return FaseView(quizController, null);
        }
        // Caso não tenha dados
        return const Text('Nenhuma palavra encontrada.');
      },
    );
  }
}
