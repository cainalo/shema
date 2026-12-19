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
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categoriasMural.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) => ChoiceChip(
                        label: Text(categoriasMural[i]),
                        selected: _filtro == categoriasMural[i],
                        selectedColor: ShemaColors.pastelTijolo,
                        side: const BorderSide(
                          color: ShemaColors.douradoClaro,
                          width: 2,
                        ),
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.w900,
                        ),
                        onSelected: (_) => setState(() {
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
                            icone: Icons.photo_library_rounded,
                            texto: 'Nada por aqui ainda.\nPartilhe a primeira foto!',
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
                  const SizedBox(height: 8),
                  BotaoPrincipal(
                    texto: 'Partilhar foto ou vídeo',
                    icone: Icons.add_a_photo_rounded,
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
              const Icon(
                Icons.favorite_rounded,
                size: 16,
                color: ShemaColors.tijolo,
              ),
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
                        icon: const Icon(Icons.delete_rounded),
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
                      backgroundColor: ShemaColors.tijolo,
                      foregroundColor: ShemaColors.superficie,
                      side: const BorderSide(
                        color: ShemaColors.douradoClaro,
                        width: 2.5,
                      ),
                    ),
                    icon: const Icon(Icons.favorite_rounded),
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
                icone: Icons.bookmark_add_rounded,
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
      backgroundColor: ShemaColors.superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: ShemaColors.dourado, width: 2.4),
      ),
      title: Text(titulo, style: estiloTitulo(22)),
      content: Text(texto),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Voltar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: ShemaColors.tijolo,
            foregroundColor: ShemaColors.tinta,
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
      widget.store.perfil.ganhar(
        pontosGanhos: 10,
        moedasGanhas: 5,
        area: 'mural',
      );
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
                  Icons.add_a_photo_rounded,
                  size: 72,
                  color: ShemaColors.tijolo,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Foto ou vídeo curto da vida do Caminho.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Tirar foto',
                        icone: Icons.photo_camera_rounded,
                        onPressed: () => _escolher(tirarFoto),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Filmar',
                        icone: Icons.videocam_rounded,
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
                      child: OutlinedButton.icon(
                        onPressed: () => _escolher(escolherFoto),
                        icon: const Icon(Icons.photo_library_rounded),
                        label: const Text('Foto da galeria'),
                        style: _estiloOutline(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _escolher(escolherVideo),
                        icon: const Icon(Icons.video_library_rounded),
                        label: const Text('Vídeo da galeria'),
                        style: _estiloOutline(),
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
                TextField(
                  controller: _legenda,
                  maxLength: 80,
                  decoration: _decoracaoCampo('Legenda curta'),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categoriasMural.length - 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final categoria = categoriasMural[i + 1];
                      return ChoiceChip(
                        label: Text(categoria),
                        selected: _categoria == categoria,
                        selectedColor: ShemaColors.pastelTijolo,
                        side: const BorderSide(
                          color: ShemaColors.douradoClaro,
                          width: 2,
                        ),
                        labelStyle: const TextStyle(
                          fontWeight: FontWeight.w900,
                        ),
                        onSelected: (_) =>
                            setState(() => _categoria = categoria),
                      );
                    },
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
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
                      child: OutlinedButton(
                        onPressed: () => setState(() => _midia = null),
                        style: _estiloOutline(),
                        child: const Text('Trocar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: BotaoPrincipal(
                        texto: _enviando ? 'Enviando…' : 'Partilhar',
                        icone: Icons.send_rounded,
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

ButtonStyle _estiloOutline() => OutlinedButton.styleFrom(
  minimumSize: const Size.fromHeight(54),
  side: const BorderSide(color: ShemaColors.dourado, width: 2.2),
  foregroundColor: ShemaColors.marfim,
);

InputDecoration _decoracaoCampo(String dica) => InputDecoration(
  hintText: dica,
  counterText: '',
  filled: true,
  fillColor: ShemaColors.superficie,
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: ShemaColors.dourado, width: 2.2),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: ShemaColors.dourado, width: 2.2),
  ),
);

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
                            icone: Icons.auto_stories_rounded,
                            texto: 'Seu álbum está vazio.\nPartilhe no mural e guarde aqui.',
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

// ---------------------------------------------------------------------------
// Preparação
// ---------------------------------------------------------------------------

class PreparacaoScreen extends StatefulWidget {
  const PreparacaoScreen({super.key, required this.store, this.sessao});
  final ShemaStore store;
  final SalaSessao? sessao;

  @override
  State<PreparacaoScreen> createState() => _PreparacaoScreenState();
}

class _PreparacaoScreenState extends State<PreparacaoScreen> {
  int _indiceLocal = 0;

  Preparacao get _preparacao {
    if (widget.sessao != null) return widget.sessao!.engine.preparacao;
    if (widget.store.preparacoes.isEmpty) {
      widget.store.preparacoes = [
        Preparacao(id: novoId(), nome: 'Celebração de sábado'),
      ];
    }
    return widget.store.preparacoes[_indiceLocal.clamp(
      0,
      widget.store.preparacoes.length - 1,
    )];
  }

  void _agir(Map<String, dynamic> acao) {
    if (widget.sessao != null) {
      widget.sessao!.agir(acao);
    } else {
      // Local: aplica direto no modelo guardado.
      final preparacao = _preparacao;
      final parte = preparacao.partes
          .where((p) => p.nome == acao['parte'])
          .firstOrNull;
      if (parte == null) return;
      switch (acao['tipo']) {
        case 'preparacao_assumir':
          parte.responsavel = widget.store.perfil.nome;
          parte.estiloResponsavel = widget.store.perfil.estilo.codificar();
          if (parte.estado == 'a fazer') parte.estado = 'ensaiando';
        case 'preparacao_estado':
          parte.estado = acao['estado'] as String;
          if (parte.estado == 'pronto') {
            widget.store.perfil.ganhar(
              pontosGanhos: 5,
              moedasGanhas: 2,
              area: 'preparacao',
            );
          }
        case 'preparacao_nota':
          parte.nota = acao['nota'] as String? ?? '';
        case 'preparacao_audio':
          parte.audioCaminho = acao['caminho'] as String?;
          parte.responsavel = widget.store.perfil.nome;
          parte.estiloResponsavel = widget.store.perfil.estilo.codificar();
          if (parte.estado == 'a fazer') parte.estado = 'ensaiando';
      }
      widget.store.atualizar();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ouvir = widget.sessao ?? widget.store;
    return ListenableBuilder(
      listenable: ouvir,
      builder: (context, _) {
        final preparacao = _preparacao;
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelOliva,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              child: Column(
                children: [
                  Cabecalho(
                    titulo: 'Preparação',
                    acao: widget.sessao == null
                        ? IconButton(
                            icon: const Icon(Icons.add_rounded, size: 30),
                            tooltip: 'Nova preparação',
                            onPressed: () async {
                              final nome = await _pedirTexto(
                                context,
                                'Nova preparação',
                                'Ex.: Eucaristia de sábado',
                              );
                              if (nome == null || nome.isEmpty) return;
                              widget.store.preparacoes = [
                                Preparacao(id: novoId(), nome: nome),
                                ...widget.store.preparacoes,
                              ];
                              _indiceLocal = 0;
                              widget.store.atualizar();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                  Text(
                    preparacao.nome,
                    style: estiloTitulo(22),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Selo(
                    texto: preparacao.tudoPronto
                        ? 'Tudo pronto. Paz!'
                        : '${preparacao.prontas} de ${preparacao.partes.length} partes prontas',
                    cor: preparacao.tudoPronto
                        ? ShemaColors.pastelOliva
                        : ShemaColors.pastelDourado,
                    icone: Icons.checklist_rounded,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Column(
                      children: [
                        for (final parte in preparacao.partes)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: ShemaCard(
                                cor: parte.estado == 'pronto'
                                    ? ShemaColors.pastelOliva
                                    : ShemaColors.superficie,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => PartePreparacaoScreen(
                                      store: widget.store,
                                      sessao: widget.sessao,
                                      nomeParte: parte.nome,
                                      aoAgir: _agir,
                                      preparacao: () => _preparacao,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      parte.estado == 'pronto'
                                          ? Icons.check_circle_rounded
                                          : parte.estado == 'ensaiando'
                                          ? Icons.music_note_rounded
                                          : Icons.circle_outlined,
                                      color: ShemaColors.oliva,
                                      size: 30,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            parte.nome,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            parte.responsavel.isEmpty
                                                ? 'Sem responsável — toque para assumir'
                                                : '${parte.responsavel} · ${parte.estado}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (parte.responsavel.isNotEmpty)
                                      AvatarJogador(
                                        estilo: EstiloAvatar.decodificar(
                                          parte.estiloResponsavel,
                                        ),
                                        tamanho: 38,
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
      },
    );
  }
}

class PartePreparacaoScreen extends StatelessWidget {
  const PartePreparacaoScreen({
    super.key,
    required this.store,
    required this.nomeParte,
    required this.aoAgir,
    required this.preparacao,
    this.sessao,
  });

  final ShemaStore store;
  final SalaSessao? sessao;
  final String nomeParte;
  final void Function(Map<String, dynamic>) aoAgir;
  final Preparacao Function() preparacao;

  @override
  Widget build(BuildContext context) {
    final ouvir = sessao ?? store;
    return ListenableBuilder(
      listenable: ouvir,
      builder: (context, _) {
        final parte = preparacao().partes
            .where((p) => p.nome == nomeParte)
            .first;
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelOliva,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Cabecalho(titulo: parte.nome),
                  if (parte.responsavel.isNotEmpty) ...[
                    AvatarJogador(
                      estilo: EstiloAvatar.decodificar(parte.estiloResponsavel),
                      tamanho: 84,
                    ),
                    const SizedBox(height: 8),
                    Text(parte.responsavel, style: estiloTitulo(20)),
                    Text('Estado: ${parte.estado}'),
                  ] else
                    const Text(
                      'Ninguém assumiu esta parte ainda.',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const SizedBox(height: 16),
                  if (parte.nota.isNotEmpty)
                    ShemaCard(
                      cor: ShemaColors.pastelDourado,
                      child: Text(parte.nota, textAlign: TextAlign.center),
                    ),
                  if (parte.audioCaminho != null ||
                      parte.audioBase64 != null) ...[
                    const SizedBox(height: 14),
                    BotaoAudio(
                      caminho: parte.audioCaminho,
                      base64: parte.audioBase64,
                      rotulo: 'Áudio de ensaio',
                    ),
                  ],
                  const Spacer(),
                  if (parte.responsavel != store.perfil.nome)
                    BotaoPrincipal(
                      texto: 'Assumir esta parte',
                      icone: Icons.handshake_rounded,
                      cor: ShemaColors.oliva,
                      onPressed: () => aoAgir({
                        'tipo': 'preparacao_assumir',
                        'parte': parte.nome,
                      }),
                    )
                  else ...[
                    Row(
                      children: [
                        for (final estado in ['ensaiando', 'pronto'])
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: estado == 'ensaiando' ? 10 : 0,
                              ),
                              child: BotaoPrincipal(
                                texto: estado == 'pronto'
                                    ? 'Está pronto'
                                    : 'Ensaiando',
                                cor: estado == 'pronto'
                                    ? ShemaColors.oliva
                                    : ShemaColors.dourado,
                                onPressed: () => aoAgir({
                                  'tipo': 'preparacao_estado',
                                  'parte': parte.nome,
                                  'estado': estado,
                                }),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final nota = await _pedirTexto(
                        context,
                        'Nota da parte',
                        'Ex.: chegar 30 min antes',
                      );
                      if (nota == null) return;
                      aoAgir({
                        'tipo': 'preparacao_nota',
                        'parte': parte.nome,
                        'nota': nota,
                      });
                    },
                    icon: const Icon(Icons.note_alt_rounded),
                    label: const Text('Escrever nota'),
                    style: _estiloOutline(),
                  ),
                  const SizedBox(height: 12),
                  ShemaCard(
                    cor: ShemaColors.pastelAzul,
                    child: GravadorAudio(
                      textoEnviar: 'Enviar ensaio',
                      maxSegundos: 90,
                      onEnviar: (caminho, segundos) async {
                        final salvo = await store.guardarArquivo(
                          caminho,
                          'ensaio',
                        );
                        final base64 = sessao == null
                            ? null
                            : await store.lerBase64(salvo ?? caminho);
                        aoAgir({
                          'tipo': 'preparacao_audio',
                          'parte': parte.nome,
                          'caminho': salvo,
                          'base64': base64,
                        });
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Ensaio enviado.')),
                          );
                        }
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

Future<String?> _pedirTexto(
  BuildContext context,
  String tituloDialogo,
  String dica,
) async {
  final controlador = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: ShemaColors.superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: ShemaColors.dourado, width: 2.4),
      ),
      title: Text(tituloDialogo, style: estiloTitulo(22)),
      content: TextField(
        controller: controlador,
        autofocus: true,
        maxLength: 60,
        decoration: _decoracaoCampo(dica),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Voltar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: ShemaColors.oliva,
            foregroundColor: ShemaColors.tinta,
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

class CantosScreen extends StatefulWidget {
  const CantosScreen({super.key, required this.store, this.sessao});
  final ShemaStore store;
  final SalaSessao? sessao;

  @override
  State<CantosScreen> createState() => _CantosScreenState();
}

class _CantosScreenState extends State<CantosScreen> {
  String _filtro = 'Todos';
  int _pagina = 0;

  List<Canto> get _todos {
    final daSala = widget.sessao?.engine.cantos ?? const <Canto>[];
    final ids = daSala.map((c) => c.id).toSet();
    return [
      ...daSala,
      ...widget.store.cantos.where((c) => !ids.contains(c.id)),
    ];
  }

  List<Canto> get _filtrados => [
    for (final c in _todos)
      if (_filtro == 'Todos' ||
          c.momento == _filtro ||
          (_filtro == 'Favoritos' &&
              widget.store.perfil.favoritos.contains(c.id)))
        c,
  ];

  @override
  Widget build(BuildContext context) {
    final ouvir = widget.sessao ?? widget.store;
    return ListenableBuilder(
      listenable: ouvir,
      builder: (context, _) {
        final filtrados = _filtrados;
        final paginas = math.max(1, (filtrados.length / 4).ceil());
        final pagina = _pagina.clamp(0, paginas - 1);
        final visiveis = filtrados.skip(pagina * 4).take(4).toList();
        return Scaffold(
          body: FundoShema(
            corCeu: ShemaColors.pastelAzul,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              child: Column(
                children: [
                  const Cabecalho(titulo: 'Cantos'),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: momentosCanto.length + 2,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final filtro = i == 0
                            ? 'Todos'
                            : i == 1
                            ? 'Favoritos'
                            : momentosCanto[i - 2];
                        return ChoiceChip(
                          label: Text(filtro),
                          selected: _filtro == filtro,
                          selectedColor: ShemaColors.pastelAzul,
                          side: const BorderSide(
                            color: ShemaColors.douradoClaro,
                            width: 2,
                          ),
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
                          ),
                          onSelected: (_) => setState(() {
                            _filtro = filtro;
                            _pagina = 0;
                          }),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: filtrados.isEmpty
                        ? const _Vazio(
                            icone: Icons.library_music_rounded,
                            texto:
                                'Nenhum canto aqui ainda.\nGrave a sua versão!',
                          )
                        : Column(
                            children: [
                              for (final canto in visiveis)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _CardCanto(
                                    store: widget.store,
                                    canto: canto,
                                  ),
                                ),
                              const Spacer(),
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
                  const SizedBox(height: 8),
                  BotaoPrincipal(
                    texto: 'Gravar minha versão',
                    icone: Icons.mic_rounded,
                    cor: ShemaColors.azul,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GravarCantoScreen(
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

class _CardCanto extends StatelessWidget {
  const _CardCanto({required this.store, required this.canto});
  final ShemaStore store;
  final Canto canto;

  @override
  Widget build(BuildContext context) {
    final favorito = store.perfil.favoritos.contains(canto.id);
    return ShemaCard(
      cor: ShemaColors.pastelAzul,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarJogador(
                estilo: EstiloAvatar.decodificar(canto.estiloAutor),
                tamanho: 40,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      canto.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: estiloTitulo(17),
                    ),
                    Text(
                      '${canto.autor} · ${canto.momento}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  favorito
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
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
          ),
          const SizedBox(height: 8),
          BotaoAudio(
            caminho: canto.caminho,
            base64: canto.base64,
            rotulo: 'Ouvir canto',
          ),
        ],
      ),
    );
  }
}

class GravarCantoScreen extends StatefulWidget {
  const GravarCantoScreen({super.key, required this.store, this.sessao});
  final ShemaStore store;
  final SalaSessao? sessao;

  @override
  State<GravarCantoScreen> createState() => _GravarCantoScreenState();
}

class _GravarCantoScreenState extends State<GravarCantoScreen> {
  final _titulo = TextEditingController();
  String _momento = 'Acolhida';
  bool _confirmo = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Gravar canto'),
              TextField(
                controller: _titulo,
                maxLength: 60,
                decoration: _decoracaoCampo('Título do canto'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: momentosCanto.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => ChoiceChip(
                    label: Text(momentosCanto[i]),
                    selected: _momento == momentosCanto[i],
                    selectedColor: ShemaColors.pastelAzul,
                    side: const BorderSide(
                      color: ShemaColors.dourado,
                      width: 1.8,
                    ),
                    labelStyle: const TextStyle(fontWeight: FontWeight.w900),
                    onSelected: (_) =>
                        setState(() => _momento = momentosCanto[i]),
                  ),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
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
