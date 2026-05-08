import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:path_provider/path_provider.dart';

class DesafiosDiariosScreen extends StatefulWidget {
  const DesafiosDiariosScreen({super.key});

  @override
  DesafiosDiariosScreenState createState() => DesafiosDiariosScreenState();
}

class DesafiosDiariosScreenState extends State<DesafiosDiariosScreen> {
  List<Map<String, dynamic>> desafiosDiarios = [];
  int pontuacao = 0;
  DateTime? ultimaAtualizacao;
  final String arquivoDesafios = 'desafiosDiarios.json';
  final String arquivoPerfil = 'perfil_idoso/dados_perfil.json';

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  Future<void> carregarDados() async {
    final dir = await getExternalStorageDirectory();
    if (dir == null) return;

    final caminhoDesafios = File('${dir.path}/$arquivoDesafios');
    final caminhoPerfil = File('${dir.path}/$arquivoPerfil');

    // Carregar perfil para obter pontuação atual
    if (await caminhoPerfil.exists()) {
      final perfilJson = jsonDecode(await caminhoPerfil.readAsString());
      pontuacao = perfilJson['pontuacao'] ?? 0;
    }

    // Verificar última atualização dos desafios
    if (await caminhoDesafios.exists()) {
      final desafiosJson = jsonDecode(await caminhoDesafios.readAsString());
      ultimaAtualizacao = DateTime.tryParse(desafiosJson['ultimaAtualizacao'] ?? '');

      if (ultimaAtualizacao != null && DateTime.now().difference(ultimaAtualizacao!).inHours < 24) {
        desafiosDiarios = List<Map<String, dynamic>>.from(desafiosJson['desafios']);
      }
    }

    // Se os desafios já foram concluídos ou passaram 24 horas, gerar novos desafios
    if (ultimaAtualizacao == null || DateTime.now().difference(ultimaAtualizacao!).inHours >= 24) {
      final response = await rootBundle.loadString('assets/doc/desafiosDiarios.json');
      final data = jsonDecode(response);
      desafiosDiarios = selecionarDesafiosAleatorios(List<Map<String, dynamic>>.from(data['desafios_diarios']), 3);
      ultimaAtualizacao = DateTime.now();
      await salvarDesafios(caminhoDesafios);
    }

    setState(() {});
  }

  List<Map<String, dynamic>> selecionarDesafiosAleatorios(List<Map<String, dynamic>> desafios, int quantidade) {
    desafios.shuffle(Random());
    return desafios.take(quantidade).toList();
  }

  Future<void> salvarDesafios(File caminhoDesafios) async {
    await caminhoDesafios.writeAsString(jsonEncode({
      'ultimaAtualizacao': ultimaAtualizacao.toString(),
      'desafios': desafiosDiarios
    }));
  }

  Future<void> completarDesafio(int index) async {
    final dir = await getExternalStorageDirectory();
    if (dir == null) return;
    
    final caminhoPerfil = File('${dir.path}/$arquivoPerfil');

    // Atualizar pontuação no perfil
    if (await caminhoPerfil.exists()) {
      final perfilJson = jsonDecode(await caminhoPerfil.readAsString());
      perfilJson['pontuacao'] = (perfilJson['pontuacao'] ?? 0) + 10;
      await caminhoPerfil.writeAsString(jsonEncode(perfilJson));
      pontuacao = perfilJson['pontuacao'];
    }

    setState(() {
      desafiosDiarios.removeAt(index);
    });

    // Atualizar lista de desafios
    final caminhoDesafios = File('${dir.path}/$arquivoDesafios');
    await salvarDesafios(caminhoDesafios);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Desafios Diários',
          'assets/images/estrela.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Pontuação: $pontuacao",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: desafiosDiarios.isNotEmpty
                ? ListView.builder(
                    itemCount: desafiosDiarios.length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: ListTile(
                          title: Text(desafiosDiarios[index]['descricao']),
                          trailing: ElevatedButton(
                            onPressed: () => completarDesafio(index),
                            child: const Text("Concluir"),
                          ),
                        ),
                      );
                    },
                  )
                : const Center(
                    child: Text(
                      "Aguarde 24 horas para novos desafios!",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
