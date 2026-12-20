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
/// Revisão de identidade (2026-12-20, pedido do Cainã): tirar a cara
/// genérica de app feito por IA — nada de degradê de fundo, brilho,
/// estrelinhas, tudo pílula e arredondado igual, título em fonte padrão
/// pesada com sombra. A linguagem passa a ser a do missal e da ficha:
/// cor chapada com grão fino, arco fino único, título serifado
/// (ShemaSerif), card quase reto com lombada na cor do tempo e filete
/// interno, botão reto com sombra dura curta e resposta ao toque.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class ShemaColors {
  /// Fundo base: quase preto azul-noite.
  static const noite = Color(0xFF0D0F16);

  /// Fundo quente, para degradês e sombras de cor.
  static const noiteQuente = Color(0xFF1B1220);

  /// Superfície de card escuro.
  static const superficie = Color(0xFF1E1B29);

  /// Superfície um degrau acima (selecionado, diálogo, snackbar).
  static const superficieAlta = Color(0xFF2C2639);

  static const dourado = Color(0xFFE8B84B);
  static const douradoClaro = Color(0xFFF6D47C);
  static const tijolo = Color(0xFFDE6A4E);
  static const azul = Color(0xFF6FA3D8);
  static const oliva = Color(0xFFA8C686);
  static const vinho = Color(0xFFD07A8C);
  static const terracota = Color(0xFFE59A63);
  static const ceu = Color(0xFF8FB8DD);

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
    acento: Color(0xFF9B7ED9),
    acentoClaro: Color(0xFFC9B3F2),
    ceu: Color(0xFF2E2148),
    colina: Color(0xFF241536),
    motivo: MotivoLiturgico.velas,
  );

  static const roxaDeserto = PaletaLiturgica(
    nomeCor: 'Roxo',
    acento: Color(0xFF9B7ED9),
    acentoClaro: Color(0xFFC9B3F2),
    ceu: Color(0xFF33203F),
    colina: Color(0xFF3A2418),
    motivo: MotivoLiturgico.deserto,
  );

  static const rosa = PaletaLiturgica(
    nomeCor: 'Rosa',
    acento: Color(0xFFE8A0BF),
    acentoClaro: Color(0xFFF6C9DA),
    ceu: Color(0xFF40263A),
    colina: Color(0xFF331A2E),
    motivo: MotivoLiturgico.velas,
  );

  static const verde = PaletaLiturgica(
    nomeCor: 'Verde',
    acento: Color(0xFF8FCB7A),
    acentoClaro: Color(0xFFBFE3AC),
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
    acento: Color(0xFFE86A5A),
    acentoClaro: Color(0xFFF2A196),
    ceu: Color(0xFF46201E),
    colina: Color(0xFF331416),
    motivo: MotivoLiturgico.chamas,
  );

  static const vermelhaCruz = PaletaLiturgica(
    nomeCor: 'Vermelho',
    acento: Color(0xFFE86A5A),
    acentoClaro: Color(0xFFF2A196),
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
    acento: Color(0xFF9FC2E8),
    acentoClaro: Color(0xFFCFE3F7),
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
    'Branco' when tempo == 'Tempo do Natal' =>
      PaletaLiturgica.brancaEstrela,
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
        textStyle: const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ShemaColors.superficie,
      hintStyle: const TextStyle(color: ShemaColors.areia),
      labelStyle: const TextStyle(color: ShemaColors.areia),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: paleta.borda, width: 1.6),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: paleta.borda, width: 1.6),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(
          color: paleta.acentoClaro,
          width: 2.2,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: ShemaColors.superficie,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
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
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: paleta.borda, width: 1.4),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: paleta.acento,
    ),
  );
}

/// Título na serifada da casa: é a voz do missal, não a fonte padrão
/// pesada de todo app. Sem sombra — o véu das ilustrações e a cor
/// chapada do fundo já dão o contraste.
TextStyle estiloTitulo(double tamanho, {Color cor = ShemaColors.marfim}) =>
    TextStyle(
      fontFamily: 'ShemaSerif',
      fontSize: tamanho,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
      color: cor,
      height: 1.08,
    );

/// Rótulo curto de seção: caixa alta espaçada com filete, como cabeçalho
/// de página de missal. Usar pouco — nunca sobre todo título.
TextStyle estiloRotulo({Color cor = ShemaColors.areia}) => TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 2.2,
      color: cor,
    );

/// Card da casa, linguagem de ficha e missal: quase reto, lombada na
/// cor do tempo à esquerda, filete interno fino e sombra dura curta.
/// Nada de canto gigante igual em tudo nem brilho.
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
    final raio = BorderRadius.circular(6);
    final card = Container(
      decoration: BoxDecoration(
        color: Color.lerp(cor, paleta.ceu, 0.14)!,
        borderRadius: raio,
        border: Border.all(color: paleta.borda.withValues(alpha: 0.85), width: 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0xFF000000), offset: Offset(3, 3), blurRadius: 0),
        ],
      ),
      child: ClipRRect(
        borderRadius: raio,
        child: Stack(
          children: [
            // Lombada: faixa da cor do tempo, borda da ficha.
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 5,
              child: ColoredBox(
                color: paleta.acento.withValues(alpha: 0.9),
              ),
            ),
            LayoutBuilder(
              builder: (context, limites) {
                final conteudo = Padding(
                  padding: padding.copyWith(left: padding.left + 8),
                  child: child,
                );
                // Card esticado pela grade: conteúdo ocupa a altura
                // toda e centra. Card de rolagem: altura do conteúdo.
                return limites.hasBoundedHeight
                    ? SizedBox(height: limites.maxHeight, child: conteudo)
                    : conteudo;
              },
            ),
            // Filete interno, o segundo traço da moldura do missal.
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(9, 4, 4, 4),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: paleta.borda.withValues(alpha: 0.28),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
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

/// Medalhão de área em arco de ícone: a forma é a assinatura, então o
/// símbolo fica sozinho, sem halo nem sombra decorando.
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
    final fundo = Color.lerp(cor, ShemaColors.noite, 0.5)!;
    return Container(
      width: tamanho,
      height: tamanho * 1.14,
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(tamanho * 0.5),
          bottom: Radius.circular(4),
        ),
        border: Border.all(
          color: TemaLiturgicoScope.de(context).borda,
          width: 1.6,
        ),
      ),
      child: Icon(icone, size: tamanho * 0.44, color: corTextoSobre(fundo)),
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
    final fundo = Color.lerp(widget.cor, ShemaColors.noite, 0.22)!;
    final frente = corTextoSobre(fundo);
    final raio = BorderRadius.circular(6);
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
            onTapDown: ativo ? (_) => setState(() => _pressionado = true) : null,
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
                  color: TemaLiturgicoScope.de(context).borda,
                  width: 1.8,
                ),
                boxShadow: _pressionado
                    ? const []
                    : const [
                        BoxShadow(
                          color: Color(0xFF000000),
                          offset: Offset(3, 3),
                          blurRadius: 0,
                        ),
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

/// Símbolo do Shemá: sol nascente dourado com cruz vazada sobre o
/// horizonte, desenhado para brilhar sobre a noite. Vetor original.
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
    final centro = Offset(size.width / 2, size.height * 0.72);
    final raio = size.width * 0.30;

    // Halo fino ao redor do sol.
    canvas.drawCircle(
      centro,
      raio * 1.34,
      Paint()
        ..color = ShemaColors.douradoClaro.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.014,
    );

    // Raios curtos e grossos.
    final raioPaint = Paint()
      ..color = corSol
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i <= 6; i++) {
      final ang = math.pi + (math.pi * i / 6);
      final p1 = centro + Offset(math.cos(ang), math.sin(ang)) * (raio * 1.18);
      final p2 = centro + Offset(math.cos(ang), math.sin(ang)) * (raio * 1.52);
      canvas.drawLine(p1, p2, raioPaint);
    }

    // Disco do sol com anel claro.
    canvas.drawCircle(
      centro,
      raio + size.width * 0.018,
      Paint()..color = ShemaColors.douradoClaro,
    );
    canvas.drawCircle(centro, raio, Paint()..color = corSol);

    // Cruz vazada: negativo da noite com contorno de tinta.
    final cruz = Path();
    final cw = raio * 0.20;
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
    canvas.drawPath(cruz, Paint()..color = ShemaColors.noite);
    canvas.drawPath(
      cruz,
      Paint()
        ..color = ShemaColors.tinta
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.016
        ..strokeJoin = StrokeJoin.round,
    );

    // Horizonte / mesa em dourado claro.
    final horizonte = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.04,
        centro.dy + raio * 0.62,
        size.width * 0.92,
        size.height * 0.075,
      ),
      Radius.circular(size.height * 0.04),
    );
    canvas.drawRRect(horizonte, Paint()..color = ShemaColors.douradoClaro);
  }

  @override
  bool shouldRepaint(_SimboloPainter old) => old.corSol != corSol;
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
    // Noite chapada tingida pela cor do tempo. Sem degradê nem brilho:
    // a textura é o grão fino do papel, como página de missal.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Color.lerp(corCeu, ShemaColors.noite, 0.62)!,
    );
    final grao = Paint()
      ..color = ShemaColors.marfim.withValues(alpha: 0.045);
    final rnd = math.Random(11);
    for (var i = 0; i < 260; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          rnd.nextDouble() * size.width,
          rnd.nextDouble() * size.height,
          1.4,
          1.4,
        ),
        grao,
      );
    }

    // Arco fino único, moldura de ícone atrás do conteúdo.
    final arco = Paint()
      ..color = paleta.acento.withValues(alpha: 0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    const recuo = 16.0;
    final caminho = Path()
      ..moveTo(recuo, size.height)
      ..lineTo(recuo, size.height * 0.30)
      ..arcToPoint(
        Offset(size.width - recuo, size.height * 0.30),
        radius: Radius.circular(size.width / 2 - recuo),
      )
      ..lineTo(size.width - recuo, size.height);
    canvas.drawPath(caminho, arco);

    // Linha do horizonte: um filete reto embaixo, sem colinas.
    canvas.drawLine(
      Offset(0, size.height * 0.965),
      Offset(size.width, size.height * 0.965),
      Paint()
        ..color = paleta.borda.withValues(alpha: 0.4)
        ..strokeWidth = 1.2,
    );
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = const Color(0x8CFFFFFF),
    );
    _motivo(canvas, size);
    canvas.restore();
  }

  /// Decoração vetorial discreta do tempo, atrás do conteúdo.
  void _motivo(Canvas canvas, Size size) {
    final acento = Paint()
      ..color = paleta.acento.withValues(alpha: 0.55)
      ..strokeCap = StrokeCap.round;
    final claro = Paint()
      ..color = paleta.acentoClaro.withValues(alpha: 0.8)
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    switch (paleta.motivo) {
      case MotivoLiturgico.velas:
        for (var i = 0; i < 2; i++) {
          final x = w * (i == 0 ? 0.055 : 0.945);
          final topo = h * 0.945;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 4, topo, 8, h * 0.04),
              const Radius.circular(4),
            ),
            Paint()..color = ShemaColors.marfim.withValues(alpha: 0.55),
          );
          final chama = Path()
            ..moveTo(x, topo - 18)
            ..quadraticBezierTo(x + 8, topo - 6, x, topo - 2)
            ..quadraticBezierTo(x - 8, topo - 6, x, topo - 18);
          canvas.drawPath(chama, claro);
        }
      case MotivoLiturgico.estrela:
        final c = Offset(w * 0.5, h * 0.13);
        for (var i = 0; i < 8; i++) {
          final ang = i * math.pi / 4;
          final r = i.isEven ? 34.0 : 18.0;
          canvas.drawLine(
            c + Offset(math.cos(ang), math.sin(ang)) * 8,
            c + Offset(math.cos(ang), math.sin(ang)) * r,
            claro..strokeWidth = 3,
          );
        }
        canvas.drawCircle(c, 7, claro);
        canvas.drawLine(
          Offset(w * 0.5, h * 0.13 + 38),
          Offset(w * 0.5, h * 0.30),
          acento..strokeWidth = 2,
        );
      case MotivoLiturgico.deserto:
        for (var i = 0; i < 3; i++) {
          final y = h * (0.90 + i * 0.03);
          final duna = Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(w * 0.35, y - 26 - i * 6, w, y - 8)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close();
          canvas.drawPath(
            duna,
            Paint()
              ..color = Color.lerp(
                paleta.colina,
                const Color(0xFF8A5A33),
                0.25 + i * 0.15,
              )!.withValues(alpha: 0.75),
          );
        }
        final cx = w * 0.82;
        final cy = h * 0.80;
        canvas.drawLine(
          Offset(cx, cy - 42),
          Offset(cx, cy + 22),
          acento..strokeWidth = 5,
        );
        canvas.drawLine(
          Offset(cx - 20, cy - 22),
          Offset(cx + 20, cy - 22),
          acento..strokeWidth = 5,
        );
      case MotivoLiturgico.cruz:
        final cx = w * 0.5;
        final cy = h * 0.16;
        canvas.drawLine(
          Offset(cx, cy - 44),
          Offset(cx, cy + 44),
          acento..strokeWidth = 7,
        );
        canvas.drawLine(
          Offset(cx - 30, cy - 18),
          Offset(cx + 30, cy - 18),
          acento..strokeWidth = 7,
        );
      case MotivoLiturgico.solNascente:
        final c = Offset(w * 0.5, h * 0.96);
        for (var i = 0; i <= 8; i++) {
          final ang = math.pi + i * math.pi / 8;
          canvas.drawLine(
            c + Offset(math.cos(ang), math.sin(ang)) * 52,
            c + Offset(math.cos(ang), math.sin(ang)) * 86,
            claro..strokeWidth = 4,
          );
        }
        canvas.drawCircle(c, 46, claro);
      case MotivoLiturgico.chamas:
        for (var i = 0; i < 7; i++) {
          final x = w * (0.12 + i * 0.13);
          final y = h * (0.10 + (i.isEven ? 0.025 : 0));
          final chama = Path()
            ..moveTo(x, y - 22)
            ..quadraticBezierTo(x + 13, y - 4, x, y + 10)
            ..quadraticBezierTo(x - 13, y - 4, x, y - 22);
          canvas.drawPath(chama, i.isEven ? claro : acento);
        }
      case MotivoLiturgico.oliveira:
        for (final lado in [-1.0, 1.0]) {
          final base = Offset(w * 0.5 + lado * w * 0.34, h * 0.98);
          final topo = Offset(w * 0.5 + lado * w * 0.42, h * 0.78);
          canvas.drawLine(base, topo, acento..strokeWidth = 3);
          for (var i = 0; i < 6; i++) {
            final t = i / 5;
            final p = Offset.lerp(base, topo, t)!;
            canvas.drawOval(
              Rect.fromCenter(
                center: p + Offset(lado * 12, -4),
                width: 26,
                height: 11,
              ),
              Paint()..color = paleta.acento.withValues(alpha: 0.5),
            );
          }
        }
      case MotivoLiturgico.halos:
        for (var i = 0; i < 5; i++) {
          final c = Offset(w * (0.14 + i * 0.18), h * (0.10 + (i % 2) * 0.035));
          canvas.drawCircle(
            c,
            17,
            Paint()
              ..color = paleta.acentoClaro.withValues(alpha: 0.75)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
        }
      case MotivoLiturgico.mariano:
        final c = Offset(w * 0.5, h * 0.14);
        canvas.drawCircle(
          c,
          34,
          Paint()
            ..color = paleta.acentoClaro.withValues(alpha: 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
        for (var i = 0; i < 12; i++) {
          final ang = i * math.pi / 6;
          canvas.drawCircle(
            c + Offset(math.cos(ang), math.sin(ang)) * 48,
            3.5,
            claro,
          );
        }
      case MotivoLiturgico.nenhum:
        break;
    }
  }

  @override
  bool shouldRepaint(_FundoPainter old) =>
      old.corCeu != corCeu || old.paleta != paleta;
}

/// Ilustração serena em **tela inteira**: abertura, capa de área, tempo
/// litúrgico, recolhimento e celebração. A imagem cobre tudo; o véu
/// escuro em cima e embaixo garante o texto legível sem card por cima.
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
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          caminho,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.3),
          errorBuilder: (_, _, _) => const ColoredBox(
            color: ShemaColors.noite,
            child: Center(child: SimboloShema(tamanho: 180)),
          ),
        ),
        // Véu da noite: escurece as pontas, deixa o símbolo respirar.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x590D0F16),
                Color(0x000D0F16),
                Color(0x000D0F16),
                Color(0x8C0D0F16),
                Color(0xF20D0F16),
              ],
              stops: [0, 0.22, 0.45, 0.62, 1],
            ),
          ),
        ),
        SafeArea(child: child),
      ],
    );
  }
}

/// Cabeçalho de página interna: voltar, título serifado e o filete do
/// missal embaixo, com o trecho curto na cor do tempo.
class Cabecalho extends StatelessWidget {
  const Cabecalho({super.key, required this.titulo, this.acao});

  final String titulo;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final paleta = TemaLiturgicoScope.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 2),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, size: 28),
                color: paleta.acentoClaro,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Text(
                  titulo,
                  style: estiloTitulo(25),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ?acao,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
          child: Stack(
            children: [
              Container(
                height: 1.2,
                color: paleta.borda.withValues(alpha: 0.45),
              ),
              Container(height: 2.6, width: 44, color: paleta.acento),
            ],
          ),
        ),
      ],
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
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: TemaLiturgicoScope.de(context).acentoClaro, width: 1.2),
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
