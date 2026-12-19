part of 'screens.dart';

// ---------------------------------------------------------------------------
// Bíblia e créditos. Sem letrinha explicativa: títulos e ações.
// ---------------------------------------------------------------------------

class BibliaScreen extends StatefulWidget {
  const BibliaScreen({super.key});

  @override
  State<BibliaScreen> createState() => _BibliaScreenState();
}

class _BibliaScreenState extends State<BibliaScreen> {
  int _pagina = 0;
  static const _porPagina = 12;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Biblia>(
      future: Biblia.carregar(),
      builder: (context, foto) {
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelAzul,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: Column(
                children: [
                  const Cabecalho(titulo: 'Bíblia'),
                  Expanded(
                    child: !foto.hasData
                        ? const Center(child: CircularProgressIndicator())
                        : Builder(
                            builder: (context) {
                              final livros = foto.data!.livros;
                              final paginas = math.max(
                                1,
                                (livros.length / _porPagina).ceil(),
                              );
                              final pagina = _pagina.clamp(0, paginas - 1);
                              final visiveis = livros
                                  .skip(pagina * _porPagina)
                                  .take(_porPagina)
                                  .toList();
                              return Column(
                                children: [
                                  Expanded(
                                    child: GridView.count(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 8,
                                      crossAxisSpacing: 8,
                                      childAspectRatio: 2.6,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      children: [
                                        for (final livro in visiveis)
                                          ShemaCard(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 4,
                                            ),
                                            onTap: () => Navigator.of(context)
                                                .push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        _CapitulosScreen(
                                                          livro: livro,
                                                        ),
                                                  ),
                                                ),
                                            child: Row(
                                              children: [
                                                Selo(texto: livro.abrev),
                                                const SizedBox(width: 9),
                                                Expanded(
                                                  child: Text(
                                                    livro.nome,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.chevron_left_rounded,
                                          size: 30,
                                        ),
                                        onPressed: pagina == 0
                                            ? null
                                            : () => setState(
                                                () => _pagina = pagina - 1,
                                              ),
                                      ),
                                      Text('${pagina + 1} de $paginas'),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 30,
                                        ),
                                        onPressed: pagina >= paginas - 1
                                            ? null
                                            : () => setState(
                                                () => _pagina = pagina + 1,
                                              ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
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

class _CapitulosScreen extends StatefulWidget {
  const _CapitulosScreen({required this.livro});
  final LivroBiblia livro;

  @override
  State<_CapitulosScreen> createState() => _CapitulosScreenState();
}

class _CapitulosScreenState extends State<_CapitulosScreen> {
  int _pagina = 0;
  static const _porPagina = 30;

  @override
  Widget build(BuildContext context) {
    final total = widget.livro.capitulos.length;
    final paginas = math.max(1, (total / _porPagina).ceil());
    final pagina = _pagina.clamp(0, paginas - 1);
    final inicio = pagina * _porPagina;
    final fim = math.min(total, inicio + _porPagina);
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Cabecalho(titulo: widget.livro.nome),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 5,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var c = inicio; c < fim; c++)
                      ShemaCard(
                        padding: EdgeInsets.zero,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LeituraBibliaScreen(
                              titulo: '${widget.livro.nome} ${c + 1}',
                              versiculos: [
                                for (
                                  var v = 0;
                                  v < widget.livro.capitulos[c].length;
                                  v++
                                )
                                  if (widget.livro.capitulos[c][v]
                                      .trim()
                                      .isNotEmpty)
                                    Versiculo(
                                      c + 1,
                                      v + 1,
                                      widget.livro.capitulos[c][v],
                                    ),
                              ],
                            ),
                          ),
                        ),
                        child: Center(
                          child: Text('${c + 1}', style: estiloTitulo(19)),
                        ),
                      ),
                  ],
                ),
              ),
              if (paginas > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded, size: 30),
                      onPressed: pagina == 0
                          ? null
                          : () => setState(() => _pagina = pagina - 1),
                    ),
                    Text('${pagina + 1} de $paginas'),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, size: 30),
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
  }
}

/// Leitura paginada, sem rolagem vertical.
class LeituraBibliaScreen extends StatefulWidget {
  const LeituraBibliaScreen({
    super.key,
    required this.titulo,
    required this.versiculos,
  });
  final String titulo;
  final List<Versiculo> versiculos;

  @override
  State<LeituraBibliaScreen> createState() => _LeituraBibliaScreenState();
}

class _LeituraBibliaScreenState extends State<LeituraBibliaScreen> {
  int _pagina = 0;

  List<List<Versiculo>> get _paginas {
    final paginas = <List<Versiculo>>[];
    var atual = <Versiculo>[];
    var caracteres = 0;
    for (final versiculo in widget.versiculos) {
      if (atual.isNotEmpty && caracteres + versiculo.texto.length > 900) {
        paginas.add(atual);
        atual = [];
        caracteres = 0;
      }
      atual.add(versiculo);
      caracteres += versiculo.texto.length;
    }
    if (atual.isNotEmpty || paginas.isEmpty) paginas.add(atual);
    return paginas;
  }

  @override
  Widget build(BuildContext context) {
    final paginas = _paginas;
    final pagina = _pagina.clamp(0, paginas.length - 1);
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            children: [
              Cabecalho(titulo: widget.titulo),
              Expanded(
                child: paginas[pagina].isEmpty
                    ? const _Vazio(
                        icone: Icons.menu_book_rounded,
                        texto: 'Sem texto',
                      )
                    : ShemaCard(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              color: ShemaColors.marfim,
                              fontSize: 17.5,
                              height: 1.45,
                            ),
                            children: [
                              for (final versiculo in paginas[pagina]) ...[
                                TextSpan(
                                  text: '${versiculo.numero} ',
                                  style: const TextStyle(
                                    color: ShemaColors.douradoClaro,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                                TextSpan(text: '${versiculo.texto} '),
                              ],
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Anterior',
                      altura: 52,
                      cor: ShemaColors.azul,
                      onPressed: pagina == 0
                          ? null
                          : () => setState(() => _pagina = pagina - 1),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('${pagina + 1} de ${paginas.length}'),
                  ),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Próxima',
                      altura: 52,
                      cor: ShemaColors.dourado,
                      onPressed: pagina >= paginas.length - 1
                          ? null
                          : () => setState(() => _pagina = pagina + 1),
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

class CreditosScreen extends StatelessWidget {
  const CreditosScreen({super.key});

  static const _itens = <(String, String)>[
    (
      'Bíblia',
      'Bíblia Portuguesa Mundial, eBible.org (porbrbsl). Domínio público. '
          'Rascunho ainda em revisão, sem aprovação eclesiástica '
          'verificada. Pode diferir da tradução oficial da CNBB.',
    ),
    (
      'Liturgia Diária',
      'Referências do Lecionário romano no Brasil. Texto oficial: '
          'Liturgia Diária das Edições CNBB.',
    ),
    (
      'Cantos do Caminho',
      'Nomes e etapas: Ressuscitou, portal do Caminho Neocatecumenal '
          'no Brasil (cn.org.br). Letras, partituras e gravações não '
          'estão no app.',
    ),
    (
      'Imagens',
      'Ilustrações originais do Shemá, inspiradas na linguagem dos '
          'ícones. Nenhuma obra do Kiko Argüello é copiada.',
    ),
    ('Sons', 'Trilha e efeitos originais sintetizados para o Shemá.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Créditos'),
              Expanded(
                child: Column(
                  children: [
                    for (final (titulo, texto) in _itens)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: ShemaCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  titulo,
                                  style: estiloTitulo(
                                    17,
                                    cor: ShemaColors.douradoClaro,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  texto,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    height: 1.22,
                                  ),
                                ),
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
