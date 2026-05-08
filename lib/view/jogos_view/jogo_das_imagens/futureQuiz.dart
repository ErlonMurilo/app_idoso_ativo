import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/controller/jogosController/jogoDasImagens/jogoDasImagensController.dart';
import 'package:idoso_ativo/model/jogosModel/jogoDasImagens/faseImagens.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/jogos_view/fase_view.dart';

class FutureJogoDasImagens extends StatelessWidget {
  final JogoDasImagensController jogoDasImagensController;

  const FutureJogoDasImagens({required this.jogoDasImagensController, super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FaseImagens>>(
      // Passando o Future para o FutureBuilder
      future: jogoDasImagensController.retornarPerguntasJogoDasImagens(),
      builder: (context, snapshot) {
        // Se o Future ainda está carregando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
              appBar: AppBar(
                leadingWidth: double.infinity,
                leading: AppbarCustomizado(
                  'Jogos',
                  'assets/images/jogos.png',
                  () {
                    Navigator.pop(context);
                  },
                ),
                backgroundColor: AppColors.corAzul,
              ),
              body: Container(
                color: AppColors.corCinzaClaro,
                child: const Center(
                  child: CircularProgressIndicator(
                    backgroundColor: AppColors.corAzul,
                    color: AppColors.corAmarelo,
                  ),
                ),
              ));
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
          List<FaseImagens> listaFases= snapshot.data ?? [];
          
          // Passa a lista para o widget CacaPalavras
          jogoDasImagensController.listaFases = listaFases;
          
          return FaseView(null, jogoDasImagensController);
        }
        // Caso não tenha dados
        return const Text('Nenhuma palavra encontrada.');
      },
    );
  }
}
