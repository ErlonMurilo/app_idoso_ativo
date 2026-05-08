import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:idoso_ativo/model/jogosModel/jogoDasImagens/faseImagens.dart';
import 'package:idoso_ativo/model/jogosModel/jogoDasImagens/imagens.dart';
import 'package:path_provider/path_provider.dart';

class JogoDasImagensModel {
  List<FaseImagens> listaFases;

  JogoDasImagensModel({
    required this.listaFases,
  });

Future<List<FaseImagens>> retornarPerguntasJogoDasImagens() async {
  try {
    // Obter o diretório externo do aplicativo
    final diretorio = await getExternalStorageDirectory();
    if (diretorio == null) {
      print("Diretório externo não encontrado.");
      return [];
    }

    final caminhoArquivo = '${diretorio.path}/jogoDasImagens.json';

    // Verificar se o arquivo existe
    final File arquivo = File(caminhoArquivo);
    if (!await arquivo.exists()) {
      print("Arquivo JSON não encontrado. Criando o arquivo...");

      try {
        // Carregar o JSON de assets
        String conteudoAssets =
            await rootBundle.loadString('assets/doc/jogoDasImagens.json');

        // Criar o arquivo no diretório externo
        await arquivo.writeAsString(conteudoAssets);
        print("Arquivo criado com sucesso.");
      } catch (e) {
        print("Erro ao carregar ou criar o arquivo: $e");
        return [];
      }
    }

    // Ler o conteúdo do arquivo JSON
    String conteudo = await arquivo.readAsString();

    // Parse o conteúdo do JSON
    Map<String, dynamic> jsonData = jsonDecode(conteudo);

    // Criar a lista de fases
    List<FaseImagens> listaFases = [];

    // Iterar pelas fases no JSON
    List<dynamic> fasesJson = jsonData['fases'];
    for (var faseJson in fasesJson) {
      // Número da fase e pontuação
      int numeroFase = faseJson['numeroFase'];
      int pontuacao = faseJson['pontuacao'];

      // Criar lista de perguntas
      List<QuestaoImagens> imagens = [];
      for (var questaoImagem in faseJson['imagens']) {
        QuestaoImagens imagem = QuestaoImagens(
          enunciado: questaoImagem['enunciado'],
          opcoes: List<String>.from(questaoImagem['opcoes']),
          respostaCorreta: questaoImagem['respostaCorreta'],
        );
        imagens.add(imagem);
      }

      // Adicionar fase à lista
      listaFases.add(FaseImagens(
        numeroFase: numeroFase,
        pontuacao: pontuacao,
        imagens: imagens
      ));
    }

    return listaFases;
  } catch (e) {
    print('Erro ao ler o arquivo JSON: $e');
    return [];
  }
}


  Future<void> atualizarPontuacao(int fase, int novaPontuacao) async {
    try {
      // Obter o diretório externo do aplicativo
      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        print("Diretório externo não encontrado.");
        return;
      }

      final caminhoArquivo = '${directory.path}/jogoDasImagens.json';

      // Ler o conteúdo do arquivo JSON
      final File arquivo = File(caminhoArquivo);
      if (await arquivo.exists()) {
        String jsonString = await arquivo.readAsString();
        Map<String, dynamic> jsonData = jsonDecode(jsonString);

        // Encontrar a fase específica e atualizar a pontuação
        for (var faseJson in jsonData['fases']) {
          if (faseJson['numeroFase'] == fase) {
            faseJson['pontuacao'] = novaPontuacao;
            break;
          }
        }

        // Substituir o conteúdo do arquivo JSON
        await arquivo.writeAsString(jsonEncode(jsonData), mode: FileMode.write);
        print('Pontuação da fase $fase atualizada com sucesso.');
        print(jsonData);
      } else {
        print("Arquivo JSON não encontrado.");
      }
    } catch (e) {
      print('Erro ao atualizar a pontuação: $e');
    }
  }
}
