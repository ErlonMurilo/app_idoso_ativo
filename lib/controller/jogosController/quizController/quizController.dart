import 'package:idoso_ativo/model/jogosModel/quiz/faseQuiz.dart';
import 'package:idoso_ativo/model/jogosModel/quiz/quizModel.dart';

class QuizController {
  QuizModel model;

  QuizController({required this.model});

  // FUNÇÕES
  
  Future<List<FaseQuiz>> retornarPerguntasQuiz(){
    return model.retornarPerguntasQuiz();
  }

  Future<void> atualizarPontuacao(int fase, int novaPontuacao) {
    return model.atualizarPontuacao(fase, novaPontuacao);
  }

  // GETTERS

  List<FaseQuiz> get listaFases{
    return model.listaFases;
  }

  // SETTERS

  set listaFases(List<FaseQuiz> listaFases){
    model.listaFases = listaFases;
  }

}
