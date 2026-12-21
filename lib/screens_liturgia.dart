part of 'screens.dart';

// ---------------------------------------------------------------------------
// Liturgia Diária — página inicial do app (decisão do Cainã, 2026-12-20).
// A primeira página é o dia: título, tempo, cor, santo e frase. Tocando
// nela (ou no botão), entra na liturgia em si: leituras, salmo,
// antífonas, reflexão e ações numa página só, sem as 4 páginas antigas.
// ---------------------------------------------------------------------------

class LiturgiaScreen extends StatefulWidget {
  const LiturgiaScreen({
    super.key,
    required this.store,
    this.sessao,
    this.data,
  });
  final ShemaStore store;
  final SalaSessao? sessao;

  /// Só para teste e print; no app começa em hoje.
  final DateTime? data;

  @override
  State<LiturgiaScreen> createState() => _LiturgiaScreenState();
}

class _LiturgiaScreenState extends State<LiturgiaScreen> {
  late DateTime _data = DateTime(
    (widget.data ?? DateTime.now()).year,
    (widget.data ?? DateTime.now()).month,
    (widget.data ?? DateTime.now()).day,
  );

  LiturgiaDia get _liturgia => liturgiaDoDia(_data);
  bool get _ehHoje {
    final hoje = DateTime.now();
    return _data.year == hoje.year &&
        _data.month == hoje.month &&
        _data.day == hoje.day;
  }

  void _mudarDia(int dias) =>
      setState(() => _data = _data.add(Duration(days: dias)));

  Color _corLiturgica(String cor) => paletaLiturgica(
    cor: cor,
    tempo: _liturgia.tempo,
    titulo: _liturgia.titulo,
  ).acento;

  void _entrar(LiturgiaDia liturgia) {
    ShemaSom.instancia.tocar('abrir_area');
    ShemaSom.instancia.vibrarLeve();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _LiturgiaDetalheScreen(
          store: widget.store,
          sessao: widget.sessao,
          liturgia: liturgia,
        ),
      ),
    );
  }

  Widget _chipDia(Widget child, {VoidCallback? onTap, String? tooltip}) {
    final caixa = Vidro(
      cor: Color.lerp(
        ShemaColors.superficie,
        TemaLiturgicoScope.de(context).acento,
        .16,
      )!,
      raio: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevacao: .8,
      child: child,
    );
    if (onTap == null) return caixa;
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(onTap: onTap, child: caixa),
    );
  }

  Widget _conteudoDia(LiturgiaDia l, bool deitado) {
    final cor = _corLiturgica(l.cor);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          child: SimboloShema(
            tamanho: deitado ? 74 : 104,
            corSol: TemaLiturgicoScope.de(context).acento,
          ),
        ),
        SizedBox(height: deitado ? 6 : 12),
        Text(
          l.titulo,
          textAlign: TextAlign.center,
          style: estiloTitulo(deitado ? 24 : 31, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 6),
        Text(
          l.dataFormatada,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: ShemaColors.areia,
          ),
        ),
        SizedBox(height: deitado ? 8 : 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Selo(texto: l.tempo, icone: Icons.wb_sunny),
            Selo(texto: 'Cor ${l.cor}', cor: cor, icone: Icons.circle),
            Selo(
              texto: 'Ano ${l.cicloDominical} · semana ${l.cicloSemanal}',
              icone: Icons.calendar_month,
            ),
          ],
        ),
        SizedBox(height: deitado ? 8 : 14),
        Text(
          decoracaoDoDia(l.data).frase,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ShemaColors.marfim,
          ),
        ),
        if (l.santo.isNotEmpty) ...[
          SizedBox(height: deitado ? 8 : 14),
          ShemaCard(
            cor: ShemaColors.pastelDourado,
            padding: const EdgeInsets.all(12),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SantoScreen(
                  store: widget.store,
                  decoracao: decoracaoDoDia(l.data),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wb_sunny, size: 22),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l.santo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ],
        if (l.antifonaEspecial.isNotEmpty) ...[
          SizedBox(height: deitado ? 8 : 12),
          Text(
            l.antifonaEspecial,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: ShemaColors.douradoClaro,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = _liturgia;
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return TemaLiturgicoScope(
      paleta: decoracaoDoDia(_data).paleta,
      child: Scaffold(
        body: FundoShema(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              6,
              18,
              // Barra inferior flutuante: o botão para acima dela.
              deitado ? 66 : folgaBarraInferior,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _chipDia(
                      const Icon(Icons.chevron_left, size: 24),
                      tooltip: 'Dia anterior',
                      onTap: () => _mudarDia(-1),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: _chipDia(
                        Text(
                          _ehHoje ? 'Hoje' : l.dataFormatada,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: ShemaColors.douradoClaro,
                          ),
                        ),
                        tooltip: 'Voltar a hoje',
                        onTap: _ehHoje
                            ? null
                            : () => setState(() {
                                final hoje = DateTime.now();
                                _data = DateTime(
                                  hoje.year,
                                  hoje.month,
                                  hoje.day,
                                );
                              }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _chipDia(
                      const Icon(Icons.chevron_right, size: 24),
                      tooltip: 'Dia seguinte',
                      onTap: () => _mudarDia(1),
                    ),
                  ],
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _entrar(l),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: deitado ? 700 : 354,
                        child: _conteudoDia(l, deitado),
                      ),
                    ),
                  ),
                ),
                BotaoPrincipal(
                  texto: 'Entrar na liturgia',
                  icone: Icons.menu_book,
                  cor: _corLiturgica(l.cor),
                  altura: deitado ? 48 : 58,
                  onPressed: () => _entrar(l),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A liturgia em si, numa página só: leituras, salmo e antífonas,
/// reflexão e propósito, e as ações do dia.
class _LiturgiaDetalheScreen extends StatelessWidget {
  const _LiturgiaDetalheScreen({
    required this.store,
    required this.sessao,
    required this.liturgia,
  });

  final ShemaStore store;
  final SalaSessao? sessao;
  final LiturgiaDia liturgia;

  Future<void> _abrirCnbb(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse(urlLiturgiaCnbb),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não consegui abrir a fonte oficial.')),
      );
    }
  }

  Future<void> _lerReferencia(
    BuildContext context,
    String titulo,
    String referencia,
  ) async {
    final biblia = await Biblia.carregar();
    final versiculos = biblia.resolver(referencia);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LeituraBibliaScreen(
          titulo: titulo,
          versiculos: versiculos,
          store: store,
        ),
      ),
    );
  }

  Future<void> _partilharIntencao(BuildContext context) async {
    final controlador = TextEditingController(text: liturgia.proposito);
    final texto = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: ShemaColors.superficie.withValues(alpha: .88),
        surfaceTintColor: Colors.transparent,
        shadowColor: ShemaColors.dourado.withValues(alpha: .45),
        elevation: 24,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('Intenção do dia', style: estiloTitulo(22)),
        content: Vidro(
          cor: Color.lerp(ShemaColors.superficie, ShemaColors.dourado, .10)!,
          raio: BorderRadius.circular(20),
          elevacao: .6,
          child: TextField(
            controller: controlador,
            autofocus: true,
            maxLines: 4,
            maxLength: 280,
            cursorColor: ShemaColors.douradoClaro,
            decoration: InputDecoration(
              hintText: 'Escreva sua intenção',
              hintStyle: const TextStyle(color: ShemaColors.areia),
              counterText: '',
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Voltar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ShemaColors.dourado,
              foregroundColor: ShemaColors.tinta,
              elevation: 6,
              shadowColor: ShemaColors.dourado.withValues(alpha: .6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(controlador.text.trim()),
            child: const Text('Partilhar'),
          ),
        ],
      ),
    );
    if (texto == null || texto.isEmpty || !context.mounted) return;
    final partilha = Partilha(
      id: novoId(),
      tipo: 'texto',
      autor: store.perfil.nome.isEmpty ? 'Irmão' : store.perfil.nome,
      estiloAutor: store.perfil.estilo.codificar(),
      legenda: '${liturgia.titulo}\n$texto',
      categoria: 'Liturgia',
      consentimento: true,
    );
    if (sessao != null) {
      sessao!.agir({'tipo': 'partilhar_mural', 'partilha': partilha.toJson()});
      store.album = [partilha, ...store.album];
      store.perfil.ganhar(pontosGanhos: 10, area: 'liturgia');
      store.atualizar();
    } else {
      store.partilharNoMural(partilha);
      store.perfil.ganhar(pontosGanhos: 0, area: 'liturgia');
    }
    ShemaSom.instancia.tocar('vitoria');
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Intenção partilhada.')));
    }
  }

  void _preparar(BuildContext context) {
    final membros = sessao != null
        ? [
            for (final jogador in sessao!.engine.jogadores.values)
              if (!jogador.bot && jogador.nome.isNotEmpty) jogador.nome,
          ]
        : [if (store.perfil.nome.isNotEmpty) store.perfil.nome];
    final preparacao = Preparacao.teminha(
      id: novoId(),
      nome: 'Liturgia — ${liturgia.titulo}',
      tema: liturgia.titulo,
      membros: membros,
    );
    preparacao.data = liturgia.dataFormatada;
    var leitura = 0;
    for (final parte in preparacao.partes) {
      if (parte.categoria == 'leitura' && leitura < liturgia.leituras.length) {
        parte.referencia = liturgia.leituras[leitura].referencia;
        leitura++;
      }
      if (parte.categoria == 'evangelho') {
        final evangelho = liturgia.leituras
            .where((l) => l.rotulo.contains('Evangelho'))
            .firstOrNull;
        if (evangelho != null) parte.referencia = evangelho.referencia;
      }
    }
    if (sessao != null) {
      sessao!.agir({
        'tipo': 'preparacao_substituir',
        'preparacao': preparacao.toJson(),
      });
    } else {
      store.preparacoes = [preparacao, ...store.preparacoes];
      store.atualizar();
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PreparacaoScreen(store: store, sessao: sessao),
      ),
    );
  }

  Widget _linha(String rotulo, String valor, IconData icone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: ShemaColors.douradoClaro),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: ShemaColors.marfim,
                  fontSize: 15,
                  height: 1.3,
                ),
                children: [
                  TextSpan(
                    text: '$rotulo: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: ShemaColors.douradoClaro,
                    ),
                  ),
                  TextSpan(text: valor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _leituras(BuildContext context) {
    final l = liturgia;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Text(
            'Leituras',
            style: estiloTitulo(24, cor: ShemaColors.douradoClaro),
          ),
        ),
        const SizedBox(height: 10),
        for (final leitura in l.leituras) ...[
          BotaoPrincipal(
            texto: '${leitura.rotulo} · ${leitura.referencia}',
            icone: Icons.menu_book,
            altura: 52,
            cor: ShemaColors.azul,
            onPressed: () => _lerReferencia(
              context,
              '${leitura.rotulo} · ${leitura.referencia}',
              leitura.referencia,
            ),
          ),
          const SizedBox(height: 8),
        ],
        BotaoPrincipal(
          texto: 'Salmo · ${l.salmo}',
          icone: Icons.music_note,
          altura: 52,
          cor: ShemaColors.vinho,
          onPressed: () =>
              _lerReferencia(context, 'Salmo ${l.salmo}', 'Sl ${l.salmo}'),
        ),
      ],
    );
  }

  Widget _salmoAntifonas() {
    final l = liturgia;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Salmo e antífonas',
          style: estiloTitulo(24, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 10),
        ShemaCard(
          cor: ShemaColors.pastelVinho,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            children: [
              if (l.refraoSalmo.isNotEmpty)
                _linha('Refrão', l.refraoSalmo, Icons.repeat),
              if (l.aclamacao.isNotEmpty)
                _linha('Aclamação', l.aclamacao, Icons.campaign),
              _linha(
                'Entrada',
                l.antifonaEntrada.replaceFirst('Entrada: ', ''),
                Icons.meeting_room,
              ),
              _linha(
                'Comunhão',
                l.antifonaComunhao.replaceFirst('Comunhão: ', ''),
                Icons.favorite,
              ),
              if (l.antifonaEspecial.isNotEmpty)
                _linha('Antífona do Ó', l.antifonaEspecial, Icons.nightlight),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reflexao() {
    final l = liturgia;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Reflexão e propósito',
          style: estiloTitulo(24, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 10),
        ShemaCard(
          cor: ShemaColors.pastelOliva,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.reflexao,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15.5, height: 1.35),
              ),
              const SizedBox(height: 8),
              _linha('Propósito de hoje', l.proposito, Icons.flag),
            ],
          ),
        ),
      ],
    );
  }

  Widget _acoes(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: BotaoPrincipal(
                texto: 'Intenção',
                icone: Icons.favorite,
                altura: 52,
                cor: ShemaColors.tijolo,
                onPressed: () => _partilharIntencao(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BotaoPrincipal(
                texto: 'Preparar a celebração',
                icone: Icons.checklist,
                altura: 52,
                cor: ShemaColors.oliva,
                onPressed: () => _preparar(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _botaoVidro(
                icone: Icons.auto_stories,
                rotulo: 'Bíblia',
                cor: ShemaColors.azul,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BibliaScreen(store: store),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _botaoVidro(
                icone: Icons.open_in_new,
                rotulo: 'CNBB',
                cor: ShemaColors.dourado,
                onPressed: () => _abrirCnbb(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Botão secundário de vidro tingido, flutuando sem borda.
  Widget _botaoVidro({
    required IconData icone,
    required String rotulo,
    required Color cor,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 54,
      child: Vidro(
        cor: Color.lerp(ShemaColors.superficie, cor, .38)!,
        raio: BorderRadius.circular(999),
        elevacao: .8,
        onTap: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, color: cor, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                rotulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: ShemaColors.marfim,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = liturgia;
    final deitado = MediaQuery.sizeOf(context).height < 520;
    final paleta = decoracaoDoDia(l.data).paleta;
    return TemaLiturgicoScope(
      paleta: paleta,
      child: Scaffold(
        body: FundoShema(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, 10, 18, deitado ? 10 : 16),
              child: Column(
                children: [
                  // Voltar e título flutuando separados, sem barra.
                  Row(
                    children: [
                      Vidro(
                        cor: Color.lerp(
                          ShemaColors.superficie,
                          paleta.acento,
                          .16,
                        )!,
                        raio: BorderRadius.circular(999),
                        elevacao: .8,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, size: 24),
                          tooltip: 'Voltar',
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Vidro(
                          cor: Color.lerp(
                            ShemaColors.superficie,
                            paleta.acento,
                            .16,
                          )!,
                          raio: BorderRadius.circular(999),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          elevacao: .8,
                          child: Text(
                            l.titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: estiloTitulo(20),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: deitado ? 780 : 354,
                        child: deitado
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(child: _leituras(context)),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        _salmoAntifonas(),
                                        const SizedBox(height: 14),
                                        _acoes(context),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _leituras(context),
                                  const SizedBox(height: 16),
                                  _salmoAntifonas(),
                                  const SizedBox(height: 16),
                                  _reflexao(),
                                  const SizedBox(height: 16),
                                  _acoes(context),
                                ],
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
