import 'package:flutter/material.dart';

import 'package:idoso_ativo/view/jogos_view/jogo_das_imagens/createEnunciado.dart';
import 'package:idoso_ativo/view/jogos_view/jogo_das_imagens/createOpcoes.dart';

class CriarFaseRelacionarImagens extends StatelessWidget {
  const CriarFaseRelacionarImagens({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TelaEnunciado(
        onAvancar: (imagensEnunciado) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  TelaOpcoes(imagensEnunciado: imagensEnunciado),
            ),
          );
        },
      ),
    );
  }
}