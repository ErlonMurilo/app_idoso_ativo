import 'package:idoso_ativo/model/noticias_model/buscarNoticia.dart';
import 'package:idoso_ativo/model/noticias_model/noticia.dart';

class Noticiascontroller{
  late NoticiaModel model;

  Noticiascontroller({required this.model});

  Future<List<Future<List<Noticia>>>> retornarListaDeNoticias() async {
    return model.retornarListaDeNoticias();
  }

  Future<List<Noticia>> retornarListaNoticiasExpecifica(String termoDaBusca) async {
    return model.retornarListaNoticiasExpecifica(termoDaBusca);
  }


}