import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/jogos_view/jogo_das_imagens/escolhaResposta.dart';
import 'package:image_picker/image_picker.dart';

class TelaOpcoes extends StatefulWidget {
  final List<File> imagensEnunciado;

  const TelaOpcoes({required this.imagensEnunciado, super.key});

  @override
  State<TelaOpcoes> createState() => _TelaOpcoesState();
}

class _TelaOpcoesState extends State<TelaOpcoes> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _imagensOpcoes = [];

  void _adicionarImagemOpcao() async {
    if (_imagensOpcoes.length >= 4) return;

    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagensOpcoes.add(File(pickedFile.path));
      });
    }
  }

  void _removerImagem(int index) {
    setState(() {
      _imagensOpcoes.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Jogo das Imagens',
          'assets/images/relacionar.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Adicione 4 imagens para as opções:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Center(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(4, (index) {
                  return Column(
                    children: [
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.grey,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          image: _imagensOpcoes.length > index
                              ? DecorationImage(
                                  image: FileImage(_imagensOpcoes[index]),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: _imagensOpcoes.length > index
                            ? null
                            : Icon(
                                Icons.add_photo_alternate,
                                size: 50,
                                color: Colors.grey.withOpacity(0.5),
                              ),
                      ),
                      if (_imagensOpcoes.length > index)
                        BotaoPersonalizado(
                          'Remover ',
                          AppColors.corBranco,
                          AppColors.corVermelha,
                          null,
                          Icons.delete,
                          150,
                          () => _removerImagem(index),
                        )
                    ],
                  );
                }),
              ),
            ),
            if (_imagensOpcoes.length < 4)
              Center(
                child: BotaoPersonalizado(
                  "Adicionar Opção",
                  AppColors.corBranco,
                  AppColors.corAzul,
                  null,
                  Icons.add_photo_alternate,
                  300,
                  _adicionarImagemOpcao,
                ),
              ),
            const Spacer(),
            if (_imagensOpcoes.length == 4)
              Center(
                child: BotaoPersonalizado(
                  'Continuar',
                  AppColors.corBranco,
                  AppColors.corAzulClaro,
                  null,
                  Icons.arrow_forward,
                  250,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EscolherRespostaCorretaPage(
                          imagensOpcoes: _imagensOpcoes,
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
