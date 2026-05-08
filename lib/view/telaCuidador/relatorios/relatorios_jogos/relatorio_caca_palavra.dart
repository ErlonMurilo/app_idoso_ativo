import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

class RelatorioCacaPalavra extends StatefulWidget {
  const RelatorioCacaPalavra({super.key});

  @override
  RelatorioCacaPalavraState createState() => RelatorioCacaPalavraState();
}

class RelatorioCacaPalavraState extends State<RelatorioCacaPalavra> {
  Map<String, List<Map<String, dynamic>>> dadosPorDificuldade = {};

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  Future<void> carregarDados() async {
    final directory = await getExternalStorageDirectory();
    if (directory == null) return;

    final file = File(
        '${directory.path}/relatorios/relatorioJogos/relatorioCacaPalavras/relatorioCacaPalavra.json');

    if (!await file.exists()) {
      setState(() {
        dadosPorDificuldade = {};
      });
      return;
    }

    String conteudo = await file.readAsString();
    if (conteudo.isEmpty) {
      setState(() {
        dadosPorDificuldade = {};
      });
      return;
    }

    List<dynamic> jsonData;
    try {
      jsonData = json.decode(conteudo);
    } catch (e) {
      print("Erro ao decodificar JSON: $e");
      return;
    }

    Map<String, List<Map<String, dynamic>>> tempData = {};

    for (var rodada in jsonData) {
      String dificuldade = rodada['dificuldade'] ?? 'Desconhecida';
      tempData.putIfAbsent(dificuldade, () => []).add(rodada);
    }

    setState(() {
      dadosPorDificuldade = tempData;
    });
  }

  double calcularMediaTempo(List<Map<String, dynamic>> rodadas) {
    if (rodadas.isEmpty) return 0;

    double totalTempo = rodadas.fold(0, (sum, rodada) {
      Duration tempo = _parseDuration(rodada['tempoTotal'] ?? "0:00:00.000000");
      return sum + tempo.inMilliseconds;
    });
    return totalTempo / rodadas.length;
  }

  double calcularMediaTemposEntrePalavras(List<Map<String, dynamic>> rodadas) {
    if (rodadas.isEmpty) return 0;

    num palavrasEncontradas = 0;
    double totalTempo = 0;

    for (var rodada in rodadas) {
      List<dynamic>? temposEntrePalavras = rodada['temposEntrePalavras'];
      if (temposEntrePalavras != null) {
        palavrasEncontradas += temposEntrePalavras.length;
        for (var tempo in temposEntrePalavras) {
          totalTempo += _parseDuration(tempo).inMilliseconds;
        }
      }
    }

    return palavrasEncontradas == 0 ? 0 : totalTempo / palavrasEncontradas;
  }

  double calcularMediaErros(List<Map<String, dynamic>> rodadas) {
    if (rodadas.isEmpty) return 0;
    return rodadas.fold<double>(
            0.0, (sum, rodada) => sum + (rodada['erros'] ?? 0)) /
        rodadas.length;
  }

  Duration _parseDuration(String time) {
    List<String> parts = time.split(':');
    return Duration(
      hours: int.tryParse(parts[0]) ?? 0,
      minutes: int.tryParse(parts[1]) ?? 0,
      microseconds: ((double.tryParse(parts[2]) ?? 0) * 1000000).toInt(),
    );
  }

  String formatarTempo(Duration duration) {
    int minutos = duration.inMinutes;
    int segundos = duration.inSeconds % 60;

    if (minutos > 0) {
      return "$minutos minuto${minutos > 1 ? 's' : ''} e $segundos segundo${segundos > 1 ? 's' : ''}";
    } else {
      return "$segundos segundo${segundos > 1 ? 's' : ''}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Relatórios',
          'assets/images/estetoscopio.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: dadosPorDificuldade.isEmpty
          ? const Center(child: Text('Nenhum dado disponível', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),))
          : ListView(
              children: dadosPorDificuldade.entries.map((entry) {
                String dificuldade = entry.key;
                List<Map<String, dynamic>> rodadas = entry.value;

                if (rodadas.isEmpty) {
                  return ListTile(
                    title: Text(formatarDificuldade(dificuldade)),
                    subtitle: const Text('Nenhuma rodada encontrada', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
                  );
                }

                rodadas.sort((a, b) => b['data'].compareTo(a['data']));

                double mediaTempo = calcularMediaTempo(rodadas);
                double mediaErros = calcularMediaErros(rodadas);
                String tempoFormatado =
                    formatarTempo(Duration(milliseconds: mediaTempo.toInt()));

                double temposEntrePalavras =
                    calcularMediaTemposEntrePalavras(rodadas);

                return ExpansionTile(
                  title: Text(
                    'Nível ${formatarDificuldade(dificuldade)} (Rodadas: ${rodadas.length})',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                      'Tempo médio da rodada: $tempoFormatado\n'
                      'Média de tempo por palavra: ${formatarTempo(Duration(milliseconds: temposEntrePalavras.toInt()))}\n'
                      'Média de erros: ${mediaErros.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16)),
                  children: rodadas.map((rodada) {
                    return GestureDetector(
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.corAzulClaro,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text('Data: ${formatarData(rodada['data'])}',
                                style: const TextStyle(
                                    color: AppColors.corBranco,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            Text('Erros: ${rodada['erros'] ?? 0}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.corBranco,
                                )),
                          ],
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetalhesRodadaScreen(rodada, formatarTempo),
                        ),
                      ),
                    );
                  }).toList(),
                );
              }).toList(),
            ),
    );
  }
}

class DetalhesRodadaScreen extends StatelessWidget {
  final Map<String, dynamic> rodada;
  final String Function(Duration) formatarTempo;

  const DetalhesRodadaScreen(this.rodada, this.formatarTempo, {super.key});

  @override
  Widget build(BuildContext context) {
    List<dynamic> palavras = rodada['palavrasEncontradas'] ?? [];
    Duration tempoTotal =
        _parseDuration(rodada['tempoTotal'] ?? "0:00:00.000000");

    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Detalhe da rodada',
          'assets/images/estetoscopio.png',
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
            Text('Data: ${formatarData(rodada['data'])}',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('Dificuldade: ${formatarDificuldade(rodada['dificuldade'])}',
                style: const TextStyle(fontSize: 16)),
            Text('Erros: ${rodada['erros'] ?? 0}',
                style: const TextStyle(fontSize: 16)),
            Text('Tempo total: ${formatarTempo(tempoTotal)}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            const Text('Palavras encontradas:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            palavras.isEmpty
                ? const Text('Nenhuma palavra encontrada',
                    style: TextStyle(fontSize: 16))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: palavras.map<Widget>((palavra) {
                      Duration tempoPalavra = _parseDuration(
                          rodada['temposPalavras']?[palavra] ??
                              "0:00:00.000000");
                      return Text(
                          '$palavra (Tempo para encontrar: ${formatarTempo(tempoPalavra)})',
                          style: const TextStyle(fontSize: 16));
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }

  Duration _parseDuration(String time) {
    List<String> parts = time.split(':');
    return Duration(
      hours: int.tryParse(parts[0]) ?? 0,
      minutes: int.tryParse(parts[1]) ?? 0,
      microseconds: ((double.tryParse(parts[2]) ?? 0) * 1000000).toInt(),
    );
  }
}

String formatarData(String data) {
  try {
    DateTime dateTime = DateTime.parse(data);
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  } catch (e) {
    return 'Data inválida';
  }
}

String formatarDificuldade(String dificuldade) {
  switch (dificuldade.toLowerCase()) {
    case 'facil':
      return 'Fácil';
    case 'medio':
      return 'Médio';
    case 'dificil':
      return 'Difícil';
    default:
      return 'Desconhecida';
  }
}
