import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:path_provider/path_provider.dart';

class EditarPerfilView extends StatefulWidget {
  final String nome;
  final String dataNascimento ;
  final String sexo;
  final String cidade;
  final String estado;

  const EditarPerfilView({super.key, required this.nome, required this.dataNascimento, required this.sexo, required this.cidade, required this.estado});

  @override
  EditarPerfilViewState createState() => EditarPerfilViewState();
}

class EditarPerfilViewState extends State<EditarPerfilView> {
  final _formKey = GlobalKey<FormState>();

  late String nome;
  late String dataNascimento;
  late String sexo;
  late String cidade;
  late String estado;

  @override
  void initState() {
    super.initState();
    
    nome = widget.nome;
    dataNascimento = widget.dataNascimento;
    sexo = widget.sexo;
    cidade = widget.cidade;
    estado = widget.estado;
  }

  Future<void> _salvarPerfil() async {
  try {
    final directory = await getExternalStorageDirectory();
    if (directory == null) return;

    final perfilDirectory = Directory('${directory.path}/perfil_idoso');
    if (!await perfilDirectory.exists()) {
      await perfilDirectory.create();
    }

    final file = File('${perfilDirectory.path}/dados_perfil.json');

    // Variável para armazenar a pontuação existente
    int pontuacaoAtual = 0;

    // Se o arquivo já existir, ler o valor da pontuação
    if (await file.exists()) {
      String conteudo = await file.readAsString();
      Map<String, dynamic> dadosExistentes = jsonDecode(conteudo);
      pontuacaoAtual = dadosExistentes['pontuacao'] ?? 0;
    }

    // Criar novo perfil mantendo a pontuação
    final perfil = {
      'nome': nome,
      'data_nascimento': dataNascimento,
      'sexo': sexo,
      'cidade': cidade,
      'estado': estado,
      'pontuacao': pontuacaoAtual, // Mantém a pontuação existente
    };

    await file.writeAsString(jsonEncode(perfil));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil atualizado com sucesso!'))
    );
  } catch (e) {
    print("Erro ao salvar perfil: $e");
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: nome,
                decoration: const InputDecoration(labelText: 'Nome'),
                onChanged: (value) => setState(() => nome = value),
              ),
              TextFormField(
                initialValue: dataNascimento,
                decoration: const InputDecoration(labelText: 'Data de Nascimento'),
                onChanged: (value) => setState(() => dataNascimento = value),
              ),
              DropdownButtonFormField<String>(
                value: sexo.isEmpty ? null : sexo,
                decoration: const InputDecoration(labelText: 'Sexo'),
                items: ['Masculino', 'Feminino', 'Outro'].map((sexoOption) {
                  return DropdownMenuItem<String>(
                    value: sexoOption,
                    child: Text(sexoOption),
                  );
                }).toList(),
                onChanged: (value) => setState(() => sexo = value ?? ''),
              ),
              TextFormField(
                initialValue: cidade,
                decoration: const InputDecoration(labelText: 'Cidade'),
                onChanged: (value) => setState(() => cidade = value),
              ),
              TextFormField(
                initialValue: estado,
                decoration: const InputDecoration(labelText: 'Estado'),
                onChanged: (value) => setState(() => estado = value),
              ),
              const SizedBox(height: 20),
              Center(
                child: BotaoPersonalizado(
                  'Salvar Alterações',
                  AppColors.corBranco,
                  AppColors.corAzul,
                  null,
                  Icons.save,
                  260,
                  _salvarPerfil,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
