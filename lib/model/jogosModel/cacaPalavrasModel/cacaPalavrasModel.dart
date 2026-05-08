import 'dart:io';
import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class CacaPalavrasModel {
  final int tamanhoGrid;
  final int numPalavras;
  final String dificuldade;
  late List<String> listaPalavras;

  late List<List<String>> grid;
  late List<List<String>> gridOriginal;
  late Set<Offset> celulasCorretas;
  late double cellSize;
  late List<List<bool>> celulasSelecionadas;
  late List<List<Color?>> selectedColor;

  List<String> palavrasSelecionadas = [];
  List<Offset> selectedOffsets = [];
  bool isSelecting = false; // Para indicar se o arrasto está em andamento
  int currentWordIndex = 0;
  List<List<String>> linhas = [];
  List<String> palavrasEncontradas = [];
  String? selectionDirection; // 'horizontal' ou 'vertical'
  Map<Offset, Color> correctCellColors = {};

  var wordColors = [
    Colors.blue,
    Colors.amber,
    Colors.green,
    Colors.red,
    Colors.purple,
    Colors.pink,
  ];

  Map<String, Duration> temposPalavras = {};
  List<Duration> temposEntrePalavras = [];
  Duration tempoTotal = Duration.zero;
  int erros = 0;
  late DateTime inicioJogo;
  DateTime? ultimaPalavraEncontrada;

  CacaPalavrasModel(
      this.tamanhoGrid, this.numPalavras, this.dificuldade, this.listaPalavras);

  void limparCodigo() {
    grid = [];
    gridOriginal = [];
    cellSize = 0;
    palavrasSelecionadas = [];
    selectedOffsets = [];
    isSelecting = false;
    currentWordIndex = 0;
    linhas = [];
  }

  void gerarJogo() {
    limparCodigo();
    gerarListaPalavras();
    gerarRows();
    grid = gerarGrid(palavrasSelecionadas);
    gridOriginal = List.from(grid);
    celulasSelecionadas = List.generate(
        grid.length, (_) => List.generate(grid[0].length, (_) => false));
    selectedColor = List.generate(
        grid.length, (_) => List.generate(grid[0].length, (_) => null));
    celulasCorretas = {};
    temposPalavras.clear();
    temposEntrePalavras.clear();
    tempoTotal = Duration.zero;
    erros = 0;
    inicioJogo = DateTime.now();
    ultimaPalavraEncontrada = inicioJogo;
  }

  void gerarListaPalavras() {
    while (palavrasSelecionadas.length < numPalavras) {
      int randomIndex = Random().nextInt(listaPalavras.length);
      String palavraSelecionada = listaPalavras[randomIndex];

      // Verificar se a palavra já foi selecionada
      if (!palavrasSelecionadas.contains(palavraSelecionada)) {
        palavrasSelecionadas.add(palavraSelecionada);
      }
    }
  }

  void gerarRows() {
    for (int i = 0; i < palavrasSelecionadas.length; i += 2) {
      linhas.add(palavrasSelecionadas.sublist(
        i,
        i + 2 > palavrasSelecionadas.length
            ? palavrasSelecionadas.length
            : i + 2,
      ));
    }
  }

  void onPanStart(DragStartDetails details) {
    isSelecting = true;
    selectedOffsets.clear();

    int row = (details.localPosition.dy ~/ cellSize).toInt();
    int col = (details.localPosition.dx ~/ cellSize).toInt();

    selectedOffsets.add(Offset(col.toDouble(), row.toDouble()));

    // Aplica a cor inicial à célula selecionada
    selectedColor[row][col] = wordColors[currentWordIndex % wordColors.length];

    celulasSelecionadas[row][col] = true;

    // Inicializa a direção da seleção como null
    selectionDirection = null;
  }

  void onPanUpdate(DragUpdateDetails details) {
    int row = (details.localPosition.dy ~/ cellSize).toInt();
    int col = (details.localPosition.dx ~/ cellSize).toInt();

    // Verifica se a célula está dentro dos limites
    if (!_isValidCell(row, col)) return;

    if (selectedOffsets.isEmpty) return;

    var lastOffset = selectedOffsets.last;
    int lastRow = lastOffset.dy.toInt();
    int lastCol = lastOffset.dx.toInt();

    // Define a direção no primeiro movimento válido
    if (selectionDirection == null) {
      if (row == lastRow && col != lastCol) {
        selectionDirection = 'horizontal';
      } else if (col == lastCol && row != lastRow) {
        selectionDirection = 'vertical';
      } else {
        return; // Movimento inválido no início
      }
    }

    // Verifica se o movimento atual está na direção permitida
    bool isValidMove = (selectionDirection == 'horizontal' && row == lastRow) ||
        (selectionDirection == 'vertical' && col == lastCol);

    if (!isValidMove) return;

    // Preenche automaticamente as células entre o último ponto registrado e o novo
    if (selectionDirection == 'horizontal') {
      int start = lastCol < col ? lastCol + 1 : lastCol - 1;
      int end = col;
      int step = lastCol < col ? 1 : -1;

      for (int currentCol = start;
          currentCol != end + step;
          currentCol += step) {
        _addCellToSelection(row, currentCol);
      }
    } else if (selectionDirection == 'vertical') {
      int start = lastRow < row ? lastRow + 1 : lastRow - 1;
      int end = row;
      int step = lastRow < row ? 1 : -1;

      for (int currentRow = start;
          currentRow != end + step;
          currentRow += step) {
        _addCellToSelection(currentRow, col);
      }
    }
  }

  void onPanEnd(DragEndDetails details) {
    isSelecting = false;
    selectionDirection = null; // Resetar a direção no final
    List<String> selectedWord = getSelectedWord(selectedOffsets);

    if (isWordCorrect(selectedWord)) {
      if (isAlreadyCorrect(selectedWord)) {
        // Se a palavra já foi marcada como correta, restaure a cor original das células
        for (var offset in selectedOffsets) {
          int row = offset.dy.toInt();
          int col = offset.dx.toInt();
          selectedColor[row][col] =
              correctCellColors[Offset(col.toDouble(), row.toDouble())];
        }
      } else {
        celulasCorretas.addAll(selectedOffsets);

        for (var offset in selectedOffsets) {
          int row = offset.dy.toInt();
          int col = offset.dx.toInt();
          celulasSelecionadas[row][col] = true;

          if (!correctCellColors
              .containsKey(Offset(col.toDouble(), row.toDouble()))) {
            correctCellColors[Offset(col.toDouble(), row.toDouble())] =
                wordColors[currentWordIndex % wordColors.length];
          }
        }

        palavraCorretaSelecionada(selectedOffsets);
        currentWordIndex++;

        if (verificarFimDeJogo()) {
          tempoTotal = DateTime.now().difference(inicioJogo);
          salvarDadosJogo(temposPalavras);
        }
      }
    } else {
      erros++;
      for (var offset in selectedOffsets) {
        int row = offset.dy.toInt();
        int col = offset.dx.toInt();

        if (celulasCorretas.contains(Offset(col.toDouble(), row.toDouble()))) {
          selectedColor[row][col] =
              correctCellColors[Offset(col.toDouble(), row.toDouble())];
          continue;
        } else {
          celulasSelecionadas[row][col] = false;
          selectedColor[row][col] = null;
        }
      }
    }

    selectedOffsets.clear();
  }

  bool _isValidCell(int row, int col) {
    return row >= 0 && col >= 0 && row < grid.length && col < grid[0].length;
  }

  void _addCellToSelection(int row, int col) {
    if (!_isValidCell(row, col)) return;

    if (!selectedOffsets.contains(Offset(col.toDouble(), row.toDouble()))) {
      selectedOffsets.add(Offset(col.toDouble(), row.toDouble()));

      celulasSelecionadas[row][col] = true;

      // Aplica a cor à célula atual
      selectedColor[row][col] =
          wordColors[currentWordIndex % wordColors.length];
    }
  }

  bool verificarFimDeJogo() {
    return currentWordIndex == numPalavras ? true : false;
  }

  //GERAR GRID DE PALAVRAS

  List<List<String>> gerarGrid(List<String> words) {
    int gridSize = tamanhoGrid; // Tamanho da grade
    List<List<String>> grid =
        List.generate(gridSize, (_) => List.generate(gridSize, (_) => ' '));

    // for (var word in words) {
    placeWordsInGrid(words, grid);
    // }

    // Preenche as posições vazias com letras aleatórias
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (grid[i][j] == ' ') {
          grid[i][j] = String.fromCharCode(
              Random().nextInt(26) + 65); // Gera letras aleatórias A-Z
        }
      }
    }

    return grid;
  }

  void placeWordsInGrid(List<String> words, List<List<String>> grid) {
    Random random = Random();
    bool allWordsPlaced = false;
    int maxRetries = 10; // Limitar o número de reinicializações do grid

    for (int retry = 0; retry < maxRetries && !allWordsPlaced; retry++) {
      // Limpa o grid
      for (int i = 0; i < grid.length; i++) {
        for (int j = 0; j < grid[i].length; j++) {
          grid[i][j] = ' ';
        }
      }

      allWordsPlaced = true;

      for (String word in words) {
        bool placed = false;
        int attempts = 0;
        int maxAttempts = 100; // Número de tentativas para cada palavra

        while (!placed && attempts < maxAttempts) {
          attempts++;
          int direction =
              random.nextInt(2); // 0 para horizontal, 1 para vertical
          int startX = random.nextInt(grid.length);
          int startY = random.nextInt(grid[0].length);

          if (direction == 0 && startY + word.length <= grid[0].length) {
            // Horizontal
            bool canPlace = true;
            for (int i = 0; i < word.length; i++) {
              if (grid[startX][startY + i] != ' ' &&
                  grid[startX][startY + i] != word[i]) {
                canPlace = false;
                break;
              }
            }
            if (canPlace) {
              for (int i = 0; i < word.length; i++) {
                grid[startX][startY + i] = word[i];
              }
              placed = true;
            }
          } else if (direction == 1 && startX + word.length <= grid.length) {
            // Vertical
            bool canPlace = true;
            for (int i = 0; i < word.length; i++) {
              if (grid[startX + i][startY] != ' ' &&
                  grid[startX + i][startY] != word[i]) {
                canPlace = false;
                break;
              }
            }
            if (canPlace) {
              for (int i = 0; i < word.length; i++) {
                grid[startX + i][startY] = word[i];
              }
              placed = true;
            }
          }
        }

        if (!placed) {
          allWordsPlaced = false;
          break; // Reinicia a tentativa de preencher o grid
        }
      }
    }
  }

  bool isAlreadyCorrect(List<String> selectedWord) {
    // Itera pelas células marcadas como corretas e verifica se todas as células da seleção atual
    // estão presentes entre as células corretas
    for (var offset in selectedOffsets) {
      if (!celulasCorretas.contains(offset)) {
        return false; // Se encontrar uma célula que não está marcada como correta, retorna falso
      }
    }
    return true; // Retorna verdadeiro se todas as células estiverem em `celulasCorretas`
  }

  //VERIFICAR PALAVRAS

  List<String> getSelectedWord(List<Offset> offsets) {
    List<String> word = [];
    for (var offset in offsets) {
      int row = offset.dy.toInt();
      int col = offset.dx.toInt();
      if (row >= 0 && row < grid.length && col >= 0 && col < grid[0].length) {
        word.add(grid[row][col]);
      }
    }
    return word;
  }

  void palavraCorretaSelecionada(List<Offset> offsets) {
    var selectedWord = getSelectedWord(offsets);
    String word = selectedWord.join('');
    if (palavrasSelecionadas.contains(word)) {
      palavrasEncontradas.add(word);
      DateTime agora = DateTime.now();
      temposPalavras[word] = agora.difference(inicioJogo);
      if (ultimaPalavraEncontrada != null) {
        temposEntrePalavras.add(agora.difference(ultimaPalavraEncontrada!));
      }
      ultimaPalavraEncontrada = agora;
      // bool fimDeJogo=verificarFimDeJogo();
      // print('chegou');
      // print(fimDeJogo);
      // if (fimDeJogo) {
      //   print('oiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiiii');
      //   tempoTotal = DateTime.now().difference(inicioJogo);
      //   salvarDadosJogo(temposPalavras);
      //   print('aquiiiiiii deu ceroooooooooooooooooooooo');
      // }
    }
  }

  bool isWordCorrect(List<String> selectedWord) {
    String word = selectedWord.join('');
    return palavrasSelecionadas.contains(word);
  }

  Future<List<String>> retornarLista(String tipo) async {
    // Caminho do arquivo JSON
    String caminhoArquivo = 'assets/doc/cacaPalavras.json';

    // Ler o arquivo
    String conteudo = await rootBundle.loadString(caminhoArquivo);

    // Parse o conteúdo do arquivo JSON
    Map<String, dynamic> jsonData = jsonDecode(conteudo);

    // Extraia a lista de palavras
    List<String> listaPalavras =
        List<String>.from(jsonData['niveis_de_palavras'][tipo]);

    // retorna a lista de palavras
    return listaPalavras;
  }

  Future<void> salvarDadosJogo(Map<String, dynamic> dadosRodada) async {
    final directory = await getExternalStorageDirectory();
    if (directory == null) return;

    final file = File(
        '${directory.path}/relatorios/relatorioJogos/relatorioCacaPalavras/relatorioCacaPalavra.json');

    List<dynamic> dadosExistentes = [];

    if (await file.exists()) {
      String conteudo = await file.readAsString();
      if (conteudo.isNotEmpty) {
        try {
          dadosExistentes = json.decode(conteudo);
        } catch (e) {
          print("Erro ao decodificar JSON: $e");
        }
      }
    } else {
      await file.create(recursive: true);
    }

    final Map<String, dynamic> dadosRodada = {
      "data": DateTime.now().toIso8601String(),
      "dificuldade": dificuldade,
      "palavrasEncontradas": palavrasEncontradas,
      "temposPalavras": temposPalavras
          .map((palavra, tempo) => MapEntry(palavra, tempo.toString())),
      "temposEntrePalavras":
          temposEntrePalavras.map((t) => t.toString()).toList(),
      "tempoTotal": tempoTotal.toString(),
      "erros": erros
    };

    print(dadosRodada);

    dadosExistentes.add(dadosRodada);

    await file.writeAsString(json.encode(dadosExistentes),
        mode: FileMode.write);
  }
}
