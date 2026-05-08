import 'package:idoso_ativo/model/jogosModel/jogoDaMemoriaModel/jogoDaMemoriaModel.dart';

class JogoDaMemoriaController {
  late JogoDaMemoriaModel model;

  JogoDaMemoriaController(this.model);

  //FUNÇÕES//////////////////////

  Future<List<List<String>>> retornarLista() {
    return model.retornarLista();
  }

  void gerarJogo(){
    return model.gerarJogo();
  }
  
  List<String> gerarCartas(int numPares) {
    return model.gerarCartas(numPares);
  }

  bool verificarSegundaCarta(int index){
    return model.verificarSegundaCarta(index);
  }

  bool verificarPar(int index) {
    return model.verificarPar(index);
  }

  bool verificarFimDeJogo() {
    return model.verificarFimDeJogo();
  }

  //GETTERS//////////////

  int get numPares{
    return model.numPares;
  }

  List<List<String>> get listaEmmojis{
    return model.listaEmmojis;
  }

  List<String> get cartas{
    return model.cartas;
  }

  List<bool> get visibilidade{
    return model.visibilidade;
  }

  bool get bloqueio{
    return model.bloqueio;
  }

   int? get primeiraCartaIndex{
    return model.primeiraCartaIndex;
  }

  bool get podeClicar{
    return model.podeClicar;
  }

  String get dificuldade{
    return model.dificuldade;
  }

  //SETTERS//////////////

  set listaEmmojis(List<List<String>> listaEmmojis) {
    model.listaEmmojis = listaEmmojis;
  }

  set  bloqueio(bool bloqueio){
    model.bloqueio = bloqueio;
  }

   set primeiraCartaIndex(int? primeiraCartaIndex){
    model.primeiraCartaIndex = primeiraCartaIndex;
  }

  set podeClicar(bool podeClicar){
    model.podeClicar = podeClicar;
  }

}