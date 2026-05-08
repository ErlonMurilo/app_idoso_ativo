import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/medicacao_view/cadastro_medicacao/tipo_medicacao.dart';
import 'package:idoso_ativo/view/telaMicrofone.dart';
import 'package:speech_to_text/speech_to_text.dart';

class CadastroMedicacao extends StatefulWidget {
  const CadastroMedicacao({super.key});

  @override
  CadastroMedicacaoState createState() => CadastroMedicacaoState();
}

class CadastroMedicacaoState extends State<CadastroMedicacao> {
  final TextEditingController _medicacaoController = TextEditingController();
  bool _isListening = false;
  String _spokenText = "";
  SpeechToText speechToText = SpeechToText();
  bool _overlayShown = false;

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  void _startListening() async {
    bool available = await speechToText.initialize();

    if (available) {
      setState(() {
        _isListening = true;
        _overlayShown = true; 
      });

      Navigator.push(
        context,
        PageRouteBuilder(
          opaque: false,
          barrierDismissible: false,
          pageBuilder: (_, __, ___) => const TelaMicrofone(),
        ),
      );

      speechToText.listen(
        localeId: 'pt_BR',
        onResult: (result) {
          if (mounted) {
            setState(() {
              _spokenText = result.recognizedWords;
              _medicacaoController.text = _spokenText;
              _isListening = false;
            });
          }
          if (_overlayShown && Navigator.canPop(context)) {
            Navigator.of(context).pop();
            _overlayShown = false; 
          }
        },
      );

      Future.delayed(const Duration(seconds: 6), () {
        if (_isListening) {
          if (mounted) {
            setState(() {
              _isListening = false;
              speechToText.stop();
            });
          }
          if (_overlayShown && Navigator.canPop(context)) {
            Navigator.of(context).pop();
            _overlayShown = false; 
          }
        }
      });
    } else {
      if (mounted) {
        setState(() {
          _isListening = false;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reconhecimento de voz não disponível.')),
      );
    }
  }

  void _stopListening() {
    speechToText.stop();
    setState(() => _isListening = false);
  }

  Future<void> _tirarFoto() async {
    final XFile? imagemSelecionada = await _picker.pickImage(source: ImageSource.camera);
    if (imagemSelecionada != null) {
      setState(() {
        _imageFile = File(imagemSelecionada.path);
      });
    }
  }

  void _validarCampos() {
    if (_medicacaoController.text.isEmpty || _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Preencha todos os campos antes de avançar."),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TipoMedicacaoScreen(
            nomeMedicacao: _medicacaoController.text,
            imagemMedicacao: _imageFile!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Medicação',
          'assets/images/medicacoes.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Nome da medicação:",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const Divider(color: AppColors.corPreto),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _medicacaoController,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: AppColors.corBranco,
                      border: OutlineInputBorder(),
                      hintText: "Digite ou fale o nome da medicação...",
                      hintStyle: TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.mic),
                  color: AppColors.corPreto,
                  onPressed: () {
                    if (_isListening) {
                      _stopListening();
                    } else {
                      _startListening();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "Adicionar imagem:",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const Divider(color: AppColors.corPreto),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _tirarFoto,
              child: DottedBorder(
                borderType: BorderType.RRect,
                radius: const Radius.circular(12),
                color: Colors.black,
                dashPattern: const [6, 6],
                strokeWidth: 2,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  color: Colors.grey[200],
                  child: _imageFile == null
                      ? Center(
                          child: Icon(
                            Icons.add_a_photo,
                            size: 50,
                            color: Colors.grey.withOpacity(0.5),
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _imageFile!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: 200,
                          ),
                        ),
                ),
              ),
            ),
            Center(
              child: BotaoPersonalizado(
                "Tirar Foto",
                AppColors.corBranco,
                AppColors.corAzul,
                null,
                Icons.camera_alt,
                300,
                _tirarFoto,
              ),
            ),
            const Spacer(),
            const Divider(color: AppColors.corPreto),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BotaoPersonalizado(
                  "Cancelar ",
                  AppColors.corBranco,
                  AppColors.corVermelha,
                  null,
                  Icons.cancel_rounded,
                  160,
                  () {
                    Navigator.pop(context);
                  },
                ),
                BotaoPersonalizado(
                  "Avançar ",
                  AppColors.corBranco,
                  AppColors.corAzulClaro,
                  null,
                  Icons.arrow_forward,
                  160,
                  _validarCampos,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
