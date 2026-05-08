import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/jogos_view/painel_de_jogo.dart';
import 'package:idoso_ativo/view/telaCuidador/relatorios/relatorios_jogos/relatorio_caca_palavra.dart';

class RelatorioJogos extends StatelessWidget {
  const RelatorioJogos({super.key});

  @override
  Widget build(BuildContext context) {
    void abrirRelatorioCacaPalavras(String categoriasJogos) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => RelatorioCacaPalavra()),
      );
    }

    return MaterialApp(
        home: Scaffold(
      backgroundColor: AppColors.corCinzaClaro,
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Relatórios',
          'assets/images/estetoscopio.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PainelDeJogo('Caça Palavras', 'assets/images/lupa.png', () {
            abrirRelatorioCacaPalavras('cacaPalavras');
          }),
          PainelDeJogo('Jogo da Memória', 'assets/images/cerebro.png', () {
            abrirRelatorioCacaPalavras('jogoDaMemoria');
          }),
          PainelDeJogo('Quiz', 'assets/images/interrogacao.png', () {
            abrirRelatorioCacaPalavras('jogoDaMemoria');
          }),
          PainelDeJogo('Identificar Imagens', 'assets/images/relacionar.png',
              () {
            abrirRelatorioCacaPalavras('jogoDaMemoria');
          }),
        ],
      ),
    ));
  }
}
