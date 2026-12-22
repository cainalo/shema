part of 'screens.dart';

// ---------------------------------------------------------------------------
// Preparação das celebrações — teminha e temão, como o Cainã explicou.
// Teminha: 1 celebração (monição ambiental, canto de entrada, 3 leituras
// com monição/leitor/canto de resposta, Evangelho do responsável da
// comunidade sem canto de resposta, canto final).
// Temão: 4 celebrações (leituras escolhidas com monição do canto de
// resposta; catequeses divididas; questionário nas casas com 3 perguntas;
// e uma final igual ao teminha).
// ---------------------------------------------------------------------------

/// Abre a leitura completa (texto da Bíblia do app) da referência
/// já definida na preparação, para preparar a parte.
Future<void> _abrirLeituraCompleta(
  BuildContext context,
  ShemaStore store,
  String referencia,
) async {
  if (referencia.trim().isEmpty) return;
  final biblia = await Biblia.carregar();
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LeituraBibliaScreen(
        titulo: referencia,
        versiculos: biblia.resolver(referencia),
        store: store,
      ),
    ),
  );
}

class PreparacaoScreen extends StatefulWidget {
  const PreparacaoScreen({super.key, required this.store, this.sessao});
  final ShemaStore store;
  final SalaSessao? sessao;

  @override
  State<PreparacaoScreen> createState() => _PreparacaoScreenState();
}

class _PreparacaoScreenState extends State<PreparacaoScreen> {
  @override
  void initState() {
    super.initState();
    // Quem recebeu a preparação pela sala também ganha o aviso no
    // próprio aparelho ao abrir a Preparação.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.sessao != null) {
        AvisosCelebracao.instancia.reagendarPreparacao(
          widget.sessao!.engine.preparacao,
        );
      } else {
        AvisosCelebracao.instancia.reagendarTodas(widget.store.preparacoes);
      }
    });
  }

  Preparacao get _preparacao => widget.sessao!.engine.preparacao;

  void _salvar() {
    if (widget.sessao != null) {
      widget.sessao!.agir({
        'tipo': 'preparacao_substituir',
        'preparacao': _preparacao.toJson(),
      });
    } else {
      widget.store.atualizar();
    }
    if (mounted) setState(() {});
  }

  Future<void> _novaPreparacao() async {
    // Modal bonito e maior (Cainã): cards grandes com imagem,
    // tipo os das intenções, para escolher o tipo.
    final tipo = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        Widget cardTipo(
          String tipo,
          String titulo,
          String detalhe,
          String imagem,
          Color cor,
        ) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ShemaCard(
              cor: ShemaColors.superficieLimpa,
              padding: EdgeInsets.zero,
              onTap: () => Navigator.of(context).pop(tipo),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(24),
                    ),
                    child: Image.asset(
                      imagem,
                      width: 104,
                      height: 104,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(titulo, style: estiloTitulo(24, cor: cor)),
                        const SizedBox(height: 3),
                        Text(
                          detalhe,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: ShemaColors.areia,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 28),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF141518).withValues(alpha: .97),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.paddingOf(context).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 52,
                  height: 5,
                  decoration: BoxDecoration(
                    color: ShemaColors.areia.withValues(alpha: .55),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Nova preparação',
                textAlign: TextAlign.center,
                style: estiloTitulo(28, cor: ShemaColors.douradoClaro),
              ),
              const SizedBox(height: 16),
              cardTipo(
                'teminha',
                'Teminha',
                'Uma celebração',
                'assets/intencoes/comunidade.webp',
                ShemaColors.douradoClaro,
              ),
              cardTipo(
                'temao',
                'Temão',
                'Quatro celebrações',
                'assets/intencoes/fe.webp',
                ShemaColors.douradoClaro,
              ),
              cardTipo(
                'eucaristia',
                'Eucaristia',
                'Domingo seguinte',
                'assets/intencoes/gratidao.webp',
                ShemaColors.douradoClaro,
              ),
            ],
          ),
        );
      },
    );
    if (tipo == null || !mounted) return;
    if (tipo == 'eucaristia') {
      await _prepararEucaristia();
      return;
    }
    final tema = await _pedirTexto(
      context,
      tipo == 'temao' ? 'Tema do temão' : 'Tema sorteado do teminha',
      'Ex.: O Bom Pastor',
    );
    if (!mounted) return;
    var leituras = 3;
    if (tipo == 'temao') {
      leituras =
          await showDialog<int>(
            context: context,
            builder: (context) => AlertDialog(
              scrollable: true,
              title: const Text('1ª celebração'),
              content: const Text('Quantas leituras ela terá?'),
              actions: [
                for (final n in [2, 3, 4, 5, 6])
                  FilledButton(
                    style: FilledButton.styleFrom(
                      elevation: 8,
                      shadowColor: const Color(0x80000000),
                      surfaceTintColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(n),
                    child: Text('$n'),
                  ),
              ],
            ),
          ) ??
          3;
    }
    if (!mounted) return;
    final membros = [
      if (widget.store.perfil.nome.isNotEmpty) widget.store.perfil.nome,
    ];
    final nova = tipo == 'temao'
        ? Preparacao.temao(
            id: novoId(),
            nome: 'Temão${(tema ?? '').isEmpty ? '' : ' — $tema'}',
            tema: tema ?? '',
            membros: membros,
            leiturasPrimeira: leituras,
          )
        : Preparacao.teminha(
            id: novoId(),
            nome: 'Teminha${(tema ?? '').isEmpty ? '' : ' — $tema'}',
            tema: tema ?? '',
            membros: membros,
          );
    if (widget.sessao != null) {
      widget.sessao!.engine.preparacao = nova;
      _salvar();
    } else {
      widget.store.preparacoes = [nova, ...widget.store.preparacoes];
      widget.store.atualizar();
      setState(() {});
    }
  }

  /// Domingo seguinte (se hoje é domingo, o da semana que vem).
  static DateTime proximoDomingo(DateTime hoje) {
    final dia = DateTime(hoje.year, hoje.month, hoje.day);
    final faltam = (DateTime.sunday - dia.weekday) % 7;
    return dia.add(Duration(days: faltam == 0 ? 7 : faltam));
  }

  Future<void> _prepararEucaristia() async {
    final domingo = proximoDomingo(DateTime.now());
    // Já existe a deste domingo? Abre a mesma, sem duplicar.
    for (final existente in widget.store.preparacoes) {
      final data = existente.celebracoes.firstOrNull?.dataHora;
      if (existente.tipo == 'eucaristia' &&
          data != null &&
          data.year == domingo.year &&
          data.month == domingo.month &&
          data.day == domingo.day) {
        // Repara a já criada: referências sempre as da liturgia
        // completa daquele domingo (com segunda leitura quando
        // houver), sem apagar o que já foi preparado.
        final liturgia = liturgiaDoDia(domingo);
        String refDe(String trecho) => liturgia.leituras
            .firstWhere(
              (l) => l.rotulo.toLowerCase().contains(trecho),
              orElse: () => const LeituraLiturgica('', ''),
            )
            .referencia;
        final refs = {
          '1ª leitura': refDe('primeira'),
          'Salmo responsorial': liturgia.salmo,
          '2ª leitura': refDe('segunda'),
          'Evangelho': refDe('evangelho'),
        };
        var mudou = false;
        for (final parte in existente.partes) {
          final ref = refs[parte.nome];
          if (ref != null && ref.isNotEmpty && parte.referencia != ref) {
            parte.referencia = ref;
            parte.textoLeitura = '';
            mudou = true;
          }
        }
        if (existente.tema != liturgia.titulo) {
          existente.tema = liturgia.titulo;
          mudou = true;
        }
        if (mudou) {
          unawaited(() async {
            try {
              final biblia = await Biblia.carregar();
              for (final parte in existente.partes) {
                if (parte.referencia.isNotEmpty && parte.textoLeitura.isEmpty) {
                  parte.textoLeitura = biblia
                      .resolver(parte.referencia)
                      .map((v) => v.texto)
                      .join(' ');
                }
              }
              widget.store.atualizar();
            } catch (_) {}
          }());
          widget.store.atualizar();
        }
        _abrir(context, existente);
        return;
      }
    }
    final liturgia = liturgiaDoDia(domingo);
    String referenciaDe(String trecho) => liturgia.leituras
        .firstWhere(
          (l) => l.rotulo.toLowerCase().contains(trecho),
          orElse: () => const LeituraLiturgica('', ''),
        )
        .referencia;
    String dois(int n) => n.toString().padLeft(2, '0');
    final nova = Preparacao.eucaristia(
      id: novoId(),
      nome: 'Eucaristia — domingo ${dois(domingo.day)}/${dois(domingo.month)}',
      tema: liturgia.titulo,
      membros: [
        if (widget.store.perfil.nome.isNotEmpty) widget.store.perfil.nome,
      ],
      domingo: domingo,
      primeira: referenciaDe('primeira'),
      salmo: liturgia.salmo,
      segunda: referenciaDe('segunda'),
      evangelho: referenciaDe('evangelho'),
    );
    // Texto das leituras da Bíblia do app entra em cada parte sem
    // travar a abertura da preparação.
    unawaited(() async {
      try {
        final biblia = await Biblia.carregar();
        for (final parte in nova.partes) {
          if (parte.referencia.isNotEmpty) {
            parte.textoLeitura = biblia
                .resolver(parte.referencia)
                .map((v) => v.texto)
                .join(' ');
          }
        }
        widget.store.atualizar();
      } catch (_) {
        // Sem texto resolvido, a referência continua lá para abrir.
      }
    }());
    if (widget.sessao != null) {
      widget.sessao!.engine.preparacao = nova;
      _salvar();
    } else {
      widget.store.preparacoes = [nova, ...widget.store.preparacoes];
      widget.store.atualizar();
      setState(() {});
    }
    _abrir(context, nova);
  }

  Future<void> _excluir(Preparacao preparacao) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Excluir esta preparação?'),
        content: Text(
          '"${preparacao.nome}" e tudo o que foi preparado nela '
          'serão apagados deste celular. Não dá para desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ShemaColors.tijolo.withValues(alpha: .94),
              foregroundColor: ShemaColors.marfim,
              elevation: 8,
              shadowColor: ShemaColors.tijolo.withValues(alpha: .5),
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    widget.store.apagarPreparacao(preparacao.id);
    AvisosCelebracao.instancia.cancelarPreparacao(preparacao.id);
    setState(() {});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('"${preparacao.nome}" excluída.')));
  }

  void _abrir(BuildContext context, Preparacao preparacao) {
    if (preparacao.tipo == 'temao') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _TemaoScreen(
            store: widget.store,
            sessao: widget.sessao,
            preparacao: preparacao,
            aoSalvar: _salvar,
          ),
        ),
      );
    } else {
      // Teminha é a preparação de uma celebração específica:
      // abre direto nela, na ordem do que acontece.
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _CelebracaoScreen(
            store: widget.store,
            sessao: widget.sessao,
            preparacao: preparacao,
            celebracao: preparacao.celebracoes.first,
            aoSalvar: _salvar,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ouvir = widget.sessao ?? widget.store;
    return ListenableBuilder(
      listenable: ouvir,
      builder: (context, _) {
        final lista = widget.sessao != null
            ? [widget.sessao!.engine.preparacao]
            : widget.store.preparacoes;
        final visiveis = lista;
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelOliva,
            seguroTopo: false,
            child: Stack(
              children: [
                // Cabeçalho fixo no topo da página (Cainã,
                // 2026-12-21): a lista rola abaixo dele, sem
                // cards passando por trás.
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        MediaQuery.paddingOf(context).top + 8,
                        18,
                        0,
                      ),
                      child: Cabecalho(
                        titulo: 'Preparação',
                        acao: IconButton(
                          icon: const Icon(Icons.add, size: 30),
                          tooltip: 'Nova preparação',
                          onPressed: _novaPreparacao,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                        child: visiveis.isEmpty
                            ? const Padding(
                                // Respiro para o texto não ficar
                                // atrás dos botões da base.
                                padding: EdgeInsets.only(bottom: 90),
                                child: _Vazio(
                                  icone: Icons.church,
                                  texto: 'Nenhuma preparação ainda.\nToque em Nova preparação.',
                                ),
                              )
                            : DegradeRolagem(
                                child: ListView.separated(
                                  // Cards de tamanho fixo, igual aos
                                  // cantos: não esticam para preencher
                                  // a tela; as novas aparecem embaixo.
                                  padding: const EdgeInsets.only(
                                    top: 8,
                                    bottom: folgaBarraInferior + 72,
                                  ),
                                  itemCount: visiveis.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 9),
                                  itemBuilder: (context, i) {
                                    final preparacao = visiveis[i];
                                    return SizedBox(
                                      height: 72,
                                      child: _CardPreparacao(
                                        icone: preparacao.tipo == 'temao'
                                            ? Icons.celebration
                                            : Icons.church,
                                        titulo: preparacao.nome,
                                        detalhe:
                                            '${preparacao.rotuloTipo} · '
                                            '${preparacao.prontas}/${preparacao.partes.length} prontas',
                                        onTap: () =>
                                            _abrir(context, preparacao),
                                        aoExcluir: widget.sessao == null
                                            ? () => _excluir(preparacao)
                                            : null,
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: folgaBarraInferior,
                  child: CabecalhoQueRecolhe(
                    paraBaixo: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BotaoPrincipal(
                          texto: 'Nova preparação',
                          icone: Icons.add,
                          cor: ShemaColors.oliva,
                          onPressed: _novaPreparacao,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Página do temão: grupo, datas e as quatro celebrações em ordem.
/// Cada celebração tem a sua página; as perguntas moram na 3ª.
class _TemaoScreen extends StatelessWidget {
  const _TemaoScreen({
    required this.store,
    required this.sessao,
    required this.preparacao,
    required this.aoSalvar,
  });
  final ShemaStore store;
  final SalaSessao? sessao;
  final Preparacao preparacao;
  final VoidCallback aoSalvar;

  @override
  Widget build(BuildContext context) {
    final marco = proximoMarco([preparacao]);
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        seguroTopo: false,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              child: _ListaCardsFixos(
                folgaSuperior: MediaQuery.paddingOf(context).top + 68,
                children: [
                  _CardPreparacao(
                    icone: Icons.groups,
                    titulo: 'Grupo',
                    detalhe: '${preparacao.membros.length} no grupo',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _GrupoPreparacaoScreen(
                          preparacao: preparacao,
                          aoSalvar: aoSalvar,
                        ),
                      ),
                    ),
                  ),
                  _CardPreparacao(
                    icone: Icons.event,
                    titulo: 'Datas',
                    detalhe: marco == null
                        ? 'Marcar datas'
                        : '${formatarDataHora(marco.dataHora)} · '
                              '${contagemCurta(marco.dataHora)}',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DataCelebracaoScreen(
                          preparacao: preparacao,
                          aoSalvar: aoSalvar,
                        ),
                      ),
                    ),
                  ),
                  for (final celebracao in preparacao.celebracoes)
                    _CardPreparacao(
                      icone: switch (celebracao.tipo) {
                        'catequeses' => Icons.school,
                        'questionario' => Icons.home,
                        _ => Icons.church,
                      },
                      titulo: celebracao.titulo,
                      detalhe:
                          '${celebracao.prontas}/${celebracao.partes.length} prontas'
                          '${celebracao.dataHora == null ? '' : ' · ${formatarDataHora(celebracao.dataHora!)}'}',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _CelebracaoScreen(
                            store: store,
                            sessao: sessao,
                            preparacao: preparacao,
                            celebracao: celebracao,
                            aoSalvar: aoSalvar,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              top: MediaQuery.paddingOf(context).top + 8,
              child: Cabecalho(titulo: preparacao.nome),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardPreparacao extends StatelessWidget {
  const _CardPreparacao({
    required this.icone,
    required this.titulo,
    required this.detalhe,
    required this.onTap,
    this.aoExcluir,
    this.aoAbrirReferencia,
  });
  final IconData icone;
  final String titulo;
  final String detalhe;
  final VoidCallback onTap;

  /// Tocar na referência/detalhe abre a leitura completa.
  final VoidCallback? aoAbrirReferencia;

  /// Só na lista de preparações: botão de excluir aquela preparação.
  final VoidCallback? aoExcluir;

  @override
  Widget build(BuildContext context) {
    return ShemaCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      onTap: onTap,
      child: Row(
        children: [
          MedallhaoArea(icone: icone, cor: ShemaColors.oliva, tamanho: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                GestureDetector(
                  onTap: aoAbrirReferencia,
                  child: Text(
                    detalhe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: aoAbrirReferencia == null
                          ? ShemaColors.areia
                          : ShemaColors.douradoClaro,
                      fontWeight: FontWeight.w700,
                      decoration: aoAbrirReferencia == null
                          ? null
                          : TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (aoExcluir != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Excluir preparação',
              onPressed: aoExcluir,
            )
          else
            const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _GrupoPreparacaoScreen extends StatefulWidget {
  const _GrupoPreparacaoScreen({
    required this.preparacao,
    required this.aoSalvar,
  });
  final Preparacao preparacao;
  final VoidCallback aoSalvar;

  @override
  State<_GrupoPreparacaoScreen> createState() => _GrupoPreparacaoScreenState();
}

class _GrupoPreparacaoScreenState extends State<_GrupoPreparacaoScreen> {
  Future<void> _adicionar() async {
    final nome = await _pedirTexto(context, 'Quem entra no grupo?', 'Nome');
    if (nome == null || nome.trim().isEmpty) return;
    if (!widget.preparacao.membros.contains(nome.trim())) {
      widget.preparacao.membros.add(nome.trim());
      // Catequeses e questionário ganham a parte do novo membro.
      for (final c in widget.preparacao.celebracoes) {
        if (c.tipo == 'catequeses') {
          c.partes.add(
            PartePreparacao(
              nome: 'Catequese de ${nome.trim()}',
              categoria: 'catequese',
              responsavel: nome.trim(),
            ),
          );
        }
        if (c.tipo == 'questionario') {
          c.partes.add(
            PartePreparacao(
              nome: 'Grupo na casa de ${nome.trim()}',
              categoria: 'questionario',
              responsavel: nome.trim(),
            ),
          );
        }
      }
    }
    widget.aoSalvar();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final preparacao = widget.preparacao;
    final membros = preparacao.membros;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        seguroTopo: false,
        child: RolagemFlutuante(
          folgaTopoInicial: 90,
          folgaBaseInicial: 110,
          topo: Cabecalho(
            titulo: 'Grupo',
            acao: IconButton(
              icon: const Icon(Icons.person_add, size: 28),
              tooltip: 'Adicionar ao grupo',
              onPressed: _adicionar,
            ),
          ),
          base: BotaoPrincipal(
            texto: preparacao.responsavelComunidade.isEmpty
                ? 'Responsável da comunidade (Evangelho)'
                : 'Evangelho: ${preparacao.responsavelComunidade}',
            icone: Icons.menu_book,
            altura: 56,
            cor: ShemaColors.dourado,
            onPressed: () async {
              final nome = await _pedirTexto(
                context,
                'Responsável da comunidade',
                'Quem lê o Evangelho',
              );
              if (nome == null) return;
              preparacao.responsavelComunidade = nome.trim();
              for (final parte in preparacao.partes) {
                if (parte.categoria == 'evangelho') {
                  parte.responsavel = nome.trim();
                }
              }
              widget.aoSalvar();
              setState(() {});
            },
          ),
          builder: (context, folgaTopo, folgaBase) => membros.isEmpty
              ? const _Vazio(
                  icone: Icons.groups,
                  texto: 'Ninguém no grupo ainda.\nToque em + para adicionar.',
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: _ListaCardsFixos(
                    altura: 56,
                    folgaSuperior: folgaTopo,
                    folgaInferior: folgaBase,
                    children: [
                      for (final membro in membros)
                        ShemaCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.person,
                                color: ShemaColors.oliva,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  membro,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                tooltip: 'Tirar do grupo',
                                onPressed: () {
                                  preparacao.membros.remove(membro);
                                  widget.aoSalvar();
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _CelebracaoScreen extends StatefulWidget {
  const _CelebracaoScreen({
    required this.store,
    required this.sessao,
    required this.preparacao,
    required this.celebracao,
    required this.aoSalvar,
  });
  final ShemaStore store;
  final SalaSessao? sessao;
  final Preparacao preparacao;
  final CelebracaoPreparacao celebracao;
  final VoidCallback aoSalvar;

  @override
  State<_CelebracaoScreen> createState() => _CelebracaoScreenState();
}

/// Lista de cards de tamanho fixo (igual aos cantos): não estica
/// para preencher a tela; o que passa rola e aparece embaixo.
class _ListaCardsFixos extends StatelessWidget {
  const _ListaCardsFixos({
    required this.children,
    this.altura = 72,
    this.folgaInferior = folgaBarraInferior + 64,
    this.folgaSuperior = 96,
  });
  final List<Widget> children;
  final double altura;
  final double folgaInferior;

  /// Espaço do cabeçalho flutuante: a lista rola por baixo dele.
  final double folgaSuperior;

  @override
  Widget build(BuildContext context) {
    return DegradeRolagem(
      child: ListView.separated(
        // Rola por baixo do cabeçalho, da barra inferior flutuante
        // e do botão flutuante da tela, com sombra em degradê nas
        // duas pontas; as folgas fazem o primeiro e o último card
        // pararem inteiros, sem corte.
        padding: EdgeInsets.only(top: folgaSuperior, bottom: folgaInferior),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(height: 9),
        itemBuilder: (context, i) =>
            SizedBox(height: altura, child: children[i]),
      ),
    );
  }
}

/// Um bloquinho da celebração: cada leitura junta monição, leitura,
/// quem lê e canto de resposta (no temão, também a monição do canto
/// de resposta); o Evangelho junta monição e Evangelho. As funções
/// sozinhas — monição ambiental, canto de entrada, canto final —
/// ficam sozinhas.
class _BlocoCelebracao {
  const _BlocoCelebracao(this.titulo, this.partes);
  final String titulo;
  final List<PartePreparacao> partes;

  bool get ehLeitura => partes.length > 1;
  int get prontas => partes.where((p) => p.estado == 'pronto').length;
  bool get tudoPronto => partes.isNotEmpty && prontas == partes.length;
}

List<_BlocoCelebracao> _blocosDaCelebracao(List<PartePreparacao> partes) {
  final blocos = <_BlocoCelebracao>[];
  var i = 0;
  while (i < partes.length) {
    final parte = partes[i];
    final proxima = i + 1 < partes.length ? partes[i + 1] : null;
    final abreLeitura =
        (parte.categoria == 'monicao' &&
            proxima != null &&
            (proxima.categoria == 'leitura' ||
                proxima.categoria == 'evangelho')) ||
        parte.categoria == 'leitura' ||
        parte.categoria == 'evangelho';
    if (!abreLeitura) {
      blocos.add(_BlocoCelebracao(parte.nome, [parte]));
      i++;
      continue;
    }
    final grupo = <PartePreparacao>[parte];
    i++;
    // Monição + leitura/Evangelho, depois monição do canto de
    // resposta e canto de resposta, quando existirem.
    while (i < partes.length &&
        (partes[i].categoria == 'leitura' ||
            partes[i].categoria == 'evangelho' ||
            partes[i].categoria == 'monicao-canto' ||
            partes[i].categoria == 'canto-resposta')) {
      grupo.add(partes[i]);
      i++;
      if (grupo.last.categoria == 'canto-resposta') break;
    }
    final leitura = grupo.firstWhere(
      (p) => p.categoria == 'leitura' || p.categoria == 'evangelho',
      orElse: () => grupo.first,
    );
    blocos.add(
      _BlocoCelebracao(
        leitura.categoria == 'evangelho' ? 'Evangelho' : leitura.nome,
        grupo,
      ),
    );
  }
  return blocos;
}

/// Nome da função dentro do bloquinho da leitura.
String _funcaoDaParte(PartePreparacao parte) => switch (parte.categoria) {
  'monicao' => 'Monição',
  'leitura' => 'Leitura',
  'evangelho' => 'Evangelho',
  'monicao-canto' => 'Monição do canto de resposta',
  'canto-resposta' => 'Canto de resposta',
  _ => parte.nome,
};

String _detalheDaParte(PartePreparacao parte) => [
  if (parte.referencia.isNotEmpty) parte.referencia,
  if (parte.canto.isNotEmpty) parte.canto,
  if (parte.responsavel.isNotEmpty) parte.responsavel,
].join(' · ');

IconData _iconeDaParte(PartePreparacao parte) => switch (parte.categoria) {
  'monicao' || 'monicao-canto' => Icons.campaign,
  'canto' || 'canto-resposta' => Icons.music_note,
  'leitura' => Icons.menu_book,
  'evangelho' => Icons.auto_stories,
  'salmo' => Icons.music_note,
  'preces' => Icons.favorite,
  'catequese' => Icons.school,
  'questionario' => Icons.home,
  _ => Icons.checklist,
};

class _CelebracaoScreenState extends State<_CelebracaoScreen> {
  void _abrirParte(PartePreparacao parte) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => _ParteScreen(
              store: widget.store,
              sessao: widget.sessao,
              preparacao: widget.preparacao,
              celebracao: widget.celebracao,
              parte: parte,
              aoSalvar: () {
                widget.aoSalvar();
                if (mounted) setState(() {});
              },
            ),
          ),
        )
        .then((_) {
          if (mounted) setState(() {});
        });
  }

  void _abrirBloco(_BlocoCelebracao bloco) {
    if (!bloco.ehLeitura) {
      _abrirParte(bloco.partes.single);
      return;
    }
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => _BlocoLeituraScreen(
              store: widget.store,
              sessao: widget.sessao,
              preparacao: widget.preparacao,
              celebracao: widget.celebracao,
              bloco: bloco,
              aoSalvar: () {
                widget.aoSalvar();
                if (mounted) setState(() {});
              },
            ),
          ),
        )
        .then((_) {
          if (mounted) setState(() {});
        });
  }

  Widget _cardBloco(int indice, _BlocoCelebracao bloco) {
    final solo = bloco.ehLeitura ? null : bloco.partes.single;
    final canto = solo == null ? null : cantoDoCatalogo(solo.canto);
    final detalhe = bloco.ehLeitura
        ? [
            for (final parte in bloco.partes)
              if (_detalheDaParte(parte).isNotEmpty) _detalheDaParte(parte),
            '${bloco.prontas}/${bloco.partes.length} prontas',
          ].join(' · ')
        : _detalheDaParte(solo!);
    return ShemaCard(
      cor: canto != null
          ? Color(corFundoCanto(canto.cor))
          : bloco.tudoPronto
          ? Color.lerp(ShemaColors.pastelOliva, ShemaColors.oliva, .32)!
          : ShemaColors.superficie,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
      onTap: () => _abrirBloco(bloco),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: decoracaoVidro(
              cor: bloco.tudoPronto
                  ? ShemaColors.oliva
                  : ShemaColors.superficieAlta,
              raio: BorderRadius.circular(999),
              alphaTopo: .95,
              alphaBase: .85,
              elevacao: .6,
            ),
            child: bloco.tudoPronto
                ? const Icon(Icons.check, size: 18, color: ShemaColors.tinta)
                : Icon(
                    _iconeDaParte(
                      bloco.partes.firstWhere(
                        (p) =>
                            p.categoria == 'leitura' ||
                            p.categoria == 'evangelho',
                        orElse: () => bloco.partes.first,
                      ),
                    ),
                    size: 18,
                    color: ShemaColors.marfim,
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  bloco.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: canto != null
                        ? ShemaColors.tinta
                        : ShemaColors.marfim,
                  ),
                ),
                if (detalhe.isNotEmpty)
                  Text(
                    detalhe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: canto != null
                          ? ShemaColors.tinta
                          : ShemaColors.areia,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocos = _blocosDaCelebracao(widget.celebracao.partes);
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        seguroTopo: false,
        child: RolagemFlutuante(
          folgaTopoInicial: 90,
          folgaBaseInicial: 150,
          topo: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Cabecalho(
                titulo: widget.celebracao.titulo == 'Celebração do teminha'
                    ? 'Celebração'
                    : widget.celebracao.titulo,
                acao: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.groups, size: 28),
                      tooltip: 'Grupo',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _GrupoPreparacaoScreen(
                            preparacao: widget.preparacao,
                            aoSalvar: widget.aoSalvar,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.event, size: 28),
                      tooltip: 'Datas',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => DataCelebracaoScreen(
                            preparacao: widget.preparacao,
                            aoSalvar: widget.aoSalvar,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.celebracao.tipo == 'questionario') ...[
                const SizedBox(height: 9),
                SizedBox(
                  height: 72,
                  child: _CardPreparacao(
                    icone: Icons.help,
                    titulo: 'Perguntas do questionário',
                    detalhe:
                        '${widget.preparacao.perguntas.where((p) => p.trim().isNotEmpty).length}/3 definidas',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _QuestionarioScreen(
                          preparacao: widget.preparacao,
                          aoSalvar: () {
                            widget.aoSalvar();
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          base: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BotaoPrincipal(
                texto: 'Montar arte do roteiro',
                icone: Icons.qr_code_2,
                altura: 54,
                cor: ShemaColors.oliva,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ArteRoteiroScreen(
                      roteiro: roteiroDaCelebracao(
                        widget.preparacao,
                        widget.celebracao,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              if (widget.celebracao.tipo == 'catequeses' ||
                  widget.celebracao.tipo == 'questionario')
                FilledButton.icon(
                  onPressed: () async {
                    final nome = await _pedirTexto(
                      context,
                      widget.celebracao.tipo == 'catequeses'
                          ? 'Nova catequese'
                          : 'Novo grupo',
                      'Título da parte',
                    );
                    if (nome == null || nome.trim().isEmpty) return;
                    widget.celebracao.partes.add(
                      PartePreparacao(
                        nome: nome.trim(),
                        categoria: widget.celebracao.tipo == 'catequeses'
                            ? 'catequese'
                            : 'questionario',
                      ),
                    );
                    widget.aoSalvar();
                    setState(() {});
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar parte'),
                  style: _estiloBotaoVidro(),
                ),
            ],
          ),
          builder: (context, folgaTopo, folgaBase) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: _ListaCardsFixos(
              folgaSuperior: folgaTopo,
              folgaInferior: folgaBase,
              children: [
                for (final (indice, bloco) in blocos.indexed)
                  _cardBloco(indice, bloco),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dentro do bloquinho da leitura: monição, leitura, quem lê e
/// canto de resposta, cada um abrindo a sua parte.
class _BlocoLeituraScreen extends StatefulWidget {
  const _BlocoLeituraScreen({
    required this.store,
    required this.sessao,
    required this.preparacao,
    required this.celebracao,
    required this.bloco,
    required this.aoSalvar,
  });
  final ShemaStore store;
  final SalaSessao? sessao;
  final Preparacao preparacao;
  final CelebracaoPreparacao celebracao;
  final _BlocoCelebracao bloco;
  final VoidCallback aoSalvar;

  @override
  State<_BlocoLeituraScreen> createState() => _BlocoLeituraScreenState();
}

class _BlocoLeituraScreenState extends State<_BlocoLeituraScreen> {
  void _abrirParte(PartePreparacao parte) {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => _ParteScreen(
              store: widget.store,
              sessao: widget.sessao,
              preparacao: widget.preparacao,
              celebracao: widget.celebracao,
              parte: parte,
              aoSalvar: () {
                widget.aoSalvar();
                if (mounted) setState(() {});
              },
            ),
          ),
        )
        .then((_) {
          if (mounted) setState(() {});
        });
  }

  @override
  Widget build(BuildContext context) {
    final bloco = widget.bloco;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        seguroTopo: false,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              child: _ListaCardsFixos(
                folgaSuperior: MediaQuery.paddingOf(context).top + 68,
                children: [
                  for (final parte in bloco.partes)
                    _CardPreparacao(
                      icone: _iconeDaParte(parte),
                      titulo: _funcaoDaParte(parte),
                      detalhe: _detalheDaParte(parte),
                      onTap: () => _abrirParte(parte),
                      aoAbrirReferencia: parte.referencia.isEmpty
                          ? null
                          : () => _abrirLeituraCompleta(
                              context,
                              widget.store,
                              parte.referencia,
                            ),
                    ),
                ],
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              top: MediaQuery.paddingOf(context).top + 8,
              child: Cabecalho(titulo: bloco.titulo),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParteScreen extends StatefulWidget {
  const _ParteScreen({
    required this.store,
    required this.sessao,
    required this.preparacao,
    required this.celebracao,
    required this.parte,
    required this.aoSalvar,
  });
  final ShemaStore store;
  final SalaSessao? sessao;
  final Preparacao preparacao;
  final CelebracaoPreparacao celebracao;
  final PartePreparacao parte;
  final VoidCallback aoSalvar;

  @override
  State<_ParteScreen> createState() => _ParteScreenState();
}

class _ParteScreenState extends State<_ParteScreen> {
  PartePreparacao get parte => widget.parte;
  bool get _ehCanto =>
      parte.categoria == 'canto' || parte.categoria == 'canto-resposta';
  bool get _ehLeitura =>
      parte.categoria == 'leitura' ||
      parte.categoria == 'evangelho' ||
      parte.categoria == 'salmo';

  Future<void> _escolherResponsavel() async {
    final membros = widget.preparacao.membros;
    final escolhido = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Quem faz esta parte?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final membro in membros)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(membro),
                  tileColor: ShemaColors.superficieAlta.withValues(alpha: .5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onTap: () => Navigator.of(context).pop(membro),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Escrever outro nome'),
              tileColor: ShemaColors.superficieAlta.withValues(alpha: .5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onTap: () => Navigator.of(context).pop('__outro__'),
            ),
          ],
        ),
      ),
    );
    if (escolhido == null || !mounted) return;
    var nome = escolhido;
    if (nome == '__outro__') {
      nome = await _pedirTexto(context, 'Responsável', 'Nome') ?? '';
    }
    if (nome.trim().isEmpty) return;
    parte.responsavel = nome.trim();
    if (parte.estado == 'a fazer') parte.estado = 'ensaiando';
    widget.aoSalvar();
    setState(() {});
  }

  Future<void> _escolherCanto() async {
    final escolhido = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) =>
            _CatalogoCantosScreen(store: widget.store, sessao: widget.sessao),
      ),
    );
    if (escolhido == null || escolhido.isEmpty) return;
    parte.canto = escolhido;
    widget.aoSalvar();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, baixa ? 12 : 20),
          child: Column(
            children: [
              Cabecalho(titulo: widget.celebracao.titulo),
              Text(
                parte.nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: estiloTitulo(baixa ? 20 : 23),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: baixa ? 3 : 6),
              Selo(
                texto: parte.estado,
                cor: parte.estado == 'pronto'
                    ? ShemaColors.pastelOliva
                    : ShemaColors.pastelDourado,
                icone: Icons.checklist,
              ),
              SizedBox(height: baixa ? 7 : 14),
              ShemaCard(
                padding: EdgeInsets.all(baixa ? 10 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (parte.categoria == 'evangelho' &&
                        (parte.responsavel.isNotEmpty ||
                            widget.preparacao.responsavelComunidade.isNotEmpty))
                      Text(
                        'Evangelho: ${parte.responsavel.isEmpty ? widget.preparacao.responsavelComunidade : parte.responsavel}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      )
                    else if (parte.responsavel.isNotEmpty)
                      Text(
                        parte.responsavel,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    if (_ehCanto && parte.canto.isNotEmpty) Text(parte.canto),
                    if (_ehLeitura && parte.referencia.isNotEmpty)
                      GestureDetector(
                        onTap: () => _abrirLeituraCompleta(
                          context,
                          widget.store,
                          parte.referencia,
                        ),
                        child: Text(
                          parte.referencia,
                          style: const TextStyle(
                            color: ShemaColors.douradoClaro,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    if (parte.nota.isNotEmpty) Text('Nota: ${parte.nota}'),
                    if (widget.celebracao.tipo == 'questionario' &&
                        (widget.preparacao.gruposQuestionario[parte
                                    .responsavel] ??
                                '')
                            .isNotEmpty)
                      Text(
                        widget.preparacao.gruposQuestionario[parte
                            .responsavel]!,
                      ),
                  ],
                ),
              ),
              const Spacer(),
              BotaoPrincipal(
                texto: rotuloEscreverParte(parte),
                icone: Icons.edit_note,
                altura: 54,
                cor: ShemaColors.dourado,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EditorTextoScreen(
                      titulo: tituloTextoParte(parte),
                      textoInicial: parte.texto,
                      aoMudar: (texto) {
                        parte.texto = texto;
                        if (texto.trim().isNotEmpty &&
                            parte.estado == 'a fazer') {
                          parte.estado = 'ensaiando';
                        }
                        widget.aoSalvar();
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                ),
              ),
              // Evangelho: sempre o responsável da comunidade,
              // sem opção de escolher quem faz/lê (Cainã).
              if (parte.categoria != 'evangelho') ...[
                SizedBox(height: baixa ? 5 : 9),
                BotaoPrincipal(
                  texto: 'Quem faz',
                  icone: Icons.handshake,
                  altura: 54,
                  cor: ShemaColors.oliva,
                  onPressed: _escolherResponsavel,
                ),
              ],
              SizedBox(height: baixa ? 5 : 9),
              if (_ehCanto)
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: parte.canto.isEmpty
                            ? 'Escolher canto'
                            : 'Trocar canto',
                        icone: Icons.library_music,
                        altura: 54,
                        cor: ShemaColors.azul,
                        onPressed: _escolherCanto,
                      ),
                    ),
                    if (cantoDoCatalogo(parte.canto) case final canto?) ...[
                      const SizedBox(width: 9),
                      Expanded(
                        child: BotaoPrincipal(
                          texto: 'Ver canto',
                          icone: Icons.music_note,
                          altura: 54,
                          cor: ShemaColors.oliva,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => _CantoCaminhoScreen(
                                canto: canto,
                                store: widget.store,
                                sessao: widget.sessao,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              if (_ehLeitura)
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Escolher leitura',
                        icone: Icons.menu_book,
                        altura: 54,
                        cor: ShemaColors.azul,
                        onPressed: () async {
                          final escolha = await Navigator.of(context)
                              .push<EscolhaLeitura>(
                                MaterialPageRoute<EscolhaLeitura>(
                                  builder: (_) => const EscolherLeituraScreen(),
                                ),
                              );
                          if (escolha == null) return;
                          parte.referencia = escolha.referencia;
                          parte.textoLeitura = escolha.texto;
                          widget.aoSalvar();
                          setState(() {});
                        },
                      ),
                    ),
                    if (parte.referencia.isNotEmpty) ...[
                      const SizedBox(width: 9),
                      Expanded(
                        child: BotaoPrincipal(
                          texto: 'Ler na Bíblia',
                          icone: Icons.auto_stories,
                          altura: 54,
                          cor: ShemaColors.oliva,
                          onPressed: () async {
                            final biblia = await Biblia.carregar();
                            if (!context.mounted) return;
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => LeituraBibliaScreen(
                                  titulo: parte.referencia,
                                  versiculos: biblia.resolver(parte.referencia),
                                  store: widget.store,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              if (widget.celebracao.tipo == 'questionario') ...[
                SizedBox(height: baixa ? 5 : 9),
                BotaoPrincipal(
                  texto: 'Quem vai neste grupo',
                  icone: Icons.groups,
                  altura: 54,
                  cor: ShemaColors.azul,
                  onPressed: () async {
                    final grupo = await _pedirTexto(
                      context,
                      'Irmãos deste grupo',
                      'Nomes separados por vírgula',
                    );
                    if (grupo == null) return;
                    widget.preparacao.gruposQuestionario[parte.responsavel] =
                        grupo.trim();
                    widget.aoSalvar();
                    setState(() {});
                  },
                ),
              ],
              SizedBox(height: baixa ? 5 : 9),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        final nota = await _pedirTexto(
                          context,
                          'Nota da parte',
                          'Ex.: chegar 30 min antes',
                        );
                        if (nota == null) return;
                        parte.nota = nota;
                        widget.aoSalvar();
                        setState(() {});
                      },
                      icon: const Icon(Icons.note_alt),
                      label: const Text('Nota'),
                      style: _estiloBotaoVidro(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: parte.estado == 'pronto'
                          ? 'Pronto ✓'
                          : 'Marcar pronto',
                      altura: 50,
                      cor: ShemaColors.dourado,
                      onPressed: () {
                        parte.estado = parte.estado == 'pronto'
                            ? 'ensaiando'
                            : 'pronto';
                        if (parte.estado == 'pronto') {
                          widget.store.perfil.ganhar(
                            pontosGanhos: 5,
                            area: 'preparacao',
                          );
                        }
                        widget.aoSalvar();
                        setState(() {});
                      },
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

class _QuestionarioScreen extends StatefulWidget {
  const _QuestionarioScreen({required this.preparacao, required this.aoSalvar});
  final Preparacao preparacao;
  final VoidCallback aoSalvar;

  @override
  State<_QuestionarioScreen> createState() => _QuestionarioScreenState();
}

class _QuestionarioScreenState extends State<_QuestionarioScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Questionário'),
              Expanded(
                child: Column(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ShemaCard(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => EditorTextoScreen(
                                  titulo: '${i + 1}ª pergunta',
                                  textoInicial: widget.preparacao.perguntas[i],
                                  dica: 'Escreva a pergunta…',
                                  aoMudar: (texto) {
                                    widget.preparacao.perguntas[i] = texto
                                        .trim();
                                    widget.aoSalvar();
                                    if (mounted) setState(() {});
                                  },
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: decoracaoVidro(
                                    cor: ShemaColors.dourado,
                                    raio: BorderRadius.circular(999),
                                    alphaTopo: .95,
                                    alphaBase: .86,
                                    elevacao: .6,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      color: ShemaColors.tinta,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.preparacao.perguntas[i].isEmpty
                                        ? 'Toque para definir a ${i + 1}ª pergunta'
                                        : widget.preparacao.perguntas[i],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.edit),
                              ],
                            ),
                          ),
                        ),
                      ),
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

/// Catálogo de cantos do Caminho por etapa, na cor de cada cartão:
/// é a página principal de Cantos e também a escolha na Preparação.
/// Tocar num canto abre a página dele, onde fica o gravar.
class _CatalogoCantosScreen extends StatefulWidget {
  const _CatalogoCantosScreen({
    this.escolher = true,
    this.titulo = 'Cantos do Caminho',
    this.store,
    this.sessao,
  });
  final bool escolher;
  final String titulo;
  final ShemaStore? store;
  final SalaSessao? sessao;

  @override
  State<_CatalogoCantosScreen> createState() => _CatalogoCantosScreenState();
}

class _CatalogoCantosScreenState extends State<_CatalogoCantosScreen> {
  String _etapa = '';

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    final cantos = cantosDaEtapa(_etapa);
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        // A lista atravessa a tela inteira e passa atrás do
        // título e dos filtros flutuantes (correção do Cainã).
        seguroTopo: false,
        child: RolagemFlutuante(
          deslocTopo: 2,
          // Respiro entre filtros e o primeiro canto: nada
          // grudado nem cortado no estado parado (Cainã).
          respiroTopo: baixa ? 12 : 16,
          folgaTopoInicial: baixa ? 150 : 210,
          folgaBaseInicial: folgaBarraInferior,
          topo: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Cabecalho(titulo: widget.titulo),
              // Filtros fixos no topo da página, em UMA linha
              // com rolagem horizontal (Cainã): economiza
              // altura e os cantos rolam abaixo deles. Mesmo
              // chip das categorias de Minhas intenções
              // (Cainã, 2026-12-21): o selecionado preenchido
              // de amarelo forte/dourado — o Todas igual ao
              // Todas de lá — e os demais na superfície escura.
              FiltrosUmaLinha(
                children: [
                  for (final etapa in ['', ...etapasCantos])
                    _FiltroIntencao(
                      rotulo: etapa.isEmpty ? 'Todas' : etapa,
                      icone: switch (etapa) {
                        '' => Icons.library_music,
                        'Pré-catecumenato' => Icons.eco,
                        'Catecumenato' => Icons.menu_book,
                        'Eleição' => Icons.local_fire_department,
                        'Liturgia' => Icons.church,
                        _ => Icons.music_note,
                      },
                      cor: ShemaColors.dourado,
                      selecionado: _etapa == etapa,
                      onTap: () => setState(() {
                        _etapa = etapa;
                      }),
                    ),
                ],
              ),
            ],
          ),
          base: null,
          deslocBase: baixa ? 10 : 18,
          builder: (context, folgaTopo, folgaBase) => cantos.isEmpty
              ? const _Vazio(icone: Icons.library_music, texto: 'Sem cantos')
              : ListView.separated(
                  // Tela inteira: ao subir, cada canto passa atrás
                  // dos filtros e do título e aparece por trás
                  // deles; as folgas medidas fazem o primeiro e o
                  // último nascerem inteiros.
                  padding: EdgeInsets.fromLTRB(
                    18,
                    folgaTopo,
                    18,
                    folgaBarraInferior,
                  ),
                  itemCount: cantos.length,
                  separatorBuilder: (_, _) => SizedBox(height: baixa ? 6 : 9),
                  itemBuilder: (context, i) {
                    final canto = cantos[i];
                    return SizedBox(
                      height: baixa ? 52 : 72,
                      child: ShemaCard(
                        // Card escuro das intenções (Cainã,
                        // 2026-12-21): a cor do canto fica no
                        // selo do ícone, não no fundo claro.
                        cor: ShemaColors.superficieLimpa,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 4,
                        ),
                        onTap: () async {
                          final escolhido = await Navigator.of(context)
                              .push<String>(
                                MaterialPageRoute<String>(
                                  builder: (_) => _CantoCaminhoScreen(
                                    canto: canto,
                                    escolher: widget.escolher,
                                    store: widget.store,
                                    sessao: widget.sessao,
                                  ),
                                ),
                              );
                          if (escolhido != null &&
                              escolhido.isNotEmpty &&
                              context.mounted) {
                            Navigator.of(context).pop(escolhido);
                          }
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Color(corFundoCanto(canto.cor)),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Icon(
                                Icons.music_note,
                                size: 20,
                                color: ShemaColors.tinta,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    canto.nome,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: ShemaColors.marfim,
                                    ),
                                  ),
                                  if (!baixa)
                                    Text(
                                      canto.momento.isEmpty
                                          ? '${canto.cor} · ${canto.etapa}'
                                          : '${canto.cor} · ${canto.etapa} · ${canto.momento}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: ShemaColors.areia,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// Canto do Caminho: nome exato, etapa e cor do cartão. É aqui que
/// se grava a minha versão e se ouvem as gravações deste canto; a
/// ficha física escaneada também fica aqui.
class _CantoCaminhoScreen extends StatefulWidget {
  const _CantoCaminhoScreen({
    required this.canto,
    this.escolher = false,
    this.store,
    this.sessao,
  });
  final CantoCaminho canto;
  final bool escolher;
  final ShemaStore? store;
  final SalaSessao? sessao;

  @override
  State<_CantoCaminhoScreen> createState() => _CantoCaminhoScreenState();
}

class _CantoCaminhoScreenState extends State<_CantoCaminhoScreen> {
  bool _temFicha = false;
  int _paginaGravacoes = 0;
  static const _gravacoesPorPagina = 2;

  CantoCaminho get canto => widget.canto;
  bool get escolher => widget.escolher;

  @override
  void initState() {
    super.initState();
    carregarFicha(canto.nome).then((ficha) {
      if (mounted) setState(() => _temFicha = ficha != null);
    });
  }

  /// Gravações deste canto: as da sala primeiro, depois as minhas,
  /// sem repetir a mesma gravação.
  List<Canto> get _gravacoes {
    bool desteCanto(Canto c) =>
        c.titulo.trim().toLowerCase() == canto.nome.trim().toLowerCase();
    final daSala = [
      for (final c in widget.sessao?.engine.cantos ?? const <Canto>[])
        if (desteCanto(c)) c,
    ];
    final ids = daSala.map((c) => c.id).toSet();
    return [
      ...daSala,
      for (final c in widget.store?.cantos ?? const <Canto>[])
        if (desteCanto(c) && !ids.contains(c.id)) c,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ouvir = Listenable.merge([widget.store, widget.sessao]);
    return ListenableBuilder(
      listenable: ouvir,
      builder: (context, _) => _pagina(context),
    );
  }

  Widget _pagina(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    final store = widget.store;
    final gravacoes = store == null ? const <Canto>[] : _gravacoes;
    final paginas = math.max(
      1,
      (gravacoes.length / _gravacoesPorPagina).ceil(),
    );
    final pagina = _paginaGravacoes.clamp(0, paginas - 1);
    final visiveis = gravacoes
        .skip(pagina * _gravacoesPorPagina)
        .take(_gravacoesPorPagina)
        .toList();
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, baixa ? 12 : 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Canto do Caminho'),
              const Spacer(),
              Icon(
                Icons.library_music,
                size: baixa ? 34 : (gravacoes.isEmpty ? 72 : 44),
                color: ShemaColors.douradoClaro,
              ),
              SizedBox(height: baixa ? 6 : 14),
              Text(
                canto.nome,
                textAlign: TextAlign.center,
                maxLines: baixa ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: estiloTitulo(baixa ? 21 : (gravacoes.isEmpty ? 28 : 24)),
              ),
              SizedBox(height: baixa ? 5 : 10),
              Selo(
                texto: canto.momento.isEmpty
                    ? '${canto.cor} · ${canto.etapa}'
                    : '${canto.cor} · ${canto.etapa} · ${canto.momento}',
                cor: Color(corFundoCanto(canto.cor)),
                icone: Icons.music_note,
              ),
              // A passagem de onde o canto nasceu: tocar abre a
              // Bíblia nela, já no versículo.
              if (passagensDoCanto(canto.nome).isNotEmpty) ...[
                SizedBox(height: baixa ? 7 : 13),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 9,
                  runSpacing: 8,
                  children: [
                    for (final passagem in passagensDoCanto(canto.nome))
                      Vidro(
                        cor: ShemaColors.pastelAzul,
                        raio: BorderRadius.circular(999),
                        padding: const EdgeInsets.fromLTRB(13, 8, 15, 8),
                        alphaTopo: 0.92,
                        alphaBase: 0.80,
                        elevacao: 0.8,
                        onTap: () => _abrirVersiculo(
                          context,
                          Versiculo(
                            passagem.capitulo,
                            passagem.inicio,
                            '',
                            livroCodigo: passagem.livro,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const IconeCantoVersiculo(tamanho: 20),
                            const SizedBox(width: 7),
                            Text(
                              passagem.referencia,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: ShemaColors.marfim,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
              if (gravacoes.isNotEmpty) ...[
                SizedBox(height: baixa ? 7 : 14),
                for (final gravacao in visiveis)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _GravacaoCanto(store: store!, canto: gravacao),
                  ),
                if (paginas > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left, size: 30),
                        onPressed: pagina == 0
                            ? null
                            : () =>
                                  setState(() => _paginaGravacoes = pagina - 1),
                      ),
                      Text('${pagina + 1} de $paginas'),
                      IconButton(
                        icon: const Icon(Icons.chevron_right, size: 30),
                        onPressed: pagina >= paginas - 1
                            ? null
                            : () =>
                                  setState(() => _paginaGravacoes = pagina + 1),
                      ),
                    ],
                  ),
              ],
              const Spacer(),
              if (baixa && store != null)
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Gravar',
                        icone: Icons.mic,
                        altura: 52,
                        cor: ShemaColors.azul,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GravarCantoScreen(
                              store: store,
                              sessao: widget.sessao,
                              canto: canto,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: _temFicha
                            ? 'Minha ficha'
                            : 'Escanear minha ficha',
                        icone: Icons.document_scanner,
                        altura: 52,
                        cor: ShemaColors.dourado,
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FichaCantoScreen(canto: canto),
                            ),
                          );
                          final ficha = await carregarFicha(canto.nome);
                          if (mounted) {
                            setState(() => _temFicha = ficha != null);
                          }
                        },
                      ),
                    ),
                  ],
                )
              else if (store != null) ...[
                BotaoPrincipal(
                  texto: 'Gravar',
                  icone: Icons.mic,
                  altura: 52,
                  cor: ShemaColors.azul,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GravarCantoScreen(
                        store: store,
                        sessao: widget.sessao,
                        canto: canto,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 9),
              ],
              if (!baixa || store == null)
                BotaoPrincipal(
                  texto: _temFicha ? 'Minha ficha' : 'Escanear minha ficha',
                  icone: Icons.document_scanner,
                  altura: 52,
                  cor: ShemaColors.dourado,
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FichaCantoScreen(canto: canto),
                      ),
                    );
                    final ficha = await carregarFicha(canto.nome);
                    if (mounted) setState(() => _temFicha = ficha != null);
                  },
                ),
              if (escolher) ...[
                const SizedBox(height: 9),
                BotaoPrincipal(
                  texto: 'Escolher este canto',
                  icone: Icons.check,
                  altura: 52,
                  cor: ShemaColors.dourado,
                  onPressed: () => Navigator.of(context).pop(canto.nome),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
