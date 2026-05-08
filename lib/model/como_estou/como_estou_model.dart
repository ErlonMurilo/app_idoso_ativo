import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:idoso_ativo/model/como_estou/pergunta.dart';

class QuestionarioModel {
  Future<List<PerguntaQuestionario>> retornarPerguntasQuestionario() async {
    try {
      // Carregar o JSON diretamente dos assets
      String conteudo = await rootBundle.loadString('assets/doc/formulario.json');

      // Decodificar o JSON
      Map<String, dynamic> jsonData = jsonDecode(conteudo);

      // Criar a lista de perguntas do questionário
      List<dynamic> perguntasJson = jsonData['formulario'];
      List<PerguntaQuestionario> perguntas = perguntasJson
          .map((questao) => PerguntaQuestionario.fromJson(questao))
          .toList();
      return perguntas;
    } catch (e) {
      print('Erro ao carregar o JSON dos assets: $e');
      return [];
    }
  }
}
