import 'package:idoso_ativo/model/jogosModel/jogoDasImagens/imagens.dart';

class FaseImagens {
  final int numeroFase;
  int pontuacao;
  final List<QuestaoImagens> imagens;

  FaseImagens({required this.numeroFase, required this.pontuacao, required this.imagens});
}