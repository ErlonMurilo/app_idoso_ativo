import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/jogoDaMemoriaController/jogoDaMemoriaController.dart';
import 'package:idoso_ativo/view/jogos_view/jogo_da_memoria/jogo_da_memoria.dart';

class FutureJogoDaMemoria extends StatelessWidget {
  final JogoDaMemoriaController jogoDaMemoriaController;

  const FutureJogoDaMemoria({required this.jogoDaMemoriaController, super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<List<String>>>(
      // Passando o Future para o FutureBuilder
      future:  jogoDaMemoriaController.retornarLista(),
      builder: (context, snapshot) {
        // Se o Future ainda está carregando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        // Se houve um erro
        else if (snapshot.hasError) {
          return Text(
            'Erro: ${snapshot.error}',
            style: const TextStyle(color: AppColors.corAzul),
          );
        }
        // Se o Future foi resolvido com sucesso
        else if (snapshot.hasData) {
          // A lista de palavras resolvida
          List<List<String>> listaEmmojis = snapshot.data ?? [];
          // Passa a lista para o widget CacaPalavras
          // jogoDaMemoriaController.listaPalavras = listaEmmojis;
          jogoDaMemoriaController.listaEmmojis = listaEmmojis;
          return JogoMemoria(jogoDaMemoriaController: jogoDaMemoriaController,);
        }
        // Caso não tenha dados
        return const Text('Nenhuma palavra encontrada.');
      },
    );
  }
}
