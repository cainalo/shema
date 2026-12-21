part of 'screens.dart';

// ---------------------------------------------------------------------------
// Orações e terço guiado
// ---------------------------------------------------------------------------

const _coresOracoes = <Color>[
  ShemaColors.dourado,
  ShemaColors.vinho,
  ShemaColors.ceu,
  ShemaColors.oliva,
  ShemaColors.tijolo,
  ShemaColors.terracota,
];

/// Grade que cabe inteira na caixa, sem rolagem e sem fileira
/// escondida: a proporção da célula nasce do espaço real.
class _GradeAjustada extends StatelessWidget {
  const _GradeAjustada({required this.colunas, required this.children});

  final int colunas;
  final List<Widget> children;
  static const double espaco = 10;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final fileiras = (children.length / colunas).ceil();
        final largura = (limites.maxWidth - espaco * (colunas - 1)) / colunas;
        final altura = limites.hasBoundedHeight
            ? (limites.maxHeight - espaco * (fileiras - 1)) / fileiras
            : largura;
        return GridView.count(
          crossAxisCount: colunas,
          mainAxisSpacing: espaco,
          crossAxisSpacing: espaco,
          childAspectRatio: altura <= 0 ? 1 : largura / altura,
          physics: const NeverScrollableScrollPhysics(),
          children: children,
        );
      },
    );
  }
}

class OracoesScreen extends StatefulWidget {
  const OracoesScreen({super.key, required this.store, this.agora, this.voz});

  final ShemaStore store;
  final DateTime? agora;
  final VozLeitura? voz;

  @override
  State<OracoesScreen> createState() => _OracoesScreenState();
}

class _OracoesScreenState extends State<OracoesScreen> {
  int _pagina = 0;
  static const _porPagina = 6;

  VozLeitura get _voz => widget.voz ?? VozLeituraAparelho();

  @override
  Widget build(BuildContext context) {
    final conjunto = misteriosDoDia(widget.agora ?? DateTime.now());
    final paginas = (oracoesConhecidas.length / _porPagina).ceil();
    final visiveis = oracoesConhecidas
        .skip(_pagina * _porPagina)
        .take(_porPagina)
        .toList();
    final deitado = MediaQuery.sizeOf(context).height < 520;

    Widget grade() => _GradeAjustada(
      colunas: deitado ? 3 : 2,
      children: [
        for (var i = 0; i < visiveis.length; i++)
          _CardOracao(
            oracao: visiveis[i],
            cor:
                _coresOracoes[(_pagina * _porPagina + i) %
                    _coresOracoes.length],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => OracaoScreen(
                  store: widget.store,
                  oracao: visiveis[i],
                  voz: _voz,
                ),
              ),
            ),
          ),
      ],
    );

    Widget paginacao() => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left, size: 30),
          tooltip: 'Orações anteriores',
          onPressed: _pagina == 0 ? null : () => setState(() => _pagina--),
        ),
        for (var i = 0; i < paginas; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _pagina ? 22 : 9,
            height: 9,
            decoration: BoxDecoration(
              color: i == _pagina
                  ? ShemaColors.dourado
                  : ShemaColors.marfim.withValues(alpha: .4),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        IconButton(
          icon: const Icon(Icons.chevron_right, size: 30),
          tooltip: 'Mais orações',
          onPressed: _pagina >= paginas - 1
              ? null
              : () => setState(() => _pagina++),
        ),
      ],
    );

    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            8,
            18,
            deitado ? 66 : folgaBarraInferior,
          ),
          child: Column(
            children: [
              Cabecalho(
                titulo: 'Orações',
                acao: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.record_voice_over, size: 27),
                      tooltip: 'Vozes',
                      color: ShemaColors.douradoClaro,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              VozesScreen(store: widget.store, voz: _voz),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: deitado
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 4,
                            child: _HeroiTerco(
                              store: widget.store,
                              conjunto: conjunto,
                              voz: _voz,
                              deitado: true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [
                                Expanded(child: grade()),
                                paginacao(),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _HeroiTerco(
                            store: widget.store,
                            conjunto: conjunto,
                            voz: _voz,
                            deitado: false,
                          ),
                          const SizedBox(height: 12),
                          Expanded(child: grade()),
                          paginacao(),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroiTerco extends StatelessWidget {
  const _HeroiTerco({
    required this.store,
    required this.conjunto,
    required this.voz,
    required this.deitado,
  });

  final ShemaStore store;
  final ConjuntoMisterios conjunto;
  final VozLeitura voz;
  final bool deitado;

  @override
  Widget build(BuildContext context) {
    final continuar = store.perfil.tercoPasso > 0;
    return ShemaCard(
      cor: ShemaColors.pastelVinho,
      padding: EdgeInsets.all(deitado ? 14 : 16),
      child: deitado
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AvatarJogador(
                  estilo: store.perfil.estilo.copyWith(
                    personagem: 'peregrina',
                    cor: 2,
                    roupa: 1,
                    acessorio: 'terco',
                    moldura: 'contas',
                  ),
                  tamanho: 92,
                  animado: true,
                ),
                const SizedBox(height: 8),
                Text(
                  'Terço guiado',
                  style: estiloTitulo(27),
                  textAlign: TextAlign.center,
                ),
                Text(
                  conjunto.titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: ShemaColors.douradoClaro,
                  ),
                ),
                const SizedBox(height: 12),
                BotaoPrincipal(
                  texto: continuar ? 'Continuar' : 'Começar',
                  icone: Icons.play_arrow,
                  cor: ShemaColors.vinho,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TercoInicioScreen(store: store, voz: voz),
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                AvatarJogador(
                  estilo: store.perfil.estilo.copyWith(
                    personagem: 'peregrina',
                    cor: 2,
                    roupa: 1,
                    acessorio: 'terco',
                    moldura: 'contas',
                  ),
                  tamanho: 104,
                  animado: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Terço guiado', style: estiloTitulo(28)),
                      const SizedBox(height: 2),
                      Text(
                        conjunto.titulo,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ShemaColors.douradoClaro,
                        ),
                      ),
                      const SizedBox(height: 12),
                      BotaoPrincipal(
                        texto: continuar ? 'Continuar' : 'Começar',
                        icone: Icons.play_arrow,
                        cor: ShemaColors.vinho,
                        altura: 52,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                TercoInicioScreen(store: store, voz: voz),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _CardOracao extends StatelessWidget {
  const _CardOracao({
    required this.oracao,
    required this.cor,
    required this.onTap,
  });

  final Oracao oracao;
  final Color cor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ShemaCard(
      cor: Color.lerp(ShemaColors.superficie, cor, .34)!,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, limites) {
          final compacto = limites.maxHeight < 112;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SimboloOracao(
                simbolo: oracao.simbolo,
                cor: cor,
                tamanho: compacto ? 27 : 46,
              ),
              SizedBox(height: compacto ? 3 : 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  oracao.titulo,
                  maxLines: 1,
                  style: estiloTitulo(compacto ? 16 : 19),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  oracao.tituloLatim,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: compacto ? 12 : 14,
                    fontWeight: FontWeight.w800,
                    color: Color.lerp(cor, ShemaColors.marfim, .35),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Símbolo vetorial original de cada oração.
class SimboloOracao extends StatelessWidget {
  const SimboloOracao({
    super.key,
    required this.simbolo,
    required this.cor,
    this.tamanho = 48,
  });

  final String simbolo;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: tamanho,
    height: tamanho,
    child: CustomPaint(painter: _SimboloOracaoPainter(simbolo, cor)),
  );
}

class _SimboloOracaoPainter extends CustomPainter {
  _SimboloOracaoPainter(this.simbolo, this.cor);

  final String simbolo;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final cheio = Paint()..color = cor;
    final traco = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final centro = Offset(s / 2, s / 2);

    switch (simbolo) {
      case 'cruz':
        canvas.drawLine(
          Offset(s * .5, s * .08),
          Offset(s * .5, s * .92),
          traco,
        );
        canvas.drawLine(
          Offset(s * .26, s * .34),
          Offset(s * .74, s * .34),
          traco,
        );
      case 'pao':
        canvas.drawOval(
          Rect.fromCenter(center: centro, width: s * .82, height: s * .52),
          cheio,
        );
        for (var i = -1; i <= 1; i++) {
          canvas.drawLine(
            Offset(s * (.5 + i * .18), s * .38),
            Offset(s * (.42 + i * .18), s * .58),
            Paint()
              ..color = ShemaColors.tinta.withValues(alpha: .55)
              ..strokeWidth = s * .055
              ..strokeCap = StrokeCap.round,
          );
        }
      case 'estrela':
        _estrela(canvas, centro, s * .44, cheio);
      case 'sol':
        for (var i = 0; i < 8; i++) {
          final ang = i * math.pi / 4;
          canvas.drawLine(
            centro + Offset(math.cos(ang), math.sin(ang)) * s * .30,
            centro + Offset(math.cos(ang), math.sin(ang)) * s * .46,
            traco,
          );
        }
        canvas.drawCircle(centro, s * .25, cheio);
      case 'chama':
        final chama = Path()
          ..moveTo(s * .5, s * .04)
          ..cubicTo(s * .72, s * .30, s * .78, s * .52, s * .66, s * .74)
          ..cubicTo(s * .58, s * .88, s * .42, s * .88, s * .34, s * .74)
          ..cubicTo(s * .22, s * .52, s * .30, s * .28, s * .5, s * .04)
          ..close();
        canvas.drawPath(chama, cheio);
        canvas.drawCircle(
          Offset(s * .5, s * .68),
          s * .12,
          Paint()..color = ShemaColors.marfim,
        );
      case 'coroa':
        final coroa = Path()
          ..moveTo(s * .12, s * .76)
          ..lineTo(s * .18, s * .30)
          ..lineTo(s * .38, s * .52)
          ..lineTo(s * .5, s * .18)
          ..lineTo(s * .62, s * .52)
          ..lineTo(s * .82, s * .30)
          ..lineTo(s * .88, s * .76)
          ..close();
        canvas.drawPath(coroa, cheio);
        canvas.drawLine(
          Offset(s * .14, s * .86),
          Offset(s * .86, s * .86),
          traco,
        );
      case 'asa':
        for (final lado in [-1.0, 1.0]) {
          final asa = Path()
            ..moveTo(s * .5, s * .72)
            ..quadraticBezierTo(
              s * (.5 + lado * .48),
              s * .08,
              s * (.5 + lado * .40),
              s * .66,
            )
            ..quadraticBezierTo(
              s * (.5 + lado * .18),
              s * .84,
              s * .5,
              s * .72,
            );
          canvas.drawPath(asa, cheio);
        }
      case 'pomba':
        // Asa erguida, corpo e cabeça: pomba descendo.
        final asa = Path()
          ..moveTo(s * .42, s * .58)
          ..quadraticBezierTo(s * .30, s * .18, s * .62, s * .06)
          ..quadraticBezierTo(s * .58, s * .34, s * .66, s * .52)
          ..quadraticBezierTo(s * .52, s * .62, s * .42, s * .58)
          ..close();
        canvas.drawPath(asa, cheio);
        final corpo = Path()
          ..moveTo(s * .14, s * .72)
          ..quadraticBezierTo(s * .34, s * .46, s * .62, s * .50)
          ..quadraticBezierTo(s * .86, s * .54, s * .84, s * .68)
          ..quadraticBezierTo(s * .66, s * .90, s * .36, s * .88)
          ..quadraticBezierTo(s * .16, s * .86, s * .14, s * .72)
          ..close();
        canvas.drawPath(corpo, cheio);
        canvas.drawCircle(Offset(s * .76, s * .48), s * .13, cheio);
        canvas.drawCircle(
          Offset(s * .79, s * .46),
          s * .035,
          Paint()..color = ShemaColors.tinta,
        );
        final bico = Path()
          ..moveTo(s * .87, s * .48)
          ..lineTo(s * .98, s * .53)
          ..lineTo(s * .87, s * .58)
          ..close();
        canvas.drawPath(bico, Paint()..color = ShemaColors.dourado);
        canvas.drawLine(
          Offset(s * .30, s * .88),
          Offset(s * .20, s * .98),
          Paint()
            ..color = ShemaColors.oliva
            ..strokeWidth = s * .06
            ..strokeCap = StrokeCap.round,
        );
      case 'calice':
        final taca = Path()
          ..moveTo(s * .20, s * .16)
          ..lineTo(s * .80, s * .16)
          ..quadraticBezierTo(s * .78, s * .52, s * .5, s * .56)
          ..quadraticBezierTo(s * .22, s * .52, s * .20, s * .16)
          ..close();
        canvas.drawPath(taca, cheio);
        canvas.drawLine(
          Offset(s * .5, s * .56),
          Offset(s * .5, s * .84),
          traco,
        );
        canvas.drawLine(
          Offset(s * .28, s * .90),
          Offset(s * .72, s * .90),
          traco,
        );
      case 'flor':
        for (var i = 0; i < 5; i++) {
          final ang = i * math.pi * 2 / 5 - math.pi / 2;
          canvas.drawCircle(
            centro + Offset(math.cos(ang), math.sin(ang)) * s * .24,
            s * .19,
            cheio,
          );
        }
        canvas.drawCircle(centro, s * .15, Paint()..color = ShemaColors.marfim);
      case 'coracao':
        final coracao = Path()
          ..moveTo(s * .5, s * .90)
          ..cubicTo(s * .08, s * .62, s * .14, s * .18, s * .36, s * .18)
          ..cubicTo(s * .46, s * .18, s * .5, s * .26, s * .5, s * .34)
          ..cubicTo(s * .5, s * .26, s * .54, s * .18, s * .64, s * .18)
          ..cubicTo(s * .86, s * .18, s * .92, s * .62, s * .5, s * .90)
          ..close();
        canvas.drawPath(coracao, cheio);
      default:
        canvas.drawCircle(centro, s * .34, cheio);
    }
  }

  void _estrela(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final ang = -math.pi / 2 + i * math.pi / 5;
      final rr = i.isEven ? r : r * .45;
      final ponto = c + Offset(math.cos(ang), math.sin(ang)) * rr;
      i == 0
          ? path.moveTo(ponto.dx, ponto.dy)
          : path.lineTo(ponto.dx, ponto.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SimboloOracaoPainter old) =>
      old.simbolo != simbolo || old.cor != cor;
}

class _SegmentoIdioma extends StatelessWidget {
  const _SegmentoIdioma({
    required this.idioma,
    required this.aoMudar,
    this.compacto = false,
  });

  final IdiomaOracao idioma;
  final ValueChanged<IdiomaOracao> aoMudar;

  /// Versão menor para caber embaixo, junto dos outros botões
  /// do terço, sem roubar espaço da volta das contas.
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    return Vidro(
      raio: BorderRadius.circular(999),
      padding: EdgeInsets.all(compacto ? 3 : 4),
      elevacao: .7,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final opcao in IdiomaOracao.values)
            GestureDetector(
              onTap: () => aoMudar(opcao),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: compacto ? 11 : 16,
                  vertical: compacto ? 6 : 8,
                ),
                decoration: BoxDecoration(
                  color: idioma == opcao
                      ? ShemaColors.dourado
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: idioma == opcao
                      ? [
                          BoxShadow(
                            color: ShemaColors.dourado.withValues(alpha: .55),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : const [],
                ),
                child: Text(
                  opcao.rotulo,
                  style: TextStyle(
                    fontSize: compacto ? 13.5 : null,
                    fontWeight: FontWeight.w900,
                    color: idioma == opcao
                        ? ShemaColors.tinta
                        : ShemaColors.marfim,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<bool> _falarTexto(
  BuildContext context, {
  required ShemaStore store,
  required VozLeitura voz,
  required String texto,
  required IdiomaOracao idioma,
  String? oracaoId,
}) async {
  if (!store.perfil.somLigado) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('O som está desligado.')));
    return false;
  }
  final ok = await voz.falar(
    texto: texto,
    idioma: idioma,
    perfil: perfilVozPorId(store.perfil.vozPerfil),
    vozAparelho: store.perfil.vozAparelho,
    oracaoId: oracaoId,
  );
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voz não disponível neste aparelho.')),
    );
  }
  return ok;
}

class OracaoScreen extends StatefulWidget {
  const OracaoScreen({
    super.key,
    required this.store,
    required this.oracao,
    this.voz,
    this.idiomaInicial = IdiomaOracao.portugues,
  });

  final ShemaStore store;
  final Oracao oracao;
  final VozLeitura? voz;
  final IdiomaOracao idiomaInicial;

  @override
  State<OracaoScreen> createState() => _OracaoScreenState();
}

class _OracaoScreenState extends State<OracaoScreen> {
  late IdiomaOracao _idioma = widget.idiomaInicial;
  int _parte = 0;
  bool _falando = false;

  VozLeitura get _voz => widget.voz ?? VozLeituraAparelho();

  @override
  void dispose() {
    unawaited(_voz.parar());
    super.dispose();
  }

  Future<void> _ouvir(IdiomaOracao idioma) async {
    if (_falando) {
      await _voz.parar();
      if (mounted) setState(() => _falando = false);
      return;
    }
    final ok = await _falarTexto(
      context,
      store: widget.store,
      voz: _voz,
      texto: widget.oracao.textoEm(idioma),
      idioma: idioma,
      oracaoId: widget.oracao.id,
    );
    if (mounted) setState(() => _falando = ok);
  }

  int get _totalPartes {
    final pt = dividirOracao(widget.oracao.portugues).length;
    final la = dividirOracao(widget.oracao.latim).length;
    return pt > la ? pt : la;
  }

  Widget _texto(IdiomaOracao idioma, Color cor) {
    final partes = dividirOracao(widget.oracao.textoEm(idioma));
    final texto = partes[_parte.clamp(0, partes.length - 1)];
    return ShemaCard(
      cor: Color.lerp(ShemaColors.superficie, cor, .22)!,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SimboloOracao(
                simbolo: widget.oracao.simbolo,
                cor: cor,
                tamanho: 34,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.oracao.tituloEm(idioma),
                    maxLines: 1,
                    style: estiloTitulo(24),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: LayoutBuilder(
              builder: (context, limites) {
                // Fonte calculada pela área real: texto longo deitado
                // usa a largura toda em vez de encolher numa coluna.
                final estimada = math.sqrt(
                  limites.maxWidth *
                      limites.maxHeight /
                      math.max(1, texto.length) /
                      .78,
                );
                final fonte = estimada.clamp(12.5, 23.0);
                return Center(
                  child: Text(
                    texto,
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                      fontSize: fonte,
                      height: 1.42,
                      fontWeight: FontWeight.w600,
                      color: ShemaColors.marfim,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deitado = MediaQuery.sizeOf(context).height < 520;
    final cor =
        _coresOracoes[oracoesConhecidas.indexOf(widget.oracao) %
            _coresOracoes.length];
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, deitado ? 10 : 20),
          child: Column(
            children: [
              Cabecalho(
                titulo: widget.oracao.titulo,
                acao: AvatarJogador(
                  estilo: widget.store.perfil.estilo.copyWith(
                    personagem: perfilVozPorId(widget.store.perfil.vozPerfil)
                        .personagem,
                  ),
                  tamanho: 38,
                ),
              ),
              if (!deitado) ...[
                _SegmentoIdioma(
                  idioma: _idioma,
                  aoMudar: (idioma) async {
                    await _voz.parar();
                    if (mounted) {
                      setState(() {
                        _idioma = idioma;
                        _falando = false;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: deitado
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _texto(IdiomaOracao.portugues, cor)),
                          const SizedBox(width: 12),
                          Expanded(child: _texto(IdiomaOracao.latim, cor)),
                        ],
                      )
                    : _texto(_idioma, cor),
              ),
              const SizedBox(height: 12),
              if (_totalPartes > 1) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, size: 30),
                      tooltip: 'Parte anterior',
                      onPressed: _parte == 0
                          ? null
                          : () => setState(() => _parte--),
                    ),
                    Text(
                      'Parte ${_parte + 1} de $_totalPartes',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, size: 30),
                      tooltip: 'Próxima parte',
                      onPressed: _parte >= _totalPartes - 1
                          ? null
                          : () => setState(() => _parte++),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (deitado)
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: _falando ? 'Parar' : 'Ouvir em português',
                        icone: _falando ? Icons.stop : Icons.volume_up,
                        cor: ShemaColors.azul,
                        altura: 50,
                        onPressed: () => _ouvir(IdiomaOracao.portugues),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: _falando ? 'Parar' : 'Ouvir em latim',
                        icone: _falando ? Icons.stop : Icons.volume_up,
                        cor: ShemaColors.vinho,
                        altura: 50,
                        onPressed: () => _ouvir(IdiomaOracao.latim),
                      ),
                    ),
                  ],
                )
              else
                BotaoPrincipal(
                  texto: _falando ? 'Parar' : 'Ouvir',
                  icone: _falando ? Icons.stop : Icons.volume_up,
                  cor: ShemaColors.vinho,
                  onPressed: () => _ouvir(_idioma),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class VozesScreen extends StatefulWidget {
  const VozesScreen({super.key, required this.store, this.voz});

  final ShemaStore store;
  final VozLeitura? voz;

  @override
  State<VozesScreen> createState() => _VozesScreenState();
}

class _VozesScreenState extends State<VozesScreen> {
  late Future<List<VozDoAparelho>> _vozes;
  IdiomaOracao _idioma = IdiomaOracao.portugues;
  int _paginaVozes = 0;
  bool _falando = false;

  VozLeitura get _voz => widget.voz ?? VozLeituraAparelho();

  @override
  void initState() {
    super.initState();
    _vozes = _voz.vozes().then(vozesParaEscolha);
  }

  @override
  void dispose() {
    unawaited(_voz.parar());
    super.dispose();
  }

  Future<void> _exemplo() async {
    if (_falando) {
      await _voz.parar();
      if (mounted) setState(() => _falando = false);
      return;
    }
    final texto = _idioma == IdiomaOracao.latim
        ? oracaoAveMaria.latim
        : oracaoAveMaria.portugues;
    final ok = await _falarTexto(
      context,
      store: widget.store,
      voz: _voz,
      texto: texto,
      idioma: _idioma,
      oracaoId: oracaoAveMaria.id,
    );
    if (mounted) setState(() => _falando = ok);
  }

  Widget _perfis(bool deitado) {
    final selecionado = perfilVozPorId(widget.store.perfil.vozPerfil);
    return _GradeAjustada(
      colunas: 2,
      children: [
        for (final perfil in perfisVoz)
          ShemaCard(
            cor: perfil.id == selecionado.id
                ? Color.lerp(
                    ShemaColors.pastelDourado,
                    ShemaColors.dourado,
                    .38,
                  )!
                : ShemaColors.superficie,
            padding: const EdgeInsets.all(8),
            onTap: () async {
              await _voz.parar();
              if (!mounted) return;
              widget.store.perfil.vozPerfil = perfil.id;
              widget.store.atualizar();
              setState(() => _falando = false);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AvatarJogador(
                  estilo: widget.store.perfil.estilo.copyWith(
                    personagem: perfil.personagem,
                    acessorio: 'terco',
                    moldura: 'arco',
                  ),
                  tamanho: deitado ? 64 : 104,
                ),
                const SizedBox(height: 4),
                Text(
                  perfil.nome,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
                if (perfil.id == selecionado.id)
                  const Icon(Icons.check_circle, color: ShemaColors.dourado),
              ],
            ),
          ),
      ],
    );
  }

  Widget _vozesAparelho(bool deitado) {
    return FutureBuilder<List<VozDoAparelho>>(
      future: _vozes,
      builder: (context, snapshot) {
        final vozes = snapshot.data ?? const <VozDoAparelho>[];
        final opcoes = <VozDoAparelho>[
          const VozDoAparelho(nome: '', idioma: 'Automática'),
          ...vozes,
        ];
        const porPagina = 4;
        final paginas = (opcoes.length / porPagina).ceil();
        final pagina = _paginaVozes.clamp(0, paginas - 1);
        final visiveis = opcoes.skip(pagina * porPagina).take(porPagina);
        String rotuloAmigavel(VozDoAparelho voz) {
          if (voz.nome.isEmpty) return 'Automática';
          final idioma = voz.idioma.toLowerCase();
          final nomeIdioma = idioma.startsWith('pt')
              ? 'Português'
              : idioma.startsWith('la')
              ? 'Latim'
              : idioma.startsWith('it')
              ? 'Italiano'
              : idioma.startsWith('es')
              ? 'Espanhol'
              : voz.idioma;
          final numero =
              vozes
                  .where(
                    (v) =>
                        v.idioma.toLowerCase().split('-').first ==
                        idioma.split('-').first,
                  )
                  .toList()
                  .indexOf(voz) +
              1;
          return '$nomeIdioma $numero';
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Voz do aparelho',
              style: estiloTitulo(deitado ? 19 : 21),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final voz in visiveis)
                  ChoiceChip(
                    label: Text(
                      rotuloAmigavel(voz),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    selected: widget.store.perfil.vozAparelho == voz.nome,
                    backgroundColor: ShemaColors.superficie.withValues(
                      alpha: .72,
                    ),
                    selectedColor: Color.lerp(
                      ShemaColors.pastelDourado,
                      ShemaColors.dourado,
                      .42,
                    ),
                    side: BorderSide.none,
                    elevation: 3,
                    shadowColor: const Color(0x66000000),
                    labelStyle: const TextStyle(fontWeight: FontWeight.w800),
                    onSelected: (_) async {
                      await _voz.parar();
                      if (!mounted) return;
                      widget.store.perfil.vozAparelho = voz.nome;
                      widget.store.atualizar();
                      setState(() => _falando = false);
                    },
                  ),
              ],
            ),
            if (paginas > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: pagina == 0
                        ? null
                        : () => setState(() => _paginaVozes--),
                  ),
                  Text('${pagina + 1} de $paginas'),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: pagina >= paginas - 1
                        ? null
                        : () => setState(() => _paginaVozes++),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final deitado = MediaQuery.sizeOf(context).height < 520;
    final perfil = perfilVozPorId(widget.store.perfil.vozPerfil);
    final controles = Column(
      children: [
        _SegmentoIdioma(
          idioma: _idioma,
          aoMudar: (idioma) async {
            await _voz.parar();
            if (mounted) {
              setState(() {
                _idioma = idioma;
                _falando = false;
              });
            }
          },
        ),
        SizedBox(height: deitado ? 8 : 12),
        BotaoPrincipal(
          texto: _falando ? 'Parar' : 'Ouvir Ave Maria',
          icone: _falando ? Icons.stop : Icons.volume_up,
          cor: ShemaColors.vinho,
          altura: deitado ? 50 : 62,
          onPressed: _exemplo,
        ),
      ],
    );

    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, deitado ? 10 : 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Vozes'),
              Expanded(
                child: deitado
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              children: [
                                Expanded(child: _perfis(true)),
                                const SizedBox(height: 8),
                                controles,
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 4,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AvatarJogador(
                                  estilo: widget.store.perfil.estilo.copyWith(
                                    personagem: perfil.personagem,
                                    acessorio: 'terco',
                                    moldura: 'arco',
                                  ),
                                  tamanho: 96,
                                  animado: true,
                                ),
                                const SizedBox(height: 10),
                                _vozesAparelho(true),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          AvatarJogador(
                            estilo: widget.store.perfil.estilo.copyWith(
                              personagem: perfil.personagem,
                              acessorio: 'terco',
                              moldura: 'arco',
                            ),
                            tamanho: 112,
                            animado: true,
                          ),
                          const SizedBox(height: 10),
                          Expanded(child: _perfis(false)),
                          const SizedBox(height: 10),
                          _vozesAparelho(false),
                          const SizedBox(height: 10),
                          controles,
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Escolha da voz do terço: Serena ou Forte, as gravadas do app.
class _SegmentoVoz extends StatelessWidget {
  const _SegmentoVoz({required this.perfilId, required this.aoMudar});

  final String perfilId;
  final ValueChanged<PerfilVoz> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Vidro(
      raio: BorderRadius.circular(999),
      padding: const EdgeInsets.all(4),
      elevacao: .7,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 10, right: 2),
            child: Icon(
              Icons.record_voice_over,
              size: 20,
              color: ShemaColors.douradoClaro,
            ),
          ),
          for (final perfil in perfisVoz)
            GestureDetector(
              onTap: () => aoMudar(perfil),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: perfilId == perfil.id
                      ? ShemaColors.dourado
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: perfilId == perfil.id
                      ? [
                          BoxShadow(
                            color: ShemaColors.dourado.withValues(alpha: .55),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : const [],
                ),
                child: Text(
                  perfil.nome,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: perfilId == perfil.id
                        ? ShemaColors.tinta
                        : ShemaColors.marfim,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TercoInicioScreen extends StatefulWidget {
  const TercoInicioScreen({
    super.key,
    required this.store,
    this.agora,
    this.voz,
  });

  final ShemaStore store;
  final DateTime? agora;
  final VozLeitura? voz;

  @override
  State<TercoInicioScreen> createState() => _TercoInicioScreenState();
}

class _TercoInicioScreenState extends State<TercoInicioScreen> {
  late ConjuntoMisterios _conjunto;
  late IdiomaOracao _idioma;
  late bool _vozAutomatica;
  late String _vozPerfilId;

  VozLeitura get _voz => widget.voz ?? VozLeituraAparelho();

  @override
  void initState() {
    super.initState();
    final perfil = widget.store.perfil;
    _conjunto = perfil.tercoPasso > 0 && perfil.tercoConjunto.isNotEmpty
        ? conjuntoMisteriosPorId(perfil.tercoConjunto)
        : misteriosDoDia(widget.agora ?? DateTime.now());
    _idioma = perfil.tercoIdioma == 'latim'
        ? IdiomaOracao.latim
        : IdiomaOracao.portugues;
    _vozAutomatica = perfil.vozAutomaticaTerco;
    _vozPerfilId = perfilVozPorId(perfil.vozPerfil).id;
  }

  void _comecar({required bool continuar}) {
    final perfil = widget.store.perfil;
    perfil.tercoConjunto = _conjunto.id;
    perfil.tercoIdioma = _idioma.name;
    perfil.vozAutomaticaTerco = _vozAutomatica;
    if (!continuar) perfil.tercoPasso = 0;
    widget.store.atualizar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TercoScreen(
          store: widget.store,
          conjunto: _conjunto,
          idioma: _idioma,
          passoInicial: continuar ? perfil.tercoPasso : 0,
          voz: _voz,
        ),
      ),
    );
  }

  Widget _conjuntos(bool deitado) {
    return _GradeAjustada(
      colunas: 2,
      children: [
        for (final conjunto in ConjuntoMisterios.values)
          ShemaCard(
            cor: conjunto == _conjunto
                ? Color.lerp(ShemaColors.pastelVinho, ShemaColors.vinho, .36)!
                : ShemaColors.superficie,
            padding: const EdgeInsets.all(10),
            onTap: () => setState(() => _conjunto = conjunto),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SimboloOracao(
                  simbolo: switch (conjunto) {
                    ConjuntoMisterios.gozosos => 'flor',
                    ConjuntoMisterios.luminosos => 'sol',
                    ConjuntoMisterios.dolorosos => 'cruz',
                    ConjuntoMisterios.gloriosos => 'coroa',
                  },
                  cor: conjunto == _conjunto
                      ? ShemaColors.douradoClaro
                      : ShemaColors.dourado,
                  tamanho: deitado ? 34 : 44,
                ),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    conjunto.titulo,
                    maxLines: 1,
                    style: estiloTitulo(deitado ? 17 : 19),
                  ),
                ),
                Text(
                  conjunto.dias,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final deitado = MediaQuery.sizeOf(context).height < 520;
    final continuar =
        widget.store.perfil.tercoPasso > 0 &&
        conjuntoMisteriosPorId(widget.store.perfil.tercoConjunto) == _conjunto;
    final controles = Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SegmentoIdioma(
                idioma: _idioma,
                aoMudar: (idioma) async {
                  await _voz.parar();
                  if (mounted) {
                    setState(() {
                      _idioma = idioma;
                    });
                  }
                },
              ),
              const SizedBox(width: 10),
              Vidro(
                raio: BorderRadius.circular(999),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                elevacao: .7,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.volume_up, size: 21),
                    Switch(
                      value: _vozAutomatica,
                      activeThumbColor: ShemaColors.dourado,
                      onChanged: (v) => setState(() => _vozAutomatica = v),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _SegmentoVoz(
          perfilId: _vozPerfilId,
          aoMudar: (perfil) async {
            await _voz.parar();
            widget.store.perfil.vozPerfil = perfil.id;
            widget.store.atualizar();
            if (mounted) setState(() => _vozPerfilId = perfil.id);
          },
        ),
        const SizedBox(height: 12),
        BotaoPrincipal(
          texto: continuar ? 'Continuar o terço' : 'Começar o terço',
          icone: Icons.play_arrow,
          cor: ShemaColors.vinho,
          altura: deitado ? 50 : 62,
          onPressed: () => _comecar(continuar: continuar),
        ),
        if (continuar) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _comecar(continuar: false),
            child: const Text('Recomeçar'),
          ),
        ],
      ],
    );

    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, deitado ? 10 : 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Terço guiado'),
              Expanded(
                child: deitado
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AvatarJogador(
                                  estilo: widget.store.perfil.estilo.copyWith(
                                    personagem: 'peregrina',
                                    cor: 2,
                                    roupa: 1,
                                    acessorio: 'terco',
                                    moldura: 'contas',
                                  ),
                                  tamanho: 104,
                                  animado: true,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _conjunto.titulo,
                                  style: estiloTitulo(24),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [
                                Expanded(child: _conjuntos(true)),
                                const SizedBox(height: 10),
                                controles,
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          AvatarJogador(
                            estilo: widget.store.perfil.estilo.copyWith(
                              personagem: 'peregrina',
                              cor: 2,
                              roupa: 1,
                              acessorio: 'terco',
                              moldura: 'contas',
                            ),
                            tamanho: 118,
                            animado: true,
                          ),
                          const SizedBox(height: 8),
                          Text(_conjunto.titulo, style: estiloTitulo(27)),
                          const SizedBox(height: 12),
                          Expanded(child: _conjuntos(false)),
                          const SizedBox(height: 12),
                          controles,
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TercoScreen extends StatefulWidget {
  const TercoScreen({
    super.key,
    required this.store,
    required this.conjunto,
    this.idioma = IdiomaOracao.portugues,
    this.passoInicial = 0,
    this.voz,
  });

  final ShemaStore store;
  final ConjuntoMisterios conjunto;
  final IdiomaOracao idioma;
  final int passoInicial;
  final VozLeitura? voz;

  @override
  State<TercoScreen> createState() => _TercoScreenState();
}

class _TercoScreenState extends State<TercoScreen> {
  late final List<PassoTerco> _passos = passosDoTerco(widget.conjunto);
  late int _passo = widget.passoInicial.clamp(0, _passos.length);
  late IdiomaOracao _idioma = widget.idioma;
  bool _falando = false;

  VozLeitura get _voz => widget.voz ?? VozLeituraAparelho();
  bool get _terminou => _passo >= _passos.length;
  PassoTerco get _atual => _passos[_passo.clamp(0, _passos.length - 1)];

  @override
  void initState() {
    super.initState();
    if (widget.store.perfil.vozAutomaticaTerco && !_terminou) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ouvir());
    }
  }

  @override
  void dispose() {
    unawaited(_voz.parar());
    super.dispose();
  }

  void _guardar() {
    final perfil = widget.store.perfil;
    perfil.tercoConjunto = widget.conjunto.id;
    perfil.tercoIdioma = _idioma.name;
    perfil.tercoPasso = _terminou ? 0 : _passo;
    widget.store.atualizar();
  }

  Future<void> _ouvir() async {
    if (_terminou) return;
    if (_falando) {
      await _voz.parar();
      if (mounted) setState(() => _falando = false);
      return;
    }
    final ok = await _falarTexto(
      context,
      store: widget.store,
      voz: _voz,
      texto: _atual.oracaoId == null
          ? '${_atual.tituloEm(_idioma)}. ${_atual.textoEm(_idioma)}'
          : _atual.textoEm(_idioma),
      idioma: _idioma,
      oracaoId: _atual.oracaoId,
    );
    if (mounted) setState(() => _falando = ok);
  }

  void _avancar() {
    if (_terminou) return;
    unawaited(_voz.parar());
    ShemaSom.instancia.vibrarLeve();
    setState(() {
      _passo++;
      _falando = false;
    });
    _guardar();
    if (widget.store.perfil.vozAutomaticaTerco && !_terminou) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ouvir());
    }
  }

  void _voltar() {
    if (_passo == 0) return;
    unawaited(_voz.parar());
    setState(() {
      _passo--;
      _falando = false;
    });
    _guardar();
  }

  /// Oração bem no meio da volta, como na entrada da caverna:
  /// sem card de fundo, título centrado e texto justificado.
  /// Tocar na oração avança a conta.
  Widget _oracaoNoMeio(bool deitado) {
    final passo = _atual;
    final texto = passo.textoEm(_idioma);
    return Semantics(
      button: true,
      label: 'Próxima conta',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _avancar,
        child: Padding(
          // Respiro lateral curto: a oração ocupa quase toda a
          // largura de dentro da volta, sem encostar nas contas.
          padding: EdgeInsets.symmetric(
            horizontal: deitado ? 20 : 12,
            vertical: deitado ? 12 : 18,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (passo.misterio case final misterio?) ...[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    misterio.tituloEm(_idioma),
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: ShemaColors.douradoClaro,
                      fontSize: deitado ? 15 : 17,
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 10),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  passo.tituloEm(_idioma),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(deitado ? 27 : 32).copyWith(
                    shadows: const [
                      Shadow(color: Colors.black54, blurRadius: 12),
                    ],
                  ),
                ),
              ),
              SizedBox(height: deitado ? 12 : 14),
              Flexible(
                child: Padding(
                  // Respiro embaixo: oração longa não encosta nas
                  // contas da base da volta nem na medalha.
                  padding: EdgeInsets.only(bottom: deitado ? 24 : 28),
                  child: LayoutBuilder(
                    builder: (context, limites) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: limites.maxWidth,
                        child: Text(
                          texto,
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                            fontSize: switch (texto.length) {
                              > 420 => deitado ? 15.5 : 17.8,
                              > 260 => deitado ? 17.5 : 20.5,
                              _ => deitado ? 20.0 : 25.0,
                            },
                            height: 1.45,
                            fontWeight: FontWeight.w600,
                            color: ShemaColors.marfim,
                            shadows: const [
                              Shadow(color: Colors.black54, blurRadius: 10),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _botaoVoltar({bool compacto = false}) {
    return Vidro(
      raio: BorderRadius.circular(999),
      elevacao: .8,
      child: IconButton(
        constraints: compacto
            ? const BoxConstraints.tightFor(width: 42, height: 42)
            : null,
        icon: const Icon(Icons.undo, size: 27),
        tooltip: 'Conta anterior',
        onPressed: _passo == 0 ? null : _voltar,
      ),
    );
  }

  Widget _botaoVoz({bool compacto = false}) {
    return Vidro(
      raio: BorderRadius.circular(999),
      elevacao: .8,
      child: TextButton.icon(
        icon: Icon(_falando ? Icons.stop : Icons.volume_up, size: 25),
        label: Text(
          _falando
              ? 'Parar'
              : 'Ouvir · ${perfilVozPorId(widget.store.perfil.vozPerfil).nome}',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        style: TextButton.styleFrom(
          foregroundColor: ShemaColors.douradoClaro,
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: compacto ? 7 : 11,
          ),
        ),
        onPressed: _ouvir,
      ),
    );
  }

  Widget _contagem() {
    return Vidro(
      raio: BorderRadius.circular(999),
      elevacao: .7,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      child: Text(
        '${_passo + 1} de ${_passos.length}',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: ShemaColors.areia,
        ),
      ),
    );
  }

  Widget _botaoProxima(bool deitado) {
    return BotaoPrincipal(
      texto: _passo == _passos.length - 1 ? 'Amém' : 'Próxima conta',
      icone: Icons.arrow_forward,
      cor: ShemaColors.vinho,
      altura: deitado ? 48 : 54,
      onPressed: _avancar,
    );
  }

  void _mudarIdioma(IdiomaOracao idioma) async {
    await _voz.parar();
    if (!mounted) return;
    setState(() {
      _idioma = idioma;
      _falando = false;
    });
    _guardar();
  }

  /// Comandos fora da volta, embaixo, dos dois lados do pendente
  /// e da cruz. O filtro de idioma mora aqui embaixo, junto dos
  /// outros botões, para a volta das contas ocupar a tela quase
  /// inteira. O centro fica livre para as contas iniciais
  /// descerem em formato de terço.
  Widget _comandosFora(bool deitado) {
    final idioma = _SegmentoIdioma(
      idioma: _idioma,
      aoMudar: _mudarIdioma,
      compacto: true,
    );
    if (_terminou) {
      if (deitado) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Row(
                children: [
                  idioma,
                  const SizedBox(width: 8),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Rezar de novo',
                      icone: Icons.replay,
                      cor: ShemaColors.dourado,
                      altura: 48,
                      onPressed: () {
                        setState(() => _passo = 0);
                        _guardar();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 56),
            Expanded(
              child: BotaoPrincipal(
                texto: 'Voltar às orações',
                icone: Icons.check,
                cor: ShemaColors.oliva,
                altura: 48,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 42,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: idioma,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                BotaoPrincipal(
                  texto: 'Rezar de novo',
                  icone: Icons.replay,
                  cor: ShemaColors.dourado,
                  altura: 54,
                  onPressed: () {
                    setState(() => _passo = 0);
                    _guardar();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 72),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 42),
                const SizedBox(height: 8),
                BotaoPrincipal(
                  texto: 'Voltar às orações',
                  icone: Icons.check,
                  cor: ShemaColors.oliva,
                  altura: 54,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      );
    }
    if (deitado) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _botaoVoltar(compacto: true),
                  const SizedBox(width: 8),
                  _botaoVoz(compacto: true),
                  const SizedBox(width: 8),
                  idioma,
                ],
              ),
            ),
          ),
          const SizedBox(width: 56),
          Expanded(
            child: Row(
              children: [
                _contagem(),
                const SizedBox(width: 8),
                Expanded(child: _botaoProxima(true)),
              ],
            ),
          ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 42,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: idioma,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 54,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: _botaoVoz(compacto: true),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 72),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 42,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _botaoVoltar(compacto: true),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: _contagem(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _botaoProxima(false),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fim() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AvatarJogador(
          estilo: widget.store.perfil.estilo.copyWith(
            personagem: 'peregrina',
            cor: 2,
            roupa: 1,
            acessorio: 'terco',
            moldura: 'contas',
          ),
          tamanho: 150,
          animado: true,
        ),
        const SizedBox(height: 16),
        Text('Amém', style: estiloTitulo(44)),
        const SizedBox(height: 8),
        Text(
          widget.conjunto.tituloEm(_idioma),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: ShemaColors.douradoClaro,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final deitado = MediaQuery.sizeOf(context).height < 520;
    // A volta acompanha o formato da tela na parte de cima; a
    // oração fica bem no meio, na entrada da caverna, e o pendente
    // desce pelo centro até a cruz, com os botões fora da volta,
    // embaixo, dos lados da cruz.
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        forcaCaverna: 1.75,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _TercoVoltaPainter(
                  passo: _terminou ? null : _atual,
                  indicePasso: _passo,
                  totalPassos: _passos.length,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
              child: Column(
                children: [
                  // Sem filtro de idioma no topo: ele fica embaixo,
                  // com os outros botões, e a volta sobe até logo
                  // abaixo do cabeçalho.
                  const Cabecalho(titulo: 'Terço guiado'),
                  Expanded(
                    child: Padding(
                      // Laterais curtas para a oração ficar larga
                      // dentro da volta; topo/base centram a
                      // oração no meio da volta maior.
                      padding: EdgeInsets.fromLTRB(
                        deitado ? 24 : 18,
                        deitado ? 24 : 17,
                        deitado ? 24 : 18,
                        deitado ? 18 : 31,
                      ),
                      child: _terminou ? _fim() : _oracaoNoMeio(deitado),
                    ),
                  ),
                  SizedBox(
                    height: deitado ? 54 : 104,
                    child: _comandosFora(deitado),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Topo da volta das contas: logo abaixo do cabeçalho. O filtro
/// de idioma saiu do topo e mora embaixo, com os outros botões,
/// então a volta ocupa a tela quase inteira.
double _topoVoltaTerco(bool deitado) => deitado ? 68 : 82;

/// Reserva embaixo da volta: o pendente desce por ela até a cruz
/// e os botões ficam dos dois lados, fora da volta.
double _reservaBaixoTerco(bool deitado) => deitado ? 94 : 142;

class _TercoVoltaPainter extends CustomPainter {
  _TercoVoltaPainter({
    required this.passo,
    required this.indicePasso,
    required this.totalPassos,
  });

  /// Passo atual; nulo quando o terço terminou (tudo aceso).
  final PassoTerco? passo;
  final int indicePasso;
  final int totalPassos;

  bool get _terminou => passo == null;

  /// Fase do terço: 0 abertura no pendente, 1 volta das dezenas,
  /// 2 encerramento de volta ao pendente.
  int get _fase {
    final p = passo;
    if (p == null) return 2;
    if (p.dezena != null) return 1;
    return switch (p.tipo) {
      TipoPassoTerco.agradecimento ||
      TipoPassoTerco.salveRainha ||
      TipoPassoTerco.intencoesPapa ||
      TipoPassoTerco.conclusao => 2,
      _ => p.titulo.contains('Papa') ? 2 : 0,
    };
  }

  ContaTerco? get _atual => passo == null ? null : contaDoPassoTerco(passo!);

  @override
  void paint(Canvas canvas, Size size) {
    final deitado = size.height < 520;
    final margem = deitado ? 13.0 : 15.0;
    // A volta acompanha o formato da tela, mas fica acima dos
    // comandos: cabeçalho fora, em cima, e embaixo a reserva do
    // pendente com os botões (idioma incluído) dos lados da cruz.
    final topoVolta = _topoVoltaTerco(deitado);
    final baseVolta = size.height - _reservaBaixoTerco(deitado);
    final centro = Offset(size.width / 2, (topoVolta + baseVolta) / 2);
    final a = size.width / 2 - margem;
    final b = (baseVolta - topoVolta) / 2;

    // Superelipse: retângulo arredondado que abraça a tela.
    Offset ponto(double angulo) {
      const n = 4.2;
      final c = math.cos(angulo);
      final s = math.sin(angulo);
      double sinal(double v) => v < 0 ? -1 : 1;
      return Offset(
        centro.dx + a * sinal(c) * math.pow(c.abs(), 2 / n).toDouble(),
        centro.dy + b * sinal(s) * math.pow(s.abs(), 2 / n).toDouble(),
      );
    }

    // Amostra a volta a partir de baixo, no centro, subindo pela
    // direita: é o caminho dos dedos depois da medalha.
    const amostras = 720;
    final caminho = <Offset>[];
    final distancias = <double>[0];
    var anterior = ponto(math.pi / 2);
    caminho.add(anterior);
    for (var i = 1; i <= amostras; i++) {
      final atual = ponto(math.pi / 2 - i * math.pi * 2 / amostras);
      distancias.add(distancias.last + (atual - anterior).distance);
      caminho.add(atual);
      anterior = atual;
    }
    final perimetro = distancias.last;
    Offset naVolta(double fracao) {
      final alvo = fracao * perimetro;
      var i = 1;
      while (i < distancias.length - 1 && distancias[i] < alvo) {
        i++;
      }
      final trecho = distancias[i] - distancias[i - 1];
      final t = trecho == 0 ? 0.0 : (alvo - distancias[i - 1]) / trecho;
      return Offset.lerp(caminho[i - 1], caminho[i], t)!;
    }

    // Entrada da caverna bem no meio da volta: luz quente e
    // arco de pedra atrás da oração, sem card por cima dela.
    final entrada = Rect.fromCenter(
      center: centro,
      width: a * 1.80,
      height: b * 1.78,
    );
    canvas.drawOval(
      entrada,
      Paint()
        ..shader = RadialGradient(
          colors: [
            ShemaColors.dourado.withValues(alpha: .20),
            ShemaColors.vinho.withValues(alpha: .12),
            Colors.transparent,
          ],
          stops: const [0, .55, 1],
        ).createShader(entrada),
    );
    final arcoEntrada = Path()
      ..moveTo(centro.dx - a * .82, baseVolta - 6)
      ..quadraticBezierTo(
        centro.dx - a * .88,
        centro.dy - b * .42,
        centro.dx - a * .38,
        topoVolta + b * .20,
      )
      ..quadraticBezierTo(
        centro.dx,
        topoVolta + 2,
        centro.dx + a * .38,
        topoVolta + b * .20,
      )
      ..quadraticBezierTo(
        centro.dx + a * .88,
        centro.dy - b * .42,
        centro.dx + a * .82,
        baseVolta - 6,
      );
    canvas.drawPath(
      arcoEntrada,
      Paint()
        ..color = ShemaColors.douradoClaro.withValues(alpha: .20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Cordão.
    final cordao = Path()..moveTo(caminho.first.dx, caminho.first.dy);
    for (final p in caminho.skip(1)) {
      cordao.lineTo(p.dx, p.dy);
    }
    cordao.close();
    canvas.drawPath(
      cordao,
      Paint()
        ..color = ShemaColors.dourado.withValues(alpha: .72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.7,
    );

    final atual = _atual;
    final fase = _fase;
    // Contas um pouco maiores, acompanhando a volta maior.
    final raioPequena = deitado ? 7.2 : 8.6;
    final raioGrande = deitado ? 10.4 : 12.2;

    void conta(
      Offset pos,
      double raio, {
      required int estado,
      bool brilho = true,
      bool paiNosso = false,
      bool medalha = false,
    }) {
      // estado: 0 falta, 1 atual, 2 rezada. Bolinha bem visível
      // em qualquer estado: Ave Maria marfim/rosa, Pai Nosso
      // sempre azul, medalha dourada, atual com halo dourado.
      if (estado == 1) {
        canvas.drawCircle(
          pos,
          raio + 9,
          Paint()..color = ShemaColors.dourado.withValues(alpha: .34),
        );
        canvas.drawCircle(
          pos,
          raio + 4,
          Paint()
            ..color = ShemaColors.dourado
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
      canvas.drawCircle(
        pos + const Offset(0, 2.4),
        raio,
        Paint()..color = Colors.black.withValues(alpha: .45),
      );
      final cor = paiNosso
          ? switch (estado) {
              1 => ShemaColors.ceu,
              2 => ShemaColors.azul,
              _ => const Color(0xFF8ED8FF),
            }
          : medalha
          ? switch (estado) {
              1 => ShemaColors.dourado,
              2 => ShemaColors.vinho,
              _ => ShemaColors.douradoClaro,
            }
          : switch (estado) {
              1 => ShemaColors.dourado,
              2 => ShemaColors.vinho,
              _ => ShemaColors.marfim,
            };
      canvas.drawCircle(
        pos,
        estado == 1 ? raio + 2.2 : raio,
        Paint()..color = cor,
      );
      canvas.drawCircle(
        pos,
        estado == 1 ? raio + 2.2 : raio,
        Paint()
          ..color = ShemaColors.tinta.withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      if (!brilho) return;
      canvas.drawCircle(
        pos + Offset(-raio * .32, -raio * .36),
        raio * .30,
        Paint()..color = Colors.white.withValues(alpha: .82),
      );
    }

    // Volta das cinco dezenas.
    final indiceAtualVolta = atual?.lugar == LugarContaTerco.volta
        ? atual!.indice
        : null;
    // Vão embaixo, no centro, para a medalha e o pendente passarem
    // sem conta da volta colada na cruz.
    final vao = (deitado ? 82 : 96) / perimetro;
    for (var i = 0; i < totalContasVoltaTerco; i++) {
      final fracao = vao / 2 + (i + .5) / totalContasVoltaTerco * (1 - vao);
      final grande = i == 10 || i == 21 || i == 32 || i == 43;
      final estado = _terminou || fase == 2
          ? 2
          : fase == 0
          ? 0
          : i == indiceAtualVolta
          ? 1
          : (indiceAtualVolta != null && i < indiceAtualVolta ? 2 : 0);
      conta(
        naVolta(fracao),
        grande ? raioGrande : raioPequena,
        estado: estado,
        paiNosso: grande,
      );
    }

    // Pendente para baixo, em formato de terço: medalha na base
    // da volta, três Ave Marias, Pai Nosso azul e cruz embaixo,
    // no centro, entre os botões.
    final medalhaCentro = Offset(centro.dx, baseVolta);
    final pendentes = deitado
        ? [
            medalhaCentro + const Offset(0, 18),
            medalhaCentro + const Offset(0, 32),
            medalhaCentro + const Offset(0, 46),
          ]
        : [
            medalhaCentro + const Offset(0, 24),
            medalhaCentro + const Offset(0, 47),
            medalhaCentro + const Offset(0, 70),
          ];
    final grandeCentro = medalhaCentro + Offset(0, deitado ? 60 : 93);
    final cruzCentro = Offset(centro.dx, size.height - (deitado ? 10 : 20));

    final fioPendente = Paint()
      ..color = ShemaColors.dourado.withValues(alpha: .78)
      ..strokeWidth = 2.7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(medalhaCentro, cruzCentro, fioPendente);
    // Ligação da medalha com a volta, dos dois lados.
    canvas.drawLine(medalhaCentro, naVolta(vao / 2), fioPendente);
    canvas.drawLine(medalhaCentro, naVolta(1 - vao / 2), fioPendente);

    int estadoPendente(LugarContaTerco lugar, [int indice = 0]) {
      if (_terminou) return 2;
      if (atual?.lugar == lugar && atual!.indice == indice) return 1;
      if (fase == 1) return 2;
      if (fase == 2) {
        // No encerramento, o que já passou da medalha para baixo
        // conforme o passo avança.
        final ordem = switch (lugar) {
          LugarContaTerco.medalha => 0,
          LugarContaTerco.pendente => 1 + indice,
          LugarContaTerco.pendenteGrande => 4,
          _ => 5,
        };
        final ordemAtual = switch (atual?.lugar) {
          LugarContaTerco.medalha => 0,
          LugarContaTerco.pendente => 1 + (atual?.indice ?? 0),
          LugarContaTerco.pendenteGrande => 4,
          _ => 5,
        };
        return ordem < ordemAtual ? 2 : 0;
      }
      // Abertura: cruz, conta grande, três Ave Marias, medalha.
      final ordem = switch (lugar) {
        LugarContaTerco.cruz => 0,
        LugarContaTerco.pendenteGrande => 1,
        LugarContaTerco.pendente => 2 + indice,
        _ => 5,
      };
      final ordemAtual = switch (atual?.lugar) {
        LugarContaTerco.cruz => 0,
        LugarContaTerco.pendenteGrande => 1,
        LugarContaTerco.pendente => 2 + (atual?.indice ?? 0),
        _ => 5,
      };
      return ordem < ordemAtual ? 2 : 0;
    }

    // Medalha com chama.
    final estadoMedalha = estadoPendente(LugarContaTerco.medalha);
    conta(
      medalhaCentro,
      raioGrande + 2,
      estado: estadoMedalha,
      brilho: false,
      medalha: true,
    );
    final chama = Path()
      ..moveTo(medalhaCentro.dx, medalhaCentro.dy - 6)
      ..quadraticBezierTo(
        medalhaCentro.dx + 4.5,
        medalhaCentro.dy - 1,
        medalhaCentro.dx + 2.5,
        medalhaCentro.dy + 3.5,
      )
      ..quadraticBezierTo(
        medalhaCentro.dx,
        medalhaCentro.dy + 5.5,
        medalhaCentro.dx - 2.5,
        medalhaCentro.dy + 3.5,
      )
      ..quadraticBezierTo(
        medalhaCentro.dx - 4.5,
        medalhaCentro.dy - 1,
        medalhaCentro.dx,
        medalhaCentro.dy - 6,
      );
    canvas.drawPath(
      chama,
      Paint()
        ..color = estadoMedalha == 0
            ? ShemaColors.douradoClaro.withValues(alpha: .55)
            : ShemaColors.marfim,
    );

    for (var i = 0; i < 3; i++) {
      conta(
        pendentes[i],
        raioPequena,
        estado: estadoPendente(LugarContaTerco.pendente, i),
      );
    }
    conta(
      grandeCentro,
      raioGrande,
      estado: estadoPendente(LugarContaTerco.pendenteGrande),
      paiNosso: true,
    );

    // Cruz.
    final estadoCruz = estadoPendente(LugarContaTerco.cruz);
    if (estadoCruz == 1) {
      canvas.drawCircle(
        cruzCentro,
        17,
        Paint()..color = ShemaColors.dourado.withValues(alpha: .30),
      );
    }
    final cruzPaint = Paint()
      ..color = switch (estadoCruz) {
        1 => ShemaColors.dourado,
        2 => ShemaColors.douradoClaro,
        _ => ShemaColors.douradoClaro.withValues(alpha: .92),
      }
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;
    final meiaCruz = deitado ? 9.0 : 14.0;
    canvas.drawLine(
      cruzCentro + Offset(0, -meiaCruz),
      cruzCentro + Offset(0, meiaCruz),
      cruzPaint,
    );
    canvas.drawLine(
      cruzCentro + Offset(-meiaCruz * .68, -meiaCruz * .36),
      cruzCentro + Offset(meiaCruz * .68, -meiaCruz * .36),
      cruzPaint,
    );
  }

  @override
  bool shouldRepaint(_TercoVoltaPainter old) =>
      old.passo != passo || old.indicePasso != indicePasso;
}
