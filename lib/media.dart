/// Foto, vídeo e áudio dentro do app: câmera/galeria, gravação e reprodução.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';

import 'models.dart';
import 'theme.dart';

class MidiaEscolhida {
  const MidiaEscolhida(this.caminho, this.tipo);
  final String caminho;
  final String tipo; // foto | video
}

Future<MidiaEscolhida?> tirarFoto() async {
  final foto = await ImagePicker().pickImage(
    source: ImageSource.camera,
    maxWidth: 1600,
    imageQuality: 82,
  );
  return foto == null ? null : MidiaEscolhida(foto.path, 'foto');
}

Future<MidiaEscolhida?> escolherFoto() async {
  final foto = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    imageQuality: 82,
  );
  return foto == null ? null : MidiaEscolhida(foto.path, 'foto');
}

Future<MidiaEscolhida?> filmarVideo() async {
  final video = await ImagePicker().pickVideo(
    source: ImageSource.camera,
    maxDuration: const Duration(seconds: 30),
  );
  return video == null ? null : MidiaEscolhida(video.path, 'video');
}

Future<MidiaEscolhida?> escolherVideo() async {
  final video = await ImagePicker().pickVideo(source: ImageSource.gallery);
  return video == null ? null : MidiaEscolhida(video.path, 'video');
}

/// Mostra foto/vídeo/áudio de uma partilha (arquivo local ou base64 da sala).
class MidiaView extends StatelessWidget {
  const MidiaView({
    super.key,
    required this.tipo,
    this.caminho,
    this.base64,
    this.altura = 220,
    this.texto = '',
    this.raio = 18,
  });

  final String tipo;
  final String? caminho;
  final String? base64;
  final double altura;
  final String texto;

  /// Raio dos cantos da mídia; dentro de card arredondado, usar
  /// o raio concêntrico (card menos respiro).
  final double raio;

  @override
  Widget build(BuildContext context) {
    if (tipo == 'texto') {
      return SizedBox(
        height: altura,
        width: double.infinity,
        child: Vidro(
          cor: ShemaColors.pastelAzul,
          raio: BorderRadius.circular(raio),
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.menu_book,
                size: 42,
                color: ShemaColors.douradoClaro,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 8,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (tipo == 'foto') {
      final Widget imagem;
      if (caminho != null && File(caminho!).existsSync()) {
        imagem = Image.file(File(caminho!), fit: BoxFit.cover);
      } else if (base64 != null) {
        imagem = Image.memory(base64Decode(base64!), fit: BoxFit.cover);
      } else {
        imagem = _SemMidia(icone: Icons.photo, raio: raio);
      }
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(raio),
          boxShadow: sombrasFlutuantes(ShemaColors.superficieAlta),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(raio),
          child: SizedBox(
            height: altura,
            width: double.infinity,
            child: imagem,
          ),
        ),
      );
    }
    if (tipo == 'video') {
      if (caminho == null) {
        return SizedBox(
          height: altura,
          child: _SemMidia(
            icone: Icons.videocam,
            texto: 'Vídeo guardado no aparelho de quem partilhou',
            raio: raio,
          ),
        );
      }
      return _VideoView(caminho: caminho!, altura: altura, raio: raio);
    }
    return BotaoAudio(caminho: caminho, base64: base64, raio: raio);
  }
}

class _SemMidia extends StatelessWidget {
  const _SemMidia({
    required this.icone,
    this.texto = 'Sem imagem',
    this.raio = 18,
  });
  final IconData icone;
  final String texto;
  final double raio;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: decoracaoVidro(
        cor: ShemaColors.pastelDourado,
        raio: BorderRadius.circular(raio),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icone, size: 52, color: ShemaColors.douradoClaro),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(texto, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

class _VideoView extends StatefulWidget {
  const _VideoView({
    required this.caminho,
    required this.altura,
    this.raio = 18,
  });
  final String caminho;
  final double altura;
  final double raio;

  @override
  State<_VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<_VideoView> {
  late final VideoPlayerController _c = VideoPlayerController.file(
    File(widget.caminho),
  );
  bool _pronto = false;

  @override
  void initState() {
    super.initState();
    _c.initialize().then((_) {
      if (mounted) setState(() => _pronto = true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.raio),
        boxShadow: sombrasFlutuantes(ShemaColors.superficieAlta),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.raio),
        child: SizedBox(
          height: widget.altura,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_pronto)
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _c.value.size.width,
                    height: _c.value.size.height,
                    child: VideoPlayer(_c),
                  ),
                )
              else
                const _SemMidia(
                  icone: Icons.videocam,
                  texto: 'Carregando vídeo…',
                ),
              Center(
                child: IconButton.filled(
                  iconSize: 44,
                  style: IconButton.styleFrom(
                    backgroundColor: ShemaColors.tijolo.withValues(alpha: .92),
                    foregroundColor: ShemaColors.marfim,
                    elevation: 12,
                    shadowColor: ShemaColors.tijolo.withValues(alpha: .55),
                  ),
                  icon: Icon(
                    _c.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                  onPressed: !_pronto
                      ? null
                      : () => setState(() {
                          _c.value.isPlaying ? _c.pause() : _c.play();
                        }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão grande de ouvir áudio (arquivo ou base64), com progresso simples.
class BotaoAudio extends StatefulWidget {
  const BotaoAudio({
    super.key,
    this.caminho,
    this.base64,
    this.rotulo = 'Ouvir',
    this.raio = 24,
  });

  final String? caminho;
  final String? base64;
  final String rotulo;
  final double raio;

  @override
  State<BotaoAudio> createState() => _BotaoAudioState();
}

class _BotaoAudioState extends State<BotaoAudio> {
  AudioPlayer? _player;
  bool _tocando = false;
  Duration _posicao = Duration.zero;
  Duration _duracao = Duration.zero;
  StreamSubscription<Duration>? _subPos;
  StreamSubscription<Duration>? _subDur;
  StreamSubscription<void>? _subFim;

  void _prepararPlayer() {
    if (_player != null) return;
    _player = AudioPlayer();
    _player!.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
      ),
    );
    _subPos = _player!.onPositionChanged.listen((d) {
      if (mounted) setState(() => _posicao = d);
    });
    _subDur = _player!.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duracao = d);
    });
    _subFim = _player!.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _tocando = false;
          _posicao = Duration.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    _subPos?.cancel();
    _subDur?.cancel();
    _subFim?.cancel();
    _player?.dispose();
    super.dispose();
  }

  Future<void> _alternar() async {
    _prepararPlayer();
    if (_tocando) {
      await _player!.pause();
      setState(() => _tocando = false);
      return;
    }
    Source? fonte;
    if (widget.caminho != null) {
      fonte = DeviceFileSource(widget.caminho!);
    } else if (widget.base64 != null) {
      fonte = BytesSource(base64Decode(widget.base64!));
    }
    if (fonte == null) return;
    await _player!.play(fonte);
    setState(() => _tocando = true);
  }

  String _tempo(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final progresso = _duracao.inMilliseconds == 0
        ? 0.0
        : (_posicao.inMilliseconds / _duracao.inMilliseconds).clamp(0.0, 1.0);
    return ShemaCard(
      raio: widget.raio,
      cor: ShemaColors.pastelAzul,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          IconButton.filled(
            iconSize: 34,
            style: IconButton.styleFrom(
              backgroundColor: ShemaColors.azul.withValues(alpha: .92),
              foregroundColor: ShemaColors.marfim,
              elevation: 12,
              shadowColor: ShemaColors.azul.withValues(alpha: .55),
            ),
            icon: Icon(_tocando ? Icons.pause : Icons.play_arrow),
            onPressed: _alternar,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.rotulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progresso,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(999),
                  backgroundColor: ShemaColors.noite.withValues(alpha: .45),
                  color: ShemaColors.dourado,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text('${_tempo(_posicao)} / ${_tempo(_duracao)}'),
        ],
      ),
    );
  }
}

/// Gravador de áudio reutilizável: gravar, ouvir antes, regravar ou enviar.
/// Enviar trava — quem chama recebe o caminho e a duração uma única vez.
class GravadorAudio extends StatefulWidget {
  const GravadorAudio({
    super.key,
    required this.onEnviar,
    this.maxSegundos = 90,
    this.textoEnviar = 'Enviar gravação',
  });

  final void Function(String caminho, int segundos) onEnviar;
  final int maxSegundos;
  final String textoEnviar;

  @override
  State<GravadorAudio> createState() => _GravadorAudioState();
}

class _GravadorAudioState extends State<GravadorAudio> {
  AudioRecorder? _rec;
  Timer? _timer;
  int _segundos = 0;
  bool _gravando = false;
  String? _caminho;
  String? _erro;

  @override
  void dispose() {
    _timer?.cancel();
    _rec?.dispose();
    super.dispose();
  }

  Future<void> _comecar() async {
    setState(() => _erro = null);
    _rec ??= AudioRecorder();
    if (!await _rec!.hasPermission()) {
      setState(() => _erro = 'Preciso da permissão do microfone para gravar.');
      return;
    }
    final dir = await getTemporaryDirectory();
    final caminho = '${dir.path}/shema_${novoId()}.m4a';
    await _rec!.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 96000),
      path: caminho,
    );
    setState(() {
      _gravando = true;
      _segundos = 0;
      _caminho = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _segundos++);
      if (_segundos >= widget.maxSegundos) _parar();
    });
  }

  Future<void> _parar() async {
    _timer?.cancel();
    final caminho = await _rec?.stop();
    if (!mounted) return;
    setState(() {
      _gravando = false;
      _caminho = caminho;
    });
  }

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_erro != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _erro!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ShemaColors.tijolo,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (_gravando) ...[
          Icon(Icons.mic, size: baixa ? 36 : 64, color: ShemaColors.tijolo),
          Text(
            'Gravando… $_segundos de ${widget.maxSegundos}s',
            style: estiloTitulo(20),
          ),
          SizedBox(height: baixa ? 8 : 16),
          BotaoPrincipal(texto: 'Parar', icone: Icons.stop, onPressed: _parar),
        ] else if (_caminho == null) ...[
          Icon(Icons.mic, size: baixa ? 36 : 64, color: ShemaColors.azul),
          const SizedBox(height: 8),
          Text(
            'Toque e cante. Até ${widget.maxSegundos} segundos.',
            textAlign: TextAlign.center,
          ),
          SizedBox(height: baixa ? 8 : 16),
          BotaoPrincipal(
            texto: 'Gravar',
            icone: Icons.mic,
            cor: ShemaColors.azul,
            onPressed: _comecar,
          ),
        ] else ...[
          BotaoAudio(caminho: _caminho, rotulo: 'Ouvir antes de enviar'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _comecar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Regravar'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    backgroundColor: Color.lerp(
                      ShemaColors.superficie,
                      ShemaColors.douradoClaro,
                      .24,
                    )!.withValues(alpha: .62),
                    foregroundColor: ShemaColors.marfim,
                    elevation: 10,
                    shadowColor: ShemaColors.douradoClaro.withValues(
                      alpha: .45,
                    ),
                    surfaceTintColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: BotaoPrincipal(
                  texto: widget.textoEnviar,
                  icone: Icons.send,
                  cor: ShemaColors.oliva,
                  onPressed: () => widget.onEnviar(_caminho!, _segundos),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
