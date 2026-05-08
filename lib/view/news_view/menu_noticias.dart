import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/noticiasController/noticiasController.dart';
import 'package:idoso_ativo/model/noticias_model/noticia.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/news_view/noticia_view.dart';
import 'package:idoso_ativo/view/telaMicrofone.dart';
import 'package:path_provider/path_provider.dart';

import 'package:speech_to_text/speech_to_text.dart';

class MenuNoticias extends StatefulWidget {
  final List<Future<List<Noticia>>> listaNoticias;
  final Noticiascontroller noticiascontroller;

  const MenuNoticias(
      {required this.listaNoticias,
      required this.noticiascontroller,
      super.key});

  @override
  State<MenuNoticias> createState() => MenuNoticiasState();
}

int cont = 0;
int indexTiposNoticias = 0;
TipoNoticia tipoNoticia = TipoNoticia.idoso;

enum TipoNoticia { idoso, cidade, nenhum }

SpeechToText speechToText = SpeechToText();
bool _isListening = false;
final TextEditingController _searchController = TextEditingController();

bool _overlayShown = false; // Controle de estado da tela de sobreposição

class MenuNoticiasState extends State<MenuNoticias> {
  @override
  void initState() {
    super.initState();
    cont = 0;
    indexTiposNoticias = 0;
    tipoNoticia = TipoNoticia.idoso;
    _searchController.clear();
  }

  Future<void> _marcarDesafioComoConcluido() async {
  final dir = await getExternalStorageDirectory();
  if (dir == null) return;

  final caminhoDesafios = File('${dir.path}/desafiosDiarios.json');
  final caminhoPerfil = File('${dir.path}/perfil_idoso/dados_perfil.json');

  if (await caminhoDesafios.exists()) {
    final desafiosJson = jsonDecode(await caminhoDesafios.readAsString());
    List<dynamic> desafios = desafiosJson['desafios'];
    String ultimaAtualizacao = desafiosJson['ultimaAtualizacao'] ?? DateTime.now().toString();

    int index = desafios.indexWhere((d) => d['descricao'].contains('cidade'));

    if (index != -1) {
      desafios.removeAt(index);
      await caminhoDesafios.writeAsString(jsonEncode({
        'ultimaAtualizacao': ultimaAtualizacao, // Mantém a data da última atualização
        'desafios': desafios
      }));

      if (await caminhoPerfil.exists()) {
        final perfilJson = jsonDecode(await caminhoPerfil.readAsString());
        perfilJson['pontuacao'] = (perfilJson['pontuacao'] ?? 0) + 10;
        await caminhoPerfil.writeAsString(jsonEncode(perfilJson));
      }
    }
  }
}

Future<void> _marcarDesafioComoConcluidoNoticiaAleatoria() async {
  final dir = await getExternalStorageDirectory();
  if (dir == null) return;

  final caminhoDesafios = File('${dir.path}/desafiosDiarios.json');
  final caminhoPerfil = File('${dir.path}/perfil_idoso/dados_perfil.json');

  if (await caminhoDesafios.exists()) {
    final desafiosJson = jsonDecode(await caminhoDesafios.readAsString());
    List<dynamic> desafios = desafiosJson['desafios'];
    String ultimaAtualizacao = desafiosJson['ultimaAtualizacao'] ?? DateTime.now().toString();

    int index = desafios.indexWhere((d) => d['descricao'].contains('interesse'));

    if (index != -1) {
      desafios.removeAt(index);
      await caminhoDesafios.writeAsString(jsonEncode({
        'ultimaAtualizacao': ultimaAtualizacao, // Mantém a data da última atualização
        'desafios': desafios
      }));

      if (await caminhoPerfil.exists()) {
        final perfilJson = jsonDecode(await caminhoPerfil.readAsString());
        perfilJson['pontuacao'] = (perfilJson['pontuacao'] ?? 0) + 10;
        await caminhoPerfil.writeAsString(jsonEncode(perfilJson));
      }
    }
  }
}

  _startListening() async {
    bool available = await speechToText.initialize();

    if (available) {
      setState(() {
        _isListening = true;
        _overlayShown = true; // Marca que a tela de sobreposição será exibida
      });

      // Abre a nova tela de sobreposição
      if (mounted) {
        Navigator.push(
          context,
          PageRouteBuilder(
            opaque: false,
            barrierDismissible: false,
            pageBuilder: (_, __, ___) => const TelaMicrofone(),
          ),
        );
      }
      // Navigator.push(

      //   context,
      //   PageRouteBuilder(
      //     opaque: false,
      //     barrierDismissible: false,
      //     pageBuilder: (_, __, ___) => const TelaMicrofone(),
      //   ),
      // );

      speechToText.listen(
        // listenFor: const Duration(seconds: 6),
        localeId: 'pt_BR',
        onResult: (result) {
          if (mounted) {
            setState(() {
              _searchController.text = result.recognizedWords;
              _isListening = false;

              //Atualize as notícias com base no texto capturado
              if (_searchController.text.isNotEmpty) {
                widget.listaNoticias[2] = widget.noticiascontroller
                    .retornarListaNoticiasExpecifica(_searchController.text);
                indexTiposNoticias = 2;
                tipoNoticia = TipoNoticia.nenhum;
                cont = 0;
                _marcarDesafioComoConcluidoNoticiaAleatoria();
              }
            });
          }
          if (_overlayShown && Navigator.canPop(context)) {
            Navigator.of(context).pop();
            _overlayShown = false; // Atualiza o estado
          }
        },
      );

      Future.delayed(const Duration(seconds: 6), () {
        if (_isListening) {
          if (mounted) {
            setState(() {
              _isListening = false;
              speechToText.stop();
            });
          }

          if (_overlayShown && Navigator.canPop(context)) {
            Navigator.of(context).pop();
            _overlayShown = false; // Atualiza o estado
          }
        }
      });
    } else {
      speechToText.stop();
      if (mounted) {
        setState(() {
          _isListening = false;
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Reconhecimento de voz não disponível.')),
        );
      }
    }
  }

  _stopListening() async {
    if (_isListening) {
      if (mounted) {
        setState(() {
          speechToText.stop();
          _isListening = false;
        });
      }

      // Fecha a tela de sobreposição, se ainda estiver aberta
      if (_overlayShown && Navigator.canPop(context)) {
        Navigator.of(context).pop();
        _overlayShown = false; // Atualiza o estado
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.corCinzaClaro,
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
      resizeToAvoidBottomInset: false,
      body: Container(
        margin: const EdgeInsets.all(20),
        child: Column(
          children: [
            SearchBar(
              controller: _searchController,
              // leading: const Icon(Icons.search, color: AppColors.corPreto),
              backgroundColor:
                  const WidgetStatePropertyAll(AppColors.corBranco),
              hintText: 'Buscar...',
              trailing: [
                IconButton(
                  onPressed: _isListening ? _stopListening : _startListening,
                  icon:
                      // _isListening
                      // ? Lottie.asset('assets/animations/animation.json',
                      //     width: 40)
                      // :
                      const Icon(Icons.mic),
                ),
                IconButton(
                  onPressed: () {
                    if (_searchController.text.isNotEmpty) {
                      setState(() {
                        widget.listaNoticias[2] = widget.noticiascontroller
                            .retornarListaNoticiasExpecifica(
                                _searchController.text);
                        indexTiposNoticias = 2; // Exibir os resultados da busca
                        tipoNoticia = TipoNoticia.nenhum; // Desmarca os rádios
                        cont = 0;
                        _marcarDesafioComoConcluidoNoticiaAleatoria();
                      });
                    }
                  },
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
            Container(
              decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(style: BorderStyle.solid))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Radio(
                        value: TipoNoticia.idoso,
                        groupValue: tipoNoticia,
                        onChanged: (TipoNoticia? value) {
                          setState(() {
                            cont = 0;
                            indexTiposNoticias = 0;
                            tipoNoticia = value!;
                            _searchController.clear();
                          });
                        },
                      ),
                      Text(
                        'IDOSO',
                        style: TextStyle(
                            color: tipoNoticia == TipoNoticia.idoso
                                ? AppColors.corAzul
                                : AppColors.corPreto,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Radio(
                          value: TipoNoticia.cidade,
                          groupValue: tipoNoticia,
                          onChanged: (TipoNoticia? value) {
                            setState(() {
                              _marcarDesafioComoConcluido();
                              cont = 0;
                              indexTiposNoticias = 1;
                              tipoNoticia = value!;
                              _searchController.clear();
                            });
                          }),
                      Text(
                        'CIDADE',
                        style: TextStyle(
                            color: tipoNoticia == TipoNoticia.cidade
                                ? AppColors.corAzul
                                : AppColors.corPreto,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            FutureBuilder<List<Noticia>>(
              // Passando o Future para o FutureBuilder
              future: widget.listaNoticias[indexTiposNoticias],
              builder: (context, snapshot) {
                // Se o Future ainda está carregando
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Column(
                    children: [
                      const BotaoPersonalizado(
                          'Notícia anterior',
                          AppColors.corCinzaClaro,
                          AppColors.corCinza,
                          null,
                          Icons.arrow_upward,
                          250,
                          null),
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        width: double.infinity,
                        height: 375,
                        decoration: BoxDecoration(
                            border: Border.all(style: BorderStyle.solid),
                            color: AppColors.corBranco),
                        child: const Center(
                          child: CircularProgressIndicator(
                            backgroundColor: AppColors.corAzul,
                            color: AppColors.corAmarelo,
                          ),
                        ),
                      ),
                      const BotaoPersonalizado(
                          'Proxima Notícia',
                          AppColors.corCinzaClaro,
                          AppColors.corCinza,
                          null,
                          Icons.arrow_downward_sharp,
                          250,
                          null)
                    ],
                  );
                }
                // Se houve um erro
                else if (snapshot.hasError) {
                  return Text(
                    'Erro: ${snapshot.error}',
                    style: const TextStyle(color: AppColors.corAmarelo),
                  );
                }
                // Se o Future foi resolvido com sucesso
                else if (snapshot.hasData) {
                  // A lista de palavras resolvida
                  List<Noticia> listaNoticias = snapshot.data ?? [];
                  // Passa a lista para o widget CacaPalavras
                  return Column(children: [
                    cont == 0 || listaNoticias.isEmpty
                        ? const BotaoPersonalizado(
                            'Notícia anterior',
                            AppColors.corCinzaClaro,
                            AppColors.corCinza,
                            null,
                            Icons.arrow_upward,
                            250,
                            null)
                        : BotaoPersonalizado(
                            'Notícia anterior',
                            AppColors.corAzul,
                            AppColors.corAmarelo,
                            null,
                            Icons.arrow_upward,
                            250, () {
                            setState(() {
                              cont--;
                            });
                          }),
                    NoticiaView(listaNoticias: listaNoticias, numNoticia: cont),
                    cont == listaNoticias.length - 1 || listaNoticias.isEmpty
                        ? const BotaoPersonalizado(
                            'Proxima Notícia',
                            AppColors.corCinzaClaro,
                            AppColors.corCinza,
                            null,
                            Icons.arrow_downward_sharp,
                            250,
                            null)
                        : BotaoPersonalizado(
                            'Proxima notícia',
                            AppColors.corAzul,
                            AppColors.corAmarelo,
                            null,
                            Icons.arrow_downward_sharp,
                            250, () {
                            setState(() {
                              cont++;
                            });
                          }),
                  ]);
                }
                // Caso não tenha dados
                return const Text('Nenhuma informação foi encontrada.');
              },
            ),
          ],
        ),
      ),
    );
  }
}
