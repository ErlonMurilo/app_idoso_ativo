import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';

class Servico extends StatelessWidget {
  final String? tituloServico;
  final String? imagemServico;
  final void Function() clickAction;

  const Servico(this.tituloServico, this.imagemServico, this.clickAction,
      {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: clickAction,
          child: Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.all(10),
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.corAzul, // Cor de fundo do aviso
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                    child: Image.asset(
                  imagemServico!,
                  color: AppColors.corBranco,
                )),
                Text(tituloServico!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.corBranco,
                        fontSize: 19,
                        letterSpacing: 2.0, 
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Arial')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
