import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/model/noticias_model/noticia.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/news_view/web_page.dart';
// import 'package:idoso_ativo/view/news_view/noticia.dart';

class NoticiaView extends StatelessWidget {
  final List<Noticia> listaNoticias;
  // final String tituloNoticia;
  // final String subtituloNoticia;
  // final String tituloImagem;
  // final String data;
  final int numNoticia;

  const NoticiaView(
      {super.key, required this.listaNoticias, required this.numNoticia});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      width: double.infinity,
      height: 375,
      decoration: BoxDecoration(
          border: Border.all(style: BorderStyle.solid),
          color: AppColors.corBranco),
      child: listaNoticias.isNotEmpty
          ? Column(
              children: [
                listaNoticias[numNoticia].urlToImage != null
                    ? SizedBox(
                        width: double.infinity,
                        height: 180,
                        child: Image.network(
                          listaNoticias[numNoticia].urlToImage!,
                          fit: BoxFit.fill,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress != null) {
                              return Container(
                                width: double.infinity,
                                height: 180,
                                color: AppColors.corCinzaClaro,
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    backgroundColor: AppColors.corAzul,
                                    color: AppColors.corAmarelo,
                                  ),
                                ),
                              );
                            } else {
                              return child; // Retorna a imagem quando carregada
                            }
                          },
                          errorBuilder: (context, error, stackTrace) {
                            // Exibe um widget alternativo quando a imagem falha ao carregar
                            return Container(
                              width: double.infinity,
                              height: 180,
                              color: AppColors.corCinzaClaro,
                              child: const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.broken_image,
                                        color: Colors.grey, size: 50),
                                    Text(
                                      'Imagem não pôde ser carregada',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        height: 180,
                        color: AppColors.corCinzaClaro,
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image,
                                  color: Colors.grey, size: 50),
                              Text(
                                'Imagem não pôde ser carregada',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                listaNoticias[numNoticia].title != null
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          listaNoticias[numNoticia].title!,
                          textAlign: TextAlign.justify,
                          maxLines: 2, // Limita a 2 linhas
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.corPreto,
                              backgroundColor: AppColors.corCinzaClaro),
                        ),
                      )
                    : const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Título indisponível.',
                          textAlign: TextAlign.justify,
                          maxLines: 2, // Limita a 2 linhas
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.corPreto,
                              backgroundColor: AppColors.corCinzaClaro),
                        ),
                      ),
                listaNoticias[numNoticia].author != null
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${listaNoticias[numNoticia].author!}, ${listaNoticias[numNoticia].publishedAt!}',
                          textAlign: TextAlign.justify,
                          maxLines: 1, // Limita a 2 linhas
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.corPreto,
                            backgroundColor: AppColors.corCinzaClaro,
                          ),
                        ))
                    : const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Autor desconhecido',
                          textAlign: TextAlign.justify,
                          maxLines: 1, // Limita a 2 linhas
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.corPreto,
                            backgroundColor: AppColors.corCinzaClaro,
                          ),
                        )),
                BotaoPersonalizado(
                    'Ler notícia',
                    AppColors.corBranco,
                    AppColors.corAzulClaro,
                    null,
                    Icons.article_outlined,
                    200,
                    () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  WebPage(url: listaNoticias[numNoticia].url)),
                        )),
              ],
            )
          : const Center(
              child: Text(
              'Nenhuma notícia foi encontrada.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.corPreto),
            )),
    );
  }
}
