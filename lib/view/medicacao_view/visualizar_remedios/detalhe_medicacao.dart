import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/main.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/home_view/home.dart';
import 'package:idoso_ativo/view/medicacao_view/edit.dart';

class DetalhesMedicacao extends StatelessWidget {
  final Map<String, dynamic> medicacao;

  const DetalhesMedicacao({super.key, required this.medicacao});

  void _confirmarExclusao(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: const Text('Tem certeza que deseja excluir esta medicação?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              
              // 1. Buscar todos os alarmes pendentes
              List<PendingNotificationRequest> notificacoes =
                  await flutterLocalNotificationsPlugin
                      .pendingNotificationRequests();

              // 2. Filtrar os alarmes dessa medicação específica
              List<int> idsParaCancelar = notificacoes
                  .where((notificacao) =>
                      notificacao.title == medicacao['nomeMedicacao'])
                  .map((notificacao) => notificacao.id)
                  .toList();

              // 3. Cancelar todos os alarmes relacionados à medicação
              for (int id in idsParaCancelar) {
                await flutterLocalNotificationsPlugin.cancel(id);
                print('Alarme cancelado: ID $id');
              }

              // 4. Excluir os arquivos da medicação
              final Directory pastaMedicacao =
                  Directory(medicacao['imagemPath']).parent;
              if (await pastaMedicacao.exists()) {
                try {
                  await pastaMedicacao.delete(recursive: true);

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const MyHomePage()),
                  );
                } catch (e) {
                  Future.delayed(Duration.zero, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Erro ao excluir a medicação: $e')),
                    );
                  });
                }
              }
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.corCinzaClaro,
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
      body: Center(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.corCinzaVariacao1,
                // borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicacao['nomeMedicacao'],
                    style: const TextStyle(
                      color: AppColors.corAzul,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    color: AppColors.corBranco,
                    child: Image.file(
                      File(medicacao['imagemPath']),
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Como usar o remédio:',
                    style: TextStyle(
                      color: AppColors.corAzul,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(
                      color: AppColors.corAzul,
                      // borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        medicacao['selectedOption'].toString() ==
                                'Todos os dias'
                            ? const Text(
                                'Todos os dias',
                                style: TextStyle(
                                  color: AppColors.corAmarelo,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : Text(
                                medicacao['selectedDays']
                                    .toString()
                                    .replaceAll('[', '')
                                    .replaceAll(']', ''),
                                style: const TextStyle(
                                  color: AppColors.corAmarelo,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                        const Divider(color: AppColors.corBranco),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.medication, color: Colors.white),
                            const SizedBox(width: 5),
                            Text(
                              medicacao['quantidade'],
                              style: const TextStyle(
                                color: AppColors.corAmarelo,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(color: AppColors.corBranco),
                        Text(
                          '${medicacao['numeroAplicacoes']} vez ao dia',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(
                      color: AppColors.corAzul,
                      // borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        for (var hora in medicacao['horarios'])
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.access_time,
                                  color: Colors.yellow),
                              const SizedBox(width: 5),
                              Text(
                                'Hora: $hora h',
                                style: const TextStyle(
                                  color: AppColors.corAmarelo,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BotaoPersonalizado(
                  'Editar',
                  AppColors.corBranco,
                  AppColors.corAzulClaro,
                  Icons.edit,
                  null,
                  150,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CadastroMedicacaoScreen(
                          medicacao: medicacao,
                          isEditing: true,
                        ),
                      ),
                    ).then((updatedMedicacao) {
                      if (updatedMedicacao != null) {
                        Navigator.pop(context, updatedMedicacao);
                      }
                    });
                  },
                ),
                const SizedBox(width: 20),
                BotaoPersonalizado(
                  'Excluir',
                  AppColors.corBranco,
                  Colors.red,
                  Icons.delete,
                  null,
                  150,
                  () => _confirmarExclusao(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
