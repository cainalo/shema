part of 'screens.dart';

// ---------------------------------------------------------------------------
// Ranking, loja e coleção
// ---------------------------------------------------------------------------

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  String _area = '';

  static const _filtros = <(String, String)>[
    ('', 'Geral'),
    ('festival', 'Festival'),
    ('desafio', 'Desafio'),
    ('cantos', 'Cantos'),
    ('mural', 'Mural'),
    ('preparacao', 'Preparação'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final ranking = widget.store.ranking(area: _area);
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelOliva,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              child: Column(
                children: [
                  const Cabecalho(titulo: 'Ranking geral'),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filtros.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) => ChoiceChip(
                        label: Text(_filtros[i].$2),
                        selected: _area == _filtros[i].$1,
                        selectedColor: ShemaColors.pastelOliva,
                        side: const BorderSide(
                          color: ShemaColors.douradoClaro,
                          width: 2,
                        ),
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.w900,
                        ),
                        onSelected: (_) =>
                            setState(() => _area = _filtros[i].$1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: Column(
                      children: [
                        for (var i = 0; i < ranking.length; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: ShemaCard(
                                cor: !ranking[i].bot
                                    ? ShemaColors.pastelDourado
                                    : i == 0
                                    ? ShemaColors.pastelOliva
                                    : ShemaColors.superficie,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                child: Row(
                                  children: [
                                    Text('${i + 1}º', style: estiloTitulo(19)),
                                    const SizedBox(width: 12),
                                    AvatarJogador(
                                      estilo: EstiloAvatar.decodificar(
                                        ranking[i].estilo,
                                      ),
                                      tamanho: 44,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        ranking[i].nome,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    if (ranking[i].bot)
                                      const Padding(
                                        padding: EdgeInsets.only(right: 8),
                                        child: Selo(
                                          texto: 'BOT',
                                          cor: ShemaColors.pastelAzul,
                                        ),
                                      ),
                                    Selo(texto: '${ranking[i].pontos} pts'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Text(
                    'Ranking de participação e brincadeira, nunca de fé.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class LojaScreen extends StatefulWidget {
  const LojaScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  State<LojaScreen> createState() => _LojaScreenState();
}

class _LojaScreenState extends State<LojaScreen> {
  String _categoria = 'Tudo';
  int _pagina = 0;

  List<ItemLoja> get _filtrados => [
    for (final item in catalogoLoja)
      if (_categoria == 'Tudo' || item.categoria == _categoria) item,
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final filtrados = _filtrados;
        final paginas = math.max(1, (filtrados.length / 6).ceil());
        final pagina = _pagina.clamp(0, paginas - 1);
        final visiveis = filtrados.skip(pagina * 6).take(6).toList();
        const categorias = [
          'Tudo',
          'Acessório',
          'Moldura',
          'Título',
          'Medalha',
        ];
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelDourado,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              child: Column(
                children: [
                  Cabecalho(
                    titulo: 'Loja',
                    acao: Selo(
                      texto: '${widget.store.perfil.moedas}',
                      icone: Icons.monetization_on_rounded,
                    ),
                  ),
                  const Text(
                    'Moedas só participando. Sem dinheiro real, sem vantagem no jogo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categorias.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) => ChoiceChip(
                        label: Text(categorias[i]),
                        selected: _categoria == categorias[i],
                        selectedColor: ShemaColors.pastelDourado,
                        side: const BorderSide(
                          color: ShemaColors.douradoClaro,
                          width: 2,
                        ),
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.w900,
                        ),
                        onSelected: (_) => setState(() {
                          _categoria = categorias[i];
                          _pagina = 0;
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.02,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final item in visiveis)
                          _CardItemLoja(store: widget.store, item: item),
                      ],
                    ),
                  ),
                  if (paginas > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            size: 32,
                          ),
                          onPressed: pagina == 0
                              ? null
                              : () => setState(() => _pagina = pagina - 1),
                        ),
                        Text('${pagina + 1} de $paginas'),
                        IconButton(
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            size: 32,
                          ),
                          onPressed: pagina >= paginas - 1
                              ? null
                              : () => setState(() => _pagina = pagina + 1),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CardItemLoja extends StatelessWidget {
  const _CardItemLoja({required this.store, required this.item});
  final ShemaStore store;
  final ItemLoja item;

  EstiloAvatar get _previa {
    var estilo = store.perfil.estilo;
    if (item.acessorio != null) {
      estilo = estilo.copyWith(acessorio: item.acessorio);
    }
    if (item.moldura != null) estilo = estilo.copyWith(moldura: item.moldura);
    return estilo;
  }

  @override
  Widget build(BuildContext context) {
    final tenho = store.perfil.colecao.contains(item.id);
    final posso = store.perfil.moedas >= item.preco;
    return ShemaCard(
      cor: item.raridade == 'especial'
          ? ShemaColors.pastelVinho
          : item.raridade == 'raro'
          ? ShemaColors.pastelAzul
          : ShemaColors.superficie,
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          if (item.categoria == 'Medalha')
            const Icon(
              Icons.military_tech_rounded,
              size: 58,
              color: ShemaColors.dourado,
            )
          else if (item.categoria == 'Título')
            const Icon(Icons.badge_rounded, size: 50, color: ShemaColors.vinho)
          else
            AvatarJogador(estilo: _previa, tamanho: 48),
          const SizedBox(height: 8),
          Text(
            item.nome,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
          Text(
            '${item.categoria} · ${item.raridade}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: tenho
                    ? ShemaColors.oliva
                    : posso
                    ? ShemaColors.tijolo
                    : Colors.grey,
                side: const BorderSide(color: ShemaColors.dourado, width: 1.8),
              ),
              icon: Icon(
                tenho ? Icons.check_rounded : Icons.monetization_on_rounded,
                size: 18,
              ),
              label: Text(tenho ? 'Equipar' : '${item.preco}'),
              onPressed: () {
                if (tenho) {
                  store.equipar(item);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${item.nome} equipado.')),
                  );
                } else if (store.comprar(item)) {
                  ShemaSom.instancia.tocar('moeda');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${item.nome} é seu!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Moedas insuficientes. Participe para ganhar mais.',
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ColecaoScreen extends StatelessWidget {
  const ColecaoScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final itens = [
          for (final item in catalogoLoja)
            if (store.perfil.colecao.contains(item.id)) item,
        ];
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelVinho,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              child: Column(
                children: [
                  const Cabecalho(titulo: 'Minha coleção'),
                  Expanded(
                    child: itens.isEmpty
                        ? const _Vazio(
                            icone: Icons.collections_bookmark_rounded,
                            texto: 'Nada colecionado ainda.\nGanhe moedas participando e passe na loja.',
                          )
                        : GridView.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.95,
                            children: [
                              for (final item in itens.take(6))
                                _CardItemLoja(store: store, item: item),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
