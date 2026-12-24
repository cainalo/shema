/// Ícones exclusivos das páginas principais do Dabar, desenhados em
/// vetor no código: traço grosso arredondado, um acento cheio por
/// ícone, mesma família visual da marca (chama, ficha, pauta, livro).
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum IconePrincipal { liturgia, preparacao, cantos, oracoes, biblia, studio }

class IconePrincipalDesenho extends StatelessWidget {
  const IconePrincipalDesenho({
    super.key,
    required this.icone,
    required this.cor,
    this.tamanho = 26,
  });

  final IconePrincipal icone;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: CustomPaint(painter: _IconePrincipalPainter(icone, cor)),
    );
  }
}

class _IconePrincipalPainter extends CustomPainter {
  _IconePrincipalPainter(this.icone, this.cor);

  final IconePrincipal icone;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final traco = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cheio = Paint()..color = cor;

    switch (icone) {
      case IconePrincipal.liturgia:
        // Lecionário aberto com a chama sobre a dobra central.
        final livro = Path()
          ..moveTo(s * 0.50, s * 0.42)
          ..cubicTo(s * 0.38, s * 0.34, s * 0.24, s * 0.32, s * 0.13, s * 0.36)
          ..lineTo(s * 0.13, s * 0.82)
          ..cubicTo(s * 0.24, s * 0.78, s * 0.38, s * 0.80, s * 0.50, s * 0.88)
          ..cubicTo(s * 0.62, s * 0.80, s * 0.76, s * 0.78, s * 0.87, s * 0.82)
          ..lineTo(s * 0.87, s * 0.36)
          ..cubicTo(s * 0.76, s * 0.32, s * 0.62, s * 0.34, s * 0.50, s * 0.42);
        canvas.drawPath(livro, traco);
        canvas.drawLine(
          Offset(s * 0.50, s * 0.42),
          Offset(s * 0.50, s * 0.88),
          traco,
        );
        // Chama.
        final chama = Path()
          ..moveTo(s * 0.50, s * 0.06)
          ..cubicTo(s * 0.60, s * 0.16, s * 0.62, s * 0.24, s * 0.56, s * 0.30)
          ..cubicTo(s * 0.52, s * 0.34, s * 0.48, s * 0.34, s * 0.44, s * 0.30)
          ..cubicTo(s * 0.38, s * 0.24, s * 0.42, s * 0.14, s * 0.50, s * 0.06)
          ..close();
        canvas.drawPath(chama, cheio);

      case IconePrincipal.preparacao:
        // Ficha da celebração: prancheta com as partes marcadas.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.20, s * 0.14, s * 0.60, s * 0.74),
            Radius.circular(s * 0.10),
          ),
          traco,
        );
        // Presilha.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.38, s * 0.06, s * 0.24, s * 0.16),
            Radius.circular(s * 0.06),
          ),
          cheio,
        );
        // Três partes: ponto cheio + linha, a primeira com visto.
        for (var i = 0; i < 3; i++) {
          final y = s * (0.42 + i * 0.18);
          canvas.drawCircle(Offset(s * 0.34, y), s * 0.045, cheio);
          canvas.drawLine(Offset(s * 0.46, y), Offset(s * 0.68, y), traco);
        }

      case IconePrincipal.cantos:
        // Pauta com duas notas ligadas pela haste.
        final pauta = Paint()
          ..color = cor.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.06
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 3; i++) {
          final y = s * (0.32 + i * 0.19);
          canvas.drawLine(Offset(s * 0.08, y), Offset(s * 0.92, y), pauta);
        }
        // Hastes e bandeira.
        canvas.drawLine(
          Offset(s * 0.38, s * 0.78),
          Offset(s * 0.38, s * 0.24),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.74, s * 0.68),
          Offset(s * 0.74, s * 0.14),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.38, s * 0.24),
          Offset(s * 0.74, s * 0.14),
          traco,
        );
        // Cabeças das notas.
        canvas.save();
        canvas.translate(s * 0.30, s * 0.80);
        canvas.rotate(-0.35);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: s * 0.24,
            height: s * 0.17,
          ),
          cheio,
        );
        canvas.restore();
        canvas.save();
        canvas.translate(s * 0.66, s * 0.70);
        canvas.rotate(-0.35);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: s * 0.24,
            height: s * 0.17,
          ),
          cheio,
        );
        canvas.restore();

      case IconePrincipal.oracoes:
        // Contas do terço em arco, com cruz no centro.
        for (var i = 0; i < 12; i++) {
          final ang = -math.pi / 2 + i * math.pi * 2 / 12;
          final pos = Offset(
            s * 0.50 + math.cos(ang) * s * 0.36,
            s * 0.46 + math.sin(ang) * s * 0.36,
          );
          canvas.drawCircle(pos, s * (i % 3 == 0 ? 0.055 : 0.040), cheio);
        }
        canvas.drawLine(
          Offset(s * 0.50, s * 0.30),
          Offset(s * 0.50, s * 0.66),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.38, s * 0.42),
          Offset(s * 0.62, s * 0.42),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.50, s * 0.82),
          Offset(s * 0.50, s * 0.97),
          traco,
        );

      case IconePrincipal.biblia:
        // Bíblia fechada: lombada, cruz e fita marcadora.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.24, s * 0.08, s * 0.56, s * 0.78),
            Radius.circular(s * 0.09),
          ),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.38, s * 0.08),
          Offset(s * 0.38, s * 0.86),
          traco,
        );
        // Cruz na capa.
        canvas.drawLine(
          Offset(s * 0.60, s * 0.30),
          Offset(s * 0.60, s * 0.58),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.50, s * 0.40),
          Offset(s * 0.70, s * 0.40),
          traco,
        );
        // Fita saindo embaixo.
        final fita = Path()
          ..moveTo(s * 0.62, s * 0.86)
          ..lineTo(s * 0.62, s * 0.98)
          ..lineTo(s * 0.69, s * 0.92)
          ..lineTo(s * 0.76, s * 0.98)
          ..lineTo(s * 0.76, s * 0.86);
        canvas.drawPath(fita, cheio);

      case IconePrincipal.studio:
        // Cartão comemorativo com a estrela no meio.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.16, s * 0.10, s * 0.68, s * 0.80),
            Radius.circular(s * 0.10),
          ),
          traco,
        );
        final estrela = Path();
        for (var i = 0; i < 8; i++) {
          final ang = -math.pi / 2 + i * math.pi / 4;
          final r = i.isEven ? s * 0.20 : s * 0.085;
          final ponto = Offset(
            s * 0.50 + math.cos(ang) * r,
            s * 0.44 + math.sin(ang) * r,
          );
          if (i == 0) {
            estrela.moveTo(ponto.dx, ponto.dy);
          } else {
            estrela.lineTo(ponto.dx, ponto.dy);
          }
        }
        estrela.close();
        canvas.drawPath(estrela, cheio);
        canvas.drawLine(
          Offset(s * 0.34, s * 0.76),
          Offset(s * 0.66, s * 0.76),
          traco,
        );
    }
  }

  @override
  bool shouldRepaint(_IconePrincipalPainter old) =>
      old.icone != icone || old.cor != cor;
}
