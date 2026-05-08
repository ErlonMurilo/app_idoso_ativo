import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:idoso_ativo/model/jogosModel/quiz/faseQuiz.dart';
import 'package:idoso_ativo/model/jogosModel/quiz/pergunta.dart';
import 'package:path_provider/path_provider.dart';

class QuizModel {
  List<FaseQuiz> listaFases;

  QuizModel({
    required this.listaFases,
  });

Future<List<FaseQuiz>> retornarPerguntasQuiz() async {
  try {
    // Obter o diretório externo do aplicativo
    final diretorio = await getExternalStorageDirectory();
    if (diretorio == null) {
      print("Diretório externo não encontrado.");
      return [];
    }

    final caminhoArquivo = '${diretorio.path}/perguntas.json';

    // Verificar se o arquivo existe
    final File arquivo = File(caminhoArquivo);
    if (!await arquivo.exists()) {
      print("Arquivo JSON não encontrado. Criando o arquivo...");

      try {
        // Carregar o JSON de assets
        String conteudoAssets =
            await rootBundle.loadString('assets/doc/perguntas.json');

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
    List<FaseQuiz> listaFases = [];

    // Iterar pelas fases no JSON
    List<dynamic> fasesJson = jsonData['fases'];
    for (var faseJson in fasesJson) {
      // Número da fase e pontuação
      int numeroFase = faseJson['fase'];
      int pontuacao = faseJson['pontuacao'];

      // Criar lista de perguntas
      List<Pergunta> perguntas = [];
      for (var questao in faseJson['questoes']) {
        Pergunta pergunta = Pergunta(
          enunciado: questao['enunciado'],
          opcoes: List<String>.from(questao['opcoes']),
          respostaCorreta: questao['respostaCorreta'],
        );
        perguntas.add(pergunta);
      }

      // Adicionar fase à lista
      listaFases.add(FaseQuiz(
        numeroFase: numeroFase,
        pontuacao: pontuacao,
        perguntas: perguntas,
      ));
    }

    return listaFases;
  } catch (e) {
    print('Erro ao ler o arquivo JSON: $e');
    return [];
  }
}

  // Future<List<Fase>> retornarPerguntasQuiz() async {
  //   try {
  //     // Obter o diretório externo do aplicativo
  //     final diretorio = await getExternalStorageDirectory();
  //     if (diretorio == null) {
  //       print("Diretório externo não encontrado.");
  //       return [];
  //     }

  //     final caminhoArquivo = '${diretorio.path}/pergunta.json';

  //     // Ler o arquivo JSON
  //     String conteudo = await rootBundle.loadString(caminhoArquivo);

  //     // Parse o conteúdo do JSON
  //     Map<String, dynamic> jsonData = jsonDecode(conteudo);

  //     // Extraindo a lista de perguntas com base no nível
  //     // Lista para armazenar as fases
  //     List<Fase> listaFases = [];

  //     // Iterar pelas fases do JSON
  //     List<dynamic> fasesJson = jsonData['fases'];

  //     for (var faseJson in fasesJson) {
  //       // Número da fase
  //       int numeroFase = faseJson['fase'];
  //       int pontuacao = faseJson['pontuacao'];

  //       // Criar lista de perguntas
  //       List<Pergunta> perguntas = [];

  //       for (var questao in faseJson['questoes']) {
  //         Pergunta pergunta = Pergunta(
  //           enunciado: questao['enunciado'],
  //           opcoes: List<String>.from(questao['opcoes']),
  //           respostaCorreta: questao['respostaCorreta'],
  //         );
  //         perguntas.add(pergunta);
  //       }

  //       // Adicionar fase à lista
  //       listaFases.add(Fase(
  //           numeroFase: numeroFase,
  //           pontuacao: pontuacao,
  //           perguntas: perguntas));
  //     }

  //     return listaFases;
  //   } catch (e) {
  //     print("Erro ao carregar o arquivo JSON: $e");
  //     return [];
  //     }
  // }

  // Future<List<Fase>> retornarPerguntasQuiz() async {
  //   // Caminho do arquivo XML
  //   String caminhoArquivo = 'assets/doc/perguntas.xml';

  //   try {
  //     // Ler o arquivo XML
  //     String conteudo = await rootBundle.loadString(caminhoArquivo);

  //     // Parse do conteúdo do XML
  //     final XmlDocument xmlData = XmlDocument.parse(conteudo);

  //     // Lista para armazenar as fases
  //     List<Fase> listaFases = [];

  //     // Iterar pelas fases no XML
  //     for (var faseXml in xmlData.findAllElements('fases')) {
  //       int numeroFase =
  //           int.parse(faseXml.findElements('numeroFase').first.innerText);
  //       int pontuacao = int.parse(faseXml.findElements('pontuacao').first.innerText);

  //       // Criar lista de perguntas
  //       List<Pergunta> perguntas = [];

  //       for (var questaoXml in faseXml.findAllElements('questoes')) {
  //         String enunciado = questaoXml.findElements('enunciado').first.innerText;

  //         // Coletar todas as opções
  //         List<String> opcoes =
  //             questaoXml.findElements('opcoes').map((e) => e.innerText).toList();

  //         // Índice da resposta correta
  //         int respostaCorreta =
  //             int.parse(questaoXml.findElements('respostaCorreta').first.innerText);

  //         Pergunta pergunta = Pergunta(
  //           enunciado: enunciado,
  //           opcoes: opcoes,
  //           respostaCorreta: respostaCorreta,
  //         );
  //         perguntas.add(pergunta);
  //       }

  //       // Adicionar fase à lista
  //       listaFases.add(Fase(
  //         numeroFase: numeroFase,
  //         pontuacao: pontuacao,
  //         perguntas: perguntas,
  //       ));
  //     }

  //     return listaFases;
  //   } catch (e) {
  //     print("Erro ao carregar o arquivo XML: $e");
  //     return [];
  //   }
  // }

  Future<void> atualizarPontuacao(int fase, int novaPontuacao) async {
    try {
      // Obter o diretório externo do aplicativo
      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        print("Diretório externo não encontrado.");
        return;
      }

      final caminhoArquivo = '${directory.path}/perguntas.json';

      // Ler o conteúdo do arquivo JSON
      final File arquivo = File(caminhoArquivo);
      if (await arquivo.exists()) {
        String jsonString = await arquivo.readAsString();
        Map<String, dynamic> jsonData = jsonDecode(jsonString);

        // Encontrar a fase específica e atualizar a pontuação
        for (var faseJson in jsonData['fases']) {
          if (faseJson['fase'] == fase) {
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

// Future<void> salvarXml(String nomeArquivo, String conteudoXml) async {
//   try {
//     // Obter o diretório para salvar o arquivo
//     final directory = await getApplicationDocumentsDirectory();
//     final caminhoArquivo = '${directory.path}/perguntas.json';

//     // Criar ou abrir o arquivo para escrita
//     final arquivo = File(caminhoArquivo);

//     // Garantir que o diretório exista
//     if (!await arquivo.exists()) {
//       await arquivo.create(recursive: true);
//     }

//     // Escrever o conteúdo no arquivo
//     final sink = arquivo.openWrite();
//     sink.write(conteudoXml);
//     await sink.close();

//     print("Arquivo salvo com sucesso em: $caminhoArquivo");
//   } catch (e) {
//     print("Erro ao salvar o arquivo XML: $e");
//   }
// }

  // Future<List<Fase>> retornarPerguntasQuiz() async {
  //   // Caminho do arquivo JSON
  //   String caminhoArquivo = 'assets/doc/perguntas.json';

  //   try {
  //     // Ler o arquivo JSON
  //     String conteudo = await rootBundle.loadString(caminhoArquivo);

  //     // Parse o conteúdo do JSON
  //     Map<String, dynamic> jsonData = jsonDecode(conteudo);

  //     // Extraindo a lista de perguntas com base no nível
  //     // Lista para armazenar as fases
  //     List<Fase> listaFases = [];

  //     // Iterar pelas fases do JSON
  //     List<dynamic> fasesJson = jsonData['fases'];

  //     for (var faseJson in fasesJson) {
  //       // Número da fase
  //       int numeroFase = faseJson['fase'];
  //       int pontuacao = faseJson['pontuacao'];

  //       // Criar lista de perguntas
  //       List<Pergunta> perguntas = [];

  //       for (var questao in faseJson['questoes']) {
  //         Pergunta pergunta = Pergunta(
  //           enunciado: questao['enunciado'],
  //           opcoes: List<String>.from(questao['opcoes']),
  //           respostaCorreta: questao['respostaCorreta'],
  //         );
  //         perguntas.add(pergunta);
  //       }

  //       // Adicionar fase à lista
  //       listaFases.add(Fase(
  //           numeroFase: numeroFase,
  //           pontuacao: pontuacao,
  //           perguntas: perguntas));
  //     }

  //     return listaFases;
  //   } catch (e) {
  //     print("Erro ao carregar o arquivo JSON: $e");
  //     return [];
  //   }
  // }

//   Future<void> atualizar(int fase, int pontuacao) async {
//   // Caminho do arquivo na pasta assets
//   const String filePath = 'assets/doc/perguntas.json';

//   // Lê o arquivo JSON
//   String jsonData = await rootBundle.loadString(filePath);

//   // Atualiza a pontuação da fase 2 para 10
//   String jsonAtualizado = atualizarPontuacao(jsonData, fase, pontuacao);

//   // Salva o JSON atualizado (para fins de exemplo, aqui salvamos em local storage)
//   await salvarJsonAtualizado(jsonAtualizado, 'assets/doc/perguntas.json');
// }

// // Função para atualizar a pontuação de uma fase
// String atualizarPontuacao(String jsonStr, int fase, int novaPontuacao) {
//   Map<String, dynamic> jsonMap = json.decode(jsonStr);

//   for (var f in jsonMap['fases']) {
//     if (f['fase'] == fase) {
//       f['pontuacao'] = novaPontuacao;
//       break;
//     }
//   }

//   return json.encode(jsonMap);
// }

// // Função para salvar o JSON atualizado
// Future<void> salvarJsonAtualizado(String jsonStr, String filePath) async {
//   final file = File(filePath);

//   // Salva no arquivo
//   await file.writeAsString(jsonStr);

//   print('Arquivo salvo em: $filePath');
// }
}
