import 'package:flutter/material.dart';

class PainelDeServicos extends StatelessWidget {
  final List<Widget> listaServicos;

  const PainelDeServicos(this.listaServicos, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: listaServicos,
      
    );
  }
}
