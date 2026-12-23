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

enum EstiloCardsOracoes { atual, transparente, semCard }

class OracoesScreen extends StatefulWidget {
  const OracoesScreen({
    super.key,
    required this.store,
    this.agora,
    this.voz,
    this.estiloCards = EstiloCardsOracoes.transparente,
  });

  /// Na lista de orações os cards são transparentes (Cainã,
  /// 2026-12-22); as outras variantes ficam só para print de
  /// comparação. Dentro de cada oração não há card nenhum.
  final EstiloCardsOracoes estiloCards;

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
            estilo: widget.estiloCards,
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
        child: Stack(
          children: [
            const ArteFundoKiko('rosto-cristo', opacidade: .55),
            Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                8,
                18,
                deitado ? 66 : folgaBarraInferior,
              ),
              child: Column(
                children: [
                  const Cabecalho(titulo: 'Orações', voltar: false),
                  Expanded(
                    child: deitado
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 4,
                                child: _HeroiTerco(
                                  estilo: widget.estiloCards,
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
                                estilo: widget.estiloCards,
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
          ],
        ),
      ),
    );
  }
}

class _HeroiTerco extends StatelessWidget {
  const _HeroiTerco({
    this.estilo = EstiloCardsOracoes.transparente,
    required this.store,
    required this.conjunto,
    required this.voz,
    required this.deitado,
  });

  final EstiloCardsOracoes estilo;
  final ShemaStore store;
  final ConjuntoMisterios conjunto;
  final VozLeitura voz;
  final bool deitado;

  @override
  Widget build(BuildContext context) {
    final continuar = store.perfil.tercoPasso > 0;
    // Deitado também lado a lado: empilhado, avatar + título +
    // dois botões estouravam a altura do card.
    final conteudo = Row(
      children: [
        AvatarJogador(
          estilo: store.perfil.estilo.copyWith(
            personagem: 'peregrina',
            cor: 2,
            roupa: 1,
            acessorio: 'terco',
            moldura: 'contas',
          ),
          tamanho: deitado ? 76 : 104,
          animado: true,
        ),
        SizedBox(width: deitado ? 10 : 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Terço guiado',
                  maxLines: 1,
                  style: estiloTitulo(deitado ? 23 : 28),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                conjunto.titulo,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: ShemaColors.douradoClaro,
                ),
              ),
              SizedBox(height: deitado ? 8 : 12),
              BotaoPrincipal(
                texto: continuar ? 'Continuar' : 'Começar',
                icone: Icons.play_arrow,
                cor: ShemaColors.vinho,
                altura: deitado ? 46 : 52,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TercoInicioScreen(store: store, voz: voz),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _BotaoIntencoes(store: store),
            ],
          ),
        ),
      ],
    );
    if (estilo == EstiloCardsOracoes.semCard) {
      return Padding(
        padding: EdgeInsets.all(deitado ? 14 : 16),
        child: conteudo,
      );
    }
    return ShemaCard(
      cor: ShemaColors.superficieLimpa,
      alpha: estilo == EstiloCardsOracoes.transparente ? .26 : null,
      elevacao: estilo == EstiloCardsOracoes.transparente ? .22 : 1,
      padding: EdgeInsets.all(deitado ? 14 : 16),
      child: conteudo,
    );
  }
}

/// Botão das intenções do terço, fora do terço, na página de
/// Orações: o que ele anota aqui aparece depois do primeiro
/// mistério, em todo terço, até marcar como já foi ou excluir.
class _BotaoIntencoes extends StatelessWidget {
  const _BotaoIntencoes({required this.store});

  final ShemaStore store;

  @override
  Widget build(BuildContext context) {
    final ativas = store.perfil.intencoesAtivas.length;
    return Vidro(
      raio: BorderRadius.circular(999),
      elevacao: .8,
      child: TextButton.icon(
        icon: const Icon(Icons.favorite, size: 22),
        label: Text(
          ativas == 0 ? 'Minhas intenções' : 'Minhas intenções · $ativas',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        style: TextButton.styleFrom(
          foregroundColor: ShemaColors.douradoClaro,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => IntencoesTercoScreen(store: store),
          ),
        ),
      ),
    );
  }
}

class _CategoriaIntencao {
  const _CategoriaIntencao(this.id, this.nome, this.icone, this.cor);

  final String id;
  final String nome;
  final IconData icone;
  final Color cor;

  String get imagem => 'assets/intencoes/$id.webp';
}

const _categoriasIntencao = <_CategoriaIntencao>[
  _CategoriaIntencao('familia', 'Família', Icons.home, ShemaColors.vinho),
  _CategoriaIntencao('saude', 'Saúde', Icons.favorite, ShemaColors.oliva),
  _CategoriaIntencao(
    'fe',
    'Fé e conversão',
    Icons.local_fire_department,
    ShemaColors.dourado,
  ),
  _CategoriaIntencao(
    'trabalho-estudos',
    'Trabalho e estudos',
    Icons.menu_book,
    ShemaColors.ceu,
  ),
  _CategoriaIntencao(
    'comunidade',
    'Comunidade',
    Icons.groups,
    ShemaColors.terracota,
  ),
  _CategoriaIntencao(
    'gratidao',
    'Gratidão',
    Icons.wb_sunny,
    ShemaColors.dourado,
  ),
  _CategoriaIntencao(
    'almas',
    'Almas',
    Icons.nightlight_round,
    Color(0xFF9B8CFF),
  ),
  _CategoriaIntencao(
    'paz-protecao',
    'Paz e proteção',
    Icons.shield,
    ShemaColors.azul,
  ),
];

const _coresIntencao = <Color>[
  ShemaColors.dourado,
  ShemaColors.vinho,
  ShemaColors.ceu,
  ShemaColors.oliva,
  ShemaColors.terracota,
  Color(0xFF9B8CFF),
];

_CategoriaIntencao _categoriaIntencao(String id) => _categoriasIntencao
    .firstWhere((c) => c.id == id, orElse: () => _categoriasIntencao.first);

String _imagemIntencao(String id) =>
    'assets/intencoes/${_categoriaIntencao(id).id}.webp';

/// Feed das intenções: cartões grandes com imagem, categoria e cor,
/// para anotar e personalizar. As ativas continuam aparecendo no
/// terço depois do primeiro mistério, até marcar como já foi.
class IntencoesTercoScreen extends StatefulWidget {
  const IntencoesTercoScreen({super.key, required this.store});

  final ShemaStore store;

  @override
  State<IntencoesTercoScreen> createState() => _IntencoesTercoScreenState();
}

class _IntencoesTercoScreenState extends State<IntencoesTercoScreen> {
  String _filtro = 'todas';

  /// Mesma regra dos Cantos: filtros escondidos, botão redondo
  /// embaixo à esquerda mostra/esconde no topo abaixo do título.
  bool _filtrosVisiveis = false;

  Future<void> _abrirEditor([IntencaoTerco? intencao]) async {
    final guardou = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            _EditorIntencaoScreen(store: widget.store, intencao: intencao),
      ),
    );
    if (guardou == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tamanho = MediaQuery.sizeOf(context);
    final deitado = tamanho.width > tamanho.height;
    final todas = widget.store.perfil.intencoesTerco;
    final visiveis = [
      for (final intencao in todas)
        if (_filtro == 'todas' || intencao.categoria == _filtro) intencao,
    ];

    Widget cartao(IntencaoTerco intencao) => _CartaoIntencao(
      intencao: intencao,
      compacto: deitado,
      onFeita: () {
        intencao.feita = !intencao.feita;
        widget.store.atualizar();
        setState(() {});
      },
      onEditar: () => _abrirEditor(intencao),
      onExcluir: () {
        todas.remove(intencao);
        widget.store.atualizar();
        setState(() {});
      },
    );

    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        seguroTopo: false,
        child: Stack(
          children: [
            RolagemFlutuante(
              // Respiro entre categorias e o primeiro cartão:
              // nada grudado nem cortado parado (Cainã).
              respiroTopo: 16,
              folgaTopoInicial: 260,
              topo: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Cabecalho(
                    titulo: 'Minhas intenções',
                    acao: IconButton(
                      key: const ValueKey('nova-intencao'),
                      icon: const Icon(Icons.add_circle, size: 32),
                      tooltip: 'Nova intenção',
                      color: ShemaColors.douradoClaro,
                      onPressed: () => _abrirEditor(),
                    ),
                  ),
                  // Categorias escondidas até tocar no botão redondo
                  // embaixo à esquerda; aparecem no topo, em UMA
                  // linha com rolagem horizontal.
                  if (_filtrosVisiveis)
                    FiltrosUmaLinha(
                      children: [
                        _FiltroIntencao(
                          rotulo: 'Todas',
                          icone: Icons.favorite,
                          cor: ShemaColors.dourado,
                          selecionado: _filtro == 'todas',
                          onTap: () => setState(() => _filtro = 'todas'),
                        ),
                        for (final categoria in _categoriasIntencao)
                          _FiltroIntencao(
                            key: ValueKey('filtro-${categoria.id}'),
                            rotulo: categoria.nome,
                            icone: categoria.icone,
                            cor: categoria.cor,
                            selecionado: _filtro == categoria.id,
                            onTap: () => setState(() => _filtro = categoria.id),
                          ),
                      ],
                    ),
                ],
              ),
              builder: (context, folgaTopo, folgaBase) => visiveis.isEmpty
                  ? _FeedIntencoesVazio(onNova: () => _abrirEditor())
                  : deitado
                  ? GridView.builder(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        folgaTopo,
                        18,
                        folgaBarraInferior,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            mainAxisExtent: 438,
                          ),
                      itemCount: visiveis.length,
                      itemBuilder: (_, i) => cartao(visiveis[i]),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        18,
                        folgaTopo,
                        18,
                        folgaBarraInferior,
                      ),
                      itemCount: visiveis.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 18),
                      itemBuilder: (_, i) => cartao(visiveis[i]),
                    ),
            ),
            Positioned(
              left: 18,
              bottom: baseBotoesFlutuantes,
              child: BotaoFiltrosRedondo(
                visiveis: _filtrosVisiveis,
                onTap: () =>
                    setState(() => _filtrosVisiveis = !_filtrosVisiveis),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltroIntencao extends StatelessWidget {
  const _FiltroIntencao({
    super.key,
    required this.rotulo,
    required this.icone,
    required this.cor,
    required this.selecionado,
    required this.onTap,
  });

  final String rotulo;
  final IconData icone;
  final Color cor;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // A tag ocupa a coluna inteira da fileira simétrica, com o
    // conteúdo centrado; o FittedBox só encolhe o rótulo longo
    // (Trabalho e estudos) em vez de cortar.
    return Material(
      color: selecionado
          ? cor
          : ShemaColors.superficieLimpa.withValues(alpha: .88),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icone,
                  size: 19,
                  color: selecionado ? corTextoSobre(cor) : cor,
                ),
                const SizedBox(width: 7),
                Text(
                  rotulo,
                  maxLines: 1,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: selecionado
                        ? corTextoSobre(cor)
                        : ShemaColors.marfim,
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

class _FeedIntencoesVazio extends StatelessWidget {
  const _FeedIntencoesVazio({required this.onNova});

  final VoidCallback onNova;

  @override
  Widget build(BuildContext context) {
    final deitado =
        MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: folgaBarraInferior),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/intencoes/fe.webp',
                width: deitado ? 300 : 330,
                height: deitado ? 190 : 300,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Nenhuma intenção aqui',
              textAlign: TextAlign.center,
              style: estiloTitulo(26),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 250,
              child: BotaoPrincipal(
                texto: 'Nova intenção',
                icone: Icons.add,
                cor: ShemaColors.vinho,
                onPressed: onNova,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cartão grande da intenção: imagem, selo da categoria, faixa na
/// cor escolhida, texto em serifada e ações. Já foi deixa a
/// imagem em cinza, o texto riscado e o selo no canto.
class _CartaoIntencao extends StatelessWidget {
  const _CartaoIntencao({
    required this.intencao,
    this.compacto = false,
    this.alturaImagem,
    this.mostrarAcoes = true,
    this.onFeita,
    this.onEditar,
    this.onExcluir,
  });

  final IntencaoTerco intencao;
  final bool compacto;
  final double? alturaImagem;
  final bool mostrarAcoes;
  final VoidCallback? onFeita;
  final VoidCallback? onEditar;
  final VoidCallback? onExcluir;

  @override
  Widget build(BuildContext context) {
    final categoria = _categoriaIntencao(intencao.categoria);
    final cor =
        _coresIntencao[intencao.cor.clamp(0, _coresIntencao.length - 1)];
    final feita = intencao.feita;
    Widget imagem = Image.asset(
      _imagemIntencao(intencao.imagem),
      height: alturaImagem ?? (compacto ? 190 : 235),
      width: double.infinity,
      fit: BoxFit.cover,
    );
    if (feita) {
      imagem = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          .2126, .7152, .0722, 0, 0, //
          .2126, .7152, .0722, 0, 0, //
          .2126, .7152, .0722, 0, 0, //
          0, 0, 0, 1, 0,
        ]),
        child: imagem,
      );
    }
    Widget selo(IconData icone, String texto) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 19, color: corTextoSobre(cor)),
          const SizedBox(width: 7),
          Text(
            texto,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: corTextoSobre(cor),
            ),
          ),
        ],
      ),
    );
    Widget acao(
      IconData icone,
      String texto,
      VoidCallback? onTap, {
      bool destaque = false,
    }) => Material(
      color: destaque
          ? cor
          : Color.lerp(ShemaColors.superficieLimpa, cor, .28)!,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icone,
                size: 20,
                color: destaque ? corTextoSobre(cor) : ShemaColors.marfim,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    texto,
                    maxLines: 1,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: destaque ? corTextoSobre(cor) : ShemaColors.marfim,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        color: ShemaColors.superficieLimpa,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                imagem,
                Positioned(
                  left: 16,
                  bottom: 14,
                  child: selo(categoria.icone, categoria.nome),
                ),
                if (feita)
                  Positioned(
                    right: 16,
                    top: 14,
                    child: selo(Icons.check_circle, 'Já foi'),
                  ),
              ],
            ),
            Container(height: 4, color: cor),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                children: [
                  Text(
                    intencao.texto.trim().isEmpty
                        ? 'Sua intenção'
                        : intencao.texto.trim(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'ShemaSerif',
                      fontSize: compacto ? 22 : 26,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: feita ? ShemaColors.areia : ShemaColors.marfim,
                      decoration: feita
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  if (mostrarAcoes) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: acao(
                            feita ? Icons.undo : Icons.check_circle_outline,
                            feita ? 'Desmarcar' : 'Já foi',
                            onFeita,
                            destaque: !feita,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: acao(
                            Icons.palette_outlined,
                            'Personalizar',
                            onEditar,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Excluir intenção',
                          icon: const Icon(Icons.delete_outline),
                          color: ShemaColors.douradoClaro,
                          onPressed: onExcluir,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniaturaImagemIntencao extends StatelessWidget {
  const _MiniaturaImagemIntencao({
    required this.opcao,
    required this.selecionada,
    required this.onTap,
  });

  final _CategoriaIntencao opcao;
  final bool selecionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selecionada,
      label: 'Imagem ${opcao.nome}',
      child: GestureDetector(
        key: ValueKey('imagem-${opcao.id}'),
        onTap: onTap,
        child: Container(
          height: 118,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selecionada ? ShemaColors.dourado : Colors.transparent,
              width: 3,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(opcao.imagem, fit: BoxFit.cover),
                if (selecionada)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: ShemaColors.dourado,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 17,
                        color: ShemaColors.tinta,
                      ),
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

/// Editor do cartão: prévia ao vivo, texto, categoria, imagem e
/// cor. Guardar devolve `true` para o feed se atualizar.
class _EditorIntencaoScreen extends StatefulWidget {
  const _EditorIntencaoScreen({required this.store, this.intencao});

  final ShemaStore store;
  final IntencaoTerco? intencao;

  @override
  State<_EditorIntencaoScreen> createState() => _EditorIntencaoScreenState();
}

class _EditorIntencaoScreenState extends State<_EditorIntencaoScreen> {
  late final TextEditingController _controlador = TextEditingController(
    text: widget.intencao?.texto ?? '',
  );
  late String _categoria = widget.intencao?.categoria ?? 'familia';
  late String _imagem = widget.intencao?.imagem ?? _categoria;
  late int _cor = widget.intencao?.cor ?? 0;
  bool _semTexto = false;

  @override
  void initState() {
    super.initState();
    _controlador.addListener(_aoDigitar);
  }

  void _aoDigitar() {
    if (mounted) setState(() => _semTexto = false);
  }

  @override
  void dispose() {
    _controlador.removeListener(_aoDigitar);
    _controlador.dispose();
    super.dispose();
  }

  IntencaoTerco get _previa => IntencaoTerco(
    texto: _controlador.text,
    feita: widget.intencao?.feita ?? false,
    categoria: _categoria,
    imagem: _imagem,
    cor: _cor,
  );

  void _guardar() {
    final texto = _controlador.text.trim();
    if (texto.isEmpty) {
      setState(() => _semTexto = true);
      return;
    }
    final existente = widget.intencao;
    if (existente == null) {
      widget.store.perfil.intencoesTerco.insert(
        0,
        IntencaoTerco(
          texto: texto,
          categoria: _categoria,
          imagem: _imagem,
          cor: _cor,
        ),
      );
    } else {
      existente
        ..texto = texto
        ..categoria = _categoria
        ..imagem = _imagem
        ..cor = _cor;
    }
    widget.store.atualizar();
    Navigator.of(context).pop(true);
  }

  Widget _tituloSecao(String texto) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(texto, style: estiloTitulo(24)),
    ),
  );

  Widget _controles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Vidro(
          raio: BorderRadius.circular(28),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: TextField(
            key: const ValueKey('campo-intencao'),
            controller: _controlador,
            minLines: 3,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: 'Escreva sua intenção',
              border: InputBorder.none,
              errorText: _semTexto ? 'Escreva a intenção' : null,
            ),
            style: const TextStyle(
              fontSize: 19,
              height: 1.35,
              fontWeight: FontWeight.w700,
              color: ShemaColors.marfim,
            ),
          ),
        ),
        _tituloSecao('Categoria'),
        // Tags simétricas preenchendo a largura antes de quebrar.
        TagsSimetricas(
          larguraMinima: 132,
          children: [
            for (final categoria in _categoriasIntencao)
              _FiltroIntencao(
                key: ValueKey('categoria-${categoria.id}'),
                rotulo: categoria.nome,
                icone: categoria.icone,
                cor: categoria.cor,
                selecionado: _categoria == categoria.id,
                onTap: () => setState(() {
                  _categoria = categoria.id;
                  _imagem = categoria.id;
                }),
              ),
          ],
        ),
        _tituloSecao('Imagem'),
        TagsSimetricas(
          larguraMinima: 72,
          espaco: 11,
          espacoFileiras: 11,
          children: [
            for (var i = 0; i < _categoriasIntencao.length; i++)
              _MiniaturaImagemIntencao(
                opcao: _categoriasIntencao[i],
                selecionada: _imagem == _categoriasIntencao[i].id,
                onTap: () =>
                    setState(() => _imagem = _categoriasIntencao[i].id),
              ),
          ],
        ),
        _tituloSecao('Cor'),
        TagsSimetricas(
          larguraMinima: 46,
          espaco: 10,
          children: [
            for (var i = 0; i < _coresIntencao.length; i++)
              Semantics(
                button: true,
                label: 'Cor ${i + 1}',
                child: GestureDetector(
                  key: ValueKey('cor-intencao-$i'),
                  onTap: () => setState(() => _cor = i),
                  child: Center(
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: _coresIntencao[i],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _cor == i
                              ? ShemaColors.marfim
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: _cor == i
                          ? Icon(
                              Icons.check,
                              color: corTextoSobre(_coresIntencao[i]),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tamanho = MediaQuery.sizeOf(context);
    final deitado = tamanho.width > tamanho.height;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        seguroTopo: false,
        child: RolagemFlutuante(
          folgaTopoInicial: 90,
          folgaBaseInicial: 110,
          topo: Cabecalho(
            titulo: widget.intencao == null
                ? 'Nova intenção'
                : 'Personalizar intenção',
          ),
          base: BotaoPrincipal(
            texto: 'Guardar intenção',
            icone: Icons.favorite,
            cor: ShemaColors.vinho,
            onPressed: _guardar,
          ),
          builder: (context, folgaTopo, folgaBase) => deitado
              ? Padding(
                  padding: EdgeInsets.fromLTRB(18, folgaTopo, 18, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: SingleChildScrollView(
                          padding: EdgeInsets.only(bottom: folgaBase),
                          child: _CartaoIntencao(
                            intencao: _previa,
                            compacto: true,
                            alturaImagem: 116,
                            mostrarAcoes: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 6,
                        child: SingleChildScrollView(
                          padding: EdgeInsets.only(bottom: folgaBase),
                          child: _controles(),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: EdgeInsets.fromLTRB(18, folgaTopo, 18, folgaBase),
                  children: [
                    _CartaoIntencao(intencao: _previa, mostrarAcoes: false),
                    const SizedBox(height: 20),
                    _controles(),
                  ],
                ),
        ),
      ),
    );
  }
}

class _CardOracao extends StatelessWidget {
  const _CardOracao({
    this.estilo = EstiloCardsOracoes.transparente,
    required this.oracao,
    required this.cor,
    required this.onTap,
  });

  final EstiloCardsOracoes estilo;
  final Oracao oracao;
  final Color cor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final conteudo = LayoutBuilder(
      builder: (context, limites) {
        final compacto = limites.maxHeight < 130;
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SimboloOracao(
                simbolo: oracao.simbolo,
                cor: cor,
                tamanho: compacto ? 23 : 42,
              ),
              SizedBox(height: compacto ? 3 : 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  oracao.titulo,
                  maxLines: 1,
                  style: estiloTitulo(compacto ? 15 : 19),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  oracao.tituloLatim,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: compacto ? 11 : 14,
                    fontWeight: FontWeight.w800,
                    color: Color.lerp(cor, ShemaColors.marfim, .35),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (estilo == EstiloCardsOracoes.semCard) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(10), child: conteudo),
      );
    }
    return ShemaCard(
      cor: Color.lerp(ShemaColors.superficieLimpa, cor, .10)!,
      alpha: estilo == EstiloCardsOracoes.transparente ? .26 : null,
      elevacao: estilo == EstiloCardsOracoes.transparente ? .22 : 1,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: conteudo,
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

Future<ResultadoVoz> _falarTexto(
  BuildContext context, {
  required ShemaStore store,
  required VozLeitura voz,
  required String texto,
  required IdiomaOracao idioma,
  String? oracaoId,
}) async {
  if (!store.perfil.somLigado) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('O som está desligado.')));
    return ResultadoVoz.falhou;
  }
  final resultado = await voz.falar(
    texto: texto,
    idioma: idioma,
    perfil: perfilVozPorId(store.perfil.vozPerfil),
    vozAparelho: store.perfil.vozAparelho,
    oracaoId: oracaoId,
  );
  // A voz é gravada e embutida: nada aqui depende do aparelho.
  // Cancelada não avisa nada; sem gravação e falha de verdade
  // avisam o que realmente aconteceu, sem empilhar avisos.
  final aviso = switch (resultado) {
    ResultadoVoz.semGravacao => 'Esta oração ainda não tem voz gravada.',
    ResultadoVoz.falhou => 'Não consegui tocar a voz gravada.',
    _ => null,
  };
  if (aviso != null && context.mounted) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(aviso)));
  }
  return resultado;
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
    final resultado = await _falarTexto(
      context,
      store: widget.store,
      voz: _voz,
      texto: widget.oracao.textoEm(idioma),
      idioma: idioma,
      oracaoId: widget.oracao.id,
    );
    if (mounted && resultado != ResultadoVoz.cancelada) {
      setState(() => _falando = resultado == ResultadoVoz.falando);
    }
  }

  Widget _texto(IdiomaOracao idioma, Color cor) {
    // Oração inteira na mesma página, sem setinha/paginação
    // (Cainã): fonte ajustada para caber; só oração muito
    // grande rola na vertical.
    final texto = widget.oracao.textoEm(idioma);
    // Sem card atrás da oração (Cainã, 2026-12-22): título e
    // texto direto sobre o fundo, com sombra suave para ler.
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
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
                final estilo = TextStyle(
                  fontSize: estimada.clamp(14.0, 23.0),
                  height: 1.42,
                  fontWeight: FontWeight.w600,
                  color: ShemaColors.marfim,
                  shadows: const [
                    Shadow(color: Colors.black54, blurRadius: 10),
                  ],
                );
                final corpo = Text(
                  texto,
                  textAlign: TextAlign.justify,
                  style: estilo,
                );
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: limites.maxHeight),
                    child: Center(child: corpo),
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
        child: Stack(
          children: [
            const ArteFundoKiko('virgem-do-caminho', opacidade: .55),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 8, 18, deitado ? 10 : 20),
              child: Column(
                children: [
                  Cabecalho(
                    titulo: widget.oracao.titulo,
                    acao: AvatarJogador(
                      estilo: widget.store.perfil.estilo.copyWith(
                        personagem: perfilVozPorId(
                          widget.store.perfil.vozPerfil,
                        ).personagem,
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
                              Expanded(
                                child: _texto(IdiomaOracao.portugues, cor),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: _texto(IdiomaOracao.latim, cor)),
                            ],
                          )
                        : _texto(_idioma, cor),
                  ),
                  const SizedBox(height: 12),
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
          ],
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
  IdiomaOracao _idioma = IdiomaOracao.portugues;
  bool _falando = false;

  VozLeitura get _voz => widget.voz ?? VozLeituraAparelho();

  @override
  void initState() {
    super.initState();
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
    final resultado = await _falarTexto(
      context,
      store: widget.store,
      voz: _voz,
      texto: texto,
      idioma: _idioma,
      oracaoId: oracaoAveMaria.id,
    );
    if (mounted && resultado != ResultadoVoz.cancelada) {
      setState(() => _falando = resultado == ResultadoVoz.falando);
    }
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
              widget.store.perfil.vozAparelho = '';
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
                Text(
                  perfil.descricao,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: ShemaColors.areia,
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
    // Decodifica já as pinturas do conjunto do dia, ainda na
    // tela de escolha: ao chegar no 1º mistério a pintura tem
    // de estar pronta, não decodificando (Cainã viu os dois
    // primeiros mistérios sem imagem em 2026-12-23).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (var d = 1; d <= 5; d++) {
        unawaited(
          _ImagemSanto.precarregar(
            context,
            'assets/misterios_b64/${_conjunto.id}-$d.webp.b64',
          ),
        );
      }
    });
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
            // Cards dos mistérios transparentes sobre a caverna;
            // o escolhido só acende um pouco mais.
            cor: conjunto == _conjunto
                ? Color.lerp(ShemaColors.pastelVinho, ShemaColors.vinho, .36)!
                : ShemaColors.superficie,
            alpha: conjunto == _conjunto ? .42 : .14,
            elevacao: .45,
            padding: const EdgeInsets.all(10),
            onTap: () {
              setState(() => _conjunto = conjunto);
              for (var d = 1; d <= 5; d++) {
                unawaited(
                  _ImagemSanto.precarregar(
                    context,
                    'assets/misterios_b64/${conjunto.id}-$d.webp.b64',
                  ),
                );
              }
            },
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
        const SizedBox(height: 12),
        BotaoPrincipal(
          texto: continuar ? 'Continuar o terço' : 'Começar o terço',
          icone: Icons.play_arrow,
          cor: ShemaColors.vinho,
          altura: deitado ? 50 : 62,
          onPressed: () => _comecar(continuar: continuar),
        ),
      ],
    );

    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        child: Stack(
          children: [
            const ArteFundoKiko('virgem-do-caminho', opacidade: .55),
            Padding(
              padding: EdgeInsets.fromLTRB(18, 8, 18, deitado ? 10 : 20),
              child: Column(
                children: [
                  // Sem card atrás dela: só a Aparecida no topo,
                  // voltar flutuando à esquerda.
                  SizedBox(
                    height: deitado ? 48 : 64,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, size: 24),
                            color: ShemaColors.douradoClaro,
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        IconeNossaSenhoraAparecida(altura: deitado ? 42 : 52),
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
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    AvatarJogador(
                                      estilo: widget.store.perfil.estilo
                                          .copyWith(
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
          ],
        ),
      ),
    );
  }
}

/// Tipografia da oração no terço: serifada do missal (ShemaSerif,
/// já embutida e licenciada), título dourado e texto marfim com
/// respiro — em vez do peso padrão que o Cainã achou feio.
TextStyle estiloTituloOracaoTerco(double tamanho) => TextStyle(
  fontFamily: 'ShemaSerif',
  fontSize: tamanho,
  fontWeight: FontWeight.w700,
  letterSpacing: .25,
  height: 1.12,
  color: ShemaColors.douradoClaro,
  shadows: const [Shadow(color: Colors.black54, blurRadius: 12)],
);

TextStyle estiloTextoOracaoTerco(double tamanho) => TextStyle(
  fontFamily: 'ShemaSerif',
  fontSize: tamanho,
  fontWeight: FontWeight.w700,
  letterSpacing: .15,
  height: 1.52,
  color: ShemaColors.marfim,
  shadows: const [Shadow(color: Colors.black54, blurRadius: 10)],
);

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
  late final List<PassoTerco> _passos = passosDoTerco(
    widget.conjunto,
    intencoes: widget.store.perfil.intencoesAtivas,
  );
  late int _passo = widget.passoInicial.clamp(0, _passos.length);
  late IdiomaOracao _idioma = widget.idioma;
  bool _falando = false;

  VozLeitura get _voz => widget.voz ?? VozLeituraAparelho();
  bool get _terminou => _passo >= _passos.length;
  PassoTerco get _atual => _passos[_passo.clamp(0, _passos.length - 1)];

  @override
  void initState() {
    super.initState();
    // Pré-carrega E decodifica as pinturas dos 5 mistérios
    // para o fundo trocar sem piscar a caverna ao chegar na
    // dezena. Só ler os bytes não bastava: a decodificação do
    // webp ficava para a primeira exibição e os dois primeiros
    // mistérios apareciam sem pintura no aparelho do Cainã
    // (2026-12-23).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (var d = 1; d <= 5; d++) {
        unawaited(
          _ImagemSanto.precarregar(
            context,
            'assets/misterios_b64/${widget.conjunto.id}-$d.webp.b64',
          ),
        );
      }
    });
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
    final resultado = await _falarTexto(
      context,
      store: widget.store,
      voz: _voz,
      texto: _atual.oracaoId == null
          ? '${_atual.tituloEm(_idioma)}. ${_atual.textoEm(_idioma)}'
          : _atual.textoEm(_idioma),
      idioma: _idioma,
      // Um narrador só no terço inteiro: a voz gravada escolhida
      // no perfil (Serena feminina ou Forte masculina) lê cada
      // passo, mistérios incluídos, sem voz do aparelho no meio.
      // Configurar a voz é só no perfil, nunca no terço. A música
      // para enquanto o narrador lê.
      oracaoId: _atual.oracaoId,
    );
    if (mounted && resultado != ResultadoVoz.cancelada) {
      setState(() => _falando = resultado == ResultadoVoz.falando);
    }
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
    if (widget.store.perfil.vozAutomaticaTerco && !_terminou) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ouvir());
    }
  }

  /// Toque direto numa conta: vai àquela parte (ex.: a conta
  /// grande do 2º mistério), sem passar pelas contas do meio.
  void _irParaConta(ContaTerco conta) {
    final destino = passoDaContaTerco(_passos, conta);
    if (destino == _passo && !_terminou) return;
    unawaited(_voz.parar());
    ShemaSom.instancia.vibrarLeve();
    setState(() {
      _passo = destino;
      _falando = false;
    });
    _guardar();
    if (widget.store.perfil.vozAutomaticaTerco && !_terminou) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ouvir());
    }
  }

  /// Mistério abrindo a dezena: título dourado, reflexão
  /// justificada e o fruto — sem a leitura na tela do terço
  /// (decisão do Cainã): a passagem completa abre num modal,
  /// pelo botão. Tocar fora do botão avança a conta.
  // Bloco de texto com altura própria (shrink-wrap): é isso que
  // permite à Aparecida ficar sempre no meio da altura entre as
  // contas do topo e o começo do texto, curto ou longo. Se o
  // bloco passar da altura máxima, o FittedBox encolhe tudo um
  // fio, sem corte nem rolagem.
  Widget _misterioNoMeio(bool deitado, double largura) {
    final passo = _atual;
    final misterio = passo.misterio!;
    final latim = _idioma == IdiomaOracao.latim;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: largura,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              passo.tituloEm(_idioma),
              textAlign: TextAlign.center,
              style: estiloTituloOracaoTerco(deitado ? 14 : 16)
                  .copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                misterio.tituloEm(_idioma),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: estiloTituloOracaoTerco(deitado ? 22 : 26),
              ),
            ),
            SizedBox(height: deitado ? 10 : 16),
            Text(
              misterio.explicacaoEm(_idioma),
              textAlign: TextAlign.justify,
              style: estiloTextoOracaoTerco(deitado ? 17 : 20.5),
            ),
            SizedBox(height: deitado ? 10 : 14),
            Text(
              latim
                  ? 'Fructus: ${misterio.frutoLatim}'
                  : 'Fruto: ${misterio.fruto}',
              textAlign: TextAlign.center,
              style: estiloTituloOracaoTerco(deitado ? 15 : 17)
                  .copyWith(fontStyle: FontStyle.italic),
            ),
            SizedBox(height: deitado ? 8 : 14),
            Vidro(
              raio: BorderRadius.circular(999),
              elevacao: .8,
              child: TextButton.icon(
                icon: const Icon(Icons.menu_book, size: 22),
                label: Text(
                  latim
                      ? 'Lectio · ${misterio.referencia}'
                      : 'Ler a passagem · ${misterio.referencia}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: ShemaColors.douradoClaro,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: deitado ? 7 : 11,
                  ),
                ),
                onPressed: () => _abrirLeitura(misterio, passo.dezena ?? 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Leitura completa do mistério num modal: a passagem inteira
  /// da referência, versículo a versículo, na Bíblia embutida.
  /// Em latim vai o versículo central na Vulgata, que é o texto
  /// latino que o app tem. A voz pode ler a passagem no modal.
  Future<void> _abrirLeitura(Misterio misterio, int dezena) async {
    unawaited(_voz.parar());
    if (mounted) setState(() => _falando = false);
    final latim = _idioma == IdiomaOracao.latim;
    var falandoModal = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (contextoModal) {
        final altura = MediaQuery.sizeOf(contextoModal).height * .88;
        return StatefulBuilder(
          builder: (contextoModal, setModal) => Container(
            height: altura,
            decoration: const BoxDecoration(
              color: Color(0xFF101112),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: ShemaColors.areia.withValues(alpha: .45),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        misterio.tituloEm(_idioma),
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: estiloTituloOracaoTerco(24),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      latim ? misterio.leituraReferencia : misterio.referencia,
                      textAlign: TextAlign.center,
                      style: estiloTituloOracaoTerco(16)
                          .copyWith(fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: latim
                          ? SingleChildScrollView(
                              child: Text(
                                misterio.leituraLatim,
                                textAlign: TextAlign.justify,
                                style: estiloTextoOracaoTerco(19)
                                    .copyWith(fontStyle: FontStyle.italic),
                              ),
                            )
                          : FutureBuilder<Biblia>(
                              future: Biblia.carregar(),
                              builder: (context, foto) {
                                if (!foto.hasData) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                                final versiculos = foto.data!.resolver(
                                  misterio.referencia,
                                );
                                return SingleChildScrollView(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        for (final v in versiculos) ...[
                                          TextSpan(
                                            text: '${v.numero} ',
                                            style: estiloTituloOracaoTerco(13),
                                          ),
                                          TextSpan(
                                            text: '${v.texto} ',
                                            style: estiloTextoOracaoTerco(18.5),
                                          ),
                                        ],
                                      ],
                                    ),
                                    textAlign: TextAlign.justify,
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 14),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Vidro(
                            raio: BorderRadius.circular(999),
                            elevacao: .8,
                            child: TextButton.icon(
                              icon: Icon(
                                falandoModal ? Icons.stop : Icons.volume_up,
                                size: 24,
                              ),
                              label: Text(
                                falandoModal ? 'Parar' : 'Ouvir a leitura',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: ShemaColors.douradoClaro,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 11,
                                ),
                              ),
                              onPressed: () async {
                                if (falandoModal) {
                                  await _voz.parar();
                                  setModal(() => falandoModal = false);
                                  return;
                                }
                                final texto = latim
                                    ? misterio.leituraLatim
                                    : (await Biblia.carregar())
                                          .resolver(misterio.referencia)
                                          .map((v) => v.texto)
                                          .join(' ');
                                if (!contextoModal.mounted) return;
                                final resultado = await _falarTexto(
                                  contextoModal,
                                  store: widget.store,
                                  voz: _voz,
                                  texto: texto,
                                  idioma: _idioma,
                                  // Leitura gravada no mesmo narrador
                                  // do perfil, como o terço inteiro.
                                  oracaoId:
                                      'leitura-misterio-${widget.conjunto.id}-$dezena',
                                );
                                if (resultado != ResultadoVoz.cancelada) {
                                  setModal(
                                    () => falandoModal =
                                        resultado == ResultadoVoz.falando,
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Vidro(
                            raio: BorderRadius.circular(999),
                            elevacao: .8,
                            child: TextButton(
                              onPressed: () {
                                unawaited(_voz.parar());
                                Navigator.of(contextoModal).pop();
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: ShemaColors.marfim,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 11,
                                ),
                              ),
                              child: const Text(
                                'Fechar',
                                style: TextStyle(fontWeight: FontWeight.w900),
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
          ),
        );
      },
    );
    unawaited(_voz.parar());
  }

  Widget _intencoesNoMeio(bool deitado, double largura) {
    final passo = _atual;
    final linhas = passo.textoEm(_idioma).split('\n');
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: largura,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                passo.tituloEm(_idioma),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: estiloTituloOracaoTerco(deitado ? 25 : 30),
              ),
            ),
            SizedBox(height: deitado ? 12 : 16),
            for (final linha in linhas)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Icon(
                        Icons.favorite,
                        size: 20,
                        color: ShemaColors.douradoClaro,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        linha,
                        textAlign: TextAlign.justify,
                        style: estiloTextoOracaoTerco(deitado ? 17 : 20),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _oracaoNoMeio(bool deitado, double largura) {
    final passo = _atual;
    if (passo.tipo == TipoPassoTerco.misterio) {
      return _misterioNoMeio(deitado, largura);
    }
    if (passo.tipo == TipoPassoTerco.intencoes) {
      return _intencoesNoMeio(deitado, largura);
    }
    final texto = passo.textoEm(_idioma);
    // Largura quase toda de dentro da volta, sem encostar nas
    // contas; altura própria, para ela ficar no meio do vão
    // entre as contas do topo e o texto.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: largura,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (passo.misterio case final misterio?) ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  misterio.tituloEm(_idioma),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: estiloTituloOracaoTerco(deitado ? 13.5 : 16.5)
                      .copyWith(fontStyle: FontStyle.italic),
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
                style: estiloTituloOracaoTerco(deitado ? 25 : 30),
              ),
            ),
            SizedBox(height: deitado ? 12 : 14),
            Text(
              texto,
              textAlign: TextAlign.justify,
              // Serifada é mais larga: um ponto menor mantém a
              // oração larga sem apertar.
              style: estiloTextoOracaoTerco(switch (texto.length) {
                > 420 => deitado ? 14.4 : 16.4,
                > 260 => deitado ? 16.2 : 18.8,
                _ => deitado ? 18.5 : 22.5,
              }),
            ),
          ],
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

  /// Setinha de voltar ao aplicativo, embaixo com os outros
  /// botões (não mais no topo, onde o toque avançava a conta).
  Widget _botaoSair() {
    return Vidro(
      raio: BorderRadius.circular(999),
      elevacao: .8,
      child: IconButton(
        constraints: const BoxConstraints.tightFor(width: 42, height: 42),
        icon: const Icon(Icons.arrow_back, size: 24),
        color: ShemaColors.douradoClaro,
        tooltip: 'Voltar às orações',
        onPressed: () => Navigator.of(context).maybePop(),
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
    // Voz automática lê tudo no idioma novo: oração ou mistério.
    if (widget.store.perfil.vozAutomaticaTerco && !_terminou) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ouvir());
    }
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
                  _botaoSair(),
                  const SizedBox(width: 8),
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _botaoSair(),
                        const SizedBox(width: 8),
                        idioma,
                      ],
                    ),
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
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          Text('Amém', style: estiloTituloOracaoTerco(42)),
          const SizedBox(height: 8),
          Text(
            widget.conjunto.tituloEm(_idioma),
            textAlign: TextAlign.center,
            style: estiloTituloOracaoTerco(17)
                .copyWith(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deitado = MediaQuery.sizeOf(context).height < 520;
    // A volta acompanha o formato da tela na parte de cima; a
    // oração fica bem no meio da caverna preta e acinzentada,
    // sem iluminação no centro, e o pendente
    // desce pelo centro até a cruz, com os botões fora da volta,
    // embaixo, dos lados da cruz.
    // Pintura clássica do mistério como fundo de tela cheia
    // durante a dezena inteira (Cainã, 2026-12-22); fora dos
    // mistérios volta a caverna. Véu escuro por cima para a
    // oração e as contas continuarem legíveis.
    final dezenaAtual = _terminou ? null : _atual.dezena;
    return Scaffold(
      body: FundoShema(
        cavernaRealista: true,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 700),
                child: dezenaAtual == null
                    ? const SizedBox.expand(key: ValueKey('sem-pintura'))
                    : Stack(
                        key: ValueKey(
                          'pintura-${widget.conjunto.id}-$dezenaAtual',
                        ),
                        fit: StackFit.expand,
                        children: [
                          _ImagemSanto(
                            'assets/misterios_b64/'
                            '${widget.conjunto.id}-$dezenaAtual.webp.b64',
                            fit: BoxFit.cover,
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                // Véu leve: o anterior (55–65% de
                                // preto) apagava as pinturas mais
                                // escuras a ponto de parecer que
                                // não havia imagem (2026-12-23).
                                colors: [
                                  Color(0x66000000),
                                  Color(0x4D000000),
                                  Color(0x80000000),
                                ],
                                stops: [0, 0.45, 1],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _TercoVoltaPainter(
                  passo: _terminou ? null : _atual,
                  indicePasso: _passo,
                  totalPassos: _passos.length,
                ),
              ),
            ),
            // Ela dentro do terço, sem card atrás, sempre no
            // meio da altura entre o texto e o terço (pedido do
            // Cainã): o bloco de texto tem altura própria e os
            // vãos de cima e de baixo dividem o que sobra em
            // partes iguais, com ela centrada no vão de cima —
            // ou seja, a meio caminho entre as contas do topo e
            // o começo do texto, seja ele curto ou longo. O topo
            // da área fica logo abaixo das contas do topo.
            Padding(
              padding: EdgeInsets.fromLTRB(14, deitado ? 20 : 24, 14, 10),
              child: Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, limites) {
                        final larguraTexto =
                            limites.maxWidth - (deitado ? 88 : 60);
                        final conteudo = Column(
                          children: [
                            Expanded(
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: IconeNossaSenhoraAparecida(
                                    altura: deitado ? 64 : 104,
                                  ),
                                ),
                              ),
                            ),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                // Deitado, teto menor: o botão do
                                // mistério não encosta nas contas
                                // da base da volta.
                                maxHeight:
                                    limites.maxHeight * (deitado ? .54 : .66),
                              ),
                              child: _terminou
                                  ? _fim()
                                  : _oracaoNoMeio(deitado, larguraTexto),
                            ),
                            const Expanded(child: SizedBox.shrink()),
                          ],
                        );
                        if (_terminou) return conteudo;
                        return Semantics(
                          button: true,
                          label: 'Próxima conta',
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _avancar,
                            child: conteudo,
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    height: deitado ? 54 : 104,
                    child: _comandosFora(deitado),
                  ),
                ],
              ),
            ),
            // Contas clicáveis por cima de tudo, só no círculo
            // de cada conta: tocar vai direto àquela parte e
            // nunca avança a oração por engano. Fora dos
            // círculos o toque segue para o centro/botões.
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, limites) {
                  final geo = geometriaTerco(
                    Size(limites.maxWidth, limites.maxHeight),
                  );
                  Widget toque(Offset centro, ContaTerco conta, String rotulo) {
                    const diametro = 36.0;
                    return Positioned(
                      left: centro.dx - diametro / 2,
                      top: centro.dy - diametro / 2,
                      width: diametro,
                      height: diametro,
                      child: Semantics(
                        button: true,
                        label: rotulo,
                        child: GestureDetector(
                          key: ValueKey(
                            'conta-terco-${conta.lugar.name}-${conta.indice}',
                          ),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _irParaConta(conta),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    );
                  }

                  return Stack(
                    children: [
                      for (var i = 0; i < totalContasVoltaTerco; i++)
                        toque(
                          geo.centrosVolta[i],
                          ContaTerco(
                            LugarContaTerco.volta,
                            indice: i,
                            grande: i == 10 || i == 21 || i == 32 || i == 43,
                          ),
                          (i == 10 || i == 21 || i == 32 || i == 43)
                              ? '${i ~/ 11 + 2}º mistério'
                              : 'Ave Maria ${i % 11 + 1} da ${i ~/ 11 + 1}ª dezena',
                        ),
                      toque(
                        geo.medalha,
                        const ContaTerco(LugarContaTerco.medalha, grande: true),
                        '1º mistério',
                      ),
                      for (var i = 0; i < 3; i++)
                        toque(
                          geo.pendentes[i],
                          ContaTerco(LugarContaTerco.pendente, indice: i),
                          'Ave Maria inicial ${i + 1}',
                        ),
                      toque(
                        geo.grandePendente,
                        const ContaTerco(
                          LugarContaTerco.pendenteGrande,
                          grande: true,
                        ),
                        'Pai Nosso inicial',
                      ),
                      toque(
                        geo.cruz,
                        const ContaTerco(LugarContaTerco.cruz, grande: true),
                        'Sinal da cruz',
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Geometria do terço desenhado em volta da tela, separada do
/// pintor para o teste conferir que nenhuma conta fica por cima
/// da outra — sobretudo antes do entremeio, onde o Cainã viu
/// bolinhas encostadas.
class GeometriaTerco {
  const GeometriaTerco({
    required this.centro,
    required this.topoVolta,
    required this.baseVolta,
    required this.semiLargura,
    required this.semiAltura,
    required this.caminho,
    required this.centrosVolta,
    required this.medalha,
    required this.pendentes,
    required this.grandePendente,
    required this.cruz,
    required this.raioPequena,
    required this.raioGrande,
    required this.raioMedalha,
    required this.raioPendentePequena,
    required this.raioPendenteGrande,
  });

  final Offset centro;
  final double topoVolta;
  final double baseVolta;
  final double semiLargura;
  final double semiAltura;

  /// Pontos do cordão da volta, amostrados a partir da base.
  final List<Offset> caminho;

  /// Centros das 54 contas da volta, na ordem dos dedos.
  final List<Offset> centrosVolta;
  final Offset medalha;
  final List<Offset> pendentes;
  final Offset grandePendente;
  final Offset cruz;
  final double raioPequena;
  final double raioGrande;
  final double raioMedalha;
  final double raioPendentePequena;
  final double raioPendenteGrande;

  double raioDaVolta(int indice) =>
      indice == 10 || indice == 21 || indice == 32 || indice == 43
      ? raioGrande
      : raioPequena;
}

GeometriaTerco geometriaTerco(Size size) {
  final deitado = size.height < 520;
  const margem = 12.0;
  // Sem card no topo e com ela dentro da volta: a volta sobe
  // até o espaço superior da tela, só com respiro das contas.
  // Embaixo, reserva maior para o pendente respirar — o Cainã
  // viu no aparelho as bolinhas do início ainda muito coladas —
  // com os botões (idioma incluído) dos lados da cruz.
  final topoVolta = deitado ? 12.0 : 14.0;
  final reservaBaixo = deitado ? 114.0 : 154.0;
  final baseVolta = size.height - reservaBaixo;
  final centro = Offset(size.width / 2, (topoVolta + baseVolta) / 2);
  final a = size.width / 2 - margem;
  final b = (baseVolta - topoVolta) / 2;

  // Superelipse bem quadrada: laterais e topo retos, cantos
  // curtos, abraçando o formato da tela sem desperdiçar os cantos.
  Offset ponto(double angulo) {
    const n = 7.0;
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

  // O entremeio é a 55ª conta do laço: o vão da base vale um
  // espaçamento de conta, então as vizinhas da medalha ficam à
  // mesma distância de todas as outras — nada colado nem buraco.
  final vao = (perimetro / (totalContasVoltaTerco + 1)) / perimetro;
  final centrosVolta = [
    for (var i = 0; i < totalContasVoltaTerco; i++)
      naVolta(vao / 2 + (i + .5) / totalContasVoltaTerco * (1 - vao)),
  ];

  final medalha = Offset(centro.dx, baseVolta);
  // Pendente com passo bem folgado e contas um fio menores que
  // as da volta: medalha, três Ave Marias e Pai Nosso separados
  // de verdade, mesmo com a conta atual um pouco maior.
  final passoPendente = deitado ? 20.5 : 26.5;
  return GeometriaTerco(
    centro: centro,
    topoVolta: topoVolta,
    baseVolta: baseVolta,
    semiLargura: a,
    semiAltura: b,
    caminho: caminho,
    centrosVolta: centrosVolta,
    medalha: medalha,
    pendentes: [
      for (var i = 1; i <= 3; i++) medalha + Offset(0, passoPendente * i),
    ],
    grandePendente: medalha + Offset(0, passoPendente * 4),
    cruz: Offset(centro.dx, size.height - (deitado ? 12 : 16)),
    raioPequena: deitado ? 6.9 : 8.2,
    raioGrande: deitado ? 10.0 : 11.6,
    raioMedalha: deitado ? 9.8 : 12.0,
    raioPendentePequena: deitado ? 6.2 : 7.4,
    raioPendenteGrande: deitado ? 9.0 : 10.4,
  );
}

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
      TipoPassoTerco.providencia ||
      TipoPassoTerco.conclusao => 2,
      _ => p.titulo.contains('Papa') ? 2 : 0,
    };
  }

  ContaTerco? get _atual => passo == null ? null : contaDoPassoTerco(passo!);

  @override
  void paint(Canvas canvas, Size size) {
    final deitado = size.height < 520;
    final geo = geometriaTerco(size);
    final caminho = geo.caminho;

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

    // Fio do pendente e ligação da medalha com as vizinhas da
    // volta, desenhados já aqui, antes de qualquer bolinha: o
    // Cainã viu no aparelho o fio passando por cima da primeira
    // conta de cada lado depois do entremeio, porque a ligação
    // era desenhada depois das contas da volta.
    final fioPendente = Paint()
      ..color = ShemaColors.dourado.withValues(alpha: .78)
      ..strokeWidth = 2.7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(geo.medalha, geo.cruz, fioPendente);
    canvas.drawLine(geo.medalha, geo.centrosVolta.first, fioPendente);
    canvas.drawLine(geo.medalha, geo.centrosVolta.last, fioPendente);

    final atual = _atual;
    final fase = _fase;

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
        // Halo contido: marca a conta sem invadir as vizinhas,
        // sobretudo no pendente antes do entremeio.
        canvas.drawCircle(
          pos,
          raio + 6,
          Paint()..color = ShemaColors.dourado.withValues(alpha: .30),
        );
        canvas.drawCircle(
          pos,
          raio + 3,
          Paint()
            ..color = ShemaColors.dourado
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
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
        estado == 1 ? raio + .9 : raio,
        Paint()..color = cor,
      );
      canvas.drawCircle(
        pos,
        estado == 1 ? raio + .9 : raio,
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

    // Volta das cinco dezenas, nos centros da geometria: o
    // entremeio entra como 55ª conta, sem buraco nem conta colada.
    final indiceAtualVolta = atual?.lugar == LugarContaTerco.volta
        ? atual!.indice
        : null;
    for (var i = 0; i < totalContasVoltaTerco; i++) {
      final grande = i == 10 || i == 21 || i == 32 || i == 43;
      final estado = _terminou || fase == 2
          ? 2
          : fase == 0
          ? 0
          : i == indiceAtualVolta
          ? 1
          : (indiceAtualVolta != null && i < indiceAtualVolta ? 2 : 0);
      conta(
        geo.centrosVolta[i],
        geo.raioDaVolta(i),
        estado: estado,
        paiNosso: grande,
      );
    }

    // Pendente para baixo, em formato de terço: medalha na base
    // da volta, três Ave Marias, Pai Nosso azul e cruz embaixo,
    // no centro, entre os botões.
    final medalhaCentro = geo.medalha;
    final pendentes = geo.pendentes;
    final grandeCentro = geo.grandePendente;
    final cruzCentro = geo.cruz;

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
      geo.raioMedalha,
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
        geo.raioPendentePequena,
        estado: estadoPendente(LugarContaTerco.pendente, i),
      );
    }
    conta(
      grandeCentro,
      geo.raioPendenteGrande,
      estado: estadoPendente(LugarContaTerco.pendenteGrande),
      paiNosso: true,
    );

    // Cruz.
    final estadoCruz = estadoPendente(LugarContaTerco.cruz);
    if (estadoCruz == 1) {
      canvas.drawCircle(
        cruzCentro,
        deitado ? 12 : 15,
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
    final meiaCruz = deitado ? 8.0 : 12.5;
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
