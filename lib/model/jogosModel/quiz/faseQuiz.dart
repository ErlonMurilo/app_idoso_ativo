import 'package:idoso_ativo/model/jogosModel/quiz/pergunta.dart';

class FaseQuiz {
  final int numeroFase;
  int pontuacao;
  final List<Pergunta> perguntas;

  FaseQuiz({required this.numeroFase, required this.pontuacao, required this.perguntas});
}