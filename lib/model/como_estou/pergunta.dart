class PerguntaQuestionario {
  final int id;
  final String pergunta;
  final List<String> opcoes;

  PerguntaQuestionario({
    required this.id,
    required this.pergunta,
    required this.opcoes,
  });

  factory PerguntaQuestionario.fromJson(Map<String, dynamic> json) {
    return PerguntaQuestionario(
      id: json['id'],
      pergunta: json['pergunta'],
      opcoes: List<String>.from(json['opcoes']),
    );
  }
}
