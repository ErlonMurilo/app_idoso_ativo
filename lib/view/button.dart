import 'package:flutter/material.dart';

class BotaoPersonalizado extends StatelessWidget {
  final String textoBotao;
  final Color corTexto;
  final Color corBotao;
  final IconData? iconeBotaoEsquerdo;
  final IconData? iconeBotaoDireito;
  final double tamanhoBotao;
  final void Function()? funcao;

  const BotaoPersonalizado(
      this.textoBotao,
      this.corTexto,
      this.corBotao,
      this.iconeBotaoEsquerdo,
      this.iconeBotaoDireito,
      this.tamanhoBotao,
      this.funcao,
      {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 20, 0, 20),
      width: tamanhoBotao,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      // height: 50,
      child: TextButton(
        onPressed: funcao,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.fromLTRB(5, 5, 10, 5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: corBotao,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (iconeBotaoEsquerdo != null) // Verifica se o ícone não é nulo
            Icon(
              iconeBotaoEsquerdo,
              color: corTexto,
            ),
          Text(
            textoBotao,
            style: TextStyle(
                fontSize: 22, letterSpacing: 2.0, fontWeight: FontWeight.bold, color: corTexto),
          ),
          if (iconeBotaoDireito != null) // Verifica se o ícone não é nulo
            Icon(
              iconeBotaoDireito,
              color: corTexto,
            ),
        ]),
      ),
    );
  }
}
