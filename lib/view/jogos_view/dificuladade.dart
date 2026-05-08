import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/cacaPalavraController/cacaPalavrasController.dart';
import 'package:idoso_ativo/controller/jogosController/jogoDaMemoriaController/jogoDaMemoriaController.dart';

import 'package:idoso_ativo/model/jogosModel/cacaPalavrasModel/cacaPalavrasModel.dart';
import 'package:idoso_ativo/model/jogosModel/jogoDaMemoriaModel/jogoDaMemoriaModel.dart';

import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/jogos_view/caca_palavras/futureCacaPalavras.dart';
import 'package:idoso_ativo/view/jogos_view/jogo_da_memoria/futureJogoDaMemoria.dart';


class DificuldadeView extends StatelessWidget {
  final String categoriasJogos;

  const DificuldadeView({required this.categoriasJogos, super.key});

  void _navigateToGame(BuildContext context, String dificuldade) {
    
    switch (categoriasJogos) {
      case 'cacaPalavras':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FutureCacaPalavras(
                cacaPalavrasController:
                    CacaPalavrasController(CacaPalavrasModel(
                        dificuldade == 'facil'
                            ? 4
                            : dificuldade == 'medio'
                                ? 6
                                : 8,
                        dificuldade == 'facil'
                            ? 3
                            : dificuldade == 'medio'
                                ? 4
                                : 6,
                        dificuldade,
                        []))),
          ),
        );
        break;
      case 'jogoDaMemoria':
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => FutureJogoDaMemoria(
                    jogoDaMemoriaController:
                        JogoDaMemoriaController(JogoDaMemoriaModel(
                            numPares: dificuldade == 'facil'
                                ? 4
                                : dificuldade == 'medio'
                                    ? 6
                                    : 8,
                            dificuldade: dificuldade,
                            listaEmmojis: [])),
                  )
              ),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jogo não reconhecido!')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.corAzul,
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Jogos',
          'assets/images/jogos.png',
          () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: AppColors.corCinzaClaro,
      body: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Escolha o nível de dificuldade',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.corPreto, fontSize: 25),
            ),
            BotaoPersonalizado(
              'Fácil',
              AppColors.corBranco,
              AppColors.corAzul,
              null,
              null,
              200,
              () => _navigateToGame(context, 'facil'),
            ),
            BotaoPersonalizado(
              'Médio',
              AppColors.corBranco,
              AppColors.corAzul,
              null,
              null,
              200,
              () => _navigateToGame(context, 'medio'),
            ),
            BotaoPersonalizado(
              'Difícil',
              AppColors.corBranco,
              AppColors.corAzul,
              null,
              null,
              200,
              () => _navigateToGame(context, 'dificil'),
            ),
          ],
        ),
      ),
    );
  }
}
