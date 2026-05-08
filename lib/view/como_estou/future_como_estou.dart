import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/comoEstouController/comoEstouController.dart';
import 'package:idoso_ativo/model/como_estou/pergunta.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/como_estou/como_estou.dart';

class FutureQuestionario extends StatelessWidget {
  final QuestionarioController questionarioController;

  const FutureQuestionario({required this.questionarioController, super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PerguntaQuestionario>>(
      future: questionarioController.retornarPerguntasQuestionario(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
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
            body: _buildLoading(),
          );
        } else if (snapshot.hasError || snapshot.data == null) {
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
            body: _buildError(snapshot.error),
          );
        } else if (snapshot.data!.isNotEmpty) {
          List<PerguntaQuestionario> listaQuestionario = snapshot.data!;
          
          return QuestionarioView(listaQuestionario: listaQuestionario);
        } else {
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
            body: _buildNoData(),
          );
        }
      },
    );
  }

  Widget _buildLoading() {
    return Container(
      color: AppColors.corCinzaClaro,
      child: const Center(
        child: CircularProgressIndicator(
          backgroundColor: AppColors.corAzul,
          color: AppColors.corAmarelo,
        ),
      ),
    );
  }

  Widget _buildError(dynamic error) {
    return Center(
      child: Text(
        'Erro ao carregar perguntas: $error',
        style: const TextStyle(color: AppColors.corVermelha),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildNoData() {
    return const Center(
      child: Text(
        'Nenhuma pergunta encontrada.',
        style: TextStyle(fontSize: 16, color: Colors.black54),
      ),
    );
  }
}
