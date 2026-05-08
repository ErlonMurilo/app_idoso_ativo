import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebPage extends StatefulWidget {
  final String? url;

  const WebPage({super.key, required this.url});

  @override
  WebPageState createState() => WebPageState();
}

class WebPageState extends State<WebPage> {
  late WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _marcarDesafioComoConcluido();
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

    int index = desafios.indexWhere((d) => d['descricao'].contains('Leia'));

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

  @override
  Widget build(BuildContext context) {

    // Verifica se a URL é nula ou vazia
    if (widget.url == null || widget.url!.isEmpty) {
      return Scaffold(
          backgroundColor: AppColors.corCinzaClaro,
          appBar: AppBar(
            leadingWidth: double.infinity,
            leading: AppbarCustomizado(
              'Erro',
              'assets/images/noticia.png',
              () {
                Navigator.pop(context);
              },
            ),
            backgroundColor: AppColors.corAzul,
          ),
          body: Container(
            color: AppColors.corCinzaClaro, // Cor de fundo geral da tela
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width *
                    0.7, // 80% da largura da tela
                padding: const EdgeInsets.all(20), // Espaçamento interno
                decoration: BoxDecoration(
                  color: AppColors.corAzul, // Cor de fundo do aviso
                  borderRadius:
                      BorderRadius.circular(15), // Bordas arredondadas
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min, // Ajusta ao tamanho do conteúdo
                  children: [
                    const Icon(
                      Icons.error,
                      color: AppColors.corAmarelo,
                      size: 60,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Link inválido.',
                      style: TextStyle(
                          fontSize: 22,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    BotaoPersonalizado(
                      'Voltar',
                      AppColors.corAzul,
                      AppColors.corAmarelo,
                      null,
                      Icons.arrow_back,
                      180,
                      () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ));
    }

    // Configuração do WebViewController
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..enableZoom(false)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            _controller.runJavaScript("""
              document.body.style.backgroundColor = "white";
              document.body.style.color = "black";
              document.body.style.overflow = 'hidden';
              document.body.style.fontSize = "22px";
            """);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url!));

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
      body: Column(
        children: [
          BotaoPersonalizado(
            'Subir a tela',
            AppColors.corAzul,
            AppColors.corAmarelo,
            null,
            Icons.arrow_upward,
            250,
            () {
              _controller.runJavaScript('window.scrollBy(0, -100);');
            },
          ),
          Expanded(
            child: WebViewWidget(controller: _controller),
            
    
            
          ),
    
          BotaoPersonalizado(
            'Descer a tela',
            AppColors.corAzul,
            AppColors.corAmarelo,
            null,
            Icons.arrow_downward,
            250,
            () {
              _controller.runJavaScript('window.scrollBy(0, 100);');
            },
          ),
        ],
      ),
    );
  }
}
