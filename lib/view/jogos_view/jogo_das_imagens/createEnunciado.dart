import "dart:io";

import "package:flutter/material.dart";
import "package:idoso_ativo/appColors.dart";
import "package:idoso_ativo/view/app_bar.dart";
import "package:idoso_ativo/view/button.dart";
import "package:image_picker/image_picker.dart";

class TelaEnunciado extends StatefulWidget {
  final Function(List<File>) onAvancar;

  const TelaEnunciado({required this.onAvancar, super.key});

  @override
  State<TelaEnunciado> createState() => _TelaEnunciadoState();
}

class _TelaEnunciadoState extends State<TelaEnunciado> {
  final ImagePicker _picker = ImagePicker();
  final List<File> _imagensEnunciado = [];

  void _adicionarImagemEnunciado() async {
    if (_imagensEnunciado.length >= 2) return;

    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagensEnunciado.add(File(pickedFile.path));
      });
    }
  }

  void _removerImagem(int index) {
    setState(() {
      _imagensEnunciado.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Jogo das Imagens',
          'assets/images/relacionar.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              'Adicione uma ou mais imagens para o enunciado:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Center(
                child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(2, (index) {
                      return Column(
                        children: [
                          Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.grey,
                                style: BorderStyle.solid,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              image: _imagensEnunciado.length > index
                                  ? DecorationImage(
                                      image:
                                          FileImage(_imagensEnunciado[index]),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: _imagensEnunciado.length > index
                                ? null
                                : Icon(
                                    Icons.add_photo_alternate,
                                    size: 50,
                                    color: Colors.grey.withOpacity(0.5),
                                  ),
                          ),
                          if (_imagensEnunciado.length > index)
                            BotaoPersonalizado(
                                'Remover ',
                                AppColors.corBranco,
                                AppColors.corVermelha,
                                null,
                                Icons.delete,
                                150,
                                () => _removerImagem(index))
                        ],
                      );
                    }))),
            if (_imagensEnunciado.length < 2)
              BotaoPersonalizado(
                  "Adicionar Imagem  ",
                  AppColors.corBranco,
                  AppColors.corAzul,
                  null,
                  Icons.add_photo_alternate,
                  300,
                  _adicionarImagemEnunciado),
            const Spacer(),
            BotaoPersonalizado(
              'Continuar',
              AppColors.corBranco,
              AppColors.corAzulClaro,
              null,
              Icons.arrow_forward,
              200,
              () {
                if (_imagensEnunciado.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'É necessário adicionar pelo menos uma imagem para continuar.',
                        style: TextStyle(fontSize: 16),
                      ),
                      duration: Duration(seconds: 3),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else {
                  widget.onAvancar(_imagensEnunciado);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
