import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';

class PainelDeRemedio extends StatelessWidget {
  final String tituloRemedio;
  final String tituloImagem;
  final void Function() clickAction;

  const PainelDeRemedio(this.tituloRemedio, this.tituloImagem, this.clickAction,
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
              Image.file(
                File(tituloImagem),
                // width: 80,
                // height: 80,
                fit: BoxFit.cover,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  tituloRemedio,
                  maxLines: 2, // Limita a 2 linhas
                  overflow: TextOverflow.ellipsis,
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
