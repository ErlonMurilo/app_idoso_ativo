import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';

class EscolherRespostaCorretaPage extends StatefulWidget {
  final List<File> imagensOpcoes;

  const EscolherRespostaCorretaPage({
    super.key,
    required this.imagensOpcoes,
  });

  @override
  State<EscolherRespostaCorretaPage> createState() =>
      _EscolherRespostaCorretaPageState();
}

class _EscolherRespostaCorretaPageState
    extends State<EscolherRespostaCorretaPage> {
  int? _indiceRespostaCorreta;

  void _salvarFase() {
    if (_indiceRespostaCorreta == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione a opção correta antes de salvar.'),
          duration: Duration(seconds: 3),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fase salva com sucesso!'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
    Navigator.pop(context);
    Navigator.pop(context);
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
            const Text(
              'Selecione a resposta correta:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Center(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(widget.imagensOpcoes.length, (index) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _indiceRespostaCorreta == index
                          ? AppColors.corAzul
                          : AppColors.corCinzaVariacao1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      fixedSize: const Size(140, 50),
                    ),
                    onPressed: () {
                      setState(() {
                        _indiceRespostaCorreta = index;
                      });
                    },
                    child: Text(
                      'Opção ${index + 1}',
                      style: TextStyle(
                          fontSize: 20,
                          color: _indiceRespostaCorreta == index
                              ? AppColors.corBranco
                              : AppColors.corPreto),
                    ),
                  );
                }),
              ),
            ),
            const Spacer(),
            Center(
              child: BotaoPersonalizado(
                'Salvar Fase',
                AppColors.corBranco,
                AppColors.corVerde,
                null,
                Icons.save,
                250,
                _salvarFase,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
