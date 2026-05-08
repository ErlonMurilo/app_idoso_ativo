import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/comoEstouController/comoEstouController.dart';
import 'package:idoso_ativo/controller/noticiasController/noticiasController.dart';
import 'package:idoso_ativo/model/como_estou/como_estou_model.dart';
import 'package:idoso_ativo/model/noticias_model/buscarNoticia.dart';
import 'package:idoso_ativo/my_app.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/como_estou/future_como_estou.dart';
import 'package:idoso_ativo/view/exercicio_view/lista_exercicios.dart';
import 'package:idoso_ativo/view/home_view/desafios.dart';
import 'package:idoso_ativo/view/home_view/painel_de_servicos.dart';
import 'package:idoso_ativo/view/home_view/servico.dart';
import 'package:idoso_ativo/view/informacoes/perfil_idoso.dart';
import 'package:idoso_ativo/view/jogos_view/menu_jogos.dart';
import 'package:idoso_ativo/view/medicacao_view/menu_medicacao.dart';
import 'package:idoso_ativo/view/news_view/future_noticias.dart';
import 'package:path_provider/path_provider.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int pontuacao = 0;

  @override
  void initState() {
    super.initState();
    carregarPontuacao();
  }

  void abirMenuJogos() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MenuJogos()),
    );
  }

  void abirMenuNoticias() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => FutureNoticias(
                noticiascontroller: Noticiascontroller(model: NoticiaModel()),
              )),
    );
  }

  void abirMenuMedicacao() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MenuMedicacao()),
    );
  }

  void abirMenuExercicios() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const VideoListScreen()),
    );
  }

  void abirComoEstou() {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => FutureQuestionario(
                questionarioController:
                    QuestionarioController(model: QuestionarioModel()),
              )),
    );
  }

  void abirInformacoes() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PerfilIdosoView()),
    );
  }

  Future<void> carregarPontuacao() async {
    final dir = await getExternalStorageDirectory();
    if (dir == null) return;
    final caminhoPerfil = File('${dir.path}/perfil_idoso/dados_perfil.json');

     // Atualizar pontuação no perfil
    if (await caminhoPerfil.exists()) {
      final perfilJson = jsonDecode(await caminhoPerfil.readAsString());
      await caminhoPerfil.writeAsString(jsonEncode(perfilJson));
      pontuacao = perfilJson['pontuacao'];
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.corCinzaClaro,
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Row(
            children: [
              TextButton(
                onPressed: () async {
                  bool desejaSair = await _mostrarDialogoConfirmacao(context);
                  if (desejaSair) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const MyApp()),
                      (Route<dynamic> route) => false,
                    );
                  }
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.fromLTRB(5, 5, 10, 5),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(width: 1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: AppColors.corAmarelo,
                ),
                child: const Row(children: [
                  Icon(
                    Icons.exit_to_app,
                    color: AppColors.corAzul,
                  ),
                  Text(
                    'Sair',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.corAzul),
                  )
                ]),
              ),
              Image.asset(
                'assets/images/logos/logo.png',
                width: 190,
              ),
            ],
          ),
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.end, // Alinha o conteúdo à direita
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.corAmarelo,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  width: 110,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.star,
                        color: AppColors.corAzul,
                        size: 30,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$pontuacao',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.corAzul,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            PainelDeServicos([
              Servico('Jogos', 'assets/images/jogos.png', abirMenuJogos),
              Servico(
                  'Notícias', 'assets/images/noticia.png', abirMenuNoticias),
            ]),
            PainelDeServicos([
              Servico('Exercícios', 'assets/images/exercicio.png',
                  abirMenuExercicios),
              Servico('Medicação', 'assets/images/medicacoes.png',
                  abirMenuMedicacao),
            ]),
            PainelDeServicos([
              Servico('Como estou', 'assets/images/estetoscopio.png',
                  abirComoEstou),
              Servico('Informações', 'assets/images/informacao.png',
                  abirInformacoes),
            ]),
            BotaoPersonalizado('Desafios diários', AppColors.corAzul,
                AppColors.corAmarelo, Icons.star, null, 320, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const DesafiosDiariosScreen()),
              ).then((_) => carregarPontuacao());
            })
          ],
        ),
      ),
    );
  }
}

Future<bool> _mostrarDialogoConfirmacao(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sair da área do idoso'),
          content: const Text(
            'Tem certeza que deseja sair para a tela inicial?',
            style: TextStyle(fontSize: 18),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BotaoPersonalizado(
                  'Cancelar',
                  AppColors.corBranco,
                  AppColors.corAzul,
                  null,
                  null,
                  120,
                  () => Navigator.of(context).pop(false),
                ),
                BotaoPersonalizado(
                  'Sair',
                  AppColors.corBranco,
                  AppColors.corAzul,
                  null,
                  null,
                  100,
                  () => Navigator.of(context).pop(true),
                ),
              ],
            )
          ],
        ),
      ) ??
      false;
}
