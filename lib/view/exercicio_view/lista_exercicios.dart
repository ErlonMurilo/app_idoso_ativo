import 'dart:io';
import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/exercicio_view/reproducao_video.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

class VideoListScreen extends StatefulWidget {
  const VideoListScreen({super.key});

  @override
  VideoListScreenState createState() => VideoListScreenState();
}

class VideoListScreenState extends State<VideoListScreen> {
  List<File> videoFiles = [];
  Map<String, String> thumbnails = {};
  int _indiceInicial = 0;
  final int _itensPorPagina = 2;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    Directory? dir = await getExternalStorageDirectory();
    String path = "${dir?.path}/VideosExercicios";
    Directory videoDir = Directory(path);
    if (await videoDir.exists()) {
      List<FileSystemEntity> files = videoDir.listSync();
      List<File> filteredVideos = files.whereType<File>().where((file) {
        return file.path.endsWith('.mp4') || file.path.endsWith('.mov');
      }).toList();
      setState(() {
        videoFiles = filteredVideos;
      });
      for (var video in filteredVideos) {
        _generateThumbnail(video.path);
      }
    }
  }

  Future<void> _generateThumbnail(String videoPath) async {
    final File videoFile = File(videoPath);

    // Verificar as dimensões do vídeo
    final VideoPlayerController controller =
        VideoPlayerController.file(videoFile);
    await controller.initialize();

    // Obter a proporção do vídeo
    double aspectRatio = controller.value.aspectRatio;
    bool isPortrait = aspectRatio <
        1.0; // Se a proporção for menor que 1, o vídeo é vertical.

    // Definir parâmetros para o thumbnail dependendo da orientação do vídeo
    final int maxHeight =
        isPortrait ? 150 : 150; // Para vídeos verticais, aumenta a altura
    final int maxWidth =
        isPortrait ? 150 : 0; // Para vídeos verticais, diminui a largura

    final String? thumbPath = await VideoThumbnail.thumbnailFile(
      video: videoPath,
      thumbnailPath: (await getTemporaryDirectory()).path,
      imageFormat: ImageFormat.JPEG,
      maxHeight: maxHeight,
      maxWidth: maxWidth,
      quality: 75,
    );

    if (thumbPath != null) {
      setState(() {
        thumbnails[videoPath] = thumbPath;
      });
    }

    controller.dispose();
  }

  void _scrollUp() {
    if (_indiceInicial > 0) {
      setState(() {
        _indiceInicial--;
      });
    }
  }

  void _scrollDown() {
    if (_indiceInicial + _itensPorPagina < videoFiles.length) {
      setState(() {
        _indiceInicial++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final listaVisivel =
        videoFiles.skip(_indiceInicial).take(_itensPorPagina).toList();

    return Scaffold(
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Exercícios',
          'assets/images/exercicio.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Container(
        margin: const EdgeInsets.all(20),
        child: Column(
          children: [
            _indiceInicial == 0 || videoFiles.isEmpty
                ? const BotaoPersonalizado(
                    'Subir Tela',
                    AppColors.corCinzaClaro,
                    AppColors.corCinza,
                    null,
                    Icons.arrow_upward,
                    200,
                    null,
                  )
                : BotaoPersonalizado(
                    'Subir Tela',
                    AppColors.corAzul,
                    AppColors.corAmarelo,
                    null,
                    Icons.arrow_upward,
                    200,
                    _scrollUp,
                  ),
            Expanded(
              child: videoFiles.isEmpty
                  ? const Center(
                      child: Text(
                        "Nenhum vídeo encontrado.",
                        style: TextStyle(fontSize: 20),
                      ),
                    )
                  : ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: listaVisivel.length,
                      itemBuilder: (context, index) {
                        File video = listaVisivel[index];
                        String title = video.uri.pathSegments.last
                            .replaceAll(RegExp(r'\.\w+$'), '');
                        String? thumbnailPath = thumbnails[video.path];

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    VideoPlayerScreen(videoFile: video),
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              Container(
                                color: AppColors.corAzul,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    if (thumbnailPath != null)
                                      Container(
                                        color: AppColors.corPreto,
                                        width: double.infinity,
                                        height: 150,
                                        alignment: Alignment.center,
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Stack(
                                            alignment: Alignment
                                                .center, // Centraliza os itens dentro do Stack
                                            children: [
                                              // A imagem do thumbnail
                                              Image.file(
                                                File(thumbnailPath),
                                                fit: BoxFit.cover,
                                              ),
                                              const Icon(
                                                Icons.play_circle_outline,
                                                color: AppColors.corBranco,
                                                size: 50, // Tamanho do ícone
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    else
                                      Container(
                                        width: double.infinity,
                                        height: 150,
                                        color: AppColors.corBranco,
                                        child: const Icon(Icons.video_library,
                                            size: 50),
                                      ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.corBranco),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            (_indiceInicial + _itensPorPagina >= videoFiles.length ||
                    videoFiles.isEmpty)
                ? const BotaoPersonalizado(
                    'Descer Tela',
                    AppColors.corCinzaClaro,
                    AppColors.corCinza,
                    null,
                    Icons.arrow_downward,
                    250,
                    null,
                  )
                : BotaoPersonalizado(
                    'Descer Tela',
                    AppColors.corAzul,
                    AppColors.corAmarelo,
                    null,
                    Icons.arrow_downward,
                    250,
                    _scrollDown,
                  ),
          ],
        ),
      ),
    );
  }
}
