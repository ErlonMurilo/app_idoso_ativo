import 'package:idoso_ativo/model/jogosModel/jogoDasImagens/faseImagens.dart';
import 'package:idoso_ativo/model/jogosModel/jogoDasImagens/jogoDasImagensModel.dart';

class JogoDasImagensController {
  JogoDasImagensModel model;

  JogoDasImagensController({required this.model});

  // FUNÇÕES
  
  Future<List<FaseImagens>> retornarPerguntasJogoDasImagens(){
    return model.retornarPerguntasJogoDasImagens();
  }

  Future<void> atualizarPontuacao(int fase, int novaPontuacao) {
    return model.atualizarPontuacao(fase, novaPontuacao);
  }

  // GETTERS

  List<FaseImagens> get listaFases{
    return model.listaFases;
  }

  // SETTERS

  set listaFases(List<FaseImagens> listaFases){
    model.listaFases = listaFases;
  }

}
