import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';

class PainelDeMedicacao extends StatelessWidget {
  final String tituloMensagem;
  final String tituloImagem;
  final void Function() clickAction;

  const PainelDeMedicacao(
      this.tituloMensagem, this.tituloImagem, this.clickAction,
      {super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: clickAction,
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.fromLTRB(0, 20, 0, 0),
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.corAzul,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Image.asset(
                tituloImagem,
                color: AppColors.corBranco,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  tituloMensagem,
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
