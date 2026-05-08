import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/telaCuidador/painel_opcao.dart';
import 'package:idoso_ativo/view/telaCuidador/relatorios/relatorios_jogos/menu_jogos.dart';
import 'package:idoso_ativo/view/telaCuidador/relatorios/relatorios_questionario/relatorio_questionario.dart';

class TelaCuidadorView extends StatelessWidget {
  const TelaCuidadorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Cuidador',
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
          PainelOpcao(
            'Relatórios de Questionário',
            'assets/images/estetoscopio.png',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const RelatorioQuestionariosView()),
              );

              // Navegar para a tela de relatórios de questionário
            },
          ),
          PainelOpcao(
            'Relatórios de Jogos',
            'assets/images/jogos.png',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RelatorioJogos()),
              );

              // Navegar para a tela de relatórios de jogos
            },
          ),
          PainelOpcao(
            'Relatórios de Desafios',
            'assets/images/estrela.png',
            () {
              // Navegar para a tela de relatórios de desafios
            },
          ),
          PainelOpcao(
            'Cadastrar Exercícios',
            'assets/images/exercicio.png',
            () {
              // Navegar para a tela de cadastro de exercícios
            },
          ),
        ],
      ),
    );
  }
}
