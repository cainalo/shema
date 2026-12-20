/// Personagem do jogador: vetor original em código, fundo profundo derivado
/// da cor escolhida para o personagem nunca misturar com o fundo (lição da
/// Turmora). Estilo codificado em String compacta para viajar na sala QR.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class EstiloAvatar {
  const EstiloAvatar({
    this.personagem = 'irmao',
    this.cor = 0,
    this.acessorio = 'nenhum',
    this.expressao = 'feliz',
    this.moldura = 'nenhuma',
    this.pele = 1,
    this.cabelo = 0,
    this.roupa = 0,
  });

  final String personagem;
  final int cor;
  final String acessorio;
  final String expressao;
  final String moldura;
  final int pele;
  final int cabelo;
  final int roupa;

  EstiloAvatar copyWith({
    String? personagem,
    int? cor,
    String? acessorio,
    String? expressao,
    String? moldura,
    int? pele,
    int? cabelo,
    int? roupa,
  }) => EstiloAvatar(
    personagem: personagem ?? this.personagem,
    cor: cor ?? this.cor,
    acessorio: acessorio ?? this.acessorio,
    expressao: expressao ?? this.expressao,
    moldura: moldura ?? this.moldura,
    pele: pele ?? this.pele,
    cabelo: cabelo ?? this.cabelo,
    roupa: roupa ?? this.roupa,
  );

  String codificar() =>
      'v1|p=$personagem|c=$cor|a=$acessorio|e=$expressao|m=$moldura|pe=$pele|ca=$cabelo|ro=$roupa';

  static EstiloAvatar decodificar(String? texto) {
    if (texto == null || texto.isEmpty) return const EstiloAvatar();
    final mapa = <String, String>{};
    for (final parte in texto.split('|')) {
      final i = parte.indexOf('=');
      if (i > 0) mapa[parte.substring(0, i)] = parte.substring(i + 1);
    }
    int inteiro(String chave, int padrao) =>
        int.tryParse(mapa[chave] ?? '') ?? padrao;
    return EstiloAvatar(
      personagem: mapa['p'] ?? 'irmao',
      cor: inteiro('c', 0).clamp(0, coresAvatar.length - 1),
      acessorio: mapa['a'] ?? 'nenhum',
      expressao: mapa['e'] ?? 'feliz',
      moldura: mapa['m'] ?? 'nenhuma',
      pele: inteiro('pe', 1).clamp(0, tonsPele.length - 1),
      cabelo: inteiro('ca', 0).clamp(0, coresCabelo.length - 1),
      roupa: inteiro('ro', 0).clamp(0, coresRoupa.length - 1),
    );
  }
}

const personagensAvatar = <(String, String)>[
  ('irmao', 'Irmão'),
  ('irma', 'Irmã'),
  ('salmista', 'Salmista'),
  ('cordeiro', 'Cordeiro'),
  ('pomba', 'Pomba'),
  ('peixe', 'Peixe'),
  ('sol', 'Sol nascente'),
  ('estrela', 'Estrela'),
  ('oliveira', 'Oliveira'),
  ('anjo', 'Anjo'),
  ('pastor', 'Pastor'),
  ('crianca', 'Criança'),
];

const coresAvatar = <Color>[
  ShemaColors.dourado,
  ShemaColors.tijolo,
  ShemaColors.azul,
  ShemaColors.oliva,
  ShemaColors.vinho,
  ShemaColors.terracota,
  ShemaColors.ceu,
  Color(0xFF8E6FB8),
];

const acessoriosAvatar = <(String, String)>[
  ('nenhum', 'Nenhum'),
  ('coroa', 'Coroa'),
  ('aureola', 'Auréo­la'),
  ('oculos', 'Óculos'),
  ('chapeu', 'Chapéu'),
  ('flor', 'Flor'),
  ('cachecol', 'Cachecol'),
  ('violao', 'Violão'),
];

const expressoesAvatar = <(String, String)>[
  ('feliz', 'Feliz'),
  ('alegre', 'Alegre'),
  ('sereno', 'Sereno'),
  ('cantando', 'Cantando'),
  ('surpreso', 'Surpreso'),
  ('confiante', 'Confiante'),
];

const moldurasAvatar = <(String, String)>[
  ('nenhuma', 'Nenhuma'),
  ('ouro', 'Anel de ouro'),
  ('raios', 'Raios'),
  ('folhas', 'Folhas'),
  ('estrelas', 'Estrelas'),
];

const tonsPele = <Color>[
  Color(0xFFFFDFC4),
  Color(0xFFF1C27D),
  Color(0xFFE0AC69),
  Color(0xFFC68642),
  Color(0xFF8D5524),
  Color(0xFF5C3A21),
];

const coresCabelo = <Color>[
  Color(0xFF2B2118),
  Color(0xFF5A3A22),
  Color(0xFF8A5A2B),
  Color(0xFFD9A441),
  Color(0xFFB3402A),
  Color(0xFF9A9A9A),
  Color(0xFFF2EDE4),
  Color(0xFF1F4E79),
];

const coresRoupa = <Color>[
  ShemaColors.tijolo,
  ShemaColors.azul,
  ShemaColors.oliva,
  ShemaColors.dourado,
  ShemaColors.vinho,
  ShemaColors.terracota,
  Color(0xFFF2EDE4),
  Color(0xFF4E7FA6),
];

class AvatarJogador extends StatelessWidget {
  const AvatarJogador({
    super.key,
    required this.estilo,
    this.tamanho = 64,
    this.animado = false,
  });

  final EstiloAvatar estilo;
  final double tamanho;
  final bool animado;

  @override
  Widget build(BuildContext context) {
    final desenho = SizedBox(
      width: tamanho,
      height: tamanho,
      child: CustomPaint(painter: _AvatarPainter(estilo)),
    );
    if (!animado) return desenho;
    // Camada própria: o balanço contínuo não repinta o vidro nem o
    // fundo ao redor a cada quadro, só move a camada do desenho.
    return RepaintBoundary(child: _AvatarAnimado(child: desenho));
  }
}

class _AvatarAnimado extends StatefulWidget {
  const _AvatarAnimado({required this.child});
  final Widget child;

  @override
  State<_AvatarAnimado> createState() => _AvatarAnimadoState();
}

class _AvatarAnimadoState extends State<_AvatarAnimado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -4 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter(this.e);
  final EstiloAvatar e;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final raio = size.width / 2;
    final cor = coresAvatar[e.cor.clamp(0, coresAvatar.length - 1)];
    // Fundo profundo derivado: separa personagem e acessório do fundo.
    final fundo = Color.lerp(cor, ShemaColors.tinta, 0.55)!;
    canvas.drawCircle(centro, raio, Paint()..color = fundo);
    // Raios suaves atrás.
    final raioPaint = Paint()
      ..color = cor.withValues(alpha: 0.35)
      ..strokeWidth = size.width * 0.05
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final ang = i * math.pi / 4 + 0.4;
      canvas.drawLine(
        centro + Offset(math.cos(ang), math.sin(ang)) * raio * 0.55,
        centro + Offset(math.cos(ang), math.sin(ang)) * raio * 0.92,
        raioPaint,
      );
    }
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: centro, radius: raio)),
    );
    _personagem(canvas, size, centro, raio);
    canvas.restore();
    // Borda e moldura.
    canvas.drawCircle(
      centro,
      raio - size.width * 0.02,
      Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.045,
    );
    _moldura(canvas, size, centro, raio, cor);
  }

  void _moldura(
    Canvas canvas,
    Size size,
    Offset centro,
    double raio,
    Color cor,
  ) {
    switch (e.moldura) {
      case 'ouro':
        canvas.drawCircle(
          centro,
          raio - size.width * 0.055,
          Paint()
            ..color = ShemaColors.dourado
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * 0.05,
        );
      case 'raios':
        final p = Paint()
          ..color = ShemaColors.dourado
          ..strokeWidth = size.width * 0.04
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 12; i++) {
          final ang = i * math.pi / 6;
          canvas.drawLine(
            centro + Offset(math.cos(ang), math.sin(ang)) * raio * 0.88,
            centro + Offset(math.cos(ang), math.sin(ang)) * raio * 1.0,
            p,
          );
        }
      case 'folhas':
        final p = Paint()..color = ShemaColors.oliva;
        for (var i = 0; i < 10; i++) {
          final ang = i * math.pi / 5 + 0.3;
          final pos =
              centro + Offset(math.cos(ang), math.sin(ang)) * raio * 0.93;
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(ang + math.pi / 2);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: size.width * 0.09,
              height: size.width * 0.16,
            ),
            p,
          );
          canvas.restore();
        }
      case 'estrelas':
        final p = Paint()..color = ShemaColors.dourado;
        for (var i = 0; i < 8; i++) {
          final ang = i * math.pi / 4 + 0.2;
          final pos =
              centro + Offset(math.cos(ang), math.sin(ang)) * raio * 0.93;
          _estrela(canvas, pos, size.width * 0.055, p);
        }
    }
  }

  void _estrela(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final ang = -math.pi / 2 + i * math.pi / 5;
      final rr = i.isEven ? r : r * 0.45;
      final ponto = c + Offset(math.cos(ang), math.sin(ang)) * rr;
      if (i == 0) {
        path.moveTo(ponto.dx, ponto.dy);
      } else {
        path.lineTo(ponto.dx, ponto.dy);
      }
    }
    path.close();
    canvas.drawPath(path, p);
  }

  void _personagem(Canvas canvas, Size size, Offset centro, double raio) {
    final pele = tonsPele[e.pele.clamp(0, tonsPele.length - 1)];
    final cabelo = coresCabelo[e.cabelo.clamp(0, coresCabelo.length - 1)];
    final roupa = coresRoupa[e.roupa.clamp(0, coresRoupa.length - 1)];
    final tinta = Paint()..color = ShemaColors.tinta;
    final w = size.width;

    // Sombra de chão.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centro.dx, size.height * 0.94),
        width: w * 0.55,
        height: w * 0.10,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    switch (e.personagem) {
      case 'cordeiro':
        _corpo(canvas, size, centro, const Color(0xFFF6EFE3), roupa);
        // Lã: círculos em volta da cabeça.
        final la = Paint()..color = const Color(0xFFF6EFE3);
        for (var i = 0; i < 9; i++) {
          final ang = math.pi * (0.05 + i * 0.11);
          final pos = Offset(
            centro.dx + math.cos(ang + math.pi) * w * 0.20,
            size.height * 0.34 - math.sin(ang) * w * 0.10,
          );
          canvas.drawCircle(pos, w * 0.085, la);
          canvas.drawCircle(
            pos,
            w * 0.085,
            Paint()
              ..color = ShemaColors.tinta
              ..style = PaintingStyle.stroke
              ..strokeWidth = w * 0.014,
          );
        }
        _rosto(
          canvas,
          size,
          Offset(centro.dx, size.height * 0.42),
          w * 0.17,
          const Color(0xFF8D6E63),
        );
      case 'pomba':
        _corpo(canvas, size, centro, const Color(0xFFF6EFE3), roupa);
        // Asas.
        final asa = Paint()..color = const Color(0xFFE8DFCE);
        for (final lado in [-1.0, 1.0]) {
          final path = Path()
            ..moveTo(centro.dx + lado * w * 0.10, size.height * 0.55)
            ..quadraticBezierTo(
              centro.dx + lado * w * 0.48,
              size.height * 0.30,
              centro.dx + lado * w * 0.42,
              size.height * 0.62,
            )
            ..quadraticBezierTo(
              centro.dx + lado * w * 0.20,
              size.height * 0.72,
              centro.dx + lado * w * 0.10,
              size.height * 0.55,
            );
          canvas.drawPath(path, asa);
        }
        _rosto(
          canvas,
          size,
          Offset(centro.dx, size.height * 0.40),
          w * 0.18,
          const Color(0xFFF6EFE3),
        );
        // Bico dourado e ramo de oliveira.
        final bico = Path()
          ..moveTo(centro.dx - w * 0.05, size.height * 0.47)
          ..lineTo(centro.dx + w * 0.05, size.height * 0.47)
          ..lineTo(centro.dx, size.height * 0.55)
          ..close();
        canvas.drawPath(bico, Paint()..color = ShemaColors.dourado);
      case 'peixe':
        final corpo = Path()
          ..moveTo(w * 0.14, size.height * 0.52)
          ..quadraticBezierTo(
            w * 0.45,
            size.height * 0.22,
            w * 0.78,
            size.height * 0.52,
          )
          ..quadraticBezierTo(
            w * 0.45,
            size.height * 0.82,
            w * 0.14,
            size.height * 0.52,
          );
        canvas.drawPath(corpo, Paint()..color = ShemaColors.ceu);
        canvas.drawPath(
          corpo,
          Paint()
            ..color = ShemaColors.tinta
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.025,
        );
        final cauda = Path()
          ..moveTo(w * 0.74, size.height * 0.52)
          ..lineTo(w * 0.92, size.height * 0.34)
          ..lineTo(w * 0.92, size.height * 0.70)
          ..close();
        canvas.drawPath(cauda, Paint()..color = ShemaColors.dourado);
        canvas.drawCircle(
          Offset(w * 0.30, size.height * 0.47),
          w * 0.045,
          tinta,
        );
        canvas.drawCircle(
          Offset(w * 0.315, size.height * 0.455),
          w * 0.016,
          Paint()..color = Colors.white,
        );
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(w * 0.24, size.height * 0.55),
            radius: w * 0.07,
          ),
          0.3,
          1.8,
          false,
          Paint()
            ..color = ShemaColors.tinta
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.02
            ..strokeCap = StrokeCap.round,
        );
      case 'sol':
        final solPaint = Paint()..color = ShemaColors.dourado;
        final raioPaint = Paint()
          ..color = ShemaColors.dourado
          ..strokeWidth = w * 0.07
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 8; i++) {
          final ang = i * math.pi / 4;
          canvas.drawLine(
            centro + Offset(math.cos(ang), math.sin(ang)) * w * 0.30,
            centro + Offset(math.cos(ang), math.sin(ang)) * w * 0.44,
            raioPaint,
          );
        }
        canvas.drawCircle(centro, w * 0.30, solPaint);
        canvas.drawCircle(
          centro,
          w * 0.30,
          Paint()
            ..color = ShemaColors.tinta
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.025,
        );
        _olhosBoca(canvas, centro, w * 0.30);
      case 'estrela':
        _estrela(
          canvas,
          centro,
          w * 0.42,
          Paint()..color = ShemaColors.dourado,
        );
        _olhosBoca(canvas, centro, w * 0.30);
      case 'oliveira':
        // Tronco e copa.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              centro.dx - w * 0.06,
              size.height * 0.55,
              w * 0.12,
              size.height * 0.38,
            ),
            Radius.circular(w * 0.05),
          ),
          Paint()..color = const Color(0xFF6D4C2F),
        );
        final copa = Paint()..color = ShemaColors.oliva;
        for (final (dx, dy, r) in [
          (0.0, 0.34, 0.26),
          (-0.20, 0.44, 0.19),
          (0.20, 0.44, 0.19),
          (0.0, 0.52, 0.20),
        ]) {
          canvas.drawCircle(
            Offset(centro.dx + dx * w, size.height * dy),
            w * r,
            copa,
          );
        }
        // Azeitonas.
        final azeitona = Paint()..color = ShemaColors.tinta;
        for (final (dx, dy) in [
          (-0.14, 0.36),
          (0.12, 0.30),
          (0.02, 0.48),
          (-0.22, 0.50),
          (0.24, 0.46),
        ]) {
          canvas.drawCircle(
            Offset(centro.dx + dx * w, size.height * dy),
            w * 0.032,
            azeitona,
          );
        }
        _olhosBoca(canvas, Offset(centro.dx, size.height * 0.42), w * 0.22);
      case 'anjo':
        // Asas douradas atrás.
        final asa = Paint()..color = ShemaColors.areia;
        for (final lado in [-1.0, 1.0]) {
          final path = Path()
            ..moveTo(centro.dx + lado * w * 0.08, size.height * 0.50)
            ..quadraticBezierTo(
              centro.dx + lado * w * 0.52,
              size.height * 0.18,
              centro.dx + lado * w * 0.46,
              size.height * 0.58,
            )
            ..quadraticBezierTo(
              centro.dx + lado * w * 0.22,
              size.height * 0.70,
              centro.dx + lado * w * 0.08,
              size.height * 0.50,
            );
          canvas.drawPath(path, asa);
        }
        _humano(canvas, size, centro, pele, cabelo, roupa, vestido: true);
        _aureola(canvas, size, centro);
      case 'salmista':
        _humano(canvas, size, centro, pele, cabelo, roupa);
        _violao(canvas, size, centro);
      case 'pastor':
        _humano(canvas, size, centro, pele, cabelo, roupa, barba: true);
        // Cajado.
        final cajado = Paint()
          ..color = const Color(0xFF6D4C2F)
          ..strokeWidth = w * 0.035
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(w * 0.80, size.height * 0.30),
          Offset(w * 0.80, size.height * 0.96),
          cajado,
        );
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(w * 0.74, size.height * 0.28),
            radius: w * 0.07,
          ),
          -1.2,
          3.4,
          false,
          cajado,
        );
      case 'irma':
        _humano(canvas, size, centro, pele, cabelo, roupa, cabeloLongo: true);
      case 'crianca':
        _humano(canvas, size, centro, pele, cabelo, roupa, pequeno: true);
      default: // irmao
        _humano(canvas, size, centro, pele, cabelo, roupa);
    }

    _acessorio(canvas, size, centro);
  }

  void _corpo(Canvas canvas, Size size, Offset centro, Color cor, Color roupa) {
    final w = size.width;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centro.dx, size.height * 0.82),
        width: w * 0.62,
        height: size.height * 0.52,
      ),
      Paint()..color = cor,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centro.dx, size.height * 0.82),
        width: w * 0.62,
        height: size.height * 0.52,
      ),
      Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02,
    );
    // Lenço colorido.
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(centro.dx, size.height * 0.60),
        radius: w * 0.20,
      ),
      0.2,
      math.pi - 0.4,
      false,
      Paint()
        ..color = roupa
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.07
        ..strokeCap = StrokeCap.round,
    );
  }

  void _rosto(Canvas canvas, Size size, Offset c, double r, Color cor) {
    canvas.drawCircle(c, r, Paint()..color = cor);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.02,
    );
    _olhosBoca(canvas, c, r);
  }

  void _humano(
    Canvas canvas,
    Size size,
    Offset centro,
    Color pele,
    Color cabelo,
    Color roupa, {
    bool cabeloLongo = false,
    bool barba = false,
    bool vestido = false,
    bool pequeno = false,
  }) {
    final w = size.width;
    final escala = pequeno ? 0.86 : 1.0;
    final cabecaC = Offset(centro.dx, size.height * (pequeno ? 0.44 : 0.40));
    final cabecaR = w * 0.21 * escala;

    // Cabelo longo atrás.
    if (cabeloLongo) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centro.dx, size.height * 0.52),
            width: w * 0.52,
            height: size.height * 0.62,
          ),
          Radius.circular(w * 0.24),
        ),
        Paint()..color = cabelo,
      );
    }
    // Corpo / roupa.
    final corpo = Path()
      ..moveTo(centro.dx - w * 0.30 * escala, size.height)
      ..quadraticBezierTo(
        centro.dx - w * 0.30 * escala,
        size.height * 0.66,
        centro.dx - w * 0.13,
        size.height * 0.62,
      )
      ..lineTo(centro.dx + w * 0.13, size.height * 0.62)
      ..quadraticBezierTo(
        centro.dx + w * 0.30 * escala,
        size.height * 0.66,
        centro.dx + w * 0.30 * escala,
        size.height,
      )
      ..close();
    canvas.drawPath(
      corpo,
      Paint()..color = vestido ? const Color(0xFFF6EFE3) : roupa,
    );
    canvas.drawPath(
      corpo,
      Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02,
    );
    // Gola.
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(centro.dx, size.height * 0.63),
        radius: w * 0.11,
      ),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = ShemaColors.dourado
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..strokeCap = StrokeCap.round,
    );
    // Cabeça.
    canvas.drawCircle(cabecaC, cabecaR, Paint()..color = pele);
    canvas.drawCircle(
      cabecaC,
      cabecaR,
      Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02,
    );
    // Cabelo no topo.
    canvas.drawArc(
      Rect.fromCircle(center: cabecaC, radius: cabecaR * 0.98),
      math.pi * 1.02,
      math.pi * 0.96,
      false,
      Paint()
        ..color = cabelo
        ..style = PaintingStyle.stroke
        ..strokeWidth = cabecaR * 0.42
        ..strokeCap = StrokeCap.round,
    );
    if (barba) {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(cabecaC.dx, cabecaC.dy + cabecaR * 0.18),
          radius: cabecaR * 0.82,
        ),
        0.35,
        math.pi - 0.7,
        false,
        Paint()
          ..color = cabelo
          ..style = PaintingStyle.stroke
          ..strokeWidth = cabecaR * 0.34
          ..strokeCap = StrokeCap.round,
      );
    }
    _olhosBoca(canvas, cabecaC, cabecaR);
  }

  void _olhosBoca(Canvas canvas, Offset c, double r) {
    final tinta = Paint()..color = ShemaColors.tinta;
    final olhoY = c.dy - r * 0.08;
    final olhoDx = r * 0.36;
    final olhoR = r * 0.11;
    if (e.expressao == 'sereno') {
      final p = Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.09
        ..strokeCap = StrokeCap.round;
      for (final lado in [-1.0, 1.0]) {
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(c.dx + lado * olhoDx, olhoY),
            radius: olhoR * 1.3,
          ),
          0.3,
          math.pi - 0.6,
          false,
          p,
        );
      }
    } else {
      for (final lado in [-1.0, 1.0]) {
        canvas.drawCircle(
          Offset(c.dx + lado * olhoDx, olhoY),
          olhoR,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(c.dx + lado * olhoDx, olhoY),
          olhoR * 0.55,
          tinta,
        );
        canvas.drawCircle(
          Offset(c.dx + lado * olhoDx + olhoR * 0.3, olhoY - olhoR * 0.3),
          olhoR * 0.22,
          Paint()..color = Colors.white,
        );
      }
    }
    // Bochechas suaves.
    final bochecha = Paint()
      ..color = ShemaColors.tijolo.withValues(alpha: 0.30);
    for (final lado in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(c.dx + lado * r * 0.58, c.dy + r * 0.28),
          width: r * 0.34,
          height: r * 0.20,
        ),
        bochecha,
      );
    }
    // Boca por expressão.
    final bocaC = Offset(c.dx, c.dy + r * 0.30);
    switch (e.expressao) {
      case 'cantando':
        canvas.drawOval(
          Rect.fromCenter(center: bocaC, width: r * 0.42, height: r * 0.52),
          Paint()..color = const Color(0xFF7A2E3F),
        );
        // Notas musicais.
        final nota = Paint()..color = ShemaColors.dourado;
        for (final (dx, dy) in [(0.95, -0.7), (1.25, -0.25)]) {
          final pos = Offset(c.dx + dx * r, c.dy + dy * r);
          canvas.drawCircle(pos, r * 0.13, nota);
          canvas.drawLine(
            pos + Offset(r * 0.12, 0),
            pos + Offset(r * 0.12, -r * 0.42),
            Paint()
              ..color = ShemaColors.dourado
              ..strokeWidth = r * 0.07,
          );
        }
      case 'surpreso':
        canvas.drawCircle(
          bocaC,
          r * 0.16,
          Paint()..color = const Color(0xFF7A2E3F),
        );
      case 'alegre':
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(c.dx, c.dy + r * 0.18),
            radius: r * 0.38,
          ),
          0.25,
          math.pi - 0.5,
          true,
          Paint()..color = const Color(0xFF7A2E3F),
        );
      case 'confiante':
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(c.dx + r * 0.08, c.dy + r * 0.22),
            radius: r * 0.30,
          ),
          0.4,
          math.pi * 0.62,
          false,
          Paint()
            ..color = ShemaColors.tinta
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.09
            ..strokeCap = StrokeCap.round,
        );
      default: // feliz, sereno
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(c.dx, c.dy + r * 0.16),
            radius: r * 0.36,
          ),
          0.35,
          math.pi - 0.7,
          false,
          Paint()
            ..color = ShemaColors.tinta
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.09
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  void _aureola(Canvas canvas, Size size, Offset centro) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centro.dx, size.height * 0.15),
        width: size.width * 0.42,
        height: size.height * 0.11,
      ),
      Paint()
        ..color = ShemaColors.dourado
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.045,
    );
  }

  void _violao(Canvas canvas, Size size, Offset centro) {
    final w = size.width;
    canvas.save();
    canvas.translate(w * 0.66, size.height * 0.78);
    canvas.rotate(-0.6);
    canvas.drawCircle(
      Offset.zero,
      w * 0.20,
      Paint()..color = const Color(0xFFB07A3F),
    );
    canvas.drawCircle(
      Offset.zero,
      w * 0.20,
      Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02,
    );
    canvas.drawCircle(
      Offset.zero,
      w * 0.075,
      Paint()..color = ShemaColors.tinta,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, -w * 0.045, w * 0.34, w * 0.09),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = const Color(0xFF6D4C2F),
    );
    canvas.restore();
  }

  void _acessorio(Canvas canvas, Size size, Offset centro) {
    final w = size.width;
    switch (e.acessorio) {
      case 'coroa':
        final path = Path()
          ..moveTo(w * 0.30, size.height * 0.24)
          ..lineTo(w * 0.32, size.height * 0.10)
          ..lineTo(w * 0.42, size.height * 0.19)
          ..lineTo(w * 0.50, size.height * 0.07)
          ..lineTo(w * 0.58, size.height * 0.19)
          ..lineTo(w * 0.68, size.height * 0.10)
          ..lineTo(w * 0.70, size.height * 0.24)
          ..close();
        canvas.drawPath(path, Paint()..color = ShemaColors.dourado);
        canvas.drawPath(
          path,
          Paint()
            ..color = ShemaColors.tinta
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.02
            ..strokeJoin = StrokeJoin.round,
        );
      case 'aureola':
        _aureola(canvas, size, centro);
      case 'oculos':
        final p = Paint()
          ..color = ShemaColors.tinta
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.028;
        for (final lado in [-1.0, 1.0]) {
          canvas.drawCircle(
            Offset(centro.dx + lado * w * 0.085, size.height * 0.38),
            w * 0.075,
            p,
          );
        }
        canvas.drawLine(
          Offset(centro.dx - w * 0.02, size.height * 0.38),
          Offset(centro.dx + w * 0.02, size.height * 0.38),
          p,
        );
      case 'chapeu':
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(centro.dx, size.height * 0.24),
            width: w * 0.62,
            height: size.height * 0.13,
          ),
          Paint()..color = ShemaColors.areia,
        );
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(centro.dx, size.height * 0.24),
            radius: w * 0.20,
          ),
          math.pi,
          math.pi,
          true,
          Paint()..color = ShemaColors.dourado,
        );
      case 'flor':
        final pos = Offset(w * 0.70, size.height * 0.24);
        for (var i = 0; i < 5; i++) {
          final ang = i * math.pi * 2 / 5;
          canvas.drawCircle(
            pos + Offset(math.cos(ang), math.sin(ang)) * w * 0.055,
            w * 0.05,
            Paint()..color = ShemaColors.vinho,
          );
        }
        canvas.drawCircle(pos, w * 0.04, Paint()..color = ShemaColors.dourado);
      case 'cachecol':
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(centro.dx, size.height * 0.58),
            radius: w * 0.22,
          ),
          0.15,
          math.pi - 0.3,
          false,
          Paint()
            ..color = ShemaColors.tijolo
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.09
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              w * 0.58,
              size.height * 0.66,
              w * 0.11,
              size.height * 0.24,
            ),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = ShemaColors.tijolo,
        );
      case 'violao':
        if (e.personagem != 'salmista') _violao(canvas, size, centro);
    }
  }

  @override
  bool shouldRepaint(_AvatarPainter old) => old.e.codificar() != e.codificar();
}
