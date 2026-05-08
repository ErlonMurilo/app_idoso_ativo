import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  final File videoFile;

  const VideoPlayerScreen({super.key, required this.videoFile});

  @override
  VideoPlayerScreenState createState() => VideoPlayerScreenState();
}

class VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;
  bool _isFullScreen = false;
  bool _showControls = false;
  Timer? _hideControlsTimer;

  @override
  void initState() {
    super.initState();
    _marcarDesafioComoConcluido();
    _controller = VideoPlayerController.file(widget.videoFile)
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
        }
      });
    _controller.addListener(_updateState);
  }


  Future<void> _marcarDesafioComoConcluido() async {
  final dir = await getExternalStorageDirectory();
  if (dir == null) return;

  final caminhoDesafios = File('${dir.path}/desafiosDiarios.json');
  final caminhoPerfil = File('${dir.path}/perfil_idoso/dados_perfil.json');

  if (await caminhoDesafios.exists()) {
    final desafiosJson = jsonDecode(await caminhoDesafios.readAsString());
    List<dynamic> desafios = desafiosJson['desafios'];
    String ultimaAtualizacao = desafiosJson['ultimaAtualizacao'] ?? DateTime.now().toString();

    int index = desafios.indexWhere((d) => d['descricao'].contains('vídeo'));

    if (index != -1) {
      desafios.removeAt(index);
      await caminhoDesafios.writeAsString(jsonEncode({
        'ultimaAtualizacao': ultimaAtualizacao, // Mantém a data da última atualização
        'desafios': desafios
      }));

      if (await caminhoPerfil.exists()) {
        final perfilJson = jsonDecode(await caminhoPerfil.readAsString());
        perfilJson['pontuacao'] = (perfilJson['pontuacao'] ?? 0) + 10;
        await caminhoPerfil.writeAsString(jsonEncode(perfilJson));
      }
    }
  }
}

  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_updateState);
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        _isPlaying = false;
      } else {
        _controller.play();
        _isPlaying = true;
      }
      _showControls = true;
      _startHideControlsTimer();
    });
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _enterFullScreen() {
    double videoAspectRatio = _controller.value.aspectRatio;

    // Verifica se o vídeo é vertical ou horizontal
    bool isPortrait = videoAspectRatio < 1.0;

    if (isPortrait) {
      setState(() {
        _isFullScreen = true;
      });
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      _showControls = true;
      _startHideControlsTimer();
    } else {
      setState(() {
        _isFullScreen = true;
      });
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      _showControls = true;
      _startHideControlsTimer();
    }
  }

  void _exitFullScreen() {
    setState(() {
      _isFullScreen = false;
      _showControls = false;
    });
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  Widget normalControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatDuration(_controller.value.position),
                style: const TextStyle(fontSize: 18)),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.corAzul,
                inactiveTrackColor: AppColors.corCinzaVariacao1,
                thumbColor: AppColors.corAzul,
              ),
              child: SizedBox(
                width: 255,
                child: Slider(
                  value: _controller.value.position.inSeconds.toDouble(),
                  max: _controller.value.duration.inSeconds.toDouble(),
                  min: 0,
                  onChanged: (value) {
                    _controller.seekTo(Duration(seconds: value.toInt()));
                  },
                ),
              ),
            ),
            Text(_formatDuration(_controller.value.duration),
                style: const TextStyle(fontSize: 18)),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            BotaoPersonalizado(
                _isPlaying ? 'Pausar' : 'Iniciar',
                AppColors.corAzul,
                AppColors.corAmarelo,
                null,
                _isPlaying ? Icons.pause : Icons.play_arrow,
                150,
                _togglePlayPause),
            BotaoPersonalizado(
                'Ampliar',
                AppColors.corAzul,
                AppColors.corAmarelo,
                null,
                Icons.fullscreen,
                150,
                _enterFullScreen),
          ],
        ),
      ],
    );
  }

  Widget fullScreenControls() {
    if (_showControls) {
      return Positioned(
        bottom: 20,
        left: 0,
        right: 0,
        child: Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.corBranco,
                inactiveTrackColor: Colors.white54,
                thumbColor: AppColors.corBranco,
              ),
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Slider(
                  value: _controller.value.position.inSeconds.toDouble(),
                  max: _controller.value.duration.inSeconds.toDouble(),
                  min: 0,
                  onChanged: (value) {
                    _controller.seekTo(Duration(seconds: value.toInt()));
                  },
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                BotaoPersonalizado(
                    _isPlaying ? 'Pausar' : 'Iniciar',
                    AppColors.corAzul,
                    AppColors.corAmarelo,
                    null,
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    150,
                    _togglePlayPause),
                BotaoPersonalizado(
                    'Reduzir',
                    AppColors.corAzul,
                    AppColors.corAmarelo,
                    null,
                    Icons.fullscreen_exit,
                    150,
                    _exitFullScreen),
              ],
            ),
          ],
        ),
      );
    } else {
      return Container();
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(duration.inMinutes)}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    double videoAspectRatio = _controller.value.aspectRatio;
    double maxVideoHeight = screenHeight * (_isFullScreen ? 1 : 0.3);

    double videoWidth = screenWidth;
    double videoHeight = videoWidth / videoAspectRatio;

    if (videoHeight > maxVideoHeight) {
      videoHeight = maxVideoHeight;
      videoWidth = videoHeight * videoAspectRatio;
    }

    Widget videoPlayer = GestureDetector(
      onTap: () {
        if (_isFullScreen) {
          setState(() {
            _showControls = !_showControls;
          });
          if (_showControls) {
            _startHideControlsTimer();
          }
        }
      },
      child: Container(
        color: AppColors.corPreto,
        width: double.infinity,
        height: videoHeight,
        alignment: Alignment.center,
        child: SizedBox(
          width: videoWidth,
          height: videoHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              VideoPlayer(_controller),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: _isFullScreen
          ? null
          : AppBar(
              backgroundColor: AppColors.corAzul,
              leadingWidth: double.infinity,
              leading: AppbarCustomizado(
                'Exercícios',
                'assets/images/exercicio.png',
                () {
                  Navigator.pop(context);
                },
              ),
            ),
      body: _isFullScreen
          ? Container(
              color: AppColors.corPreto,
              child: Stack(
                children: [
                  Center(child: videoPlayer),
                  Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: _isFullScreen
                          ? fullScreenControls()
                          : normalControls()),
                ],
              ),
            )
          : Column(
              children: [
                videoPlayer,
                Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    child: _isFullScreen
                        ? fullScreenControls()
                        : normalControls()),
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Descrição do exercício:',
                          style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                      Text(
                        '\nMantenha a postura correta e execute o movimento lentamente para evitar lesões.',
                        textAlign: TextAlign.justify,
                        style: TextStyle(fontSize: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
