import 'package:intl/intl.dart';

class Noticia {
  late Map<String, dynamic>? source;
  late String? author;
  late String? title;
  late String? description;
  late String? url;
  late String? urlToImage;
  late String? publishedAt;
  late String? content;

  Noticia({
    required this.source,
    required this.author,
    required this.title,
    required this.description,
    required this.url,
    required this.urlToImage,
    required this.publishedAt,
    required this.content,
  });

  static String formatarDataBrasileira(String? dataISO) {
    if (dataISO == null || dataISO.isEmpty) {
      return "Data inválida";
    }

    try {
      // Converte a string ISO 8601 para DateTime
      DateTime data = DateTime.parse(dataISO);

      // Formata a data para o formato brasileiro
      return DateFormat('dd/MM/yyyy HH:mm').format(data);
    } catch (e) {
      return "Erro ao formatar data";
    }
  }
}
