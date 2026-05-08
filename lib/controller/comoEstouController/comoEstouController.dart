import 'package:idoso_ativo/model/como_estou/como_estou_model.dart';
import 'package:idoso_ativo/model/como_estou/pergunta.dart';

class QuestionarioController {
  QuestionarioModel model;

  QuestionarioController({required this.model});

  // FUNÇÕES
  Future<List<PerguntaQuestionario>> retornarPerguntasQuestionario() {
    return model.retornarPerguntasQuestionario();
  }

}
