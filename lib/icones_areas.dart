/// Ícones vetoriais próprios das áreas do Shemá, desenhados em
/// [CustomPaint] — nenhum ícone Material, nenhuma imagem.
///
/// Linguagem: gravura fina de missal/ficha. Contorno firme de canto
/// quase reto (nada de pílula arredondada genérica), preenchimento
/// chapado e vibrante, hachura curta interna e um detalhe pequeno em
/// tom vizinho deslocado da cor recebida. A cor de entrada — em geral
/// a cor do tempo litúrgico ou a cor da área — é avivada (saturação e
/// luminosidade mínimas) para o ícone não apagar sobre o fundo escuro;
/// branco de festa continua branco, com o detalhe em dourado quente.
///
/// Cada desenho vive numa grade de 100×100 e foi pensado para ler bem
/// já nos 28dp padrão: silhueta grande primeiro, hachura depois.
library;

import 'package:material_ui/material_ui.dart';

/// As sete áreas do Shemá que têm ícone próprio.
enum IconeArea { liturgia, mural, preparacao, cantos, festival, desafio, album }

/// Resolve o id textual de uma área (`'liturgia'`, `'mural'`, …) para
/// o seu ícone. Aceita maiúsculas, espaços nas pontas e as grafias
/// acentuadas (`'preparação'`, `'álbum'`). Devolve `null` para id
/// desconhecido, para quem chama decidir o substituto.
IconeArea? iconeAreaPorId(String id) {
  return switch (id.trim().toLowerCase()) {
    'liturgia' => IconeArea.liturgia,
    'mural' => IconeArea.mural,
    'preparacao' || 'preparação' => IconeArea.preparacao,
    'cantos' => IconeArea.cantos,
    'festival' => IconeArea.festival,
    'desafio' => IconeArea.desafio,
    'album' || 'álbum' => IconeArea.album,
    _ => null,
  };
}

/// Desenha o ícone de [area] num quadrado de [tamanho] dp, na cor
/// [cor] avivada. Sem texto: é só o desenho.
class IconeAreaDesenho extends StatelessWidget {
  const IconeAreaDesenho({
    super.key,
    required this.area,
    required this.cor,
    this.tamanho = 28,
  });

  final IconeArea area;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: tamanho,
      child: CustomPaint(painter: _IconeAreaPainter(area, cor)),
    );
  }
}

class _IconeAreaPainter extends CustomPainter {
  const _IconeAreaPainter(this.area, this.cor);

  final IconeArea area;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    // Grade de desenho 100×100, centrada mesmo se vier retângulo.
    final lado = size.width < size.height ? size.width : size.height;
    canvas.translate((size.width - lado) / 2, (size.height - lado) / 2);
    canvas.scale(lado / 100);
    final p = _Pincel(canvas, cor);
    switch (area) {
      case IconeArea.liturgia:
        _liturgia(p);
      case IconeArea.mural:
        _mural(p);
      case IconeArea.preparacao:
        _preparacao(p);
      case IconeArea.cantos:
        _cantos(p);
      case IconeArea.festival:
        _festival(p);
      case IconeArea.desafio:
        _desafio(p);
      case IconeArea.album:
        _album(p);
    }
  }

  @override
  bool shouldRepaint(_IconeAreaPainter oldDelegate) =>
      oldDelegate.area != area || oldDelegate.cor != cor;
}

/// Pincel com a paleta derivada de uma única cor: a cor avivada, o
/// seu tom claro (luz da gravura), o seu tom escuro (corte da
/// hachura) e um acento de matiz deslocado para o detalhe pequeno.
class _Pincel {
  _Pincel(this.canvas, Color cor)
    : viva = _avivar(cor),
      clara = Color.lerp(_avivar(cor), const Color(0xFFFFFFFF), 0.72)!,
      escura = Color.lerp(_avivar(cor), const Color(0xFF000000), 0.58)!,
      luz = _luz(cor),
      acento = _acento(cor);

  final Canvas canvas;

  /// Cor principal: chapada e vibrante.
  final Color viva;

  /// Tom claro derivado, para superfícies de luz (vela, ficha, foto).
  final Color clara;

  /// Tom escuro derivado, para hachura e cortes internos.
  final Color escura;

  /// Detalhe sobre a cor principal: claro, mas escuro quando a cor é
  /// quase branca (festa), para não sumir sobre ela.
  final Color luz;

  /// Detalhe pequeno em matiz vizinho (chama, alfinete, fita…).
  final Color acento;

  /// Véu da cor principal, para fundos internos.
  Color get veu => viva.withValues(alpha: 0.22);

  static Color _avivar(Color cor) {
    final hsl = HSLColor.fromColor(cor);
    // Branco/cinza de festa não ganha matiz inventado.
    if (hsl.saturation < 0.12) return cor;
    return hsl
        .withSaturation(hsl.saturation.clamp(0.72, 1.0).toDouble())
        .withLightness(hsl.lightness.clamp(0.48, 0.66).toDouble())
        .toColor();
  }

  static Color _luz(Color cor) {
    final viva = _avivar(cor);
    final quaseBranca = HSLColor.fromColor(viva).lightness > 0.85;
    return Color.lerp(
      viva,
      quaseBranca ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      quaseBranca ? 0.58 : 0.72,
    )!;
  }

  static Color _acento(Color cor) {
    final hsl = HSLColor.fromColor(cor);
    // Sem matiz (branco de festa), o detalhe é dourado quente.
    if (hsl.saturation < 0.12) return const Color(0xFFFF8A3D);
    return hsl
        .withHue((hsl.hue - 35) % 360)
        .withSaturation(hsl.saturation.clamp(0.78, 1.0).toDouble())
        .withLightness(0.58)
        .toColor();
  }

  Paint _traco(Color cor, double largura) => Paint()
    ..color = cor
    ..style = PaintingStyle.stroke
    ..strokeWidth = largura
    ..strokeCap = StrokeCap.square
    ..strokeJoin = StrokeJoin.miter;

  Paint _cheio(Color cor) => Paint()..color = cor;

  void linha(double x1, double y1, double x2, double y2, Color cor, double w) {
    canvas.drawLine(Offset(x1, y1), Offset(x2, y2), _traco(cor, w));
  }

  void polilinha(List<Offset> pontos, Color cor, double w) {
    final caminho = Path()..moveTo(pontos.first.dx, pontos.first.dy);
    for (final ponto in pontos.skip(1)) {
      caminho.lineTo(ponto.dx, ponto.dy);
    }
    canvas.drawPath(caminho, _traco(cor, w));
  }

  void forma(Path caminho, {Color? enche, Color? contorno, double w = 5}) {
    if (enche != null) canvas.drawPath(caminho, _cheio(enche));
    if (contorno != null) canvas.drawPath(caminho, _traco(contorno, w));
  }

  void ret(
    double x,
    double y,
    double largura,
    double altura, {
    Color? enche,
    Color? contorno,
    double w = 5,
    double raio = 0,
  }) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, largura, altura),
      Radius.circular(raio),
    );
    if (enche != null) canvas.drawRRect(rect, _cheio(enche));
    if (contorno != null) canvas.drawRRect(rect, _traco(contorno, w));
  }

  void circulo(
    double x,
    double y,
    double r, {
    Color? enche,
    Color? contorno,
    double w = 4,
  }) {
    if (enche != null) canvas.drawCircle(Offset(x, y), r, _cheio(enche));
    if (contorno != null) {
      canvas.drawCircle(Offset(x, y), r, _traco(contorno, w));
    }
  }

  void oval(
    double cx,
    double cy,
    double rx,
    double ry, {
    Color? enche,
    Color? contorno,
    double w = 4,
  }) {
    final rect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: rx * 2,
      height: ry * 2,
    );
    if (enche != null) canvas.drawOval(rect, _cheio(enche));
    if (contorno != null) canvas.drawOval(rect, _traco(contorno, w));
  }
}

/// Liturgia: vela acesa dentro do arco da página do dia, com as
/// argolas do calendário no topo do arco.
void _liturgia(_Pincel p) {
  final arco = Path()
    ..moveTo(22, 88)
    ..lineTo(22, 44)
    ..quadraticBezierTo(22, 16, 50, 13)
    ..quadraticBezierTo(78, 16, 78, 44)
    ..lineTo(78, 88)
    ..close();
  p.forma(arco, enche: p.veu, contorno: p.viva, w: 5);
  // Filete interno do arco, como a margem gravada da página.
  final filete = Path()
    ..moveTo(29, 88)
    ..lineTo(29, 45)
    ..quadraticBezierTo(29, 23, 50, 20)
    ..quadraticBezierTo(71, 23, 71, 45)
    ..lineTo(71, 88);
  p.forma(filete, contorno: p.viva.withValues(alpha: 0.6), w: 2.4);
  // Argolas do calendário atravessando o topo do arco.
  p.linha(37, 8, 37, 19, p.viva, 4.5);
  p.linha(63, 8, 63, 19, p.viva, 4.5);
  // Raios curtos da chama.
  p.linha(33, 31, 38, 36, p.acento, 3.4);
  p.linha(67, 31, 62, 36, p.acento, 3.4);
  p.linha(30, 46, 36, 46, p.acento, 3.4);
  p.linha(70, 46, 64, 46, p.acento, 3.4);
  // Chama em gota, com miolo claro.
  final chama = Path()
    ..moveTo(50, 25)
    ..cubicTo(57, 33, 58, 39, 50, 46)
    ..cubicTo(42, 39, 43, 33, 50, 25)
    ..close();
  p.forma(chama, enche: p.acento, contorno: p.escura, w: 2.2);
  final miolo = Path()
    ..moveTo(50, 33)
    ..cubicTo(53.5, 37, 53.5, 40.5, 50, 43.5)
    ..cubicTo(46.5, 40.5, 46.5, 37, 50, 33)
    ..close();
  p.forma(miolo, enche: p.clara);
  p.linha(50, 46, 50, 51, p.escura, 3);
  // Corpo da vela, claro, com escorrido de cera e hachura vertical.
  p.ret(42, 51, 16, 31, enche: p.clara, contorno: p.viva, w: 4.5);
  p.polilinha(
    const [
      Offset(42, 56),
      Offset(47, 53),
      Offset(51, 57),
      Offset(55, 53),
      Offset(58, 56),
    ],
    p.escura.withValues(alpha: 0.55),
    2.2,
  );
  p.linha(47, 62, 47, 78, p.escura.withValues(alpha: 0.45), 2.2);
  p.linha(53, 62, 53, 78, p.escura.withValues(alpha: 0.45), 2.2);
  // Castiçal: haste e prato sobre a base da página.
  p.linha(50, 82, 50, 86, p.viva, 4.5);
  p.linha(35, 86, 65, 86, p.viva, 4.5);
}

/// Mural: duas fotos pregadas na parede, uma sobre a outra, cada uma
/// com a sua paisagem gravada e o alfinete no topo.
void _mural(_Pincel p) {
  // Foto de trás, mais alta à esquerda.
  p.ret(13, 20, 46, 38, enche: p.clara, contorno: p.viva, w: 4.5);
  p.ret(19, 26, 34, 26, enche: p.veu);
  p.circulo(45, 33, 4.5, enche: p.acento);
  p.polilinha(
    const [
      Offset(19, 52),
      Offset(30, 39),
      Offset(38, 47),
      Offset(45, 41),
      Offset(53, 52),
    ],
    p.escura,
    3.4,
  );
  // Foto da frente, mais baixa à direita, cobrindo a primeira.
  p.ret(41, 43, 46, 39, enche: p.viva, contorno: p.escura, w: 2.6);
  p.ret(47, 49, 34, 27, enche: p.clara);
  p.circulo(73, 56, 4.5, enche: p.acento);
  p.polilinha(
    const [
      Offset(47, 76),
      Offset(58, 62),
      Offset(66, 70),
      Offset(73, 64),
      Offset(81, 76),
    ],
    p.escura,
    3.4,
  );
  // Hachura da moldura da frente.
  p.linha(47, 79.5, 81, 79.5, p.clara.withValues(alpha: 0.7), 2.2);
  // Alfinetes.
  p.circulo(36, 20, 4.2, enche: p.acento, contorno: p.escura, w: 2.2);
  p.circulo(64, 43, 4.2, enche: p.acento, contorno: p.escura, w: 2.2);
}

/// Preparação: a ficha da celebração — folha com canto dobrado, cruz
/// no cabeçalho e a lista de funções sendo conferida.
void _preparacao(_Pincel p) {
  final folha = Path()
    ..moveTo(28, 11)
    ..lineTo(60, 11)
    ..lineTo(73, 24)
    ..lineTo(73, 89)
    ..lineTo(28, 89)
    ..close();
  p.forma(folha, enche: p.clara, contorno: p.viva, w: 5);
  // Canto dobrado.
  final dobra = Path()
    ..moveTo(60, 11)
    ..lineTo(73, 24)
    ..lineTo(60, 24)
    ..close();
  p.forma(dobra, enche: p.viva, contorno: p.escura, w: 2.2);
  // Cruz do cabeçalho.
  p.ret(37.5, 18, 5.5, 19, enche: p.acento);
  p.ret(33, 24, 14.5, 5.5, enche: p.acento);
  // Linhas do título ao lado da cruz.
  p.linha(52, 23, 63, 23, p.escura, 3.6);
  p.linha(52, 31, 59, 31, p.escura.withValues(alpha: 0.65), 3.6);
  // Lista de funções: duas conferidas, uma por conferir.
  for (final (indice, y) in const [(0, 49.0), (1, 64.0), (2, 79.0)]) {
    p.ret(34, y - 5.5, 11, 11, contorno: p.viva, w: 3.6);
    if (indice < 2) {
      p.polilinha(
        [Offset(36, y), Offset(38.8, y + 3), Offset(43.5, y - 3.6)],
        p.acento,
        3.8,
      );
    }
    p.linha(
      51,
      y,
      indice == 1 ? 60 : 66,
      y,
      p.escura.withValues(alpha: indice == 2 ? 0.45 : 0.8),
      3.6,
    );
  }
}

/// Cantos: duas notas ligadas por barra sobre a pauta, cabeças
/// chapadas com corte de luz.
void _cantos(_Pincel p) {
  // Pauta de quatro linhas.
  for (final y in const [30.0, 42.0, 54.0, 66.0]) {
    p.linha(13, y, 87, y, p.viva.withValues(alpha: 0.65), 2.6);
  }
  // Hastes.
  p.linha(46, 71, 46, 29, p.viva, 5);
  p.linha(78, 59, 78, 17, p.viva, 5);
  // Barra ligando as hastes, inclinada como na ficha do canto.
  final barra = Path()
    ..moveTo(43.5, 29)
    ..lineTo(80.5, 17)
    ..lineTo(80.5, 27)
    ..lineTo(43.5, 39)
    ..close();
  p.forma(barra, enche: p.acento, contorno: p.escura, w: 2.2);
  // Cabeças das notas.
  p.oval(35, 73, 11.5, 8.5, enche: p.viva, contorno: p.escura, w: 2.4);
  p.oval(67, 61, 11.5, 8.5, enche: p.viva, contorno: p.escura, w: 2.4);
  // Corte de luz em cada cabeça.
  p.linha(29, 70, 38, 66.5, p.luz, 3);
  p.linha(61, 58, 70, 54.5, p.luz, 3);
  // Hachura curta sob a pauta.
  p.linha(20, 86, 27, 80, p.viva.withValues(alpha: 0.6), 2.6);
  p.linha(32, 86, 39, 80, p.viva.withValues(alpha: 0.6), 2.6);
}

/// Festival: coroa de três pontas com pedras, sobre dois ramos de
/// louro amarrados embaixo.
void _festival(_Pincel p) {
  // Ramos de louro: arco de cada lado, do nó inferior às laterais.
  final ramoEsquerdo = Path()
    ..moveTo(50, 90)
    ..quadraticBezierTo(23, 87, 17, 56);
  final ramoDireito = Path()
    ..moveTo(50, 90)
    ..quadraticBezierTo(77, 87, 83, 56);
  p.forma(ramoEsquerdo, contorno: p.viva, w: 4);
  p.forma(ramoDireito, contorno: p.viva, w: 4);
  // Folhas pontudas apontando para fora e para cima.
  void folha(double x, double y, double dir, Color cor) {
    final caminho = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + dir * 11, y - 1, x + dir * 13, y - 12)
      ..quadraticBezierTo(x + dir * 3, y - 10, x, y)
      ..close();
    p.forma(caminho, enche: cor, contorno: p.escura, w: 2);
  }

  folha(24, 80, -1, p.viva);
  folha(19, 68, -1, p.clara);
  folha(18, 56, -1, p.viva);
  folha(76, 80, 1, p.viva);
  folha(81, 68, 1, p.clara);
  folha(82, 56, 1, p.viva);
  // Nó que amarra os ramos, com pontas de fita.
  p.linha(46, 91, 41, 97, p.acento, 4);
  p.linha(54, 91, 59, 97, p.acento, 4);
  p.circulo(50, 89, 4.6, enche: p.acento, contorno: p.escura, w: 2.2);
  // Coroa.
  final coroa = Path()
    ..moveTo(28, 59)
    ..lineTo(24, 31)
    ..lineTo(40, 45)
    ..lineTo(50, 25)
    ..lineTo(60, 45)
    ..lineTo(76, 31)
    ..lineTo(72, 59)
    ..close();
  p.forma(coroa, enche: p.viva, contorno: p.escura, w: 2.6);
  // Hachura vertical dentro da coroa.
  p.linha(38, 50, 38, 57, p.escura.withValues(alpha: 0.5), 2.4);
  p.linha(50, 40, 50, 57, p.escura.withValues(alpha: 0.5), 2.4);
  p.linha(62, 50, 62, 57, p.escura.withValues(alpha: 0.5), 2.4);
  // Faixa da base com pedras.
  p.ret(28, 59, 44, 10, enche: p.acento, contorno: p.escura, w: 2.4);
  p.circulo(38, 64, 3, enche: p.clara);
  p.circulo(50, 64, 3.4, enche: p.clara);
  p.circulo(62, 64, 3, enche: p.clara);
  // Pedras nas pontas.
  p.circulo(24, 26, 4.6, enche: p.acento, contorno: p.escura, w: 2.2);
  p.circulo(50, 19, 5, enche: p.acento, contorno: p.escura, w: 2.2);
  p.circulo(76, 26, 4.6, enche: p.acento, contorno: p.escura, w: 2.2);
}

/// Desafio: câmera de frente cuja lente é um olho — íris colorida e
/// pupila —, o olhar que procura a foto.
void _desafio(_Pincel p) {
  // Saliência superior e botão.
  p.ret(38, 23, 24, 12, enche: p.viva, contorno: p.escura, w: 2.4);
  p.linha(70, 27, 79, 27, p.acento, 5);
  // Corpo quase reto, sem pílula.
  p.ret(13, 34, 74, 47, enche: p.viva, contorno: p.escura, w: 2.8, raio: 3);
  // Hachura da empunhadura à esquerda.
  p.linha(20, 44, 20, 72, p.escura.withValues(alpha: 0.45), 2.6);
  p.linha(25, 44, 25, 72, p.escura.withValues(alpha: 0.45), 2.6);
  // Visor e flash.
  p.ret(70, 42, 11, 8, enche: p.escura);
  p.circulo(75.5, 62, 4, enche: p.clara, contorno: p.escura, w: 2);
  // Lente-olho: anel escuro, filete claro, íris, pupila e brilho.
  p.circulo(50, 58, 17.5, enche: p.escura, contorno: p.clara, w: 3);
  p.circulo(50, 58, 12.5, contorno: p.clara.withValues(alpha: 0.75), w: 2.4);
  p.circulo(50, 58, 8.5, enche: p.acento);
  p.circulo(50, 58, 3.8, enche: p.escura);
  p.circulo(54.5, 53.5, 2.2, enche: p.clara);
  // Linha da base do corpo.
  p.linha(13, 74, 87, 74, p.escura.withValues(alpha: 0.5), 2.6);
}

/// Álbum: livro de memórias fechado, lombada à esquerda, foto na
/// capa, páginas aparecendo na lateral e fita marcadora embaixo.
void _album(_Pincel p) {
  // Bloco de páginas aparecendo à direita e embaixo da capa.
  p.ret(30, 17, 51, 71, enche: p.clara, contorno: p.escura, w: 2.4);
  p.linha(76, 24, 76, 82, p.escura.withValues(alpha: 0.4), 2.2);
  p.linha(35, 83.5, 76, 83.5, p.escura.withValues(alpha: 0.4), 2.2);
  // Capa.
  p.ret(23, 11, 52, 73, enche: p.viva, contorno: p.escura, w: 2.8);
  // Lombada: sulco escuro, filete claro e costuras curtas.
  p.linha(34, 11, 34, 84, p.escura.withValues(alpha: 0.65), 4);
  p.linha(38.5, 14, 38.5, 81, p.luz.withValues(alpha: 0.65), 2.2);
  for (final y in const [24.0, 47.5, 71.0]) {
    p.linha(25.5, y, 31.5, y, p.luz.withValues(alpha: 0.8), 2.6);
  }
  // Foto colada na capa.
  p.ret(45, 24, 23, 25, enche: p.clara, contorno: p.escura, w: 2.4);
  p.circulo(62, 31, 3.6, enche: p.acento);
  p.polilinha(
    const [
      Offset(45, 49),
      Offset(53, 37),
      Offset(59, 44),
      Offset(63, 40),
      Offset(68, 49),
    ],
    p.escura,
    3,
  );
  // Linhas do título sob a foto.
  p.linha(46, 60, 67, 60, p.luz, 3.6);
  p.linha(50, 68, 63, 68, p.luz.withValues(alpha: 0.7), 3.6);
  // Fita marcadora saindo por baixo da capa.
  final fita = Path()
    ..moveTo(57, 84)
    ..lineTo(57, 96)
    ..lineTo(62.5, 90.5)
    ..lineTo(68, 96)
    ..lineTo(68, 84)
    ..close();
  p.forma(fita, enche: p.acento, contorno: p.escura, w: 2.2);
}
