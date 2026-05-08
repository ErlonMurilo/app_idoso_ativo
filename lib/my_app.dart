import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:idoso_ativo/cadastro_perfil.dart';
import 'package:idoso_ativo/escolha_versao.dart';
import 'package:path_provider/path_provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> _verificarPerfil() async {
    final directory = await getExternalStorageDirectory();
    if (directory == null) {
      return false;
    }

    final perfilDirectory = Directory('${directory.path}/perfil_idoso');

    if (!await perfilDirectory.exists()) {
      return false;
    }

    final file = File('${perfilDirectory.path}/dados_perfil.json');

    if (!await file.exists()) {
      return false;
    }


    return true;

  }

  @override
  Widget build(BuildContext context) {
    void orientacaoVertical() {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }

    orientacaoVertical();

    return MaterialApp(
      title: 'Idoso Ativo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: FutureBuilder<bool>(
        future: _verificarPerfil(),
        builder: (context, snapshot) {
          print(snapshot.data == true);
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else {
            return snapshot.data == true
                ? const EscolhaPerfilView()
                : const CadastroPerfilView();
          }
        },
      ),
    );
  }
}
