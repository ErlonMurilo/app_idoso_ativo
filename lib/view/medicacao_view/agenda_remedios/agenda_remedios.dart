import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/alarm.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:path_provider/path_provider.dart';

class AgendaRemedios extends StatefulWidget {
  const AgendaRemedios({super.key});

  @override
  State<AgendaRemedios> createState() => _AgendaRemediosState();
}

class _AgendaRemediosState extends State<AgendaRemedios> {
  Map<String, List<Map<String, dynamic>>> agendaPorDia = {
    'Domingo': [],
    'Segunda': [],
    'Terça': [],
    'Quarta': [],
    'Quinta': [],
    'Sexta': [],
    'Sábado': [],
  };

  @override
  void initState() {
    Alarme().listarAlarmesAgendados();
    super.initState();
    _carregarMedicacoes();
  }
  

  Future<void> _carregarMedicacoes() async {
    try {
      final directory = await getExternalStorageDirectory();
      if (directory == null) return;

      // Caminho completo para a pasta 'medicacoes'
    final medicacoesDirectory = Directory('${directory.path}/medicacoes');
    
    // Verifica se a pasta 'medicacoes' existe
    if (!await medicacoesDirectory.exists()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pasta de medicamentos não encontrada.")),
      );
      return;
    }

      final List<FileSystemEntity> folders = medicacoesDirectory.listSync();

      for (var folder in folders) {
        if (folder is Directory) {
          final jsonFile = File('${folder.path}/dados_medicacao.json');
          if (await jsonFile.exists()) {
            final data = jsonDecode(await jsonFile.readAsString());

            List<String> diasSelecionados =
                List<String>.from(data['selectedDays']);
            String selectedOption = data['selectedOption'] ?? '';

            // Adicionar o medicamento a todos os dias se a opção for "Todos os dias"
            if (selectedOption == 'Todos os dias') {
              agendaPorDia.forEach((dia, lista) {
                for (var horario in data['horarios']) {
                  lista.add({
                    'nome': data['nomeMedicacao'],
                    'horario': horario,
                    'quantidade': data['quantidade'],
                    'imagem': data['imagemPath'],
                  });
                }
              });
            } else {
              // Caso contrário, adiciona nos dias selecionados
              for (var dia in diasSelecionados) {
                if (agendaPorDia.containsKey(dia)) {
                  for (var horario in data['horarios']) {
                    agendaPorDia[dia]?.add({
                      'nome': data['nomeMedicacao'],
                      'horario': horario,
                      'quantidade': data['quantidade'],
                      'imagem': data['imagemPath'],
                    });
                  }
                }
              }
            }
          }
        }
      }

      // Ordena os remédios por horário dentro de cada dia
      agendaPorDia.forEach((dia, lista) {
        lista.sort((a, b) => a['horario'].compareTo(b['horario']));
      });

      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao carregar medicamentos: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Obtém o dia da semana atual
    String diaAtual = obterDiaSemanaAtual();
    DateTime dataAtual = DateTime.now();

    // Criar lista ordenada com nomes personalizados (Hoje - data, Amanhã - data, dias reais)
    List<Map<String, String>> diasOrdenados = [];
    bool encontrouDiaAtual = false;

    agendaPorDia.forEach((dia, lista) {
      if (dia == diaAtual || encontrouDiaAtual) {
        String dataFormatada = formatarData(dataAtual);

        if (diasOrdenados.isEmpty) {
          diasOrdenados.add({'nome': 'Hoje', 'data': dataFormatada});
        } else if (diasOrdenados.length == 1) {
          diasOrdenados.add({
            'nome': 'Amanhã',
            'data': formatarData(dataAtual.add(const Duration(days: 1)))
          });
        } else {
          diasOrdenados.add({
            'nome': dia,
            'data': formatarData(
                dataAtual.add(Duration(days: diasOrdenados.length)))
          });
        }
        encontrouDiaAtual = true;
      }
    });

    return Scaffold(
      backgroundColor: AppColors.corCinzaClaro,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.corAzul,
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Agenda',
          'assets/images/agenda.png',
          () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: agendaPorDia.values.every((list) => list.isEmpty)
            ? const Center(
                child: Text(
                  "Nenhum medicamento agendado",
                  style: TextStyle(fontSize: 20),
                ),
              )
            : ListView.builder(
                itemCount: diasOrdenados.length,
                itemBuilder: (context, index) {
                  final diaNome = diasOrdenados[index]['nome']!;
                  final diaData = diasOrdenados[index]['data']!;
                  final listaRemedios = index == 0
                      ? agendaPorDia[diaAtual]
                      : index == 1
                          ? agendaPorDia[obterProximoDia(diaAtual)]
                          : agendaPorDia[diasOrdenados[index]['nome']];

                  if (listaRemedios == null || listaRemedios.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return ExpansionTile(
                    title: Text(
                      '$diaNome - $diaData',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.corAzul,
                      ),
                    ),
                    initiallyExpanded: true,
                    children: listaRemedios.map((remedio) {
                      return Card(
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 15),
                        child: ListTile(
                          leading: Image.file(
                            File(remedio['imagem']),
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                          title: Text(
                            remedio['nome'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            'Horário: ${remedio['horario']}\nQuantidade: ${remedio['quantidade']}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          trailing:
                              const Icon(Icons.alarm, color: AppColors.corAzul),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
      ),
    );
  }

// Função para obter o nome do dia da semana atual
  String obterDiaSemanaAtual() {
    DateTime now = DateTime.now();
    List<String> diasSemana = [
      'Domingo',
      'Segunda',
      'Terça',
      'Quarta',
      'Quinta',
      'Sexta',
      'Sábado'
    ];
    return diasSemana[now.weekday % 7];
  }

// Função para obter o próximo dia da semana
  String obterProximoDia(String diaAtual) {
    List<String> diasSemana = [
      'Domingo',
      'Segunda',
      'Terça',
      'Quarta',
      'Quinta',
      'Sexta',
      'Sábado'
    ];
    int index = diasSemana.indexOf(diaAtual);
    return diasSemana[(index + 1) % 7];
  }

// Função para formatar a data no formato DD/MM/YYYY
  String formatarData(DateTime data) {
    return "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}";
  }
}
