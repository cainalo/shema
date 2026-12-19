/// Identidade visual do Shema: manhã de Páscoa, cards coloridos com borda
/// grossa de tinta e sombra dura, no espírito da Turmora. Símbolo e ícones
/// são vetor original, inspirados só na linguagem (traço firme, cor chapada,
/// dourado) associada às obras do Kiko — nenhuma obra é copiada.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class ShemaColors {
  static const dourado = Color(0xFFD9A441);
  static const tijolo = Color(0xFFB3402A);
  static const azul = Color(0xFF1F4E79);
  static const oliva = Color(0xFF6B8E4E);
  static const marfim = Color(0xFFFFF7E8);
  static const tinta = Color(0xFF2B2118);
  static const vinho = Color(0xFF7A2E3F);
  static const terracota = Color(0xFFC96F3B);
  static const ceu = Color(0xFF4E7FA6);
  static const areia = Color(0xFFF2DFA7);

  static const pastelDourado = Color(0xFFF7E3B0);
  static const pastelTijolo = Color(0xFFF3C4B4);
  static const pastelAzul = Color(0xFFBFD6E8);
  static const pastelOliva = Color(0xFFD3E2BC);
  static const pastelVinho = Color(0xFFEBC3CC);
  static const pastelTerracota = Color(0xFFF5D3B8);
}

ThemeData shemaTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: ShemaColors.marfim,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ShemaColors.dourado,
      surface: ShemaColors.marfim,
    ),
    fontFamily: 'Roboto',
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: ShemaColors.tinta,
      displayColor: ShemaColors.tinta,
    ),
  );
}

TextStyle estiloTitulo(double tamanho, {Color cor = ShemaColors.tinta}) =>
    TextStyle(
      fontSize: tamanho,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.5,
      color: cor,
      height: 1.05,
    );

/// Card colorido com borda grossa e sombra dura — a assinatura da casa.
class ShemaCard extends StatelessWidget {
  const ShemaCard({
    super.key,
    required this.child,
    this.cor = Colors.white,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.rotacao = 0,
  });

  final Widget child;
  final Color cor;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double rotacao;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ShemaColors.tinta, width: 3),
        boxShadow: const [
          BoxShadow(
            color: ShemaColors.tinta,
            offset: Offset(5, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
    final girado = rotacao == 0
        ? card
        : Transform.rotate(angle: rotacao, child: card);
    if (onTap == null) return girado;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: girado,
      ),
    );
  }
}

/// Botão principal grande, sempre embaixo, sempre no mesmo lugar.
class BotaoPrincipal extends StatelessWidget {
  const BotaoPrincipal({
    super.key,
    required this.texto,
    required this.onPressed,
    this.cor = ShemaColors.tijolo,
    this.icone,
  });

  final String texto;
  final VoidCallback? onPressed;
  final Color cor;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final ativo = onPressed != null;
    return SizedBox(
      width: double.infinity,
      height: 62,
      child: Material(
        color: ativo ? cor : cor.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              color: ativo ? cor : cor.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ShemaColors.tinta, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: ShemaColors.tinta,
                  offset: Offset(4, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icone != null) ...[
                  Icon(icone, color: Colors.white, size: 26),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    texto,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Símbolo do Shema: sol nascente dourado com cruz vazada sobre o horizonte.
/// Vetor original desenhado em código.
class SimboloShema extends StatelessWidget {
  const SimboloShema({super.key, this.tamanho = 120, this.corSol});

  final double tamanho;
  final Color? corSol;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho * 0.78,
      child: CustomPaint(
        painter: _SimboloPainter(corSol ?? ShemaColors.dourado),
      ),
    );
  }
}

class _SimboloPainter extends CustomPainter {
  _SimboloPainter(this.corSol);
  final Color corSol;

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()..color = ShemaColors.tinta;
    final sol = Paint()..color = corSol;
    final centro = Offset(size.width / 2, size.height * 0.72);
    final raio = size.width * 0.30;

    // Raios curtos e grossos.
    final raioPaint = Paint()
      ..color = corSol
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round;
    final raioTinta = Paint()
      ..color = ShemaColors.tinta
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i <= 6; i++) {
      final ang = math.pi + (math.pi * i / 6);
      final p1 = centro + Offset(math.cos(ang), math.sin(ang)) * (raio * 1.18);
      final p2 = centro + Offset(math.cos(ang), math.sin(ang)) * (raio * 1.52);
      canvas.drawLine(p1, p2, raioTinta);
      canvas.drawLine(p1, p2, raioPaint);
    }

    // Disco do sol com borda de tinta.
    canvas.drawCircle(centro, raio + size.width * 0.018, tinta);
    canvas.drawCircle(centro, raio, sol);

    // Cruz vazada (negativo marfim com contorno).
    final cruz = Path();
    final cw = raio * 0.20; // meia largura do braço vertical
    final topo = centro.dy - raio * 0.78;
    final base = centro.dy + raio * 0.55;
    final bracoY = centro.dy - raio * 0.28;
    final bracoH = raio * 0.20;
    final bracoW = raio * 0.62;
    cruz
      ..moveTo(centro.dx - cw, topo)
      ..lineTo(centro.dx + cw, topo)
      ..lineTo(centro.dx + cw, bracoY - bracoH / 2)
      ..lineTo(centro.dx + bracoW, bracoY - bracoH / 2)
      ..lineTo(centro.dx + bracoW, bracoY + bracoH / 2)
      ..lineTo(centro.dx + cw, bracoY + bracoH / 2)
      ..lineTo(centro.dx + cw, base)
      ..lineTo(centro.dx - cw, base)
      ..lineTo(centro.dx - cw, bracoY + bracoH / 2)
      ..lineTo(centro.dx - bracoW, bracoY + bracoH / 2)
      ..lineTo(centro.dx - bracoW, bracoY - bracoH / 2)
      ..lineTo(centro.dx - cw, bracoY - bracoH / 2)
      ..close();
    canvas.drawPath(cruz, Paint()..color = ShemaColors.marfim);
    canvas.drawPath(
      cruz,
      Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.016
        ..strokeJoin = StrokeJoin.round,
    );

    // Horizonte / mesa.
    final horizonte = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.04,
        centro.dy + raio * 0.62,
        size.width * 0.92,
        size.height * 0.075,
      ),
      Radius.circular(size.height * 0.04),
    );
    canvas.drawRRect(horizonte, tinta);
  }

  @override
  bool shouldRepaint(_SimboloPainter old) => old.corSol != corSol;
}

/// Fundo de página: marfim com sol nascendo atrás, raios e colinas em vetor.
class FundoShema extends StatelessWidget {
  const FundoShema({super.key, required this.child, this.corCeu});

  final Widget child;
  final Color? corCeu;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _FundoPainter(corCeu ?? ShemaColors.pastelDourado),
        ),
        SafeArea(child: child),
      ],
    );
  }
}

class _FundoPainter extends CustomPainter {
  _FundoPainter(this.corCeu);
  final Color corCeu;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ShemaColors.marfim);
    // Céu em faixa superior com borda ondulada.
    final ceu = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.20)
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.27,
        size.width * 0.5,
        size.height * 0.21,
      )
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.15,
        0,
        size.height * 0.23,
      )
      ..close();
    canvas.drawPath(ceu, Paint()..color = corCeu);
    // Colinas embaixo.
    final colina = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.93)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.87,
        size.width * 0.55,
        size.height * 0.94,
      )
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 1.0,
        size.width,
        size.height * 0.92,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      colina,
      Paint()..color = ShemaColors.pastelOliva.withValues(alpha: 0.65),
    );
    // Pontinhos de luz (estrelas da manhã).
    final ponto = Paint()..color = ShemaColors.dourado.withValues(alpha: 0.8);
    final rnd = math.Random(7);
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(
          rnd.nextDouble() * size.width,
          rnd.nextDouble() * size.height * 0.2,
        ),
        2.2,
        ponto,
      );
    }
  }

  @override
  bool shouldRepaint(_FundoPainter old) => old.corCeu != corCeu;
}

/// Cabeçalho simples de página interna: voltar, título e ação opcional.
class Cabecalho extends StatelessWidget {
  const Cabecalho({super.key, required this.titulo, this.acao});

  final String titulo;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 30),
            color: ShemaColors.tinta,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Text(
              titulo,
              style: estiloTitulo(26),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ?acao,
        ],
      ),
    );
  }
}

/// Selo pequeno (moedas, raridade, BOT...).
class Selo extends StatelessWidget {
  const Selo({
    super.key,
    required this.texto,
    this.cor = ShemaColors.dourado,
    this.icone,
  });

  final String texto;
  final Color cor;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ShemaColors.tinta, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 15, color: ShemaColors.tinta),
            const SizedBox(width: 4),
          ],
          Text(
            texto,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              color: ShemaColors.tinta,
            ),
          ),
        ],
      ),
    );
  }
}
