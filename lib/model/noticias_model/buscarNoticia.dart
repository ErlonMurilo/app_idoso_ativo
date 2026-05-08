import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:idoso_ativo/model/noticias_model/noticia.dart';


class NoticiaModel {
  String key = '';

  Future<List<Noticia>> retornarListaDeNoticiaIdoso() async {
    // Caminho do arquivo JSON
    String caminhoArquivo =
        'https://newsapi.org/v2/everything?q=idoso&language=pt&sortBy=publishedAt&apiKey=${key}';

    Uri uri = Uri.parse(caminhoArquivo);

    // Ler o arquivo
    var response = await http.get(uri);

    // Parse o conteúdo do arquivo JSON
    var jsonData = jsonDecode(response.body);

    List<Noticia> listaNoticia = [];

    if (jsonData['articles'] != null) {
      for (Map<String, dynamic> news in jsonData['articles']) {
        if (news['title'] != '[Removed]') {
          Noticia noticia = Noticia(
            source: news['source'],
            author: news['author'],
            title: news['title'],
            description: news['description'],
            url: news['url'],
            urlToImage: news['urlToImage'],
            publishedAt: Noticia.formatarDataBrasileira(news['publishedAt']),
            content: news['content'],
          );

          listaNoticia.add(noticia);
        }
      }
    }

    // retorna a lista de palavras
    return listaNoticia;
  }

  Future<List<Noticia>> retornarListaDeNoticiaCidade() async {
    // Caminho do arquivo JSON
    String caminhoArquivo =
        'https://newsapi.org/v2/everything?q=princesa+isabel+pb&language=pt&sortBy=publishedAt&apiKey=${key}';

    Uri uri = Uri.parse(caminhoArquivo);
    // Ler o arquivo
    var response = await http.get(uri);

    // Parse o conteúdo do arquivo JSON
    var jsonData = jsonDecode(response.body);

    List<Noticia> listaNoticia = [];

    if (jsonData['articles'] != null) {
      for (Map<String, dynamic> news in jsonData['articles']) {
        if (news['title'] != '[Removed]') {
          Noticia noticia = Noticia(
            source: news['source'],
            author: news['author'],
            title: news['title'],
            description: news['description'],
            url: news['url'],
            urlToImage: news['urlToImage'],
            publishedAt: Noticia.formatarDataBrasileira(news['publishedAt']),
            content: news['content'],
          );

          listaNoticia.add(noticia);
        }
      }
    }

    // retorna a lista de palavras
    return listaNoticia;
  }

  Future<List<Noticia>> retornarListaNoticiasExpecifica(String termoDaBusca) async {
    // Substituir espaços por +
    String termoProcessado = termoDaBusca.trim().replaceAll(' ', '+');

    // Caminho do arquivo JSON
    String caminhoArquivo =
        'https://newsapi.org/v2/everything?q=$termoProcessado&language=pt&sortBy=publishedAt&apiKey=${key}';

    Uri uri = Uri.parse(caminhoArquivo);
    // Ler o arquivo
    var response = await http.get(uri);

    // Parse o conteúdo do arquivo JSON
    var jsonData = jsonDecode(response.body);

    List<Noticia> listaNoticia = [];

    if (jsonData['articles'] != null) {
      for (Map<String, dynamic> news in jsonData['articles']) {
        if (news['title'] != '[Removed]') {
          Noticia noticia = Noticia(
            source: news['source'],
            author: news['author'],
            title: news['title'],
            description: news['description'],
            url: news['url'],
            urlToImage: news['urlToImage'],
            publishedAt: Noticia.formatarDataBrasileira(news['publishedAt']),
            content: news['content'],
          );

          listaNoticia.add(noticia);
        }

      }

    }

    // retorna a lista de palavras
    return listaNoticia;
  }

  Future<List<Future<List<Noticia>>>> retornarListaDeNoticias() async {
    // Caminho do arquivo JSON
    Future<List<Noticia>> listaNoticiasIdosos = retornarListaDeNoticiaIdoso();
    Future<List<Noticia>> listaNoticiasCidade = retornarListaDeNoticiaCidade();
    Future<List<Noticia>> listaExpecifica = retornarListaNoticiasExpecifica('');

    List<Future<List<Noticia>>> listaNoticia = [
      listaNoticiasIdosos,
      listaNoticiasCidade,
      listaExpecifica,
    ];

    // retorna a lista de palavras
    return listaNoticia;
  }

}
