import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/informacoes/editar_perfil.dart';
import 'package:path_provider/path_provider.dart';

class PerfilIdosoView extends StatefulWidget {
  const PerfilIdosoView({Key? key}) : super(key: key);

  @override
  _PerfilIdosoViewState createState() => _PerfilIdosoViewState();
}

class _PerfilIdosoViewState extends State<PerfilIdosoView> {
  late Future<Map<String, dynamic>> _perfilIdoso;

  @override
  void initState() {
    super.initState();
    _perfilIdoso = _lerPerfilIdoso();
  }

  Future<Map<String, dynamic>> _lerPerfilIdoso() async {
    try {
      final directory = await getExternalStorageDirectory();
      if (directory == null) throw Exception("Diretório não encontrado!");

      final perfilDirectory = Directory('${directory.path}/perfil_idoso');

      if (!await perfilDirectory.exists()) {
        throw Exception("Perfil do idoso não encontrado!");
      }

      final file = File('${perfilDirectory.path}/dados_perfil.json');

      if (!await file.exists()) {
        throw Exception("Arquivo JSON não encontrado!");
      }

      final conteudo = await file.readAsString();
      final dados = jsonDecode(conteudo);

      return dados;
    } catch (e) {
      return {'erro': 'Erro ao ler o perfil: $e'};
    }
  }

  // Função para calcular a idade
  int _calcularIdade(String dataNascimento) {
  DateTime hoje = DateTime.now();

  // Separando dia, mês e ano da string recebida
  List<String> partes = dataNascimento.split('/');
  int dia = int.parse(partes[0]);
  int mes = int.parse(partes[1]);
  int ano = int.parse(partes[2]);

  // Criando a data de nascimento no formato correto
  DateTime nascimento = DateTime(ano, mes, dia);

  // Calculando a idade
  int idade = hoje.year - nascimento.year;
  if (hoje.month < nascimento.month ||
      (hoje.month == nascimento.month && hoje.day < nascimento.day)) {
    idade--; // Ainda não fez aniversário este ano
  }

  return idade;
}


  void _editarPerfil(Map<String, dynamic> perfil) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditarPerfilView(
          nome: perfil['nome'] ?? '',
          dataNascimento: perfil['data_nascimento'] ?? '',
          sexo: perfil['sexo'] ?? '',
          cidade: perfil['cidade'] ?? '',
          estado: perfil['estado'] ?? '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Informações',
          'assets/images/informacao.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _perfilIdoso,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Erro: ${snapshot.error}"));
          }

          final perfil = snapshot.data;

          if (perfil == null || perfil.containsKey('erro')) {
            return const Center(child: Text("Nenhum perfil encontrado."));
          }

          String dataNascimento = perfil['data_nascimento'] ?? '';
          String idade = 'N/A';
          if (dataNascimento.isNotEmpty) {
            idade = '${_calcularIdade(dataNascimento)} anos';
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              color: AppColors.corCinzaVariacao1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nome: ${perfil['nome'] ?? 'Não disponível'}',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Data de Nascimento: $dataNascimento ($idade)', // Exibindo a idade ao lado
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sexo: ${perfil['sexo'] ?? 'Não disponível'}',
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cidade: ${perfil['cidade'] ?? 'Não disponível'}',
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Estado: ${perfil['estado'] ?? 'Não disponível'}',
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: BotaoPersonalizado('Editar Perfil', AppColors.corBranco,
                        AppColors.corAzulClaro, Icons.edit, null, 200, () {
                      _editarPerfil(perfil);
                    }),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
