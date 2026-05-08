import 'package:flutter/material.dart';
import 'package:idoso_ativo/model/jogosModel/cacaPalavrasModel/cacaPalavrasModel.dart';

class CacaPalavrasController {
  late CacaPalavrasModel model;

  CacaPalavrasController(this.model);

  //FUNÇÕES//////////////////////

  void gerarJogo() {
    model.gerarJogo();
  }

  Future<List<String>> retornarLista(String dificuldade) {
    return model.retornarLista(dificuldade);
  }

  void onPanStart(DragStartDetails details) {
    return model.onPanStart(details);
  }

  void onPanUpdate(DragUpdateDetails details) {
    return model.onPanUpdate(details);
  }

  void onPanEnd(DragEndDetails details) {
    return model.onPanEnd(details);
  }

  bool verificarFimDeJogo() {
    return model.verificarFimDeJogo();
  }

  //GETTERS///////////////////

  List<List<String>> get grid {
    return model.grid;
  }

  List<List<String>> get linhas {
    return model.linhas;
  }

  List<List<bool>> get celulasSelecionadas {
    return model.celulasSelecionadas;
  }

  List<List<Color?>> get selectedColor {
    return model.selectedColor;
  }

  List<String> get palavrasEncontradas {
    return model.palavrasEncontradas;
  }

  String get dificuldade {
    return model.dificuldade;
  }

  //SETTERS//////////////////////

  set cellSize(double cellSize) {
    model.cellSize = cellSize;
  }

  set listaPalavras(List<String> listaPalavras) {
    model.listaPalavras = listaPalavras;
  }
}
