import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/jogoDasImagens/jogoDasImagensController.dart';
import 'package:idoso_ativo/controller/jogosController/quizController/quizController.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/jogos_view/jogo_das_imagens/createJogoDasImagens.dart';
import 'package:idoso_ativo/view/jogos_view/jogo_das_imagens/jogoDasImagensView.dart';
import 'package:idoso_ativo/view/jogos_view/quiz/createQuiz.dart';
import 'package:idoso_ativo/view/jogos_view/quiz/quiz.dart';

class FaseView extends StatefulWidget {
  final QuizController? quizController;
  final JogoDasImagensController? jogoDasImagensController;

  const FaseView(this.quizController, this.jogoDasImagensController,
      {super.key});

  @override
  State<FaseView> createState() => _FaseViewState();
}

class _FaseViewState extends State<FaseView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        children: [
          // Espaço para os níveis (centralizados na tela)
          Expanded(
            child: Center(
              child: GridView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: widget.quizController != null
                    ? widget.quizController!.listaFases.length
                    : widget.jogoDasImagensController!.listaFases.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => widget.quizController != null
                              ? QuizView(
                                  indexListaPerguntas: index,
                                  quizController: widget.quizController!)
                              : JogoDasImagensView(
                                  indexListaQuestao: index,
                                  jogoDasImagensController:
                                      widget.jogoDasImagensController!),
                        ),
                      ).then((_) {
                        // Atualiza o estado ao voltar para esta tela
                        setState(() {});
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.corAzul,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Exibe o número da fase
                          Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: AppColors.corBranco,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // Exibe as estrelas de acordo com a pontuação
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (starIndex) {
                              return widget.quizController != null
                                  ? Icon(
                                      starIndex <
                                              widget.quizController!
                                                  .listaFases[index].pontuacao
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: AppColors.corAmarelo,
                                      size: 20,
                                    )
                                  : Icon(
                                      starIndex <
                                              widget.jogoDasImagensController!
                                                  .listaFases[index].pontuacao
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: AppColors.corAmarelo,
                                      size: 20,
                                    );
                            }),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Botão no final da tela
          Padding(
            padding: const EdgeInsets.only(bottom: 16), // Espaçamento do botão

            child: widget.quizController != null
                ? BotaoPersonalizado(
                    'Criar nova fase',
                    AppColors.corBranco,
                    AppColors.corAzulClaro,
                    null,
                    Icons.add,
                    250,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>  const CriarFaseQuiz())
                      );
                    },
                  )
                : BotaoPersonalizado(
                    'Criar nova fase',
                    AppColors.corBranco,
                    AppColors.corAzulClaro,
                    null,
                    Icons.add,
                    250,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>  const CriarFaseRelacionarImagens())
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
