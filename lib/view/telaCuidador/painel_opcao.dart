import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';

class PainelOpcao extends StatelessWidget {
  final String titulo;
  final String imagem;
  final void Function() onTap;

  const PainelOpcao(this.titulo, this.imagem, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        height: 140,
        width: double.infinity,
        color: AppColors.corAzul,
        child: Row(
          children: [
            Image.asset(
              imagem,
              color: AppColors.corBranco,
            ),
            Expanded(
              child: Text(
                titulo,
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
      ),
    );
  }
}
