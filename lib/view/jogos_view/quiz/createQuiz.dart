import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/jogos_view/quiz/createPerguntas.dart';

class CriarFaseQuiz extends StatefulWidget {
  const CriarFaseQuiz({super.key});

  @override
  CriarFaseQuizState createState() => CriarFaseQuizState();
}

class CriarFaseQuizState extends State<CriarFaseQuiz> {
  int numeroDePerguntas = 1;
  String tipoResposta = 'Verdadeiro ou Falso';

  void _avancarParaCriacaoPerguntas(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CriarPerguntaIndividualScreen(
          numeroDePerguntas: numeroDePerguntas,
          tipoResposta: tipoResposta,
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
          'Criar Nova Fase',
          'assets/images/jogos.png',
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
            const Spacer(),
            // Texto de escolha do número de perguntas
            const Text(
              'Escolha o número de perguntas:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Botões enumerados de 1 a 10
            Container(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
              decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(style: BorderStyle.solid))),
              child: Center(
                child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(
                  10,
                  (index) => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: numeroDePerguntas == index + 1
              ? AppColors.corAzul
              : AppColors.corCinzaVariacao1,
                      foregroundColor: numeroDePerguntas == index + 1
              ? Colors.white
              : Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      fixedSize: const Size(70, 60), // Tamanho ajustado
                    ),
                    onPressed: () {
                      setState(() {
                        numeroDePerguntas = index + 1;
                      });
                    },
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(fontSize: 20), // Tamanho ajustado
                      softWrap: false, // Impede quebra de linha
                      overflow: TextOverflow.clip, // Garante que o texto não ultrapasse os limites
                    ),
                  ),
                ),
              ),
              
              ),
            ),

            const Spacer(),

            // Tipo de resposta
            const Text(
              'Escolha o tipo de resposta:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            RadioListTile<String>(
              title: const Text('Verdadeiro ou Falso', style: TextStyle(fontSize: 22)),
              value: 'Verdadeiro ou Falso',
              groupValue: tipoResposta,
              onChanged: (value) {
                setState(() {
                  tipoResposta = value!;
                });
              },
            ),
            RadioListTile<String>(
              title: const Text('Múltipla Escolha', style: TextStyle(fontSize: 22)),
              value: 'Múltipla Escolha',
              groupValue: tipoResposta,
              onChanged: (value) {
                setState(() {
                  tipoResposta = value!;
                });
              },
            ),
            const Spacer(),

            // Botão Avançar
            Center(
              child: BotaoPersonalizado(
                'Avançar',
                AppColors.corBranco,
                AppColors.corAzulClaro,
                null,
                Icons.arrow_forward,
                200,
                () => _avancarParaCriacaoPerguntas(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
