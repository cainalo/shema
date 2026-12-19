part of 'screens.dart';

// ---------------------------------------------------------------------------
// Liturgia Diária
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
  int _pagina = 0;

  LiturgiaDia get _liturgia => liturgiaDoDia(_data);
  bool get _ehHoje {
    final hoje = DateTime.now();
    return _data.year == hoje.year &&
        _data.month == hoje.month &&
        _data.day == hoje.day;
  }

  void _mudarDia(int dias) => setState(() {
    _data = _data.add(Duration(days: dias));
    _pagina = 0;
  });

  Color _corLiturgica(String cor) {
    if (cor.startsWith('Roxo')) return const Color(0xFF8E6CC8);
    return switch (cor) {
      'Branco' => ShemaColors.marfim,
      'Vermelho' => ShemaColors.tijolo,
      'Verde' => ShemaColors.oliva,
      _ => ShemaColors.dourado,
    };
  }

  Future<void> _abrirCnbb() async {
    final ok = await launchUrl(
      Uri.parse(urlLiturgiaCnbb),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não consegui abrir a fonte oficial.')),
      );
    }
  }

  Future<void> _partilharIntencao(LiturgiaDia liturgia) async {
    final controlador = TextEditingController(text: liturgia.proposito);
    final texto = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ShemaColors.superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: ShemaColors.dourado, width: 2.4),
        ),
        title: Text('Intenção do dia', style: estiloTitulo(22)),
        content: TextField(
          controller: controlador,
          autofocus: true,
          maxLines: 4,
          maxLength: 280,
          decoration: _decoracaoCampo('Escreva sua intenção para o mural'),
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
            ),
            onPressed: () => Navigator.of(context).pop(controlador.text.trim()),
            child: const Text('Partilhar'),
          ),
        ],
      ),
    );
    if (texto == null || texto.isEmpty || !mounted) return;
    final partilha = Partilha(
      id: novoId(),
      tipo: 'texto',
      autor: widget.store.perfil.nome.isEmpty
          ? 'Irmão'
          : widget.store.perfil.nome,
      estiloAutor: widget.store.perfil.estilo.codificar(),
      legenda: '${liturgia.titulo}\n$texto',
      categoria: 'Liturgia',
      consentimento: true,
    );
    if (widget.sessao != null) {
      widget.sessao!.agir({
        'tipo': 'partilhar_mural',
        'partilha': partilha.toJson(),
      });
      widget.store.album = [partilha, ...widget.store.album];
      widget.store.perfil.ganhar(
        pontosGanhos: 10,
        moedasGanhas: 5,
        area: 'liturgia',
      );
      widget.store.atualizar();
    } else {
      widget.store.partilharNoMural(partilha);
      widget.store.perfil.ganhar(pontosGanhos: 0, area: 'liturgia');
    }
    ShemaSom.instancia.tocar('vitoria');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Intenção partilhada no mural.')),
      );
    }
  }

  void _preparar(LiturgiaDia liturgia) {
    final refs = liturgia.leituras
        .map((l) => '${l.rotulo}: ${l.referencia}')
        .join(' · ');
    if (widget.sessao != null) {
      widget.sessao!.agir({
        'tipo': 'preparacao_nota',
        'parte': 'Leituras',
        'nota': '${liturgia.titulo} — $refs',
      });
      widget.sessao!.agir({
        'tipo': 'preparacao_nota',
        'parte': 'Salmo',
        'nota': '${liturgia.salmo} — ${liturgia.refraoSalmo}',
      });
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              PreparacaoScreen(store: widget.store, sessao: widget.sessao),
        ),
      );
      return;
    }
    final preparacao = Preparacao(
      id: novoId(),
      nome: 'Liturgia — ${liturgia.titulo}',
      data: liturgia.dataFormatada,
    );
    for (final parte in preparacao.partes) {
      if (parte.nome == 'Leituras') {
        parte.nota = refs;
      } else if (parte.nome == 'Salmo') {
        parte.nota = '${liturgia.salmo} — ${liturgia.refraoSalmo}';
      } else if (parte.nome == 'Preces') {
        parte.nota = liturgia.proposito;
      }
    }
    widget.store.preparacoes = [preparacao, ...widget.store.preparacoes];
    widget.store.atualizar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PreparacaoScreen(store: widget.store),
      ),
    );
  }

  Widget _linha(String rotulo, String valor, IconData icone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 21, color: ShemaColors.douradoClaro),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: ShemaColors.marfim,
                  fontSize: 15.5,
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

  Widget _paginaDia(LiturgiaDia l, bool deitado) {
    final cor = _corLiturgica(l.cor);
    final conteudo = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          child: MedallhaoArea(
            icone: Icons.menu_book_rounded,
            cor: cor,
            tamanho: deitado ? 48 : 64,
          ),
        ),
        SizedBox(height: deitado ? 8 : 14),
        Text(
          l.titulo,
          textAlign: TextAlign.center,
          style: estiloTitulo(deitado ? 25 : 30, cor: ShemaColors.douradoClaro),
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
            Selo(texto: l.tempo, icone: Icons.wb_sunny_rounded),
            Selo(texto: 'Cor ${l.cor}', cor: cor, icone: Icons.palette_rounded),
            Selo(
              texto: 'Ano ${l.cicloDominical} · semana ${l.cicloSemanal}',
              icone: Icons.calendar_month_rounded,
            ),
          ],
        ),
        if (l.santo.isNotEmpty) ...[
          SizedBox(height: deitado ? 8 : 14),
          ShemaCard(
            cor: ShemaColors.pastelDourado,
            padding: const EdgeInsets.all(12),
            child: Text(
              '${l.grau}: ${l.santo}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900),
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
    if (!deitado) return conteudo;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(l.imagem, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(flex: 2, child: conteudo),
      ],
    );
  }

  Widget _paginaLeituras(LiturgiaDia l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Leituras do dia',
          textAlign: TextAlign.center,
          style: estiloTitulo(26, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 12),
        ShemaCard(
          cor: ShemaColors.pastelAzul,
          child: Column(
            children: [
              for (final leitura in l.leituras)
                _linha(
                  leitura.rotulo,
                  leitura.titulo.isEmpty
                      ? leitura.referencia
                      : '${leitura.referencia} — ${leitura.titulo}',
                  leitura.rotulo.contains('Evangelho') ||
                          leitura.rotulo.contains('Paixão')
                      ? Icons.auto_stories_rounded
                      : Icons.menu_book_rounded,
                ),
              _linha('Salmo responsorial', l.salmo, Icons.music_note_rounded),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l.referenciasCompletas
              ? 'Referências conferidas na base do Shemá. O texto completo fica na fonte oficial.'
              : 'Este dia ainda não está na base verificada do Shemá; confirme as referências na fonte oficial.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: ShemaColors.areia,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _abrirCnbb,
          icon: const Icon(Icons.open_in_new_rounded),
          label: const Text('Ler na Liturgia Diária da CNBB'),
          style: _estiloOutline(),
        ),
      ],
    );
  }

  Widget _paginaSalmo(LiturgiaDia l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Salmo e antífonas',
          textAlign: TextAlign.center,
          style: estiloTitulo(26, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 12),
        ShemaCard(
          cor: ShemaColors.pastelVinho,
          child: Column(
            children: [
              _linha('Salmo', l.salmo, Icons.music_note_rounded),
              _linha('Refrão', l.refraoSalmo, Icons.repeat_rounded),
              _linha('Aclamação', l.aclamacao, Icons.campaign_rounded),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ShemaCard(
          cor: ShemaColors.pastelDourado,
          child: Column(
            children: [
              _linha('Antífona', l.antifonaEntrada, Icons.meeting_room_rounded),
              _linha('Antífona', l.antifonaComunhao, Icons.favorite_rounded),
              if (l.antifonaEspecial.isNotEmpty)
                _linha(
                  'Antífona do Ó',
                  l.antifonaEspecial,
                  Icons.nightlight_round,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _paginaReflexao(LiturgiaDia l, bool deitado) {
    final textos = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Reflexão e propósito',
          textAlign: TextAlign.center,
          style: estiloTitulo(deitado ? 23 : 26, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 12),
        ShemaCard(
          cor: ShemaColors.pastelOliva,
          child: Text(
            l.reflexao,
            maxLines: 7,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
        ),
        const SizedBox(height: 12),
        ShemaCard(
          cor: ShemaColors.pastelDourado,
          child: _linha('Propósito de hoje', l.proposito, Icons.flag_rounded),
        ),
        const SizedBox(height: 10),
        const Text(
          fonteLiturgia,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: ShemaColors.areia),
        ),
      ],
    );
    final acoes = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BotaoPrincipal(
          texto: 'Partilhar intenção',
          icone: Icons.favorite_rounded,
          cor: ShemaColors.tijolo,
          onPressed: () => _partilharIntencao(l),
        ),
        const SizedBox(height: 10),
        BotaoPrincipal(
          texto: 'Foto do dia no mural',
          icone: Icons.add_a_photo_rounded,
          cor: ShemaColors.azul,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PartilharScreen(
                store: widget.store,
                sessao: widget.sessao,
                categoriaInicial: 'Liturgia',
                legendaInicial: l.titulo,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        BotaoPrincipal(
          texto: 'Preparar a celebração',
          icone: Icons.checklist_rounded,
          cor: ShemaColors.oliva,
          onPressed: () => _preparar(l),
        ),
      ],
    );
    if (deitado) {
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: SizedBox(
                width: 430,
                height: 430,
                child: Center(child: textos),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(flex: 2, child: acoes),
        ],
      );
    }
    return Column(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: SizedBox(
              width: 354,
              height: 600,
              child: Center(child: textos),
            ),
          ),
        ),
        const SizedBox(height: 12),
        acoes,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = _liturgia;
    final deitado = MediaQuery.sizeOf(context).height < 520;
    final paginas = [
      _paginaDia(l, deitado),
      _paginaLeituras(l),
      _paginaSalmo(l),
      _paginaReflexao(l, deitado),
    ];
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, deitado ? 12 : 20),
          child: Column(
            children: [
              Cabecalho(
                titulo: 'Liturgia Diária',
                acao: IconButton(
                  icon: const Icon(Icons.today_rounded, size: 28),
                  tooltip: 'Voltar a hoje',
                  onPressed: _ehHoje
                      ? null
                      : () => setState(() {
                          final hoje = DateTime.now();
                          _data = DateTime(hoje.year, hoje.month, hoje.day);
                          _pagina = 0;
                        }),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 32),
                    tooltip: 'Dia anterior',
                    onPressed: () => _mudarDia(-1),
                  ),
                  Flexible(
                    child: Text(
                      _ehHoje ? 'Hoje' : l.dataFormatada,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: ShemaColors.douradoClaro,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 32),
                    tooltip: 'Dia seguinte',
                    onPressed: () => _mudarDia(1),
                  ),
                ],
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: deitado ? 760 : 354,
                    height: deitado ? 360 : 760,
                    child: paginas[_pagina],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pagina == 0
                          ? null
                          : () => setState(() => _pagina--),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Anterior'),
                      style: _estiloOutline(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('${_pagina + 1} de ${paginas.length}'),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: _pagina == paginas.length - 1
                          ? 'Recomeçar'
                          : 'Próxima',
                      icone: Icons.arrow_forward_rounded,
                      onPressed: () => setState(
                        () => _pagina = _pagina == paginas.length - 1
                            ? 0
                            : _pagina + 1,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
