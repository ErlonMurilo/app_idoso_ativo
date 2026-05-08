import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/medicacao_view/visualizar_remedios/detalhe_medicacao.dart';
import 'package:idoso_ativo/view/medicacao_view/visualizar_remedios/painel_de_remedios.dart';
import 'package:path_provider/path_provider.dart';

class ListaMedicacoes extends StatefulWidget {
  const ListaMedicacoes({super.key});

  @override
  State<ListaMedicacoes> createState() => _ListaMedicacoesState();
}

class _ListaMedicacoesState extends State<ListaMedicacoes> {
  List<Map<String, dynamic>> medicacoes = [];
  int _indiceInicial = 0;
  final int _itensPorPagina = 3;

  @override
  void initState() {
    super.initState();
    _carregarMedicacoes();
  }

  Future<void> _carregarMedicacoes() async {
    try {
      final directory = await getExternalStorageDirectory();
      if (directory == null) return;

      final List<FileSystemEntity> folders = directory.listSync();
      for (var folder in folders) {
        if (folder is Directory) {
          final jsonFile = File('${folder.path}/dados_medicacao.json');
          if (await jsonFile.exists()) {
            final data = jsonDecode(await jsonFile.readAsString());
            setState(() {
              medicacoes.add(data);
            });
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao carregar medicamentos: $e")),
      );
    }
  }

  void _scrollUp() {
    if (_indiceInicial > 0) {
      setState(() {
        _indiceInicial--;
      });
    }
  }

  void _scrollDown() {
    if (_indiceInicial + _itensPorPagina < medicacoes.length) {
      setState(() {
        _indiceInicial++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final listaVisivel =
        medicacoes.skip(_indiceInicial).take(_itensPorPagina).toList();

    return Scaffold(
      backgroundColor: AppColors.corCinzaClaro,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.corAzul,
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Medicação',
          'assets/images/medicacoes.png',
          () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        margin: const EdgeInsets.all(20),
        child: Column(
          children: [
            _indiceInicial == 0 || medicacoes.isEmpty
                ? const BotaoPersonalizado(
                    'Subir Tela',
                    AppColors.corCinzaClaro,
                    AppColors.corCinza,
                    null,
                    Icons.arrow_upward,
                    200,
                    null,
                  )
                : BotaoPersonalizado(
                    'Subir Tela',
                    AppColors.corAzul,
                    AppColors.corAmarelo,
                    null,
                    Icons.arrow_upward,
                    200,
                    _scrollUp,
                  ),
            Expanded(
              child: medicacoes.isEmpty
                  ? const Center(
                      child: Text(
                        "Nenhuma medicação cadastrada",
                        style: TextStyle(fontSize: 20),
                      ),
                    )
                  : ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: listaVisivel.length,
                      itemBuilder: (context, index) {
                        final medicamento = listaVisivel[index];
                        return PainelDeRemedio(
                          medicamento['nomeMedicacao'],
                          medicamento['imagemPath'],
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DetalhesMedicacao(
                                  medicacao: {
                                    'nomeMedicacao':
                                        medicamento['nomeMedicacao'],
                                    'imagemPath': medicamento['imagemPath'],
                                    'selectedOption':
                                        medicamento['selectedOption'],
                                    'selectedDays': medicamento['selectedDays'],
                                    'quantidade': medicamento['quantidade'],
                                    'numeroAplicacoes':
                                        medicamento['numeroAplicacoes'],
                                    'horarios': medicamento['horarios'],
                                  },
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
            (_indiceInicial + _itensPorPagina >= medicacoes.length ||
                    medicacoes.isEmpty)
                ? const BotaoPersonalizado(
                    'Descer Tela',
                    AppColors.corCinzaClaro,
                    AppColors.corCinza,
                    null,
                    Icons.arrow_downward,
                    250,
                    null,
                  )
                : BotaoPersonalizado(
                    'Descer Tela',
                    AppColors.corAzul,
                    AppColors.corAmarelo,
                    null,
                    Icons.arrow_downward,
                    250,
                    _scrollDown,
                  ),
          ],
        ),
      ),
    );
  }
}
