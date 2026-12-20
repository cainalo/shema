/// Câmera do próprio Shemá para escanear a ficha do canto.
///
/// Pedido do Cainã (2026-12-19): o app não abre o app de câmera do
/// celular — ele próprio roda a câmera, com prévia ao vivo, moldura
/// da ficha, detecção das bordas em tempo real no fluxo de imagens,
/// captura, e daí recorte, tratamento e transcrição dentro do app
/// (ver `ficha_canto.dart`). A galeria continua como opção
/// secundária na tela da ficha.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'ficha_canto.dart';
import 'theme.dart';

// ---------------------------------------------------------------------------
// Detecção em tempo real (funções puras, testáveis sem câmera)
// ---------------------------------------------------------------------------

/// Cantos da ficha a partir da luminância de um quadro do fluxo.
///
/// [luminancia] é o plano Y (Android) já reduzido, [largura]×[altura]
/// no sensor (deitado); o quadro é endireitado para em pé antes da
/// detecção. Devolve `null` quando não há ficha com confiança — a
/// moldura guia continua na tela e o ajuste manual resolve depois
/// da captura.
CantosFicha? detectarCantosQuadro(
  Uint8List luminancia,
  int largura,
  int altura, {
  bool girar90 = true,
}) {
  if (largura < 40 || altura < 40) return null;
  if (luminancia.length < largura * altura) return null;
  final larguraPe = girar90 ? altura : largura;
  final alturaPe = girar90 ? largura : altura;
  final quadro = img.Image(width: larguraPe, height: alturaPe);
  for (var y = 0; y < alturaPe; y++) {
    for (var x = 0; x < larguraPe; x++) {
      // Girar 90° no sentido horário: o sensor deitado vira em pé.
      final sx = girar90 ? y : x;
      final sy = girar90 ? altura - 1 - x : y;
      final v = luminancia[sy * largura + sx];
      quadro.setPixelRgb(x, y, v, v, v);
    }
  }
  final cantos = detectarCantosFicha(quadro);
  if (identical(cantos, cantosPadrao)) return null;
  return cantos;
}

/// Retângulo onde a prévia realmente aparece cobrindo a tela
/// (cover): os cantos detectados vivem nesse retângulo.
Rect retanguloPrevia(Size tela, double proporcaoPrevia) {
  final escala = math.max(tela.width / proporcaoPrevia, tela.height);
  final largura = proporcaoPrevia * escala;
  final altura = escala;
  return Rect.fromLTWH(
    (tela.width - largura) / 2,
    (tela.height - altura) / 2,
    largura,
    altura,
  );
}

/// Moldura guia da ficha: cartão em pé, centrado, com respiro.
Rect molduraFicha(Size tela) {
  final largura = math.min(tela.width * 0.86, tela.height * 0.52);
  final altura = math.min(largura / 0.72, tela.height * 0.68);
  return Rect.fromCenter(
    center: Offset(tela.width / 2, tela.height * 0.47),
    width: largura,
    height: altura,
  );
}

class ResultadoCameraFicha {
  const ResultadoCameraFicha({
    this.bytesFoto,
    this.cantos,
    this.usarGaleria = false,
  });
  final Uint8List? bytesFoto;

  /// Cantos vistos ao vivo no momento da captura, quando houver.
  final CantosFicha? cantos;
  final bool usarGaleria;
}

// ---------------------------------------------------------------------------
// Tela da câmera do Shemá
// ---------------------------------------------------------------------------

class CameraFichaScreen extends StatefulWidget {
  const CameraFichaScreen({
    super.key,
    this.previaTeste,
    this.cantosTeste,
    this.capturarTeste,
  });

  /// Só para teste e print: prévia falsa no lugar da câmera real.
  final Widget? previaTeste;
  final CantosFicha? cantosTeste;
  final Future<Uint8List?> Function()? capturarTeste;

  @override
  State<CameraFichaScreen> createState() => _CameraFichaScreenState();
}

enum _EstadoCamera { abrindo, pronta, semPermissao, erro }

class _CameraFichaScreenState extends State<CameraFichaScreen>
    with WidgetsBindingObserver {
  CameraController? _controlador;
  _EstadoCamera _estado = _EstadoCamera.abrindo;
  CantosFicha? _cantosAoVivo;
  bool _lanterna = false;
  bool _capturando = false;
  bool _analisando = false;
  DateTime _ultimaAnalise = DateTime.fromMillisecondsSinceEpoch(0);
  Offset? _foco;
  Timer? _timerFoco;

  bool get _modoTeste => widget.previaTeste != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_modoTeste) {
      _estado = _EstadoCamera.pronta;
      _cantosAoVivo = widget.cantosTeste;
    } else {
      _abrirCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timerFoco?.cancel();
    _controlador?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    final controlador = _controlador;
    if (_modoTeste || controlador == null) return;
    if (estado == AppLifecycleState.inactive ||
        estado == AppLifecycleState.paused) {
      _controlador = null;
      controlador.dispose();
      if (mounted) setState(() => _estado = _EstadoCamera.abrindo);
    } else if (estado == AppLifecycleState.resumed &&
        _estado == _EstadoCamera.abrindo) {
      _abrirCamera();
    }
  }

  Future<void> _abrirCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _estado = _EstadoCamera.erro);
        return;
      }
      final traseira = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controlador = CameraController(
        traseira,
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await controlador.initialize();
      if (!mounted) {
        await controlador.dispose();
        return;
      }
      _controlador = controlador;
      setState(() => _estado = _EstadoCamera.pronta);
      await controlador.startImageStream(_analisarQuadro);
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _estado = e.code.startsWith('CameraAccess')
            ? _EstadoCamera.semPermissao
            : _EstadoCamera.erro;
      });
    } catch (_) {
      if (mounted) setState(() => _estado = _EstadoCamera.erro);
    }
  }

  /// Detecção das bordas no fluxo, no máximo ~3× por segundo e só
  /// sobre uma luminância reduzida — leve para o aparelho.
  void _analisarQuadro(CameraImage quadro) {
    if (_analisando || _capturando) return;
    final agora = DateTime.now();
    if (agora.difference(_ultimaAnalise).inMilliseconds < 320) return;
    _ultimaAnalise = agora;
    _analisando = true;
    try {
      final reduzida = _luminanciaReduzida(quadro);
      if (reduzida == null) return;
      final cantos = detectarCantosQuadro(
        reduzida.$1,
        reduzida.$2,
        reduzida.$3,
      );
      if (!mounted) return;
      setState(() {
        if (cantos == null) {
          _cantosAoVivo = null;
        } else if (_cantosAoVivo == null) {
          _cantosAoVivo = cantos;
        } else {
          // Suaviza: a moldura não treme a cada quadro.
          _cantosAoVivo = [
            for (var i = 0; i < 4; i++)
              Offset.lerp(_cantosAoVivo![i], cantos[i], 0.45)!,
          ];
        }
      });
    } finally {
      _analisando = false;
    }
  }

  /// Plano de luminância reduzido a no máximo ~360px no lado maior.
  /// Android entrega YUV420 (plano Y); iOS, BGRA8888.
  (Uint8List, int, int)? _luminanciaReduzida(CameraImage quadro) {
    if (quadro.planes.isEmpty) return null;
    final plano = quadro.planes.first;
    final passo = math.max(1, math.max(quadro.width, quadro.height) ~/ 360);
    final largura = quadro.width ~/ passo;
    final altura = quadro.height ~/ passo;
    final saida = Uint8List(largura * altura);
    final bytes = plano.bytes;
    final bytesPorPixel = plano.bytesPerPixel ?? 1;
    for (var y = 0; y < altura; y++) {
      final linha = y * passo * plano.bytesPerRow;
      for (var x = 0; x < largura; x++) {
        final indice = linha + x * passo * bytesPorPixel;
        if (indice >= bytes.length) return null;
        if (bytesPorPixel >= 4) {
          // BGRA: luminância aproximada dos três canais.
          if (indice + 2 >= bytes.length) return null;
          saida[y * largura + x] =
              (0.114 * bytes[indice] +
                      0.587 * bytes[indice + 1] +
                      0.299 * bytes[indice + 2])
                  .round();
        } else {
          saida[y * largura + x] = bytes[indice];
        }
      }
    }
    return (saida, largura, altura);
  }

  Future<void> _capturar() async {
    if (_capturando) return;
    setState(() => _capturando = true);
    try {
      Uint8List? bytes;
      if (_modoTeste) {
        bytes = await widget.capturarTeste?.call();
      } else {
        final controlador = _controlador;
        if (controlador == null || !controlador.value.isInitialized) return;
        if (controlador.value.isStreamingImages) {
          await controlador.stopImageStream();
        }
        final foto = await controlador.takePicture();
        bytes = await foto.readAsBytes();
      }
      if (!mounted || bytes == null) return;
      Navigator.of(context)
          .pop(ResultadoCameraFicha(bytesFoto: bytes, cantos: _cantosAoVivo));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não consegui fotografar. Tenta de novo.'),
        ),
      );
      // Volta o fluxo para a detecção ao vivo continuar.
      final controlador = _controlador;
      if (controlador != null &&
          controlador.value.isInitialized &&
          !controlador.value.isStreamingImages) {
        unawaited(controlador.startImageStream(_analisarQuadro));
      }
    } finally {
      if (mounted) setState(() => _capturando = false);
    }
  }

  Future<void> _alternarLanterna() async {
    final controlador = _controlador;
    if (controlador == null) return;
    try {
      await controlador.setFlashMode(
        _lanterna ? FlashMode.off : FlashMode.torch,
      );
      if (mounted) setState(() => _lanterna = !_lanterna);
    } catch (_) {
      // Sem lanterna neste aparelho: segue sem.
    }
  }

  Future<void> _focar(Offset toque, Size tela) async {
    setState(() => _foco = toque);
    _timerFoco?.cancel();
    _timerFoco = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _foco = null);
    });
    final controlador = _controlador;
    if (controlador == null) return;
    final ponto = Offset(
      (toque.dx / tela.width).clamp(0.0, 1.0),
      (toque.dy / tela.height).clamp(0.0, 1.0),
    );
    try {
      await controlador.setFocusPoint(ponto);
      await controlador.setExposurePoint(ponto);
    } catch (_) {
      // Foco fixo neste aparelho: segue sem.
    }
  }

  double get _proporcaoPrevia {
    final controlador = _controlador;
    final orientacao = MediaQuery.orientationOf(context);
    if (_modoTeste || controlador == null) {
      return orientacao == Orientation.portrait ? 9 / 16 : 16 / 9;
    }
    final proporcao = controlador.value.aspectRatio;
    return orientacao == Orientation.portrait ? 1 / proporcao : proporcao;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: switch (_estado) {
        _EstadoCamera.abrindo => const Center(
          child: CircularProgressIndicator(color: ShemaColors.douradoClaro),
        ),
        _EstadoCamera.semPermissao => _telaAviso(
          icone: Icons.no_photography_rounded,
          titulo: 'Permite a câmera',
          botao: 'Permitir',
          onPressed: () {
            setState(() => _estado = _EstadoCamera.abrindo);
            _abrirCamera();
          },
        ),
        _EstadoCamera.erro => _telaAviso(
          icone: Icons.camera_alt_rounded,
          titulo: 'Câmera indisponível',
          botao: 'Tentar de novo',
          onPressed: () {
            setState(() => _estado = _EstadoCamera.abrindo);
            _abrirCamera();
          },
        ),
        _EstadoCamera.pronta => _telaCamera(),
      },
    );
  }

  Widget _telaAviso({
    required IconData icone,
    required String titulo,
    required String botao,
    required VoidCallback onPressed,
  }) {
    return FundoShema(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          children: [
            const Cabecalho(titulo: 'Escanear a ficha'),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icone, size: 84, color: ShemaColors.douradoClaro),
                  const SizedBox(height: 16),
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: estiloTitulo(28),
                  ),
                ],
              ),
            ),
            BotaoPrincipal(
              texto: botao,
              icone: Icons.photo_camera_rounded,
              altura: 58,
              cor: ShemaColors.dourado,
              onPressed: onPressed,
            ),
            const SizedBox(height: 9),
            BotaoPrincipal(
              texto: 'Usar a galeria',
              icone: Icons.photo_library_rounded,
              altura: 58,
              cor: ShemaColors.azul,
              onPressed: () =>
                  Navigator.of(context)
                      .pop(const ResultadoCameraFicha(usarGaleria: true)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _telaCamera() {
    return LayoutBuilder(
      builder: (context, limites) {
        final tela = Size(limites.maxWidth, limites.maxHeight);
        final previa = retanguloPrevia(tela, _proporcaoPrevia);
        final moldura = molduraFicha(tela);
        final detectou = _cantosAoVivo != null;
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fromRect(
              rect: previa,
              child: _modoTeste
                  ? widget.previaTeste!
                  : CameraPreview(_controlador!),
            ),
            // Escurece fora da moldura para a ficha saltar aos olhos.
            Positioned.fill(
              child: CustomPaint(
                painter: _MolduraPainter(
                  moldura: moldura,
                  cantos: _cantosAoVivo,
                  retanguloPrevia: previa,
                ),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapDown: (d) => _focar(d.localPosition, tela),
              ),
            ),
            if (_foco != null)
              Positioned(
                left: _foco!.dx - 34,
                top: _foco!.dy - 34,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ShemaColors.douradoClaro,
                      width: 2.4,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      _botaoRedondo(
                        icone: Icons.arrow_back_rounded,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Text(
                          'Enquadra a ficha',
                          textAlign: TextAlign.center,
                          style: estiloTitulo(24),
                        ),
                      ),
                      _botaoRedondo(
                        icone: _lanterna
                            ? Icons.flashlight_on_rounded
                            : Icons.flashlight_off_rounded,
                        onPressed: _modoTeste ? null : _alternarLanterna,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 34,
              child: Center(
                child: GestureDetector(
                  onTap: _capturando ? null : _capturar,
                  child: Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.35),
                      border: Border.all(
                        color: detectou
                            ? const Color(0xFF7ED491)
                            : ShemaColors.marfim,
                        width: 5,
                      ),
                    ),
                    child: Center(
                      child: _capturando
                          ? const CircularProgressIndicator(
                              color: ShemaColors.marfim,
                            )
                          : Container(
                              width: 62,
                              height: 62,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: ShemaColors.marfim,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _botaoRedondo({required IconData icone, VoidCallback? onPressed}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icone, color: ShemaColors.marfim, size: 28),
      ),
    );
  }
}

/// Moldura guia + bordas detectadas ao vivo sobre a prévia.
class _MolduraPainter extends CustomPainter {
  const _MolduraPainter({
    required this.moldura,
    required this.cantos,
    required this.retanguloPrevia,
  });
  final Rect moldura;
  final CantosFicha? cantos;
  final Rect retanguloPrevia;

  @override
  void paint(Canvas canvas, Size size) {
    final fora = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(RRect.fromRectAndRadius(moldura, const Radius.circular(18)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      fora,
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );

    final detectados = cantos;
    if (detectados == null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(moldura, const Radius.circular(18)),
        Paint()
          ..color = ShemaColors.marfim.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      return;
    }
    Offset ponto(Offset canto) => Offset(
      retanguloPrevia.left + canto.dx * retanguloPrevia.width,
      retanguloPrevia.top + canto.dy * retanguloPrevia.height,
    );
    final caminho = Path()
      ..moveTo(ponto(detectados[0]).dx, ponto(detectados[0]).dy);
    for (final canto in detectados.skip(1)) {
      final p = ponto(canto);
      caminho.lineTo(p.dx, p.dy);
    }
    caminho.close();
    canvas.drawPath(
      caminho,
      Paint()
        ..color = const Color(0xFF7ED491).withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      caminho,
      Paint()
        ..color = const Color(0xFF7ED491)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4,
    );
    for (final canto in detectados) {
      canvas.drawCircle(
        ponto(canto),
        7,
        Paint()..color = const Color(0xFF7ED491),
      );
    }
  }

  @override
  bool shouldRepaint(_MolduraPainter antigo) =>
      antigo.moldura != moldura ||
      antigo.cantos != cantos ||
      antigo.retanguloPrevia != retanguloPrevia;
}
