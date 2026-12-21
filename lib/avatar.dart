/// Avatares vivos do Shemá: retratos gerados em estilo de ícone 2D
/// (fundo dourado, contorno forte, manto padronizado, auréola),
/// originais e só inspirados na linguagem dos ícones do Caminho —
/// sem copiar obra de nenhum artista. Embutidos no app, com
/// movimento suave: respiração, flutuação, inclinação leve, brilho
/// pulsante e faíscas orbitando. Estilo codificado em String
/// compacta para viajar na sala QR.
library;

import 'dart:math' as math;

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
      acessorio: mapa['a'] ?? 'nenhum',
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
  'pastor': 'profeta',
  'crianca': 'guardiao',
};

String personagemVivo(String id) {
  if (personagensAvatar.any((p) => p.$1 == id)) return id;
  return _equivalentesAntigos[id] ?? 'peregrina';
}

String caminhoAvatar(String personagem) =>
    'assets/avatares/${personagemVivo(personagem)}.webp';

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
  ('estrela', 'Estrela'),
  ('coroa', 'Coroa'),
  ('aureola', 'Auréo­la'),
  ('flor', 'Flor'),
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

IconData? _iconeAcessorio(String acessorio) => switch (acessorio) {
  'terco' => Icons.circle_outlined,
  'vela' => Icons.local_fire_department,
  'livro' => Icons.menu_book,
  'estrela' => Icons.star,
  'coroa' => Icons.workspace_premium,
  'aureola' => Icons.brightness_7,
  'flor' => Icons.local_florist,
  'violao' => Icons.music_note,
  _ => null,
};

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
    final icone = _iconeAcessorio(estilo.acessorio);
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
              child: Image.asset(
                caminhoAvatar(estilo.personagem),
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
          if (estilo.moldura != 'nenhuma')
            Positioned.fill(
              child: CustomPaint(painter: _MolduraPainter(estilo.moldura, cor)),
            ),
          if (icone != null)
            Positioned(
              right: -tamanho * 0.04,
              bottom: -tamanho * 0.04,
              child: Container(
                width: tamanho * 0.34,
                height: tamanho * 0.34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color.lerp(cor, Colors.white, .35)!,
                      cor,
                      Color.lerp(cor, ShemaColors.noite, .25)!,
                    ],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      offset: Offset(0, 3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Icon(
                  icone,
                  size: tamanho * 0.19,
                  color: ShemaColors.marfim,
                ),
              ),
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
        for (var i = 0; i < 26; i++) {
          final ang = i * math.pi * 2 / 26;
          canvas.drawCircle(
            centro + Offset(math.cos(ang), math.sin(ang)) * size.width * 0.485,
            size.width * 0.028,
            conta,
          );
        }
      case 'raios':
        final raio = Paint()
          ..color = cor.withValues(alpha: .8)
          ..strokeWidth = math.max(2, size.width * 0.03)
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 12; i++) {
          final ang = i * math.pi / 6;
          final dir = Offset(math.cos(ang), math.sin(ang));
          canvas.drawLine(
            centro + dir * size.width * 0.44,
            centro + dir * size.width * 0.52,
            raio,
          );
        }
      case 'folhas':
      case 'estrelas':
        final cheio = Paint()..color = cor;
        for (var i = 0; i < 10; i++) {
          final ang = i * math.pi / 5 + 0.3;
          final p =
              centro + Offset(math.cos(ang), math.sin(ang)) * size.width * 0.49;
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
