import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/noticiasController/noticiasController.dart';
import 'package:idoso_ativo/model/noticias_model/noticia.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/news_view/menu_noticias.dart';

class FutureNoticias extends StatelessWidget {
  final Noticiascontroller noticiascontroller;

  const FutureNoticias({super.key, required this.noticiascontroller});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Future<List<Noticia>>>>(
      // Passando o Future para o FutureBuilder
      future: noticiascontroller.retornarListaDeNoticias(),
      builder: (context, snapshot) {
        
        // Se o Future ainda está carregando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
              appBar: AppBar(
                leadingWidth: double.infinity,
                leading: AppbarCustomizado(
                  'Notícias',
                  'assets/images/noticia.png',
                  () {
                    Navigator.pop(context);
                  },
                ),
                backgroundColor: AppColors.corAzul,
              ),
              body: Container(
                color: AppColors.corCinzaClaro,
                child: const Center(
                  child: CircularProgressIndicator(
                    backgroundColor: AppColors.corAzul,
                    color: AppColors.corAmarelo,
                  ),
                ),
              ));
        }
        // Se houve um erro
        else if (snapshot.hasError) {
          return Scaffold(
              appBar: AppBar(
                leadingWidth: double.infinity,
                leading: AppbarCustomizado(
                  'Notícias',
                  'assets/images/noticia.png',
                  () {
                    Navigator.pop(context);
                  },
                ),
                backgroundColor: AppColors.corAzul,
              ),
              body: Container(
                margin: const EdgeInsets.all(20),
                color: AppColors.corCinzaClaro,
                child: const Center(
                    child: Text(
                  'Ocorreu um erro tente novamente mais tarde.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.corAzul, fontSize: 22),
                )),
              ));
        }
        // Se o Future foi resolvido com sucesso
        else if (snapshot.hasData) {
          List<Future<List<Noticia>>> palavras = snapshot.data ?? [];

          return MenuNoticias(
            listaNoticias: palavras,
            noticiascontroller: noticiascontroller,
          );
        }
        // Caso não tenha dados
        return const Text('Nenhuma notícia encontrada.');
      },
    );
  }
}
