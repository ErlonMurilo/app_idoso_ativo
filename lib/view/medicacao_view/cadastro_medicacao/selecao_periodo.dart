import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:idoso_ativo/alarm.dart';
import 'package:path_provider/path_provider.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';

class SelecaoPeriodoScreen extends StatefulWidget {
  final String nomeMedicacao;
  final File imagemMedicacao;
  final String tipoMedicacao;
  final String quantidade;
  final int numeroAplicacoes;
  final List<String> horarios;
  final String? selectedOption;
  final List<String> selectedDays;

  const SelecaoPeriodoScreen({
    super.key,
    required this.nomeMedicacao,
    required this.imagemMedicacao,
    required this.tipoMedicacao,
    required this.quantidade,
    required this.numeroAplicacoes,
    required this.horarios,
    required this.selectedOption,
    required this.selectedDays,
  });

  @override
  State<SelecaoPeriodoScreen> createState() => _SelecaoPeriodoScreenState();
}

@override
class _SelecaoPeriodoScreenState extends State<SelecaoPeriodoScreen> {
  String _timePeriod = "Semanas";
  int _selectedQuantity = 1;

  bool _validateSelection() {
    return _timePeriod.isNotEmpty && _selectedQuantity > 0;
  }

  Future<void> _saveData() async {
    if (!_validateSelection()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Preencha todos os campos antes de salvar."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        throw Exception("Não foi possível acessar o armazenamento.");
      }

      // Criando pasta para a medicação
      final medPath = Directory("${directory.path}/medicacoes/${widget.nomeMedicacao}");
      if (!await medPath.exists()) {
        await medPath.create(recursive: true);
      }

      // Salvando imagem na pasta da medicação
      final imagePath =
          '${medPath.path}/${widget.imagemMedicacao.path.split('/').last}';
      await widget.imagemMedicacao.copy(imagePath);

      

      // Criando dados em formato JSON
      final Map<String, dynamic> dadosMedicacao = {
        "nomeMedicacao": widget.nomeMedicacao,
        "tipoMedicacao": widget.tipoMedicacao,
        "quantidade": widget.quantidade,
        "numeroAplicacoes": widget.numeroAplicacoes,
        "horarios": widget.horarios,
        "selectedOption": widget.selectedOption,
        "selectedDays": widget.selectedDays,
        "timePeriod": _timePeriod,
        "selectedQuantity": _selectedQuantity,
        "imagemPath": imagePath
      };

      // Salvando o JSON na pasta da medicação
      final jsonFile = File('${medPath.path}/dados_medicacao.json');
      await jsonFile.writeAsString(jsonEncode(dadosMedicacao));

      // Agendar alarme medicação
      // Mapeamento dos dias da semana para valores numéricos
      Map<String, int> dayOfWeekMap = {
        'Segunda': DateTime.monday,
        'Terça': DateTime.tuesday,
        'Quarta': DateTime.wednesday,
        'Quinta': DateTime.thursday,
        'Sexta': DateTime.friday,
        'Sábado': DateTime.saturday,
        'Domingo': DateTime.sunday,
      };

// Calcula a data de término com base no período e quantidade
      DateTime _calculateEndDate(DateTime now) {
        switch (_timePeriod) {
          case 'Semanas':
            return now.add(Duration(days: _selectedQuantity * 7));
          case 'Meses':
            return DateTime(now.year, now.month + _selectedQuantity, now.day);
          case 'Anos':
            return DateTime(now.year + _selectedQuantity, now.month, now.day);
          default:
            return now;
        }
      }

      void agendarAlarmes() {
        DateTime dataAtual = DateTime.now();
        DateTime dataFinal = _calculateEndDate(dataAtual);
        print(widget.selectedDays);
        print(dataAtual);
        print(dataFinal);

        // Loop até que a data de término seja alcançada
        while (dataAtual.isBefore(dataFinal)) {
          for (String dia in widget.selectedDays) {
            print(widget.selectedDays);
            int? dayOfWeek = dayOfWeekMap[dia];
            if (dayOfWeek == null) continue; // Se não for um dia válido, pula

            // Encontrar a próxima ocorrência desse dia da semana
            DateTime proximaData = dataAtual;
            while (proximaData.weekday != dayOfWeek) {
              proximaData = proximaData.add(Duration(days: 1));
            }

            // Criar alarmes para todos os horários no dia correspondente
            for (String horario in widget.horarios) {
              List<String> partesHorario = horario.split(":");
              int horas = int.parse(partesHorario[0]);
              int minutos = int.parse(partesHorario[1]);

              DateTime alarmTime = DateTime(
                proximaData.year,
                proximaData.month,
                proximaData.day,
                horas,
                minutos,
              );

              if (alarmTime.isBefore(DateTime.now())) {
                print('Alarme ${alarmTime}');
                print(dataAtual);
              } else {
                print("O alarme está no futuro.");

                // Agendar alarme
                Alarme().agendarAlarme(
                  widget.nomeMedicacao,
                  widget.quantidade,
                  alarmTime,
                );
              }

              print('Alarme agendado para $dia às $horas:$minutos em ${alarmTime.toString()}');
            }
          }

          // Avança para a próxima semana
          dataAtual = dataAtual.add(Duration(days: 7));
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Medicação salva com sucesso! Alarmes agendados!"),
            backgroundColor: AppColors.corVerde,
          ),
        );
      }

      

      agendarAlarmes();

      // Navegando de volta
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erro ao salvar: $e"),
          backgroundColor: AppColors.corVermelha,
        ),
      );
    }
  }

  DateTime _getNextAlarmTime(int selectedDay, String horario) {
    // Convertendo a hora de string para DateTime
    List<String> timeParts = horario.split(':');
    int hour = int.parse(timeParts[0]);
    int minute = int.parse(timeParts[1]);

    // Pegando a data e hora atuais
    DateTime now = DateTime.now();

    // Definindo o próximo dia
    DateTime nextAlarm = _getNextDayOfWeek(now, selectedDay);

    // Ajustando a hora e minuto
    nextAlarm =
        DateTime(nextAlarm.year, nextAlarm.month, nextAlarm.day, hour, minute);

    // Verificando se a hora já passou para o próximo dia
    if (nextAlarm.isBefore(now)) {
      nextAlarm = nextAlarm
          .add(Duration(days: 7)); // Se passou, agendar para a próxima semana
    }

    return nextAlarm;
  }

  DateTime _getNextDayOfWeek(DateTime currentDate, int dayOfWeek) {
    // Calculando a diferença de dias para o próximo dia selecionado
    print(currentDate.weekday);
    int difference = dayOfWeek - currentDate.weekday;

    if (difference <= 0) {
      difference += 7;
    }
    return currentDate.add(Duration(days: difference));
  }

  // Future<void> _saveData() async {
  //   if (!_validateSelection()) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text("Preencha todos os campos antes de salvar."),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //     return;
  //   }

  //   try {
  //     final directory = await getExternalStorageDirectory();
  //     if (directory == null) {
  //       throw Exception("Não foi possível acessar o armazenamento.");
  //     }

  //     // Criando pasta para a medicação
  //     final medPath = Directory("${directory.path}/${widget.nomeMedicacao}");
  //     if (!await medPath.exists()) {
  //       await medPath.create(recursive: true);
  //     }

  //     // Salvando imagem na pasta da medicação
  //     final imagePath = '${medPath.path}/${widget.imagemMedicacao.path.split('/').last}';
  //     await widget.imagemMedicacao.copy(imagePath);

  //     // Criando dados em formato JSON
  //     final Map<String, dynamic> dadosMedicacao = {
  //       "nomeMedicacao": widget.nomeMedicacao,
  //       "tipoMedicacao": widget.tipoMedicacao,
  //       "quantidade": widget.quantidade,
  //       "numeroAplicacoes": widget.numeroAplicacoes,
  //       "horarios": widget.horarios,
  //       "selectedOption": widget.selectedOption,
  //       "selectedDays": widget.selectedDays,
  //       "timePeriod": _timePeriod,
  //       "selectedQuantity": _selectedQuantity,
  //       "imagemPath": imagePath
  //     };

  //     // Salvando o JSON na pasta da medicação
  //     final jsonFile = File('${medPath.path}/dados_medicacao.json');
  //     await jsonFile.writeAsString(jsonEncode(dadosMedicacao));

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text("Medicação salva com sucesso!"),
  //         backgroundColor: AppColors.corVerde,
  //       ),
  //     );
  //     Navigator.pop(context);
  //     Navigator.pop(context);
  //     Navigator.pop(context);
  //     Navigator.pop(context);
  //     Navigator.pop(context);
  //     Navigator.pop(context);
  //     Navigator.pop(context);
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text("Erro ao salvar: $e"),
  //         backgroundColor: AppColors.corVermelha,
  //       ),
  //     );
  //   }
  // }

  Widget build(BuildContext context) {
    return Scaffold(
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
              "Selecione o período:",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Divider(color: AppColors.corPreto),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ["Semanas", "Meses", "Anos"].map((period) {
                final isSelected = _timePeriod == period;
                return SizedBox(
                  width: 110,
                  child: ChoiceChip(
                    showCheckmark: false,
                    label: Text(
                      period,
                      style: const TextStyle(fontSize: 18),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _timePeriod = period;
                        _selectedQuantity = 1;
                      });
                    },
                    selectedColor: AppColors.corAzul,
                    backgroundColor: AppColors.corCinzaVariacao1,
                    labelStyle: TextStyle(
                      color:
                          isSelected ? AppColors.corBranco : AppColors.corPreto,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              "Quantidade de $_timePeriod:",
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Divider(color: AppColors.corPreto),
            Center(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(
                  _timePeriod == "Semanas"
                      ? 4
                      : _timePeriod == "Meses"
                          ? 12
                          : 10,
                  (index) {
                    final quantity = index + 1;
                    return SizedBox(
                      width: 70,
                      child: ChoiceChip(
                        showCheckmark: false,
                        label: Text(
                          quantity.toString(),
                          style: const TextStyle(fontSize: 20),
                        ),
                        selected: _selectedQuantity == quantity,
                        onSelected: (selected) {
                          setState(() {
                            _selectedQuantity = quantity;
                          });
                        },
                        selectedColor: AppColors.corAzul,
                        backgroundColor: AppColors.corCinzaVariacao1,
                        labelStyle: TextStyle(
                          color: _selectedQuantity == quantity
                              ? AppColors.corBranco
                              : AppColors.corPreto,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const Spacer(),
            const Divider(color: AppColors.corPreto),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BotaoPersonalizado(
                  "Cancelar",
                  AppColors.corBranco,
                  AppColors.corVermelha,
                  null,
                  Icons.cancel,
                  160,
                  () {
                    Navigator.pop(context);
                  },
                ),
                BotaoPersonalizado(
                  "Salvar",
                  AppColors.corBranco,
                  AppColors.corAzulClaro,
                  null,
                  Icons.save,
                  160,
                  _saveData,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
