import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';

class AppbarCustomizado extends StatelessWidget {
  final String tituloSecao;
  final String tituloImagem;
  final void Function() funcaoVoltar;

  const AppbarCustomizado(
      this.tituloSecao, this.tituloImagem, this.funcaoVoltar,
      {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(

      margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Row(
        children: [
          TextButton(
            onPressed: funcaoVoltar, 
            style: TextButton.styleFrom(
              padding: const EdgeInsets.fromLTRB(5, 5, 10, 5),
              shape: RoundedRectangleBorder(
                side: const BorderSide(width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              backgroundColor: AppColors.corAmarelo,
            ),
            child: const Row(children: [
              Icon(
                Icons.arrow_back,
                color: AppColors.corAzul,
              ),
              Text(
                'Voltar',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.corAzul),
              )
            ]),
          ),
          Expanded(
            child: Text(
              tituloSecao,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.corBranco,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
              margin: const EdgeInsets.fromLTRB(20, 10, 0, 10),
              child: Image.asset(
                tituloImagem,
                color: AppColors.corBranco,
              )),
        ],
      ),
    );
  }
}
