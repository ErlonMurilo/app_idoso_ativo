import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/button.dart';

class FaseConcluida extends StatelessWidget {
  final Widget reiniciarFase;

  const FaseConcluida(this.reiniciarFase, {super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Fundo semi-transparente
        Container(
          color: AppColors.corPreto.withOpacity(0.6),
        ),
        // Mensagem de parabenização
        Center(
            child: Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.symmetric(horizontal: 30),
          decoration: BoxDecoration(
              color: AppColors.corCinzaClaro,
              borderRadius: BorderRadius.circular(15)),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.corAzul,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  child: const Text(
                    'Parabéns',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      decoration: TextDecoration.none,
                      color: AppColors.corBranco,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  child: const Text(
                    'Você completou a fase com sucesso!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      decoration: TextDecoration.none,
                      color: AppColors.corBranco,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                BotaoPersonalizado('Voltar', AppColors.corAzul,
                    AppColors.corAmarelo, Icons.arrow_back, null, 200, () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                }),
                BotaoPersonalizado(
                  'Próxima fase',
                  AppColors.corAzul,
                  AppColors.corAmarelo,
                  null,
                  Icons.arrow_forward,
                  200,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => reiniciarFase,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }
}
