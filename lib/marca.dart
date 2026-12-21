/// Marca Shemá — identidade vetorial em código, sem imagem de IA.
///
/// Conceito novo (refeito do zero em 2026-12-20, depois de o Cainã
/// rejeitar o sol nascente no arco): **a chama tripla que escuta**.
/// Shemá é "escuta" (Dt 6,4) e começa pela letra hebraica shin (ש),
/// três hastes que sobem de um mesmo pé. O símbolo desenha esse shin
/// como três chamas — a do meio mais alta, na cor do tempo
/// litúrgico, com uma cruz vazada — nascendo de um livro aberto, a
/// Palavra escutada. Wordmark "shemá" em minúsculas serifadas, com o
/// acento do á na cor do tempo: a chama pequena da palavra.
///
/// Variantes: símbolo, wordmark, logo completa, horizontal, ícone do
/// app, selo circular e monocromáticas (marfim e tinta).
library;

import 'package:material_ui/material_ui.dart';

import 'icones_principais.dart';

/// Cores da marca (espelho de ShemaColors, para a marca não depender
/// do tema e poder ser usada em qualquer fundo).
class MarcaCores {
  static const noite = Color(0xFF0D0F16);
  static const dourado = Color(0xFFFFB81F);

  /// Dourado vivo, saturado e luminoso: o traço da Aparecida
  /// no terço, que o Cainã pediu mais vivo que o dourado claro.
  static const douradoVivo = Color(0xFFFFC21F);
  static const douradoClaro = Color(0xFFF6D47C);
  static const marfim = Color(0xFFFFF3DC);
  static const tinta = Color(0xFF17110C);
}

/// Símbolo: shin de três chamas sobre o livro aberto.
class MarcaSimbolo extends StatelessWidget {
  const MarcaSimbolo({
    super.key,
    this.tamanho = 120,
    this.corSol = MarcaCores.dourado,
    this.corArco,
    this.corCruz = MarcaCores.noite,
  });

  final double tamanho;

  /// Cor da chama central; acompanha o tempo litúrgico.
  final Color corSol;

  /// Cor das chamas laterais e do livro (padrão: dourado claro).
  final Color? corArco;
  final Color corCruz;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho * 0.88,
      child: CustomPaint(
        painter: _MarcaPainter(
          corChama: corSol,
          corLateral: corArco ?? MarcaCores.douradoClaro,
          corCruz: corCruz,
        ),
      ),
    );
  }
}

class _MarcaPainter extends CustomPainter {
  _MarcaPainter({
    required this.corChama,
    required this.corLateral,
    required this.corCruz,
  });

  final Color corChama;
  final Color corLateral;
  final Color corCruz;

  /// Chama em gota: ponta inclinada, base larga assentada em [base].
  Path _chama(
    double cx,
    double topo,
    double base,
    double largura,
    double inclinacao,
  ) {
    final meia = largura / 2;
    return Path()
      ..moveTo(cx + inclinacao, topo)
      ..cubicTo(
        cx + meia,
        topo + (base - topo) * 0.38,
        cx + meia,
        base - (base - topo) * 0.22,
        cx + meia * 0.55,
        base,
      )
      ..quadraticBezierTo(cx, base + largura * 0.16, cx - meia * 0.55, base)
      ..cubicTo(
        cx - meia,
        base - (base - topo) * 0.22,
        cx - meia * 0.72,
        topo + (base - topo) * 0.34,
        cx + inclinacao,
        topo,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centro = w / 2;
    final pe = h * 0.74; // onde as chamas assentam

    // Hastes do shin: três curvas que descem das chamas ao pé comum.
    final haste = Paint()
      ..color = corLateral
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    for (final lado in [-1.0, 1.0]) {
      final caminho = Path()
        ..moveTo(centro + lado * w * 0.27, pe - h * 0.04)
        ..cubicTo(
          centro + lado * w * 0.26,
          pe + h * 0.08,
          centro + lado * w * 0.10,
          pe + h * 0.10,
          centro,
          pe + h * 0.11,
        );
      canvas.drawPath(caminho, haste);
    }

    // Chamas laterais, inclinadas para fora.
    canvas.drawPath(
      _chama(centro - w * 0.27, h * 0.30, pe, w * 0.20, -w * 0.035),
      Paint()..color = corLateral,
    );
    canvas.drawPath(
      _chama(centro + w * 0.27, h * 0.30, pe, w * 0.20, w * 0.035),
      Paint()..color = corLateral,
    );

    // Chama central, mais alta, na cor do tempo.
    canvas.drawPath(
      _chama(centro, h * 0.04, pe + h * 0.02, w * 0.26, w * 0.02),
      Paint()..color = corChama,
    );

    // Cruz vazada na chama central.
    final cw = w * 0.026;
    final cruzTopo = h * 0.34;
    final cruzBase = h * 0.66;
    final bracoY = h * 0.46;
    final bracoMeia = w * 0.075;
    final cruz = Path()
      ..moveTo(centro - cw, cruzTopo)
      ..lineTo(centro + cw, cruzTopo)
      ..lineTo(centro + cw, bracoY - cw)
      ..lineTo(centro + bracoMeia, bracoY - cw)
      ..lineTo(centro + bracoMeia, bracoY + cw)
      ..lineTo(centro + cw, bracoY + cw)
      ..lineTo(centro + cw, cruzBase)
      ..lineTo(centro - cw, cruzBase)
      ..lineTo(centro - cw, bracoY + cw)
      ..lineTo(centro - bracoMeia, bracoY + cw)
      ..lineTo(centro - bracoMeia, bracoY - cw)
      ..lineTo(centro - cw, bracoY - cw)
      ..close();
    canvas.drawPath(cruz, Paint()..color = corCruz);

    // Livro aberto: duas páginas sob o pé do shin.
    final livro = Paint()
      ..color = corLateral
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final paginas = Path()
      ..moveTo(centro, h * 0.90)
      ..cubicTo(w * 0.34, h * 0.82, w * 0.18, h * 0.82, w * 0.07, h * 0.86)
      ..moveTo(centro, h * 0.90)
      ..cubicTo(w * 0.66, h * 0.82, w * 0.82, h * 0.82, w * 0.93, h * 0.86);
    canvas.drawPath(paginas, livro);
  }

  @override
  bool shouldRepaint(_MarcaPainter old) =>
      old.corChama != corChama ||
      old.corLateral != corLateral ||
      old.corCruz != corCruz;
}

/// Ícone dourado de Nossa Senhora Aparecida, vetor original em
/// código (pedido do Cainã, 2026-12-21: no topo do terço, só o
/// ícone, sem o título "Terço guiado", dentro da volta e sem
/// card atrás). Redesenhado minimalista a pedido dele: uma só
/// linha fina em dourado vivo sobre a caverna escura — cruz e coroa
/// simples, cabeça no topo, rosto sereno e vazio, véu
/// descendo aos ombros, manto numa silhueta só com a abertura
/// central, mãos postas com o tercinho e uma linha de base.
/// Sem preenchimento pesado, sem boca, sem bordado: o detalhe
/// está na proporção e no respiro. Nenhuma imagem ou obra é
/// copiada; é desenho próprio, simétrico, na linguagem da casa.
class IconeNossaSenhoraAparecida extends StatelessWidget {
  const IconeNossaSenhoraAparecida({super.key, this.altura = 36});

  /// Altura do ícone; a largura acompanha a proporção da imagem.
  final double altura;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Nossa Senhora Aparecida',
      child: SizedBox(
        width: altura * 0.72,
        height: altura,
        child: const CustomPaint(painter: _AparecidaPainter()),
      ),
    );
  }
}

class _AparecidaPainter extends CustomPainter {
  const _AparecidaPainter();

  // Dourado vivo a pedido do Cainã: linha saturada e luminosa
  // sobre a caverna preta, acento um tom mais fundo para a
  // coroa e as cruzes se destacarem sem pesar.
  static const _ouro = Color(0xFFFFAA00);
  static const _linha = MarcaCores.douradoVivo;

  @override
  void paint(Canvas canvas, Size size) {
    // Grade 72x100. Linha única, fina e dourada; cabeça no
    // topo (centro y=27, queixo y=36,5), ombros em y=39 e o
    // manto abrindo em uma curva só até a barra em y=89.
    canvas.scale(size.width / 72, size.height / 100);

    Paint traco(Color cor, double largura) => Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = largura
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final principal = traco(_linha, 2.0);
    final fina = traco(_linha.withValues(alpha: .78), 1.5);
    final acento = traco(_ouro, 2.0);

    // Manto: silhueta única, dos ombros à barra, com um véu
    // de ouro quase invisível dentro para assentar no fundo.
    final manto = Path()
      ..moveTo(36, 42.5)
      ..cubicTo(31, 40.5, 27.5, 39.5, 25.5, 41)
      ..cubicTo(20, 53, 15.8, 70, 12.8, 87)
      ..quadraticBezierTo(36, 91.5, 59.2, 87)
      ..cubicTo(56.2, 70, 52, 53, 46.5, 41)
      ..cubicTo(44.5, 39.5, 41, 40.5, 36, 42.5)
      ..close();
    canvas.drawPath(manto, principal);

    // Abertura do manto: duas curvas finas descendo do peito
    // à barra, marcando a túnica sem preencher nada.
    for (final lado in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(36 + lado * 4.8, 44.2)
          ..cubicTo(
            36 + lado * 8,
            58,
            36 + lado * 9.5,
            73,
            36 + lado * 10.5,
            87.5,
          ),
        fina,
      );
    }

    // Duas estrelinhas do manto, pequenas e baixas.
    void estrela(double cx, double cy) {
      const r = 2.3;
      final p = Path()
        ..moveTo(cx, cy - r)
        ..quadraticBezierTo(cx, cy, cx + r, cy)
        ..quadraticBezierTo(cx, cy, cx, cy + r)
        ..quadraticBezierTo(cx, cy, cx - r, cy)
        ..quadraticBezierTo(cx, cy, cx, cy - r)
        ..close();
      canvas.drawPath(p, Paint()..color = _linha);
    }

    estrela(20.5, 71);
    estrela(51.5, 71);

    // Mãos postas: uma amêndoa fina no peito, com a linha do
    // meio, e o tercinho pendendo dela em três contas e cruz.
    final maos = Path()
      ..moveTo(36, 47.5)
      ..cubicTo(38.6, 51, 38.8, 55.5, 36, 59.5)
      ..cubicTo(33.2, 55.5, 33.4, 51, 36, 47.5)
      ..close();
    canvas.drawPath(maos, traco(_linha, 1.5));
    canvas.drawLine(const Offset(36, 49.8), const Offset(36, 57.2), fina);
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(36, 63.5 + i * 3.4),
        1.15,
        Paint()..color = _linha,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(36, 72.5)
        ..lineTo(36, 77.5)
        ..moveTo(33.8, 74.6)
        ..lineTo(38.2, 74.6),
      acento,
    );

    // Véu: duas curvas suaves dos lados da coroa descendo
    // até os ombros do manto, abertas — sem fechar embaixo,
    // para nenhuma linha atravessar o peito.
    for (final lado in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(36 + lado * 8, 17.5)
          ..cubicTo(
            36 + lado * 10.4,
            25,
            36 + lado * 11,
            33,
            36 + lado * 10.6,
            40.8,
          ),
        fina,
      );
    }

    // Rosto: oval sereno e vazio no topo, sem olhos nem
    // boca — o silêncio do ícone, sem traço de desenho.
    final rosto = Rect.fromCenter(
      center: const Offset(36, 27),
      width: 14.5,
      height: 19,
    );
    canvas.drawOval(rosto, principal);

    // Coroa: um arco fino sobre a cabeça e três contas, a do
    // meio mais alta, com a cruz acima de tudo.
    canvas.drawPath(
      Path()
        ..moveTo(27.5, 17.5)
        ..quadraticBezierTo(36, 21.5, 44.5, 17.5),
      acento,
    );
    for (final (cx, cy, r) in [
      (29.5, 15.2, 1.35),
      (36.0, 13.6, 1.55),
      (42.5, 15.2, 1.35),
    ]) {
      canvas.drawCircle(Offset(cx, cy), r, Paint()..color = _ouro);
    }
    canvas.drawPath(
      Path()
        ..moveTo(36, 1.2)
        ..lineTo(36, 8)
        ..moveTo(33.2, 4)
        ..lineTo(38.8, 4),
      acento,
    );

    // Base: uma linha só, assentando a imagem.
    canvas.drawLine(const Offset(25, 95), const Offset(47, 95), fina);
  }

  @override
  bool shouldRepaint(_AparecidaPainter old) => false;
}

/// Wordmark "shemá": minúsculas serifadas, acento do á na cor do tempo.
class MarcaWordmark extends StatelessWidget {
  const MarcaWordmark({
    super.key,
    this.tamanho = 34,
    this.cor = MarcaCores.marfim,
    this.corAcento = MarcaCores.dourado,
  });

  final double tamanho;
  final Color cor;
  final Color corAcento;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(
      fontFamily: 'ShemaSerif',
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      letterSpacing: tamanho * 0.01,
      height: 1,
      color: cor,
    );
    return RichText(
      text: TextSpan(
        style: estilo,
        children: [
          const TextSpan(text: 'shem'),
          TextSpan(
            text: 'á',
            style: estilo.copyWith(color: corAcento),
          ),
        ],
      ),
    );
  }
}

/// Logo completa: símbolo sobre o wordmark, para abertura e capas.
class MarcaLogo extends StatelessWidget {
  const MarcaLogo({
    super.key,
    this.tamanho = 150,
    this.corSol = MarcaCores.dourado,
    this.corTexto = MarcaCores.marfim,
  });

  final double tamanho;
  final Color corSol;
  final Color corTexto;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MarcaSimbolo(tamanho: tamanho, corSol: corSol),
        SizedBox(height: tamanho * 0.06),
        MarcaWordmark(
          tamanho: tamanho * 0.34,
          cor: corTexto,
          corAcento: corSol,
        ),
      ],
    );
  }
}

/// Logo horizontal: símbolo ao lado do wordmark, para o topo do app.
class MarcaLogoHorizontal extends StatelessWidget {
  const MarcaLogoHorizontal({
    super.key,
    this.altura = 40,
    this.corSol = MarcaCores.dourado,
    this.corTexto = MarcaCores.marfim,
  });

  final double altura;
  final Color corSol;
  final Color corTexto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        MarcaSimbolo(tamanho: altura * 0.95, corSol: corSol),
        SizedBox(width: altura * 0.18),
        MarcaWordmark(tamanho: altura * 0.62, cor: corTexto, corAcento: corSol),
      ],
    );
  }
}

/// Ícone do app: quadrado arredondado da noite com o símbolo.
class MarcaIconeApp extends StatelessWidget {
  const MarcaIconeApp({super.key, this.tamanho = 96, this.corSol});

  final double tamanho;
  final Color? corSol;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: MarcaCores.noite,
        borderRadius: BorderRadius.circular(tamanho * 0.24),
      ),
      child: Center(
        child: MarcaSimbolo(
          tamanho: tamanho * 0.74,
          corSol: corSol ?? MarcaCores.dourado,
        ),
      ),
    );
  }
}

/// Selo circular da marca, para arte, QR e partilha.
class MarcaSelo extends StatelessWidget {
  const MarcaSelo({super.key, this.tamanho = 96, this.corSol});

  final double tamanho;
  final Color? corSol;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: MarcaCores.noite,
        shape: BoxShape.circle,
        border: Border.all(color: MarcaCores.dourado, width: tamanho * 0.028),
      ),
      child: Center(
        child: MarcaSimbolo(
          tamanho: tamanho * 0.68,
          corSol: corSol ?? MarcaCores.dourado,
        ),
      ),
    );
  }
}

/// Folha da marca para aprovação: variantes e ícones principais.
class FolhaDaMarca extends StatelessWidget {
  const FolhaDaMarca({super.key});

  @override
  Widget build(BuildContext context) {
    Widget rotulo(String texto) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(
          color: MarcaCores.douradoClaro,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          fontSize: 13,
        ),
      ),
    );
    return Scaffold(
      backgroundColor: MarcaCores.noite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              rotulo('LOGO COMPLETA'),
              const Center(child: MarcaLogo(tamanho: 138)),
              rotulo('HORIZONTAL · TOPO DO APP'),
              const MarcaLogoHorizontal(altura: 42),
              rotulo('SÍMBOLO · ÍCONE · SELO'),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MarcaSimbolo(tamanho: 88),
                  MarcaIconeApp(tamanho: 88),
                  MarcaSelo(tamanho: 88),
                ],
              ),
              rotulo('ÍCONES DAS PÁGINAS'),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _IconeFolha(IconePrincipal.liturgia, 'Liturgia'),
                  _IconeFolha(IconePrincipal.preparacao, 'Preparação'),
                  _IconeFolha(IconePrincipal.cantos, 'Cantos'),
                  _IconeFolha(IconePrincipal.biblia, 'Bíblia'),
                ],
              ),
              rotulo('MONOCROMÁTICA'),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MarcaSimbolo(
                    tamanho: 78,
                    corSol: MarcaCores.marfim,
                    corArco: MarcaCores.marfim,
                  ),
                  MarcaWordmark(tamanho: 34, corAcento: MarcaCores.marfim),
                ],
              ),
              const Spacer(),
              const Text(
                'A chama tripla que escuta: o shin de Shemá, três chamas '
                'nascendo do livro aberto, a do meio na cor do tempo.',
                style: TextStyle(
                  color: MarcaCores.marfim,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconeFolha extends StatelessWidget {
  const _IconeFolha(this.icone, this.nome);

  final IconePrincipal icone;
  final String nome;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFF171B2A),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: IconePrincipalDesenho(
              icone: icone,
              cor: MarcaCores.dourado,
              tamanho: 36,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          nome,
          style: const TextStyle(
            color: MarcaCores.marfim,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
