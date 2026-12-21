/// Ícones próprios dos versículos na leitura da Bíblia, desenhados em
/// código no estilo do app: comentário é a chama sobre o livro aberto
/// (a mesma linguagem da marca Dabar), canto é a nota musical.
/// Dourado para comentário, azul-céu para canto — distintos de relance
/// enquanto se lê.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Versículo com comentário: chama acesa sobre o livro aberto.
class IconeComentarioVersiculo extends StatelessWidget {
  const IconeComentarioVersiculo({
    super.key,
    this.tamanho = 21,
    this.cor = ShemaColors.douradoClaro,
  });

  final double tamanho;
  final Color cor;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Comentário deste versículo',
    child: CustomPaint(
      size: Size(tamanho, tamanho),
      painter: _PintorComentario(cor),
    ),
  );
}

class _PintorComentario extends CustomPainter {
  const _PintorComentario(this.cor);

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final tinta = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Livro aberto: duas páginas curvas a partir da lombada central.
    final paginaEsquerda = Path()
      ..moveTo(w * 0.50, h * 0.62)
      ..cubicTo(w * 0.36, h * 0.52, w * 0.20, h * 0.52, w * 0.08, h * 0.58)
      ..lineTo(w * 0.08, h * 0.88)
      ..cubicTo(w * 0.20, h * 0.82, w * 0.36, h * 0.82, w * 0.50, h * 0.92);
    final paginaDireita = Path()
      ..moveTo(w * 0.50, h * 0.62)
      ..cubicTo(w * 0.64, h * 0.52, w * 0.80, h * 0.52, w * 0.92, h * 0.58)
      ..lineTo(w * 0.92, h * 0.88)
      ..cubicTo(w * 0.80, h * 0.82, w * 0.64, h * 0.82, w * 0.50, h * 0.92);
    canvas.drawPath(paginaEsquerda, tinta);
    canvas.drawPath(paginaDireita, tinta);
    canvas.drawLine(
      Offset(w * 0.50, h * 0.62),
      Offset(w * 0.50, h * 0.92),
      tinta,
    );

    // Chama sobre a lombada: gota inclinada, cheia, com miolo claro.
    final chama = Path()
      ..moveTo(w * 0.50, h * 0.06)
      ..cubicTo(w * 0.60, h * 0.20, w * 0.66, h * 0.28, w * 0.66, h * 0.38)
      ..cubicTo(w * 0.66, h * 0.48, w * 0.59, h * 0.54, w * 0.50, h * 0.54)
      ..cubicTo(w * 0.41, h * 0.54, w * 0.34, h * 0.48, w * 0.34, h * 0.38)
      ..cubicTo(w * 0.34, h * 0.30, w * 0.40, h * 0.22, w * 0.50, h * 0.06)
      ..close();
    canvas.drawPath(chama, Paint()..color = cor);
    final miolo = Path()
      ..moveTo(w * 0.50, h * 0.30)
      ..cubicTo(w * 0.55, h * 0.37, w * 0.57, h * 0.41, w * 0.57, h * 0.45)
      ..cubicTo(w * 0.57, h * 0.50, w * 0.54, h * 0.52, w * 0.50, h * 0.52)
      ..cubicTo(w * 0.46, h * 0.52, w * 0.43, h * 0.50, w * 0.43, h * 0.45)
      ..cubicTo(w * 0.43, h * 0.41, w * 0.45, h * 0.37, w * 0.50, h * 0.30)
      ..close();
    canvas.drawPath(miolo, Paint()..color = ShemaColors.noite);
  }

  @override
  bool shouldRepaint(_PintorComentario oldDelegate) => oldDelegate.cor != cor;
}

/// Versículo com canto: nota musical cheia, haste e bandeira.
class IconeCantoVersiculo extends StatelessWidget {
  const IconeCantoVersiculo({
    super.key,
    this.tamanho = 21,
    this.cor = ShemaColors.ceu,
  });

  final double tamanho;
  final Color cor;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Canto desta passagem',
    child: CustomPaint(
      size: Size(tamanho, tamanho),
      painter: _PintorCanto(cor),
    ),
  );
}

class _PintorCanto extends CustomPainter {
  const _PintorCanto(this.cor);

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final tinta = Paint()..color = cor;

    // Cabeça da nota: elipse inclinada embaixo, à esquerda.
    canvas.save();
    canvas.translate(w * 0.36, h * 0.80);
    canvas.rotate(-0.32);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.44, height: h * 0.32),
      tinta,
    );
    canvas.restore();

    // Haste subindo da direita da cabeça.
    final haste = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.53, h * 0.10, w * 0.62, h * 0.80),
      Radius.circular(w * 0.045),
    );
    canvas.drawRRect(haste, tinta);

    // Bandeira: curva cheia saindo do topo da haste.
    final bandeira = Path()
      ..moveTo(w * 0.62, h * 0.10)
      ..cubicTo(w * 0.80, h * 0.16, w * 0.90, h * 0.28, w * 0.88, h * 0.46)
      ..cubicTo(w * 0.80, h * 0.34, w * 0.72, h * 0.30, w * 0.62, h * 0.30)
      ..close();
    canvas.drawPath(bandeira, tinta);

    // Faísca de canto: pontinho alto à esquerda, como eco da nota.
    canvas.drawCircle(
      Offset(w * 0.18, h * 0.34),
      math.max(1.2, w * 0.055),
      tinta,
    );
  }

  @override
  bool shouldRepaint(_PintorCanto oldDelegate) => oldDelegate.cor != cor;
}
