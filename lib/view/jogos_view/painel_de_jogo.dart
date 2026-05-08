import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';

class PainelDeJogo extends StatelessWidget {
  final String tituloJogo;
  final String tituloImagem;
  final void Function() clickAction;

  const PainelDeJogo(this.tituloJogo, this.tituloImagem, this.clickAction,
      {super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: clickAction,
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          height: 140,
          width: double.infinity,
          color: AppColors.corAzul,
          child: Row(
            children: [
              Image.asset(
                tituloImagem,
                color: AppColors.corBranco,
              ),
              Expanded(
                child: Text(
                  tituloJogo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.corBranco,
                    fontSize: 22,
                    letterSpacing: 2.0, 
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            ],
          ),
        ));
  }
}
