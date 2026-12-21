part of 'screens.dart';

// ---------------------------------------------------------------------------
// Mural e Álbum
// ---------------------------------------------------------------------------

class MuralScreen extends StatefulWidget {
  const MuralScreen({super.key, required this.store, this.sessao});
  final ShemaStore store;
  final SalaSessao? sessao;

  @override
  State<MuralScreen> createState() => _MuralScreenState();
}

class _MuralScreenState extends State<MuralScreen> {
  String _filtro = 'Tudo';
  int _pagina = 0;

  List<Partilha> get _todas =>
      widget.sessao?.engine.mural ?? widget.store.mural;

  List<Partilha> get _filtradas => [
    for (final p in _todas)
      if (_filtro == 'Tudo' || p.categoria == _filtro) p,
  ];

  @override
  Widget build(BuildContext context) {
    final ouvir = widget.sessao ?? widget.store;
    return ListenableBuilder(
      listenable: ouvir,
      builder: (context, _) {
        final filtradas = _filtradas;
        final paginas = math.max(1, (filtradas.length / 4).ceil());
        final pagina = _pagina.clamp(0, paginas - 1);
        final visiveis = filtradas.skip(pagina * 4).take(4).toList();
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelTijolo,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              child: Column(
                children: [
                  Cabecalho(
                    titulo: widget.sessao == null ? 'Mural' : 'Mural da sala',
                  ),
                  SizedBox(
                    height: 54,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      itemCount: categoriasMural.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) => _ChipVidro(
                        texto: categoriasMural[i],
                        selecionado: _filtro == categoriasMural[i],
                        corSelecionado: ShemaColors.tijolo,
                        onTap: () => setState(() {
                          _filtro = categoriasMural[i];
                          _pagina = 0;
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filtradas.isEmpty
                        ? _Vazio(
                            icone: Icons.photo_library,
                            texto: 'Nada por aqui ainda',
                          )
                        : GridView.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.82,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              for (final partilha in visiveis)
                                _CardPartilha(
                                  partilha: partilha,
                                  aoTocar: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PartilhaDetalheScreen(
                                        store: widget.store,
                                        sessao: widget.sessao,
                                        partilha: partilha,
                                      ),
                                    ),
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
                          icon: const Icon(Icons.chevron_left, size: 32),
                          onPressed: pagina == 0
                              ? null
                              : () => setState(() => _pagina = pagina - 1),
                        ),
                        Text('${pagina + 1} de $paginas'),
                        IconButton(
                          icon: const Icon(Icons.chevron_right, size: 32),
                          onPressed: pagina >= paginas - 1
                              ? null
                              : () => setState(() => _pagina = pagina + 1),
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  BotaoPrincipal(
                    texto: 'Partilhar foto ou vídeo',
                    icone: Icons.add_a_photo,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PartilharScreen(
                          store: widget.store,
                          sessao: widget.sessao,
                        ),
                      ),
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

class _Vazio extends StatelessWidget {
  const _Vazio({required this.icone, required this.texto});
  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Center(
      // Deitado, a área útil encolhe: o conjunto escala para caber
      // inteiro em vez de estourar a página vizinha pré-construída.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SimboloShema(tamanho: 120),
            const SizedBox(height: 14),
            Icon(icone, size: 40, color: ShemaColors.terracota),
            const SizedBox(height: 10),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardPartilha extends StatelessWidget {
  const _CardPartilha({required this.partilha, required this.aoTocar});
  final Partilha partilha;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return ShemaCard(
      padding: const EdgeInsets.all(8),
      onTap: aoTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: MidiaView(
              tipo: partilha.tipo,
              caminho: partilha.caminho,
              base64: partilha.base64,
              texto: partilha.legenda,
              altura: double.infinity,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              AvatarJogador(
                estilo: EstiloAvatar.decodificar(partilha.estiloAutor),
                tamanho: 28,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  partilha.autor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
              const Icon(Icons.favorite, size: 16, color: ShemaColors.tijolo),
              Text(' ${partilha.reacoes.length}'),
            ],
          ),
          if (partilha.legenda.isNotEmpty)
            Text(
              partilha.legenda,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5),
            ),
        ],
      ),
    );
  }
}

class PartilhaDetalheScreen extends StatelessWidget {
  const PartilhaDetalheScreen({
    super.key,
    required this.store,
    required this.partilha,
    this.sessao,
  });

  final ShemaStore store;
  final SalaSessao? sessao;
  final Partilha partilha;

  @override
  Widget build(BuildContext context) {
    final minha = partilha.autor == store.perfil.nome;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelTijolo,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          child: Column(
            children: [
              Cabecalho(
                titulo: partilha.categoria,
                acao: minha
                    ? IconButton(
                        icon: const Icon(Icons.delete),
                        tooltip: 'Apagar',
                        onPressed: () async {
                          final confirmar = await _confirmar(
                            context,
                            'Apagar esta partilha?',
                            'Ela sai do mural e do seu álbum.',
                          );
                          if (!confirmar || !context.mounted) return;
                          if (sessao != null) {
                            sessao!.agir({
                              'tipo': 'remover_mural',
                              'id': partilha.id,
                            });
                          }
                          store.apagarPartilha(partilha.id);
                          if (context.mounted) Navigator.of(context).pop();
                        },
                      )
                    : null,
              ),
              Expanded(
                child: MidiaView(
                  tipo: partilha.tipo,
                  caminho: partilha.caminho,
                  base64: partilha.base64,
                  texto: partilha.legenda,
                  altura: double.infinity,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  AvatarJogador(
                    estilo: EstiloAvatar.decodificar(partilha.estiloAutor),
                    tamanho: 46,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(partilha.autor, style: estiloTitulo(18)),
                        if (partilha.legenda.isNotEmpty) Text(partilha.legenda),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    iconSize: 30,
                    style: IconButton.styleFrom(
                      backgroundColor: ShemaColors.tijolo.withValues(
                        alpha: .92,
                      ),
                      foregroundColor: ShemaColors.marfim,
                      elevation: 12,
                      shadowColor: ShemaColors.tijolo.withValues(alpha: .55),
                    ),
                    icon: const Icon(Icons.favorite),
                    onPressed: () {
                      ShemaSom.instancia.tocar('confirmar');
                      if (sessao != null) {
                        sessao!.agir({
                          'tipo': 'reagir_mural',
                          'id': partilha.id,
                        });
                      } else {
                        partilha.reacoes.add(store.perfil.nome);
                        store.atualizar();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              BotaoPrincipal(
                texto: 'Guardar no meu álbum',
                icone: Icons.bookmark_add,
                cor: ShemaColors.dourado,
                onPressed: () async {
                  var caminho = partilha.caminho;
                  if (caminho == null && partilha.base64 != null) {
                    caminho = await store.guardarBase64(
                      partilha.base64!,
                      'album',
                      partilha.tipo == 'foto' ? 'jpg' : 'mp4',
                    );
                  }
                  store.album = [
                    Partilha(
                      id: novoId(),
                      tipo: partilha.tipo,
                      autor: partilha.autor,
                      estiloAutor: partilha.estiloAutor,
                      legenda: partilha.legenda,
                      categoria: partilha.categoria,
                      caminho: caminho,
                      consentimento: partilha.consentimento,
                    ),
                    ...store.album,
                  ];
                  store.atualizar();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Guardado no seu álbum.')),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> _confirmar(
  BuildContext context,
  String titulo,
  String texto,
) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      backgroundColor: ShemaColors.superficie.withValues(alpha: .92),
      surfaceTintColor: Colors.transparent,
      elevation: 18,
      shadowColor: ShemaColors.dourado.withValues(alpha: .35),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(titulo, style: estiloTitulo(22)),
      content: Text(texto),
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
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Apagar'),
        ),
      ],
    ),
  );
  return resposta ?? false;
}

/// Partilhar: escolher mídia, legenda, categoria e consentimento.
class PartilharScreen extends StatefulWidget {
  const PartilharScreen({
    super.key,
    required this.store,
    this.sessao,
    this.categoriaInicial = 'Convivência',
    this.legendaInicial = '',
  });
  final ShemaStore store;
  final SalaSessao? sessao;
  final String categoriaInicial;
  final String legendaInicial;

  @override
  State<PartilharScreen> createState() => _PartilharScreenState();
}

class _PartilharScreenState extends State<PartilharScreen> {
  MidiaEscolhida? _midia;
  late String _categoria = widget.categoriaInicial;
  bool _consentimento = false;
  bool _temPessoas = false;
  bool _enviando = false;
  late final _legenda = TextEditingController(text: widget.legendaInicial);

  Future<void> _escolher(Future<MidiaEscolhida?> Function() fonte) async {
    final escolhida = await fonte();
    if (escolhida != null && mounted) setState(() => _midia = escolhida);
  }

  Future<void> _enviar() async {
    final midia = _midia;
    if (midia == null) return;
    if (_temPessoas && !_consentimento) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Confirme a permissão de quem aparece na foto ou vídeo.',
          ),
        ),
      );
      return;
    }
    setState(() => _enviando = true);
    final caminhoSalvo = await widget.store.guardarArquivo(
      midia.caminho,
      'mural',
    );
    final base64 = widget.sessao == null
        ? null
        : await widget.store.lerBase64(caminhoSalvo ?? midia.caminho);
    final partilha = Partilha(
      id: novoId(),
      tipo: midia.tipo,
      autor: widget.store.perfil.nome.isEmpty
          ? 'Irmão'
          : widget.store.perfil.nome,
      estiloAutor: widget.store.perfil.estilo.codificar(),
      legenda: _legenda.text.trim(),
      categoria: _categoria,
      caminho: caminhoSalvo,
      base64: base64,
      consentimento: _consentimento,
    );
    if (widget.sessao != null) {
      widget.sessao!.agir({
        'tipo': 'partilhar_mural',
        'partilha': partilha.toJson(),
      });
      widget.store.album = [partilha, ...widget.store.album];
      widget.store.perfil.ganhar(pontosGanhos: 10, area: 'mural');
      widget.store.atualizar();
    } else {
      widget.store.partilharNoMural(partilha);
    }
    ShemaSom.instancia.tocar('vitoria');
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelTijolo,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Partilhar'),
              if (_midia == null) ...[
                const Spacer(),
                const Icon(
                  Icons.add_a_photo,
                  size: 72,
                  color: ShemaColors.tijolo,
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Tirar foto',
                        icone: Icons.photo_camera,
                        onPressed: () => _escolher(tirarFoto),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Filmar',
                        icone: Icons.videocam,
                        cor: ShemaColors.vinho,
                        onPressed: () => _escolher(filmarVideo),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _escolher(escolherFoto),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Foto da galeria'),
                        style: _estiloBotaoVidro(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _escolher(escolherVideo),
                        icon: const Icon(Icons.video_library),
                        label: const Text('Vídeo da galeria'),
                        style: _estiloBotaoVidro(),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Expanded(
                  child: MidiaView(
                    tipo: _midia!.tipo,
                    caminho: _midia!.caminho,
                    altura: double.infinity,
                  ),
                ),
                const SizedBox(height: 12),
                Vidro(
                  raio: BorderRadius.circular(18),
                  child: TextField(
                    controller: _legenda,
                    maxLength: 80,
                    decoration: _decoracaoCampo('Legenda curta'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 54,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    itemCount: categoriasMural.length - 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final categoria = categoriasMural[i + 1];
                      return _ChipVidro(
                        texto: categoria,
                        selecionado: _categoria == categoria,
                        corSelecionado: ShemaColors.tijolo,
                        onTap: () => setState(() => _categoria = categoria),
                      );
                    },
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  trackOutlineColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  activeTrackColor: ShemaColors.tijolo.withValues(alpha: .75),
                  activeThumbColor: ShemaColors.marfim,
                  inactiveTrackColor: ShemaColors.superficieAlta.withValues(
                    alpha: .55,
                  ),
                  inactiveThumbColor: ShemaColors.areia,
                  title: const Text(
                    'Aparecem pessoas?',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  value: _temPessoas,
                  onChanged: (v) => setState(() => _temPessoas = v),
                ),
                if (_temPessoas)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    side: BorderSide.none,
                    activeColor: ShemaColors.oliva,
                    checkColor: ShemaColors.tinta,
                    fillColor: WidgetStateProperty.resolveWith(
                      (estados) => estados.contains(WidgetState.selected)
                          ? ShemaColors.oliva
                          : ShemaColors.superficieAlta.withValues(alpha: .6),
                    ),
                    title: const Text(
                      'Quem aparece permitiu partilhar. Menor só com o responsável presente.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    value: _consentimento,
                    onChanged: (v) =>
                        setState(() => _consentimento = v ?? false),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => setState(() => _midia = null),
                        style: _estiloBotaoVidro(),
                        child: const Text('Trocar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: BotaoPrincipal(
                        texto: _enviando ? 'Enviando…' : 'Partilhar',
                        icone: Icons.send,
                        cor: ShemaColors.oliva,
                        onPressed: _enviando ? null : _enviar,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão secundário de vidro: preenchimento translúcido tingido,
/// sombra macia na cor e nenhuma borda — flutua sobre a caverna em
/// vez de ser um contorno desenhado nela.
ButtonStyle _estiloBotaoVidro({Color cor = ShemaColors.dourado}) =>
    FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(54),
      backgroundColor: Color.lerp(
        ShemaColors.superficie,
        cor,
        .24,
      )!.withValues(alpha: .62),
      foregroundColor: ShemaColors.marfim,
      elevation: 10,
      shadowColor: cor.withValues(alpha: .45),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
    );

/// Campo de vidro (usar dentro de [Vidro], que dá o desfoque e a
/// sombra): só o preenchimento translúcido, sem borda em nenhum
/// estado; o foco aparece pelo cursor e pelo texto.
InputDecoration _decoracaoCampo(String dica) => InputDecoration(
  hintText: dica,
  counterText: '',
  filled: true,
  fillColor: ShemaColors.superficie.withValues(alpha: .35),
  hintStyle: const TextStyle(color: ShemaColors.areia),
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide.none,
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide.none,
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide.none,
  ),
);

/// Chip de filtro de vidro, sem borda: o escolhido acende na cor viva
/// da área, ganha check e sombra colorida mais forte; os outros são
/// vidro escuro translúcido sobre a caverna.
class _ChipVidro extends StatelessWidget {
  const _ChipVidro({
    required this.texto,
    required this.selecionado,
    required this.corSelecionado,
    required this.onTap,
  });

  final String texto;
  final bool selecionado;
  final Color corSelecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = selecionado ? corSelecionado : ShemaColors.superficie;
    final frente = selecionado
        ? corTextoSobre(corSelecionado)
        : ShemaColors.marfim;
    final raio = BorderRadius.circular(999);
    return Semantics(
      button: true,
      selected: selecionado,
      label: texto,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: raio,
          child: Ink(
            decoration: decoracaoVidro(
              cor: cor,
              raio: raio,
              alphaTopo: selecionado ? .94 : .60,
              alphaBase: selecionado ? .84 : .44,
              elevacao: selecionado ? 1.15 : .55,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selecionado) ...[
                    Icon(Icons.check, size: 16, color: frente),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    texto,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: frente,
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

class AlbumScreen extends StatelessWidget {
  const AlbumScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelDourado,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              child: Column(
                children: [
                  const Cabecalho(titulo: 'Meu álbum'),
                  Expanded(
                    child: store.album.isEmpty
                        ? const _Vazio(
                            icone: Icons.auto_stories,
                            texto: 'Álbum vazio',
                          )
                        : GridView.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.82,
                            children: [
                              for (final partilha in store.album.take(12))
                                _CardPartilha(
                                  partilha: partilha,
                                  aoTocar: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PartilhaDetalheScreen(
                                        store: store,
                                        partilha: partilha,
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
      },
    );
  }
}

Future<String?> _pedirTexto(
  BuildContext context,
  String tituloDialogo,
  String dica,
) async {
  final controlador = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      backgroundColor: ShemaColors.superficie.withValues(alpha: .92),
      surfaceTintColor: Colors.transparent,
      elevation: 18,
      shadowColor: ShemaColors.dourado.withValues(alpha: .35),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(tituloDialogo, style: estiloTitulo(22)),
      content: Vidro(
        raio: BorderRadius.circular(18),
        child: TextField(
          controller: controlador,
          autofocus: true,
          maxLength: 60,
          decoration: _decoracaoCampo(dica),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Voltar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: ShemaColors.oliva.withValues(alpha: .94),
            foregroundColor: ShemaColors.tinta,
            elevation: 8,
            shadowColor: ShemaColors.oliva.withValues(alpha: .5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(controlador.text.trim()),
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Cantos
// ---------------------------------------------------------------------------

/// Página principal de Cantos: mostra os cantos do Caminho (catálogo
/// por etapa, cor do cartão). Gravar é dentro da página de cada canto.
class CantosScreen extends StatelessWidget {
  const CantosScreen({super.key, required this.store, this.sessao});
  final ShemaStore store;
  final SalaSessao? sessao;

  @override
  Widget build(BuildContext context) => _CatalogoCantosScreen(
    escolher: false,
    titulo: 'Cantos',
    store: store,
    sessao: sessao,
  );
}

/// Gravação existente de um canto: quem gravou e o play, numa linha só.
class _GravacaoCanto extends StatelessWidget {
  const _GravacaoCanto({required this.store, required this.canto});
  final ShemaStore store;
  final Canto canto;

  @override
  Widget build(BuildContext context) {
    final favorito = store.perfil.favoritos.contains(canto.id);
    return Row(
      children: [
        AvatarJogador(
          estilo: EstiloAvatar.decodificar(canto.estiloAutor),
          tamanho: 34,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: BotaoAudio(
            caminho: canto.caminho,
            base64: canto.base64,
            rotulo: canto.autor.isEmpty ? 'Gravação' : canto.autor,
          ),
        ),
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          icon: Icon(
            favorito ? Icons.favorite : Icons.favorite_border,
            color: ShemaColors.tijolo,
          ),
          onPressed: () {
            if (favorito) {
              store.perfil.favoritos.remove(canto.id);
            } else {
              store.perfil.favoritos.add(canto.id);
            }
            store.atualizar();
          },
        ),
      ],
    );
  }
}

/// Gravar a minha versão de um canto. Com [canto], o título é o nome
/// exato dele, fixo; sem, o título é escrito à mão.
class GravarCantoScreen extends StatefulWidget {
  const GravarCantoScreen({
    super.key,
    required this.store,
    this.sessao,
    this.canto,
  });
  final ShemaStore store;
  final SalaSessao? sessao;
  final CantoCaminho? canto;

  @override
  State<GravarCantoScreen> createState() => _GravarCantoScreenState();
}

class _GravarCantoScreenState extends State<GravarCantoScreen> {
  late final _titulo = TextEditingController(text: widget.canto?.nome ?? '');
  String _momento = 'Acolhida';
  bool _confirmo = false;

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, baixa ? 12 : 24),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Gravar canto'),
              if (widget.canto case final canto?) ...[
                Text(
                  canto.nome,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(baixa ? 21 : 26),
                ),
                SizedBox(height: baixa ? 4 : 8),
                Selo(
                  texto: canto.momento.isEmpty
                      ? '${canto.cor} · ${canto.etapa}'
                      : '${canto.cor} · ${canto.etapa} · ${canto.momento}',
                  cor: Color(corFundoCanto(canto.cor)),
                  icone: Icons.music_note,
                ),
              ] else
                Vidro(
                  raio: BorderRadius.circular(18),
                  child: TextField(
                    controller: _titulo,
                    maxLength: 60,
                    decoration: _decoracaoCampo('Título do canto'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
              SizedBox(height: baixa ? 6 : 12),
              SizedBox(
                height: baixa ? 44 : 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  itemCount: momentosCanto.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => _ChipVidro(
                    texto: momentosCanto[i],
                    selecionado: _momento == momentosCanto[i],
                    corSelecionado: ShemaColors.azul,
                    onTap: () => setState(() => _momento = momentosCanto[i]),
                  ),
                ),
              ),
              CheckboxListTile(
                dense: baixa,
                visualDensity: baixa ? VisualDensity.compact : null,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                side: BorderSide.none,
                activeColor: ShemaColors.azul,
                checkColor: ShemaColors.marfim,
                fillColor: WidgetStateProperty.resolveWith(
                  (estados) => estados.contains(WidgetState.selected)
                      ? ShemaColors.azul
                      : ShemaColors.superficieAlta.withValues(alpha: .6),
                ),
                title: const Text(
                  'Esta gravação é minha ou tenho permissão para partilhar.',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                value: _confirmo,
                onChanged: (v) => setState(() => _confirmo = v ?? false),
              ),
              const Spacer(),
              ShemaCard(
                cor: ShemaColors.superficie,
                padding: EdgeInsets.all(baixa ? 10 : 16),
                child: GravadorAudio(
                  textoEnviar: 'Partilhar canto',
                  maxSegundos: 120,
                  onEnviar: (caminho, segundos) async {
                    if (_titulo.text.trim().isEmpty || !_confirmo) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Dê um título ao canto e confirme a permissão.',
                          ),
                        ),
                      );
                      return;
                    }
                    final salvo = await widget.store.guardarArquivo(
                      caminho,
                      'canto',
                    );
                    final base64 = widget.sessao == null
                        ? null
                        : await widget.store.lerBase64(salvo ?? caminho);
                    final canto = Canto(
                      id: novoId(),
                      titulo: _titulo.text.trim(),
                      autor: widget.store.perfil.nome.isEmpty
                          ? 'Irmão'
                          : widget.store.perfil.nome,
                      estiloAutor: widget.store.perfil.estilo.codificar(),
                      momento: _momento,
                      caminho: salvo,
                      base64: base64,
                      duracaoSegundos: segundos,
                    );
                    widget.store.guardarCanto(canto);
                    widget.sessao?.agir({
                      'tipo': 'partilhar_canto',
                      'canto': canto.toJson(),
                    });
                    ShemaSom.instancia.tocar('vitoria');
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
