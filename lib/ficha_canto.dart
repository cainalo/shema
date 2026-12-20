/// Ficha física do canto, escaneada pelo próprio Cainã.
///
/// A ficha dele, fotografada na câmera do próprio Shemá
/// (`camera_ficha.dart`) ou vinda da galeria, é recortada no
/// formato exato da ficha (detecção das bordas com ajuste manual dos
/// cantos), tratada para leitura e transcrita por OCR no aparelho
/// (ML Kit, sem servidor). Imagem e transcrição ficam SÓ no celular,
/// ligadas ao canto — nada disso entra no repositório nem é
/// partilhado pela sala.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'camera_ficha.dart';
import 'cantos_caminho.dart';
import 'theme.dart';

// ---------------------------------------------------------------------------
// Guardado só no aparelho
// ---------------------------------------------------------------------------

/// Nome de arquivo estável a partir do nome exato do canto.
String slugFicha(String nomeCanto) {
  const acentos = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };
  final limpo = nomeCanto
      .toLowerCase()
      .split('')
      .map((c) => acentos[c] ?? c)
      .join()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return limpo.isEmpty ? 'canto' : limpo;
}

class FichaGuardada {
  const FichaGuardada({required this.imagem, required this.texto});
  final File imagem;
  final String texto;
}

/// Pasta das fichas no aparelho; [base] só para teste e print.
Future<Directory> pastaFichas([Directory? base]) async {
  final raiz = base ?? await getApplicationDocumentsDirectory();
  final pasta = Directory('${raiz.path}/fichas_canto');
  await pasta.create(recursive: true);
  return pasta;
}

Future<FichaGuardada?> carregarFicha(
  String nomeCanto, [
  Directory? base,
]) async {
  final pasta = await pastaFichas(base);
  final slug = slugFicha(nomeCanto);
  final imagem = File('${pasta.path}/$slug.jpg');
  if (!await imagem.exists()) return null;
  final textoArquivo = File('${pasta.path}/$slug.txt');
  return FichaGuardada(
    imagem: imagem,
    texto: await textoArquivo.exists() ? await textoArquivo.readAsString() : '',
  );
}

Future<FichaGuardada> guardarFicha(
  String nomeCanto,
  Uint8List imagemTratada,
  String texto, [
  Directory? base,
]) async {
  final pasta = await pastaFichas(base);
  final slug = slugFicha(nomeCanto);
  final imagem = File('${pasta.path}/$slug.jpg');
  await imagem.writeAsBytes(imagemTratada, flush: true);
  await File('${pasta.path}/$slug.txt').writeAsString(texto, flush: true);
  return FichaGuardada(imagem: imagem, texto: texto);
}

Future<void> apagarFicha(String nomeCanto, [Directory? base]) async {
  final pasta = await pastaFichas(base);
  final slug = slugFicha(nomeCanto);
  for (final extensao in ['jpg', 'txt']) {
    final arquivo = File('${pasta.path}/$slug.$extensao');
    if (await arquivo.exists()) await arquivo.delete();
  }
}

// ---------------------------------------------------------------------------
// Detecção, recorte em perspectiva e tratamento (funções puras)
// ---------------------------------------------------------------------------

/// Cantos normalizados 0..1, ordem: cima-esquerda, cima-direita,
/// baixo-direita, baixo-esquerda.
typedef CantosFicha = List<Offset>;

const cantosPadrao = <Offset>[
  Offset(0.08, 0.08),
  Offset(0.92, 0.08),
  Offset(0.92, 0.92),
  Offset(0.08, 0.92),
];

int _lum(img.Pixel p) =>
    (0.299 * p.r + 0.587 * p.g + 0.114 * p.b).round().clamp(0, 255);

/// Acha os cantos da ficha: a ficha é um cartão claro (ou bem
/// diferente) sobre o fundo. Limiar de Otsu, maior região, extremos
/// do fecho convexo. Sem confiança, devolve a margem padrão para o
/// ajuste manual.
CantosFicha detectarCantosFicha(img.Image original) {
  const larguraAnalise = 320;
  final escala = larguraAnalise / original.width;
  final pequena = img.copyResize(
    original,
    width: larguraAnalise,
    height: math.max(1, (original.height * escala).round()),
  );
  final histograma = List<int>.filled(256, 0);
  for (final p in pequena) {
    histograma[_lum(p)]++;
  }
  final total = pequena.width * pequena.height;
  var soma = 0;
  for (var i = 0; i < 256; i++) {
    soma += i * histograma[i];
  }
  var somaFundo = 0;
  var pesoFundo = 0;
  var melhor = -1.0;
  var limiar = 127;
  for (var i = 0; i < 256; i++) {
    pesoFundo += histograma[i];
    if (pesoFundo == 0) continue;
    final pesoFrente = total - pesoFundo;
    if (pesoFrente == 0) break;
    somaFundo += i * histograma[i];
    final mediaFundo = somaFundo / pesoFundo;
    final mediaFrente = (soma - somaFundo) / pesoFrente;
    final entre =
        pesoFundo * pesoFrente * math.pow(mediaFundo - mediaFrente, 2);
    if (entre > melhor) {
      melhor = entre.toDouble();
      limiar = i;
    }
  }

  List<Offset> pontos(bool claros) {
    final lista = <Offset>[];
    for (var y = 0; y < pequena.height; y += 2) {
      for (var x = 0; x < pequena.width; x += 2) {
        final claro = _lum(pequena.getPixel(x, y)) > limiar;
        if (claro == claros) lista.add(Offset(x.toDouble(), y.toDouble()));
      }
    }
    return lista;
  }

  var mascara = pontos(true);
  final fracao = mascara.length / (total / 4);
  // Ficha clara demais na foto inteira ou quase nada: tenta o inverso.
  if (fracao > 0.85 || fracao < 0.05) {
    final inversa = pontos(false);
    final fracaoInversa = inversa.length / (total / 4);
    if (fracaoInversa >= 0.05 && fracaoInversa <= 0.85) mascara = inversa;
  }
  if (mascara.length < 40) return cantosPadrao;

  Offset extremo(double Function(Offset) valor, bool maior) {
    var escolhido = mascara.first;
    var melhorValor = valor(escolhido);
    for (final p in mascara) {
      final v = valor(p);
      if (maior ? v > melhorValor : v < melhorValor) {
        melhorValor = v;
        escolhido = p;
      }
    }
    return escolhido;
  }

  final cantos = [
    extremo((p) => p.dx + p.dy, false),
    extremo((p) => p.dx - p.dy, true),
    extremo((p) => p.dx + p.dy, true),
    extremo((p) => p.dx - p.dy, false),
  ];
  final area = _areaPoligono(cantos) / (pequena.width * pequena.height);
  if (area < 0.08 || area > 0.99) return cantosPadrao;
  return [
    for (final c in cantos)
      Offset(
        (c.dx / pequena.width).clamp(0.0, 1.0),
        (c.dy / pequena.height).clamp(0.0, 1.0),
      ),
  ];
}

double _areaPoligono(List<Offset> pontos) {
  var soma = 0.0;
  for (var i = 0; i < pontos.length; i++) {
    final a = pontos[i];
    final b = pontos[(i + 1) % pontos.length];
    soma += a.dx * b.dy - b.dx * a.dy;
  }
  return soma.abs() / 2;
}

/// Endireita a ficha: perspectiva dos quatro cantos para um
/// retângulo, no formato exato da ficha.
img.Image recortarPerspectiva(img.Image original, CantosFicha cantosNorm) {
  final cantos = [
    for (final c in cantosNorm)
      Offset(c.dx * (original.width - 1), c.dy * (original.height - 1)),
  ];
  double distancia(Offset a, Offset b) => (a - b).distance;
  var largura = math
      .max(distancia(cantos[0], cantos[1]), distancia(cantos[3], cantos[2]))
      .round();
  var altura = math
      .max(distancia(cantos[0], cantos[3]), distancia(cantos[1], cantos[2]))
      .round();
  largura = largura.clamp(50, 1600);
  altura = altura.clamp(50, 2200);

  // Homografia retângulo -> foto, resolvida por eliminação de Gauss.
  final destino = [
    const Offset(0, 0),
    Offset(largura - 1, 0),
    Offset(largura - 1, altura - 1),
    Offset(0, altura - 1),
  ];
  final h = _homografia(destino, cantos);
  final saida = img.Image(width: largura, height: altura);
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      final w = h[6] * x + h[7] * y + 1;
      final fx = (h[0] * x + h[1] * y + h[2]) / w;
      final fy = (h[3] * x + h[4] * y + h[5]) / w;
      final cor = _amostrar(original, fx, fy);
      saida.setPixelRgb(x, y, cor.$1, cor.$2, cor.$3);
    }
  }
  return saida;
}

(int, int, int) _amostrar(img.Image imagem, double x, double y) {
  final x0 = x.floor().clamp(0, imagem.width - 1);
  final y0 = y.floor().clamp(0, imagem.height - 1);
  final x1 = math.min(x0 + 1, imagem.width - 1);
  final y1 = math.min(y0 + 1, imagem.height - 1);
  final tx = (x - x0).clamp(0.0, 1.0);
  final ty = (y - y0).clamp(0.0, 1.0);
  int canal(num Function(img.Pixel) ler) {
    final topo =
        ler(imagem.getPixel(x0, y0)) * (1 - tx) +
        ler(imagem.getPixel(x1, y0)) * tx;
    final baixo =
        ler(imagem.getPixel(x0, y1)) * (1 - tx) +
        ler(imagem.getPixel(x1, y1)) * tx;
    return (topo * (1 - ty) + baixo * ty).round().clamp(0, 255);
  }

  return (canal((p) => p.r), canal((p) => p.g), canal((p) => p.b));
}

List<double> _homografia(List<Offset> de, List<Offset> para) {
  final a = <List<double>>[];
  for (var i = 0; i < 4; i++) {
    final x = de[i].dx;
    final y = de[i].dy;
    final u = para[i].dx;
    final v = para[i].dy;
    a.add([x, y, 1, 0, 0, 0, -u * x, -u * y, u]);
    a.add([0, 0, 0, x, y, 1, -v * x, -v * y, v]);
  }
  for (var coluna = 0; coluna < 8; coluna++) {
    var pivo = coluna;
    for (var linha = coluna + 1; linha < 8; linha++) {
      if (a[linha][coluna].abs() > a[pivo][coluna].abs()) pivo = linha;
    }
    final troca = a[coluna];
    a[coluna] = a[pivo];
    a[pivo] = troca;
    final divisor = a[coluna][coluna];
    if (divisor.abs() < 1e-12) continue;
    for (var j = coluna; j < 9; j++) {
      a[coluna][j] /= divisor;
    }
    for (var linha = 0; linha < 8; linha++) {
      if (linha == coluna) continue;
      final fator = a[linha][coluna];
      for (var j = coluna; j < 9; j++) {
        a[linha][j] -= fator * a[coluna][j];
      }
    }
  }
  return [for (var i = 0; i < 8; i++) a[i][8]];
}

/// Tratamento para leitura e OCR: estica o contraste pelos
/// percentis e realça o texto, mantendo a cor da ficha.
img.Image tratarImagemFicha(img.Image entrada) {
  final histograma = List<int>.filled(256, 0);
  for (final p in entrada) {
    histograma[_lum(p)]++;
  }
  final total = entrada.width * entrada.height;
  int percentil(double fracao) {
    var acumulado = 0;
    for (var i = 0; i < 256; i++) {
      acumulado += histograma[i];
      if (acumulado >= total * fracao) return i;
    }
    return 255;
  }

  final baixo = percentil(0.01);
  final alto = percentil(0.99);
  // Ficha bem fotografada já tem contraste: esticar à força só
  // escurece o papel. Sem faixa larga, só realça.
  if (alto - baixo < 60) {
    return img.convolution(
      entrada,
      filter: [0, -1, 0, -1, 5, -1, 0, -1, 0],
      div: 1,
    );
  }
  final saida = img.Image(width: entrada.width, height: entrada.height);
  for (var y = 0; y < entrada.height; y++) {
    for (var x = 0; x < entrada.width; x++) {
      final p = entrada.getPixel(x, y);
      // Escala os três canais pelo mesmo fator: contraste sem
      // mudar a cor da ficha.
      final lum = _lum(p);
      final alvo = (((lum - baixo) * 255) / (alto - baixo)).clamp(0.0, 255.0);
      final fator = lum == 0 ? 1.0 : alvo / lum;
      int ajustar(num canal) => (canal * fator).round().clamp(0, 255);
      saida.setPixelRgb(x, y, ajustar(p.r), ajustar(p.g), ajustar(p.b));
    }
  }
  return img.convolution(
    saida,
    filter: [0, -1, 0, -1, 5, -1, 0, -1, 0],
    div: 1,
  );
}

/// Foto + cantos -> JPEG da ficha recortada e tratada.
Uint8List processarFicha(Uint8List bytesFoto, CantosFicha cantos) {
  final foto = img.decodeImage(bytesFoto);
  if (foto == null) throw const FormatException('imagem ilegível');
  final orientada = img.bakeOrientation(foto);
  final recorte = recortarPerspectiva(orientada, cantos);
  final tratada = tratarImagemFicha(recorte);
  return Uint8List.fromList(img.encodeJpg(tratada, quality: 88));
}

CantosFicha detectarCantosBytes(Uint8List bytesFoto) {
  final foto = img.decodeImage(bytesFoto);
  if (foto == null) return cantosPadrao;
  return detectarCantosFicha(img.bakeOrientation(foto));
}

/// Transcrição no aparelho, ML Kit latino, linha a linha.
Future<String> transcreverFicha(String caminhoImagem) async {
  final reconhecedor = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final resultado = await reconhecedor.processImage(
      InputImage.fromFilePath(caminhoImagem),
    );
    final linhas = <String>[];
    for (final bloco in resultado.blocks) {
      for (final linha in bloco.lines) {
        if (linha.text.trim().isNotEmpty) linhas.add(linha.text.trim());
      }
      linhas.add('');
    }
    return linhas.join('\n').trim();
  } finally {
    await reconhecedor.close();
  }
}

// ---------------------------------------------------------------------------
// Telas: poucos elementos, uma decisão por página
// ---------------------------------------------------------------------------

typedef SeletorFotoFicha = Future<Uint8List?> Function(bool camera);
typedef TranscritorFicha = Future<String> Function(String caminho);

/// Galeria, opção secundária. Fotografar é na câmera do próprio
/// Shemá — nunca no app de câmera do celular.
Future<Uint8List?> _escolherFoto(bool camera) async {
  final escolhida = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 2400,
    imageQuality: 92,
  );
  return escolhida?.readAsBytes();
}

class FichaCantoScreen extends StatefulWidget {
  const FichaCantoScreen({
    super.key,
    required this.canto,
    this.base,
    this.seletorFoto,
    this.transcritor,
  });
  final CantoCaminho canto;

  /// Só para teste e print.
  final Directory? base;
  final SeletorFotoFicha? seletorFoto;
  final TranscritorFicha? transcritor;

  @override
  State<FichaCantoScreen> createState() => _FichaCantoScreenState();
}

class _FichaCantoScreenState extends State<FichaCantoScreen> {
  FichaGuardada? _ficha;
  bool _carregando = true;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _recarregar();
  }

  Future<void> _recarregar() async {
    final ficha = await carregarFicha(widget.canto.nome, widget.base);
    if (mounted) {
      setState(() {
        _ficha = ficha;
        _carregando = false;
      });
    }
  }

  Future<void> _escanear(bool camera) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      Uint8List? bytes;
      CantosFicha? cantosAoVivo;
      if (camera && widget.seletorFoto == null) {
        // Câmera do próprio Shemá: prévia, moldura e captura dentro
        // do app, sem abrir o app de câmera do celular.
        final resultado = await Navigator.of(context)
            .push<ResultadoCameraFicha>(
              MaterialPageRoute<ResultadoCameraFicha>(
                builder: (_) => const CameraFichaScreen(),
              ),
            );
        if (!mounted) return;
        if (resultado?.usarGaleria ?? false) {
          bytes = await _escolherFoto(false);
        } else {
          bytes = resultado?.bytesFoto;
          cantosAoVivo = resultado?.cantos;
        }
      } else {
        bytes = await (widget.seletorFoto ?? _escolherFoto)(camera);
      }
      if (bytes == null || !mounted) return;
      final guardada = await Navigator.of(context).push<FichaGuardada>(
        MaterialPageRoute<FichaGuardada>(
          builder: (_) => _RecorteFichaScreen(
            canto: widget.canto,
            bytesFoto: bytes!,
            cantosIniciais: cantosAoVivo,
            base: widget.base,
            transcritor: widget.transcritor,
          ),
        ),
      );
      if (guardada != null && mounted) setState(() => _ficha = guardada);
    } catch (_) {
      if (mounted) _aviso('Não consegui abrir a foto. Tenta de novo.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final ficha = _ficha;
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Cabecalho(titulo: widget.canto.nome),
              const SizedBox(height: 10),
              Expanded(
                child: _carregando
                    ? const Center(child: CircularProgressIndicator())
                    : ficha == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.document_scanner_rounded,
                            size: 84,
                            color: ShemaColors.douradoClaro,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Escaneia a tua ficha',
                            textAlign: TextAlign.center,
                            style: estiloTitulo(28),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          ficha.imagem,
                          fit: BoxFit.contain,
                          width: double.infinity,
                        ),
                      ),
              ),
              const SizedBox(height: 14),
              if (ficha != null) ...[
                BotaoPrincipal(
                  texto: 'Ler o texto',
                  icone: Icons.menu_book_rounded,
                  altura: 56,
                  cor: ShemaColors.dourado,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _TextoFichaScreen(
                        canto: widget.canto,
                        texto: ficha.texto,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 9),
              ],
              Row(
                children: [
                  Expanded(
                    child: BotaoPrincipal(
                      texto: ficha == null ? 'Fotografar' : 'Escanear de novo',
                      icone: Icons.photo_camera_rounded,
                      altura: 56,
                      cor: ShemaColors.oliva,
                      onPressed: _ocupado ? null : () => _escanear(true),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Galeria',
                      icone: Icons.photo_library_rounded,
                      altura: 56,
                      cor: ShemaColors.azul,
                      onPressed: _ocupado ? null : () => _escanear(false),
                    ),
                  ),
                ],
              ),
              if (ficha != null) ...[
                const SizedBox(height: 9),
                TextButton.icon(
                  onPressed: () async {
                    await apagarFicha(widget.canto.nome, widget.base);
                    if (mounted) setState(() => _ficha = null);
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Apagar minha ficha'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ajuste dos cantos sobre a foto: arrastar cada canto até a borda
/// exata da ficha.
class _RecorteFichaScreen extends StatefulWidget {
  const _RecorteFichaScreen({
    required this.canto,
    required this.bytesFoto,
    this.cantosIniciais,
    this.base,
    this.transcritor,
  });
  final CantoCaminho canto;
  final Uint8List bytesFoto;

  /// Cantos vistos ao vivo na câmera do Shemá, quando houver.
  final CantosFicha? cantosIniciais;
  final Directory? base;
  final TranscritorFicha? transcritor;

  @override
  State<_RecorteFichaScreen> createState() => _RecorteFichaScreenState();
}

class _RecorteFichaScreenState extends State<_RecorteFichaScreen> {
  late CantosFicha _cantos;
  bool _processando = false;
  Size _fotoTamanho = const Size(3, 4);

  @override
  void initState() {
    super.initState();
    _cantos = widget.cantosIniciais ?? detectarCantosBytes(widget.bytesFoto);
    final foto = img.decodeImage(widget.bytesFoto);
    if (foto != null) {
      final orientada = img.bakeOrientation(foto);
      _fotoTamanho = Size(
        orientada.width.toDouble(),
        orientada.height.toDouble(),
      );
    }
  }

  /// Onde a foto realmente aparece dentro da caixa (contain): os
  /// cantos vivem nesse retângulo, não na caixa inteira.
  Rect _retanguloFoto(Size caixa) {
    final escala = math.min(
      caixa.width / _fotoTamanho.width,
      caixa.height / _fotoTamanho.height,
    );
    final largura = _fotoTamanho.width * escala;
    final altura = _fotoTamanho.height * escala;
    return Rect.fromLTWH(
      (caixa.width - largura) / 2,
      (caixa.height - altura) / 2,
      largura,
      altura,
    );
  }

  Future<void> _recortar() async {
    if (_processando) return;
    setState(() => _processando = true);
    try {
      final tratada = processarFicha(widget.bytesFoto, _cantos);
      if (!mounted) return;
      final guardada = await Navigator.of(context).push<FichaGuardada>(
        MaterialPageRoute<FichaGuardada>(
          builder: (_) => _RevisaoFichaScreen(
            canto: widget.canto,
            imagemTratada: tratada,
            base: widget.base,
            transcritor: widget.transcritor,
          ),
        ),
      );
      if (guardada != null && mounted) Navigator.of(context).pop(guardada);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não consegui recortar. Tenta outra foto.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _processando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Ajusta os cantos'),
              const SizedBox(height: 10),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limites) {
                    final caixa = Size(limites.maxWidth, limites.maxHeight);
                    final foto = _retanguloFoto(caixa);
                    return Stack(
                      children: [
                        Positioned.fromRect(
                          rect: foto,
                          child: Image.memory(
                            widget.bytesFoto,
                            fit: BoxFit.fill,
                          ),
                        ),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _QuadPainter(
                              cantos: _cantos,
                              retangulo: foto,
                            ),
                          ),
                        ),
                        for (var i = 0; i < 4; i++)
                          Positioned(
                            left: foto.left + _cantos[i].dx * foto.width - 26,
                            top: foto.top + _cantos[i].dy * foto.height - 26,
                            child: GestureDetector(
                              onPanUpdate: (detalhes) {
                                setState(() {
                                  final atual = _cantos[i];
                                  _cantos[i] = Offset(
                                    (atual.dx + detalhes.delta.dx / foto.width)
                                        .clamp(0.0, 1.0),
                                    (atual.dy + detalhes.delta.dy / foto.height)
                                        .clamp(0.0, 1.0),
                                  );
                                });
                              },
                              child: Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: ShemaColors.dourado.withValues(
                                    alpha: 0.85,
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: ShemaColors.tinta,
                                    width: 2.4,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.open_with_rounded,
                                  color: ShemaColors.tinta,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              BotaoPrincipal(
                texto: _processando ? 'Recortando…' : 'Recortar assim',
                icone: Icons.crop_rounded,
                altura: 58,
                cor: ShemaColors.dourado,
                onPressed: _processando ? null : _recortar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuadPainter extends CustomPainter {
  const _QuadPainter({required this.cantos, required this.retangulo});
  final CantosFicha cantos;
  final Rect retangulo;

  Offset _ponto(Offset canto) => Offset(
    retangulo.left + canto.dx * retangulo.width,
    retangulo.top + canto.dy * retangulo.height,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final inicio = _ponto(cantos[0]);
    final caminho = Path()..moveTo(inicio.dx, inicio.dy);
    for (final canto in cantos.skip(1)) {
      final ponto = _ponto(canto);
      caminho.lineTo(ponto.dx, ponto.dy);
    }
    caminho.close();
    canvas.drawPath(
      caminho,
      Paint()
        ..color = ShemaColors.dourado.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      caminho,
      Paint()
        ..color = ShemaColors.douradoClaro
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_QuadPainter antigo) =>
      antigo.cantos != cantos || antigo.retangulo != retangulo;
}

/// Revisão: ficha tratada em cima, transcrição editável embaixo.
class _RevisaoFichaScreen extends StatefulWidget {
  const _RevisaoFichaScreen({
    required this.canto,
    required this.imagemTratada,
    this.base,
    this.transcritor,
  });
  final CantoCaminho canto;
  final Uint8List imagemTratada;
  final Directory? base;
  final TranscritorFicha? transcritor;

  @override
  State<_RevisaoFichaScreen> createState() => _RevisaoFichaScreenState();
}

class _RevisaoFichaScreenState extends State<_RevisaoFichaScreen> {
  final _controlador = TextEditingController();
  bool _transcrevendo = true;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _transcrever();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _transcrever() async {
    try {
      final temporario = File(
        '${Directory.systemTemp.path}/shema_transcricao.jpg',
      );
      temporario.writeAsBytesSync(widget.imagemTratada, flush: true);
      final texto = await (widget.transcritor ?? transcreverFicha)(
        temporario.path,
      );
      if (temporario.existsSync()) temporario.deleteSync();
      if (mounted) _controlador.text = texto;
    } catch (_) {
      // Sem transcrição automática, a pessoa escreve ou cola o texto.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não deu para transcrever. Escreve o texto aqui.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _transcrevendo = false);
    }
  }

  Future<void> _salvar() async {
    if (_salvando) return;
    setState(() => _salvando = true);
    final guardada = await guardarFicha(
      widget.canto.nome,
      widget.imagemTratada,
      _controlador.text.trim(),
      widget.base,
    );
    if (mounted) Navigator.of(context).pop(guardada);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Confere o texto'),
              const SizedBox(height: 10),
              Expanded(
                flex: 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    widget.imagemTratada,
                    fit: BoxFit.contain,
                    width: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                flex: 4,
                child: _transcrevendo
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Transcrevendo…'),
                          ],
                        ),
                      )
                    : TextField(
                        controller: _controlador,
                        expands: true,
                        maxLines: null,
                        textAlignVertical: TextAlignVertical.top,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.45,
                          color: ShemaColors.tinta,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: ShemaColors.marfim,
                          hintText: 'Texto da ficha',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: ShemaColors.dourado,
                              width: 2.4,
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 14),
              BotaoPrincipal(
                texto: 'Salvar minha ficha',
                icone: Icons.check_rounded,
                altura: 58,
                cor: ShemaColors.dourado,
                onPressed: _transcrevendo || _salvando ? null : _salvar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextoFichaScreen extends StatelessWidget {
  const _TextoFichaScreen({required this.canto, required this.texto});
  final CantoCaminho canto;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Cabecalho(titulo: canto.nome),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Color(corFundoCanto(canto.cor)),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ShemaColors.dourado, width: 2.4),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      texto.isEmpty ? 'Sem texto ainda.' : texto,
                      style: const TextStyle(
                        fontSize: 19,
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: ShemaColors.tinta,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
