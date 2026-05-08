import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/cacaPalavraController/cacaPalavrasController.dart';
import 'package:idoso_ativo/view/jogos_view/caca_palavras/caca_palavras.dart';

class FutureCacaPalavras extends StatelessWidget {
  final CacaPalavrasController cacaPalavrasController;

  const FutureCacaPalavras({required this.cacaPalavrasController, super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      // Passando o Future para o FutureBuilder
      future: cacaPalavrasController.retornarLista(cacaPalavrasController.dificuldade),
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
          List<String> palavras = snapshot.data ?? [];
          // Passa a lista para o widget CacaPalavras
          cacaPalavrasController.listaPalavras = palavras;
          return CacaPalavras(cacaPalavrasController);
        }
        // Caso não tenha dados
        return const Text('Nenhuma palavra encontrada.');
      },
    );
  }
}
