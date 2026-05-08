import 'package:flutter/material.dart';
import 'package:idoso_ativo/view/telaCuidador/tela_cuidador.dart';
import 'package:idoso_ativo/view/home_view/home.dart';
import 'package:idoso_ativo/appColors.dart';

class EscolhaPerfilView extends StatefulWidget {
  const EscolhaPerfilView({super.key});

  @override
  EscolhaPerfilViewState createState() => EscolhaPerfilViewState();
}

class EscolhaPerfilViewState extends State<EscolhaPerfilView> {

  void _navegarParaIdoso() async {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MyHomePage()),
    );
  }

  void _navegarParaCuidador() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TelaCuidadorView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.corCinzaClaro,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.corAzul,
        title: Image.asset(
          'assets/images/logos/logo.png',
          width: 190,
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _botaoEscolha(
                  "Idoso", "assets/images/logos/logo5.png", _navegarParaIdoso),
              const SizedBox(height: 20),
              _botaoEscolha(
                  "Cuidador", "assets/images/estetoscopio.png", _navegarParaCuidador),
            ],
          ),
        ),
      ),
    );
  }

  Widget _botaoEscolha(String titulo, String imagem, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 150,
        decoration: const BoxDecoration(
          color: AppColors.corAzul,
          boxShadow:[
             BoxShadow(
              color: Colors.black26,
              blurRadius: 5,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Image.asset(imagem, width: 100, height: 100, color: AppColors.corBranco),
            const SizedBox(width: 10),
            Text(
              titulo,
              style: const TextStyle(
                color: AppColors.corBranco,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
