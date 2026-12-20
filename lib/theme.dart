/// Identidade visual do Shemá: noite profunda e dourado luminoso, na
/// linguagem frontal dos ícones — traço firme, cor chapada, figuras
/// simples de frente, arco e halo. Inspiração só de linguagem associada
/// às obras do Kiko Argüello; nenhuma obra, ícone ou texto é copiado,
/// tudo é vetor original desenhado em código.
///
/// Regra das ilustrações (decisão do Cainã, 2026-12-19): as imagens
/// serenas douradas vivem em **telas inteiras** — abertura, capa de cada
/// área, tempos e datas litúrgicas, recolhimento e celebração — nunca
/// como miniatura dentro de card. Card é gráfico: cor profunda, borda
/// dourada, medalhão com ícone e texto claro.
///
/// Direção do Cainã (2026-12-20): ele rejeitou a revisão editorial e
/// pediu o visual anterior com revisões — cores vibrantes, cards
/// arredondados com borda, barras flutuantes, gesto lateral entre as
/// páginas principais e tudo vetorizado, sem imagens de fundo.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'marca.dart';

class ShemaColors {
  /// Fundo base: quase preto azul-noite.
  static const noite = Color(0xFF0D0F16);

  /// Fundo quente, para degradês e sombras de cor.
  static const noiteQuente = Color(0xFF1B1220);

  /// Superfície de card escuro.
  static const superficie = Color(0xFF1E1B29);

  /// Superfície um degrau acima (selecionado, diálogo, snackbar).
  static const superficieAlta = Color(0xFF2C2639);

  static const dourado = Color(0xFFFFB81F);
  static const douradoClaro = Color(0xFFF6D47C);
  static const tijolo = Color(0xFFFF5A36);
  static const azul = Color(0xFF2E9BFF);
  static const oliva = Color(0xFF57D977);
  static const vinho = Color(0xFFFF4D7E);
  static const terracota = Color(0xFFFF8A2A);
  static const ceu = Color(0xFF38B6FF);

  /// Texto principal sobre o escuro.
  static const marfim = Color(0xFFFFF3DC);

  /// Texto secundário dourado fosco (contraste conferido sobre a noite).
  static const areia = Color(0xFFD8C491);

  /// Tinta de contorno e sombra; também texto sobre dourado.
  static const tinta = Color(0xFF17110C);

  // Superfícies profundas por cor-mãe (antes "pastéis"; hoje são os
  // fundos escuros tingidos de cada área, sempre com texto marfim).
  static const pastelDourado = Color(0xFF3B2F17);
  static const pastelTijolo = Color(0xFF40231D);
  static const pastelAzul = Color(0xFF1E3049);
  static const pastelOliva = Color(0xFF2A3A22);
  static const pastelVinho = Color(0xFF3E2230);
  static const pastelTerracota = Color(0xFF3E2A1D);
}

/// Motivo gráfico vetorial que decora o fundo conforme o tempo.
/// Decoração cristã, nunca mascote de festa comercial.
enum MotivoLiturgico {
  velas,
  estrela,
  deserto,
  cruz,
  solNascente,
  chamas,
  oliveira,
  halos,
  mariano,
  nenhum,
}

/// Paleta do dia: a cor litúrgica tinge acentos, arco, céu e colinas
/// sobre a base escura/dourada, sem trocar a identidade do Shemá.
class PaletaLiturgica {
  const PaletaLiturgica({
    required this.nomeCor,
    required this.acento,
    required this.acentoClaro,
    required this.ceu,
    required this.colina,
    required this.motivo,
  });

  final String nomeCor;
  final Color acento;
  final Color acentoClaro;
  final Color ceu;
  final Color colina;
  final MotivoLiturgico motivo;

  /// Borda dos cards: dourado da casa misturado à cor do tempo.
  Color get borda => Color.lerp(ShemaColors.dourado, acento, 0.55)!;

  static const dourada = PaletaLiturgica(
    nomeCor: 'Dourado',
    acento: ShemaColors.dourado,
    acentoClaro: ShemaColors.douradoClaro,
    ceu: ShemaColors.pastelDourado,
    colina: Color(0xFF2A1626),
    motivo: MotivoLiturgico.nenhum,
  );

  static const roxa = PaletaLiturgica(
    nomeCor: 'Roxo',
    acento: Color(0xFFA06BFF),
    acentoClaro: Color(0xFFC4A6FF),
    ceu: Color(0xFF2E2148),
    colina: Color(0xFF241536),
    motivo: MotivoLiturgico.velas,
  );

  static const roxaDeserto = PaletaLiturgica(
    nomeCor: 'Roxo',
    acento: Color(0xFFA06BFF),
    acentoClaro: Color(0xFFC4A6FF),
    ceu: Color(0xFF33203F),
    colina: Color(0xFF3A2418),
    motivo: MotivoLiturgico.deserto,
  );

  static const rosa = PaletaLiturgica(
    nomeCor: 'Rosa',
    acento: Color(0xFFFF7BAC),
    acentoClaro: Color(0xFFFFB3CC),
    ceu: Color(0xFF40263A),
    colina: Color(0xFF331A2E),
    motivo: MotivoLiturgico.velas,
  );

  static const verde = PaletaLiturgica(
    nomeCor: 'Verde',
    acento: Color(0xFF3ECF6E),
    acentoClaro: Color(0xFF8FE8AC),
    ceu: Color(0xFF1E3826),
    colina: Color(0xFF14281C),
    motivo: MotivoLiturgico.oliveira,
  );

  static const branca = PaletaLiturgica(
    nomeCor: 'Branco',
    acento: Color(0xFFFFF3DC),
    acentoClaro: Color(0xFFFFFFFF),
    ceu: Color(0xFF3B3423),
    colina: Color(0xFF2A2118),
    motivo: MotivoLiturgico.solNascente,
  );

  static const brancaEstrela = PaletaLiturgica(
    nomeCor: 'Branco',
    acento: Color(0xFFFFF3DC),
    acentoClaro: Color(0xFFFFFFFF),
    ceu: Color(0xFF2C2A45),
    colina: Color(0xFF1D1B33),
    motivo: MotivoLiturgico.estrela,
  );

  static const vermelha = PaletaLiturgica(
    nomeCor: 'Vermelho',
    acento: Color(0xFFFF4D3D),
    acentoClaro: Color(0xFFFF9A8A),
    ceu: Color(0xFF46201E),
    colina: Color(0xFF331416),
    motivo: MotivoLiturgico.chamas,
  );

  static const vermelhaCruz = PaletaLiturgica(
    nomeCor: 'Vermelho',
    acento: Color(0xFFFF4D3D),
    acentoClaro: Color(0xFFFF9A8A),
    ceu: Color(0xFF3A1B22),
    colina: Color(0xFF26101A),
    motivo: MotivoLiturgico.cruz,
  );

  static const preta = PaletaLiturgica(
    nomeCor: 'Preto',
    acento: Color(0xFFB8B2C8),
    acentoClaro: Color(0xFFDDD8EA),
    ceu: Color(0xFF1B1B26),
    colina: Color(0xFF101018),
    motivo: MotivoLiturgico.velas,
  );

  static const mariana = PaletaLiturgica(
    nomeCor: 'Branco',
    acento: Color(0xFF4DA3FF),
    acentoClaro: Color(0xFF9CC8FF),
    ceu: Color(0xFF22354F),
    colina: Color(0xFF18263C),
    motivo: MotivoLiturgico.mariano,
  );

  static const santos = PaletaLiturgica(
    nomeCor: 'Branco',
    acento: Color(0xFFF6D47C),
    acentoClaro: Color(0xFFFFF3DC),
    ceu: Color(0xFF3B2F17),
    colina: Color(0xFF2A2118),
    motivo: MotivoLiturgico.halos,
  );
}

/// Paleta a partir da cor e do tempo/título do dia.
PaletaLiturgica paletaLiturgica({
  required String cor,
  String tempo = '',
  String titulo = '',
}) {
  final t = titulo.toLowerCase();
  if (t.contains('fiéis defuntos') || t.contains('fieis defuntos')) {
    return PaletaLiturgica.preta;
  }
  if (t.contains('todos os santos')) return PaletaLiturgica.santos;
  if (t.contains('pentecostes')) return PaletaLiturgica.vermelha;
  if (t.contains('paixão') ||
      t.contains('sexta-feira santa') ||
      t.contains('ramos') ||
      t.contains('santa cruz')) {
    return PaletaLiturgica.vermelhaCruz;
  }
  if (t.contains('maria') ||
      t.contains('aparecida') ||
      t.contains('guadalupe') ||
      t.contains('carmo') ||
      t.contains('rosário') ||
      t.contains('imaculada') ||
      t.contains('assunção') ||
      t.contains('visitação') ||
      t.contains('anunciação')) {
    return PaletaLiturgica.mariana;
  }
  if (cor.contains('rosa')) return PaletaLiturgica.rosa;
  if (cor.startsWith('Roxo')) {
    return tempo == 'Quaresma'
        ? PaletaLiturgica.roxaDeserto
        : PaletaLiturgica.roxa;
  }
  return switch (cor) {
    'Verde' => PaletaLiturgica.verde,
    'Vermelho' => PaletaLiturgica.vermelha,
    'Preto' => PaletaLiturgica.preta,
    'Branco' when tempo == 'Tempo do Natal' => PaletaLiturgica.brancaEstrela,
    'Branco' => PaletaLiturgica.branca,
    _ => PaletaLiturgica.dourada,
  };
}

/// Entrega a paleta do dia para fundo, cards, medalhões e botões.
class TemaLiturgicoScope extends InheritedWidget {
  const TemaLiturgicoScope({
    super.key,
    required this.paleta,
    required super.child,
  });

  final PaletaLiturgica paleta;

  static PaletaLiturgica de(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<TemaLiturgicoScope>()
          ?.paleta ??
      PaletaLiturgica.dourada;

  @override
  bool updateShouldNotify(TemaLiturgicoScope old) => old.paleta != paleta;
}

/// Cor de texto legível sobre [fundo]: tinta sobre claro, marfim sobre
/// escuro. Usada em selos e botões para nunca perder contraste.
Color corTextoSobre(Color fundo) =>
    fundo.computeLuminance() > 0.32 ? ShemaColors.tinta : ShemaColors.marfim;

ThemeData shemaTheme([PaletaLiturgica paleta = PaletaLiturgica.dourada]) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ShemaColors.noite,
    colorScheme: ColorScheme.dark(
      primary: paleta.acento,
      onPrimary: corTextoSobre(paleta.acento),
      secondary: ShemaColors.tijolo,
      onSecondary: ShemaColors.marfim,
      surface: Color.lerp(ShemaColors.superficie, paleta.ceu, 0.35)!,
      onSurface: ShemaColors.marfim,
      error: ShemaColors.tijolo,
      onError: ShemaColors.marfim,
    ),
    fontFamily: 'Roboto',
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: ShemaColors.marfim,
      displayColor: ShemaColors.marfim,
    ),
    iconTheme: const IconThemeData(color: ShemaColors.marfim),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: paleta.acentoClaro,
        textStyle: const TextStyle(
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ShemaColors.superficie,
      hintStyle: const TextStyle(color: ShemaColors.areia),
      labelStyle: const TextStyle(color: ShemaColors.areia),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: paleta.borda, width: 1.6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: paleta.borda, width: 1.6),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: paleta.acentoClaro, width: 2.2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: ShemaColors.superficie,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: paleta.borda, width: 1.8),
      ),
      titleTextStyle: estiloTitulo(24),
      contentTextStyle: const TextStyle(
        fontFamily: 'Roboto',
        color: ShemaColors.marfim,
        fontSize: 16,
        height: 1.35,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ShemaColors.superficieAlta,
      contentTextStyle: const TextStyle(
        fontFamily: 'Roboto',
        color: ShemaColors.marfim,
        fontWeight: FontWeight.w700,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: paleta.borda, width: 1.4),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: paleta.acento),
  );
}

/// Título na serifada da casa: é a voz do missal, não a fonte padrão
/// pesada de todo app. Sem sombra — o véu das ilustrações e a cor
/// chapada do fundo já dão o contraste.
TextStyle estiloTitulo(double tamanho, {Color cor = ShemaColors.marfim}) =>
    TextStyle(
      fontSize: tamanho,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.2,
      color: cor,
      height: 1.08,
      shadows: const [
        Shadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 4),
      ],
    );

/// Rótulo curto de seção: caixa alta espaçada com filete, como cabeçalho
/// de página de missal. Usar pouco — nunca sobre todo título.
TextStyle estiloRotulo({Color cor = ShemaColors.areia}) => TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  letterSpacing: 2.2,
  color: cor,
);

/// Superfície da casa: campo chapado tingido, canto quase reto e
/// filete neutro de 1px. Sem lombada, sem moldura interna, sem sombra:
/// quem separa é o espaço e o filete, como página impressa.
class ShemaCard extends StatelessWidget {
  const ShemaCard({
    super.key,
    required this.child,
    this.cor = ShemaColors.superficie,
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
    final paleta = TemaLiturgicoScope.de(context);
    final raio = BorderRadius.circular(24);
    final fundo = Color.lerp(cor, paleta.ceu, 0.16)!;
    final card = Container(
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: raio,
        border: Border.all(color: paleta.borda, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            offset: Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, limites) {
          final conteudo = Padding(padding: padding, child: child);
          return limites.hasBoundedHeight
              ? SizedBox(height: limites.maxHeight, child: conteudo)
              : conteudo;
        },
      ),
    );
    final girado = rotacao == 0
        ? card
        : Transform.rotate(angle: rotacao, child: card);
    if (onTap == null) return girado;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: raio, child: girado),
    );
  }
}

/// Ícone de área sobre campo de cor viva, canto reto: a cor é o
/// reconhecimento, o desenho é próprio (ver icones_areas.dart).
class MedallhaoArea extends StatelessWidget {
  const MedallhaoArea({
    super.key,
    required this.icone,
    required this.cor,
    this.tamanho = 56,
  });

  final IconData icone;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icone, size: tamanho * 0.5, color: corTextoSobre(cor)),
    );
  }
}

/// Botão principal grande, sempre embaixo, sempre no mesmo lugar.
/// Reto como ficha, sombra dura curta e encolhe um fio ao toque —
/// resposta física, sem brilho. A cor é aprofundada para o texto
/// claro manter contraste.
class BotaoPrincipal extends StatefulWidget {
  const BotaoPrincipal({
    super.key,
    required this.texto,
    required this.onPressed,
    this.cor = ShemaColors.tijolo,
    this.icone,
    this.altura = 62,
  });

  final String texto;
  final VoidCallback? onPressed;
  final Color cor;
  final IconData? icone;
  final double altura;

  @override
  State<BotaoPrincipal> createState() => _BotaoPrincipalState();
}

class _BotaoPrincipalState extends State<BotaoPrincipal> {
  bool _pressionado = false;

  @override
  Widget build(BuildContext context) {
    final ativo = widget.onPressed != null;
    final fundo = widget.cor;
    final frente = corTextoSobre(fundo);
    final raio = BorderRadius.circular(999);
    return SizedBox(
      width: double.infinity,
      height: widget.altura,
      child: AnimatedScale(
        scale: _pressionado ? 0.98 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          borderRadius: raio,
          child: InkWell(
            onTap: widget.onPressed,
            onTapDown: ativo
                ? (_) => setState(() => _pressionado = true)
                : null,
            onTapUp: ativo ? (_) => setState(() => _pressionado = false) : null,
            onTapCancel: ativo
                ? () => setState(() => _pressionado = false)
                : null,
            borderRadius: raio,
            child: Container(
              decoration: BoxDecoration(
                color: ativo ? fundo : fundo.withValues(alpha: 0.45),
                borderRadius: raio,
                border: Border.all(
                  color: ShemaColors.douradoClaro.withValues(alpha: .65),
                  width: 1.6,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x4D000000), offset: Offset(0, 4)),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icone != null) ...[
                    Icon(widget.icone, color: frente, size: 25),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.texto,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: frente,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Símbolo do Shemá — ver marca.dart (sol nascente no arco).
class SimboloShema extends StatelessWidget {
  const SimboloShema({super.key, this.tamanho = 120, this.corSol});
  final double tamanho;
  final Color? corSol;
  @override
  Widget build(BuildContext context) =>
      MarcaSimbolo(tamanho: tamanho, corSol: corSol ?? ShemaColors.dourado);
}

/// Fundo de página: noite profunda com arco frontal dourado, estrelas,
/// colinas escuras e linha de horizonte. [corCeu] tinge o brilho do topo
/// com a cor profunda da área.
class FundoShema extends StatelessWidget {
  const FundoShema({super.key, required this.child, this.corCeu});

  final Widget child;
  final Color? corCeu;

  @override
  Widget build(BuildContext context) {
    final paleta = TemaLiturgicoScope.de(context);
    final ceu = corCeu == null
        ? paleta.ceu
        : Color.lerp(corCeu, paleta.ceu, 0.45)!;
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _FundoPainter(ceu, paleta)),
        SafeArea(child: child),
      ],
    );
  }
}

class _FundoPainter extends CustomPainter {
  _FundoPainter(this.corCeu, this.paleta);
  final Color corCeu;
  final PaletaLiturgica paleta;

  @override
  void paint(Canvas canvas, Size size) {
    // Tudo vetor: céu em degradê da cor do tempo, arco frontal duplo,
    // estrelas, colinas e motivo do tempo. Nenhuma imagem de fundo.
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(corCeu, paleta.acento, .38)!, ShemaColors.noite],
        ).createShader(rect),
    );
    final rnd = math.Random(7);
    final estrela = Paint()
      ..color = ShemaColors.douradoClaro.withValues(alpha: .75);
    for (var i = 0; i < 70; i++) {
      final x = rnd.nextDouble() * size.width,
          y = rnd.nextDouble() * size.height * .62,
          r = .8 + rnd.nextDouble() * 1.7;
      canvas.drawCircle(Offset(x, y), r, estrela);
    }
    // Arco frontal duplo, linguagem dos ícones.
    for (final (inset, alpha, w) in [(18.0, .55, 2.4), (30.0, .30, 1.6)]) {
      final arco = Path()
        ..moveTo(inset, size.height)
        ..lineTo(inset, size.height * .34)
        ..arcToPoint(
          Offset(size.width - inset, size.height * .34),
          radius: Radius.circular(size.width / 2),
          clockwise: true,
        )
        ..lineTo(size.width - inset, size.height);
      canvas.drawPath(
        arco,
        Paint()
          ..color = paleta.acentoClaro.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    }
    // Colinas vetoriais.
    for (final (base, amp, cor) in [
      (.86, .05, paleta.colina),
      (.93, .04, ShemaColors.noite),
    ]) {
      final colina = Path()
        ..moveTo(0, size.height)
        ..lineTo(0, size.height * base)
        ..quadraticBezierTo(
          size.width * .28,
          size.height * (base - amp),
          size.width * .52,
          size.height * base,
        )
        ..quadraticBezierTo(
          size.width * .78,
          size.height * (base + amp * .7),
          size.width,
          size.height * (base - amp * .4),
        )
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(colina, Paint()..color = cor.withValues(alpha: .92));
    }
    _motivo(canvas, size);
  }

  void _motivo(Canvas canvas, Size size) {
    final c = paleta.acentoClaro;
    final paint = Paint()..color = c.withValues(alpha: .8);
    final cx = size.width / 2, base = size.height * .965;
    switch (paleta.motivo) {
      case MotivoLiturgico.velas:
        for (final dx in [-54.0, 0.0, 54.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(cx + dx - 7, base - 34, 14, 34),
              const Radius.circular(4),
            ),
            Paint()..color = ShemaColors.marfim.withValues(alpha: .9),
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx + dx, base - 42),
              width: 11,
              height: 20,
            ),
            paint,
          );
        }
      case MotivoLiturgico.estrela:
        final path = Path();
        for (var i = 0; i < 8; i++) {
          final a = -math.pi / 2 + i * math.pi / 4;
          final r = i.isEven ? 30.0 : 10.0;
          final pt = Offset(cx + math.cos(a) * r, base - 42 + math.sin(a) * r);
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(path..close(), paint);
      case MotivoLiturgico.chamas:
        for (final dx in [-36.0, 0.0, 36.0]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx + dx, base - 28),
              width: 22,
              height: 44,
            ),
            paint,
          );
        }
      case MotivoLiturgico.cruz:
        canvas.drawRect(Rect.fromLTWH(cx - 5, base - 62, 10, 62), paint);
        canvas.drawRect(Rect.fromLTWH(cx - 24, base - 46, 48, 10), paint);
      case MotivoLiturgico.deserto:
        canvas.drawCircle(Offset(cx, base - 18), 22, paint);
      case MotivoLiturgico.oliveira:
        for (var i = 0; i < 7; i++) {
          final a = math.pi * (.15 + .7 * i / 6);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(
                cx + math.cos(a) * 34,
                base - 12 - math.sin(a) * 30,
              ),
              width: 16,
              height: 8,
            ),
            paint,
          );
        }
      case MotivoLiturgico.halos:
        for (final dx in [-42.0, 0.0, 42.0]) {
          canvas.drawCircle(
            Offset(cx + dx, base - 30),
            15,
            Paint()
              ..color = c.withValues(alpha: .8)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4,
          );
        }
      case MotivoLiturgico.mariano:
        canvas.drawCircle(
          Offset(cx, base - 34),
          24,
          Paint()
            ..color = c.withValues(alpha: .8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
        canvas.drawRect(Rect.fromLTWH(cx - 3, base - 52, 6, 36), paint);
        canvas.drawRect(Rect.fromLTWH(cx - 14, base - 42, 28, 6), paint);
      case MotivoLiturgico.solNascente:
      case MotivoLiturgico.nenhum:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, base), width: 84, height: 84),
          math.pi,
          math.pi,
          false,
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_FundoPainter old) =>
      old.corCeu != corCeu || old.paleta != paleta;
}

/// Tela inteira vetorizada: fundo em código na cor do tempo, símbolo
/// grande ao centro e conteúdo por cima. Sem imagem de fundo — decisão
/// do Cainã em 2026-12-20. [caminho] fica só por compatibilidade.
class IlustracaoTelaInteira extends StatelessWidget {
  const IlustracaoTelaInteira({
    super.key,
    required this.caminho,
    required this.child,
  });
  final String caminho;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final paleta = TemaLiturgicoScope.de(context);
    return FundoShema(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: const Alignment(0, -.42),
            child: Opacity(
              opacity: .9,
              child: SimboloShema(tamanho: 190, corSol: paleta.acento),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Cabeçalho flutuante: barra translúcida arredondada sobre o fundo.
/// Nas páginas principais da casca não há voltar — quem navega é a
/// barra inferior e o gesto lateral.
class Cabecalho extends StatelessWidget {
  const Cabecalho({super.key, required this.titulo, this.acao});
  final String titulo;
  final Widget? acao;
  @override
  Widget build(BuildContext context) {
    final paleta = TemaLiturgicoScope.de(context);
    final podeVoltar = Navigator.of(context).canPop();
    return Container(
      margin: const EdgeInsets.fromLTRB(2, 6, 2, 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: ShemaColors.superficie.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: paleta.borda, width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D000000),
            offset: Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          if (podeVoltar)
            IconButton(
              icon: const Icon(Icons.arrow_back, size: 26),
              color: paleta.acentoClaro,
              onPressed: () => Navigator.of(context).maybePop(),
            )
          else
            const SizedBox(width: 14),
          Expanded(
            child: Text(
              titulo,
              style: estiloTitulo(23),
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

/// Selo pequeno (pontos, BOT...). O texto se ajusta ao fundo.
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
    final frente = corTextoSobre(cor);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 15, color: frente),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                texto,
                maxLines: 1,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: 0.4,
                  color: frente,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
