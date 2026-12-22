/// Avatares vivos do Dabar: retratos gerados em estilo de ícone 2D
/// (fundo dourado, contorno forte, manto padronizado, auréola),
/// originais e só inspirados na linguagem dos ícones do Caminho —
/// sem copiar obra de nenhum artista. Embutidos no app, com
/// movimento suave: respiração, flutuação, inclinação leve, brilho
/// pulsante e faíscas orbitando. Estilo codificado em String
/// compacta para viajar na sala QR.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class EstiloAvatar {
  const EstiloAvatar({
    this.personagem = 'peregrina',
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
      personagem: personagemVivo(mapa['p'] ?? 'peregrina'),
      cor: inteiro('c', 0).clamp(0, coresAvatar.length - 1),
      acessorio: acessoriosAvatar.any((a) => a.$1 == mapa['a'])
          ? mapa['a']!
          : 'nenhum',
      expressao: mapa['e'] ?? 'feliz',
      moldura: mapa['m'] ?? 'nenhuma',
      pele: inteiro('pe', 1).clamp(0, tonsPele.length - 1),
      cabelo: inteiro('ca', 0).clamp(0, coresCabelo.length - 1),
      roupa: inteiro('ro', 0).clamp(0, coresRoupa.length - 1),
    );
  }
}

/// Os oito avatares vivos gerados, embutidos em assets/avatares.
const personagensAvatar = <(String, String)>[
  ('peregrina', 'Peregrina'),
  ('nova-eva', 'Nova Eva'),
  ('profeta', 'Profeta'),
  ('salmista', 'Salmista'),
  ('guardiao', 'Guardião'),
  ('anjo', 'Anjo'),
  ('irma', 'Irmã'),
  ('irmao', 'Irmão'),
  ('pastor', 'Pastor'),
  ('crianca', 'Criança'),
  ('cantora', 'Cantora'),
  ('monge', 'Monge'),
  ('pescador', 'Pescador'),
  ('viuva', 'Viúva'),
  ('jovem', 'Jovem'),
  ('missionaria', 'Missionária'),
];

/// Personagens vetoriais antigos viram o avatar vivo mais próximo,
/// para perfil e sala antigos não quebrarem.
const _equivalentesAntigos = <String, String>{
  'cordeiro': 'guardiao',
  'pomba': 'anjo',
  'peixe': 'irmao',
  'sol': 'salmista',
  'estrela': 'nova-eva',
  'oliveira': 'peregrina',
};

String personagemVivo(String id) {
  if (personagensAvatar.any((p) => p.$1 == id)) return id;
  return _equivalentesAntigos[id] ?? 'peregrina';
}

/// Acessório real na imagem: cada personagem tem versão
/// gerada com terço, vela, livro e violão nas mãos — nada de
/// ícone sobreposto no canto.
String caminhoAvatar(String personagem, [String acessorio = 'nenhum']) {
  final p = personagemVivo(personagem);
  if (acessoriosAvatar.any((a) => a.$1 == acessorio) && acessorio != 'nenhum') {
    return 'assets/avatares_b64/$p-$acessorio.b64';
  }
  return 'assets/avatares_b64/$p.b64';
}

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
  ('terco', 'Terço'),
  ('vela', 'Vela'),
  ('livro', 'Livro'),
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
  ('arco', 'Arco'),
  ('contas', 'Contas'),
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

final _cacheAvatar = <String, Future<Uint8List>>{};

Future<Uint8List> _bytesAvatar(String caminho) =>
    _cacheAvatar.putIfAbsent(caminho, () async {
      final texto = await rootBundle.loadString(caminho);
      return base64Decode(texto.trim());
    });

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
    final cor = coresAvatar[estilo.cor.clamp(0, coresAvatar.length - 1)];
    final raio = BorderRadius.vertical(
      top: Radius.circular(tamanho * 0.5),
      bottom: Radius.circular(tamanho * 0.18),
    );
    final retrato = SizedBox(
      width: tamanho,
      height: tamanho,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: raio,
                boxShadow: [
                  BoxShadow(
                    color: cor.withValues(alpha: .55),
                    blurRadius: tamanho * 0.22,
                    spreadRadius: tamanho * 0.02,
                  ),
                  const BoxShadow(
                    color: Color(0x66000000),
                    offset: Offset(0, 6),
                    blurRadius: 14,
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: ClipRRect(
              borderRadius: raio,
              child: FutureBuilder<Uint8List>(
                future: _bytesAvatar(
                  caminhoAvatar(estilo.personagem, estilo.acessorio),
                ),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const ColoredBox(color: Color(0xFF2A2118));
                  }
                  return Image.memory(
                    snap.data!,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    gaplessPlayback: true,
                  );
                },
              ),
            ),
          ),
          if (estilo.moldura != 'nenhuma')
            Positioned.fill(
              child: CustomPaint(painter: _MolduraPainter(estilo.moldura, cor)),
            ),
        ],
      ),
    );
    if (!animado) return retrato;
    // Camada própria: o movimento não repinta o vidro nem o fundo.
    return RepaintBoundary(
      child: _AvatarVivo(tamanho: tamanho, child: retrato),
    );
  }
}

/// Movimento vivo: respiração, flutuação, inclinação leve e
/// faíscas douradas orbitando devagar.
class _AvatarVivo extends StatefulWidget {
  const _AvatarVivo({required this.tamanho, required this.child});
  final double tamanho;
  final Widget child;

  @override
  State<_AvatarVivo> createState() => _AvatarVivoState();
}

class _AvatarVivoState extends State<_AvatarVivo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tamanho;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final fase = _c.value * math.pi * 2;
        final respira = 1 + 0.018 * math.sin(fase);
        return SizedBox(
          width: t,
          height: t,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Transform.translate(
                offset: Offset(0, -t * 0.022 * (0.5 + 0.5 * math.sin(fase))),
                child: Transform.rotate(
                  angle: 0.012 * math.sin(fase * 0.5),
                  child: Transform.scale(scale: respira, child: child),
                ),
              ),
              for (var i = 0; i < 5; i++) _faisca(fase, i, t),
            ],
          ),
        );
      },
      child: widget.child,
    );
  }

  Widget _faisca(double fase, int i, double t) {
    final ang = fase * 0.35 + i * math.pi * 2 / 5;
    final raio = t * (0.52 + 0.05 * math.sin(fase + i));
    final brilho = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(fase * 1.7 + i * 1.9));
    final lado = t * 0.045 * (0.7 + 0.6 * brilho);
    return Positioned(
      left: t / 2 + math.cos(ang) * raio - lado / 2,
      top: t / 2 + math.sin(ang) * raio * 0.92 - lado / 2,
      child: Icon(
        Icons.star,
        size: lado,
        color: ShemaColors.douradoClaro.withValues(alpha: brilho),
        shadows: const [Shadow(color: Color(0xAA000000), blurRadius: 4)],
      ),
    );
  }
}

/// Pontos sobre o perímetro do arco da imagem (topo
/// semicircular, lados retos, base arredondada) — a moldura
/// acompanha o formato novo, não o círculo antigo.
List<Offset> _pontosArco(Size size, int n) {
  final w = size.width, h = size.height;
  final caminho = Path()
    ..addRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * .02, h * .02, w * .96, h * .96),
        topLeft: Radius.circular(w * .48),
        topRight: Radius.circular(w * .48),
        bottomLeft: Radius.circular(w * .16),
        bottomRight: Radius.circular(w * .16),
      ),
    );
  final metrica = caminho.computeMetrics().first;
  return [
    for (var i = 0; i < n; i++)
      metrica.getTangentForOffset(metrica.length * i / n)!.position,
  ];
}

class _MolduraPainter extends CustomPainter {
  _MolduraPainter(this.moldura, this.cor);
  final String moldura;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final tinta = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2, size.width * 0.035);
    final rect = Offset.zero & size;
    final arco = RRect.fromRectAndCorners(
      rect.deflate(size.width * 0.02),
      topLeft: Radius.circular(size.width * 0.5),
      topRight: Radius.circular(size.width * 0.5),
      bottomLeft: Radius.circular(size.width * 0.16),
      bottomRight: Radius.circular(size.width * 0.16),
    );
    switch (moldura) {
      case 'ouro':
      case 'arco':
        canvas.drawRRect(arco, tinta);
        if (moldura == 'arco') {
          canvas.drawRRect(
            arco.deflate(size.width * 0.045),
            tinta..strokeWidth = math.max(1.2, size.width * 0.016),
          );
        }
      case 'contas':
        final conta = Paint()..color = cor;
        for (final p in _pontosArco(size, 30)) {
          canvas.drawCircle(p, size.width * 0.028, conta);
        }
      case 'raios':
        final raio = Paint()
          ..color = cor.withValues(alpha: .8)
          ..strokeWidth = math.max(2, size.width * 0.03)
          ..strokeCap = StrokeCap.round;
        for (final p in _pontosArco(size, 18)) {
          final dir = (p - centro);
          final normal = dir / dir.distance;
          canvas.drawLine(
            p - normal * size.width * 0.035,
            p + normal * size.width * 0.035,
            raio,
          );
        }
      case 'folhas':
      case 'estrelas':
        final cheio = Paint()..color = cor;
        final pontos = _pontosArco(size, 16);
        for (var i = 0; i < pontos.length; i++) {
          final p = pontos[i];
          final ang = math.atan2(p.dy - centro.dy, p.dx - centro.dx);
          if (moldura == 'folhas') {
            canvas.save();
            canvas.translate(p.dx, p.dy);
            canvas.rotate(ang + math.pi / 2);
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset.zero,
                width: size.width * 0.05,
                height: size.width * 0.11,
              ),
              cheio,
            );
            canvas.restore();
          } else {
            canvas.drawCircle(p, size.width * 0.032, cheio);
          }
        }
    }
  }

  @override
  bool shouldRepaint(_MolduraPainter old) =>
      old.moldura != moldura || old.cor != cor;
}
