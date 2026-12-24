part of 'screens.dart';

// ---------------------------------------------------------------------------
// Sala por QR
// ---------------------------------------------------------------------------

Future<String> _meuIdSala(ShemaStore store) async {
  // Id estável por aparelho para reconexão sem perder lugar nem voto.
  final prefsId = store.perfil.nome.hashCode.toRadixString(36);
  return 'jogador-$prefsId-${store.perfil.estilo.codificar().hashCode.toRadixString(36)}';
}

Future<Uint8List?> _carregarInstalador() async {
  try {
    final dados = await rootBundle.load('assets/installer/Shema.apk');
    return dados.buffer.asUint8List();
  } catch (_) {
    return null;
  }
}

class CriarSalaScreen extends StatefulWidget {
  const CriarSalaScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  State<CriarSalaScreen> createState() => _CriarSalaScreenState();
}

class _CriarSalaScreenState extends State<CriarSalaScreen> {
  final _nomeSala = TextEditingController(text: 'Encontro da turma');
  bool _criando = false;
  String? _erro;

  Future<void> _criar({required bool solo}) async {
    setState(() {
      _criando = true;
      _erro = null;
    });
    try {
      final meuId = await _meuIdSala(widget.store);
      final nome = widget.store.perfil.nome.isEmpty
          ? 'Anfitrião'
          : widget.store.perfil.nome;
      final estilo = widget.store.perfil.estilo.codificar();
      final sessao = solo
          ? SalaSessao.soloSimulado(
              meuId: meuId,
              meuNome: nome,
              meuEstilo: estilo,
            )
          : await SalaSessao.criar(
              nomeSala: _nomeSala.text.trim().isEmpty
                  ? 'Encontro da turma'
                  : _nomeSala.text.trim(),
              meuId: meuId,
              meuNome: nome,
              meuEstilo: estilo,
              instaladorApk: await _carregarInstalador(),
            );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => SalaScreen(store: widget.store, sessao: sessao),
        ),
      );
    } catch (e) {
      setState(() {
        _criando = false;
        _erro = 'Não consegui abrir a sala na rede. Confira o Wi-Fi e tente de novo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelDourado,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, baixa ? 12 : 24),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Criar sala'),
              const Spacer(),
              SimboloShema(tamanho: baixa ? 64 : 150),
              SizedBox(height: baixa ? 8 : 16),
              Text(
                'Como você quer se encontrar?',
                style: estiloTitulo(baixa ? 21 : 24),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: baixa ? 10 : 28),
              Vidro(
                raio: BorderRadius.circular(18),
                child: TextField(
                  controller: _nomeSala,
                  maxLength: 40,
                  textAlign: TextAlign.center,
                  decoration: _decoracaoCampo('Nome do encontro'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ),
              if (_erro != null) ...[
                const SizedBox(height: 12),
                Text(
                  _erro!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ShemaColors.tijolo,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const Spacer(),
              if (baixa)
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: _criando ? 'Abrindo…' : 'Com a turma pelo QR',
                        icone: Icons.qr_code_2,
                        onPressed: _criando ? null : () => _criar(solo: false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Sozinho, com bots',
                        icone: Icons.smart_toy,
                        cor: ShemaColors.azul,
                        onPressed: _criando ? null : () => _criar(solo: true),
                      ),
                    ),
                  ],
                )
              else ...[
                BotaoPrincipal(
                  texto: _criando ? 'Abrindo…' : 'Com a turma pelo QR',
                  icone: Icons.qr_code_2,
                  onPressed: _criando ? null : () => _criar(solo: false),
                ),
                const SizedBox(height: 12),
                BotaoPrincipal(
                  texto: 'Sozinho, com bots',
                  icone: Icons.smart_toy,
                  cor: ShemaColors.azul,
                  onPressed: _criando ? null : () => _criar(solo: true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class EntrarSalaScreen extends StatefulWidget {
  const EntrarSalaScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  State<EntrarSalaScreen> createState() => _EntrarSalaScreenState();
}

class _EntrarSalaScreenState extends State<EntrarSalaScreen> {
  bool _lendo = true;
  bool _entrando = false;
  String? _erro;
  final _codigoManual = TextEditingController();
  final _enderecoManual = TextEditingController();

  Future<void> _entrar(String endereco, String codigo) async {
    if (_entrando) return;
    setState(() {
      _entrando = true;
      _erro = null;
    });
    try {
      final meuId = await _meuIdSala(widget.store);
      final sessao = await SalaSessao.entrar(
        endereco: endereco,
        codigo: codigo.toUpperCase(),
        meuId: meuId,
        meuNome: widget.store.perfil.nome.isEmpty
            ? 'Irmão'
            : widget.store.perfil.nome,
        meuEstilo: widget.store.perfil.estilo.codificar(),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => SalaScreen(store: widget.store, sessao: sessao),
        ),
      );
    } catch (_) {
      setState(() {
        _entrando = false;
        _erro = 'Não consegui entrar. Confira se estão no mesmo Wi-Fi e leia o QR de novo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Entrar com QR'),
              if (_lendo) ...[
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: sombrasFlutuantes(ShemaColors.azul),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: MobileScanner(
                        onDetect: (captura) {
                          for (final codigo in captura.barcodes) {
                            final texto = codigo.rawValue;
                            if (texto == null) continue;
                            final roteiro = decodificarRoteiroQr(texto);
                            if (roteiro != null) {
                              setState(() => _lendo = false);
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      ArteRoteiroScreen(roteiro: roteiro),
                                ),
                              );
                              return;
                            }
                            final lido = SalaSessao.lerQrEntrada(texto);
                            if (lido != null) {
                              setState(() => _lendo = false);
                              _entrar(lido.endereco, lido.codigo);
                              return;
                            }
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Aponte para o QR de entrada do anfitrião.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => setState(() => _lendo = false),
                  style: _estiloBotaoVidro(),
                  child: const Text('Digitar código manualmente'),
                ),
              ] else ...[
                const Spacer(),
                Icon(
                  Icons.qr_code_2,
                  size: MediaQuery.sizeOf(context).height < 520 ? 36 : 72,
                  color: ShemaColors.azul,
                ),
                const SizedBox(height: 16),
                Vidro(
                  raio: BorderRadius.circular(18),
                  child: TextField(
                    controller: _enderecoManual,
                    decoration: _decoracaoCampo(
                      'Endereço da sala (ex.: 192.168.0.10:8741)',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Vidro(
                  raio: BorderRadius.circular(18),
                  child: TextField(
                    controller: _codigoManual,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    decoration: _decoracaoCampo('Código da sala'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                if (_erro != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _erro!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ShemaColors.tijolo,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const Spacer(),
                BotaoPrincipal(
                  texto: _entrando ? 'Entrando…' : 'Entrar na sala',
                  icone: Icons.login,
                  cor: ShemaColors.azul,
                  onPressed: _entrando
                      ? null
                      : () => _entrar(
                          _enderecoManual.text.trim(),
                          _codigoManual.text.trim(),
                        ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => setState(() => _lendo = true),
                  style: _estiloBotaoVidro(),
                  child: const Text('Ler QR com a câmera'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ambiente do encontro: lobby, roteiro, atividade, entre e pódio.
class SalaScreen extends StatelessWidget {
  const SalaScreen({super.key, required this.store, required this.sessao});
  final ShemaStore store;
  final SalaSessao sessao;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sessao,
      builder: (context, _) {
        final engine = sessao.engine;
        // Recolhimento e pódio são momentos de ilustração em tela
        // inteira; o resto da sala vive no fundo escuro gráfico.
        final ilustracaoMomento = engine.recolhimento
            ? 'assets/capas/preparacao.webp'
            : engine.fase == 'podio'
            ? 'assets/capas/festival.webp'
            : null;
        final conteudo = Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 30),
                    onPressed: () async {
                      final sair = await _confirmar(
                        context,
                        sessao.souAnfitriao
                            ? 'Encerrar a sala para todos?'
                            : 'Sair da sala?',
                        sessao.souAnfitriao
                            ? 'A sala fecha e o encontro termina.'
                            : 'Você pode voltar pelo QR, sem perder seu lugar.',
                      );
                      if (!sair || !context.mounted) return;
                      sessao.dispose();
                      Navigator.of(context).pop();
                    },
                  ),
                  Expanded(
                    child: Text(
                      engine.nomeSala,
                      style: estiloTitulo(22),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (sessao.souAnfitriao && !sessao.solo)
                    IconButton(
                      icon: const Icon(Icons.qr_code_2, size: 30),
                      tooltip: 'QR da sala',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QrSalaScreen(sessao: sessao),
                        ),
                      ),
                    ),
                ],
              ),
              if (!sessao.conectado)
                ShemaCard(
                  cor: ShemaColors.pastelTijolo,
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Conexão caiu. Seu lugar e votos estão guardados.',
                        ),
                      ),
                      TextButton(
                        onPressed: () => sessao.reconectar(
                          store.perfil.nome.isEmpty
                              ? 'Irmão'
                              : store.perfil.nome,
                          store.perfil.estilo.codificar(),
                        ),
                        child: const Text('Reconectar'),
                      ),
                    ],
                  ),
                ),
              if (sessao.ultimoErro != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    sessao.ultimoErro!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ShemaColors.tijolo,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Expanded(child: _conteudo(context)),
            ],
          ),
        );
        return Scaffold(
          body: ilustracaoMomento != null
              ? IlustracaoTelaInteira(
                  caminho: ilustracaoMomento,
                  child: conteudo,
                )
              : FundoShema(corCeu: ShemaColors.pastelDourado, child: conteudo),
        );
      },
    );
  }

  Widget _conteudo(BuildContext context) {
    final engine = sessao.engine;
    if (engine.recolhimento) return _recolhimento(context);
    return switch (engine.fase) {
      'roteiro' => _roteiro(context),
      'atividade' => _atividade(context),
      'entre' => _entre(context),
      'podio' => _podio(context),
      _ => _lobby(context),
    };
  }

  Widget _jogadores() {
    final jogadores = sessao.engine.jogadores.values.toList();
    return TagsSimetricas(
      larguraMinima: 86,
      espaco: 14,
      espacoFileiras: 14,
      children: [
        for (final jogador in jogadores)
          Column(
            children: [
              AvatarJogador(
                estilo: EstiloAvatar.decodificar(jogador.estilo),
                tamanho: 62,
                animado: jogador.conectado,
              ),
              const SizedBox(height: 4),
              Text(
                jogador.nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
              Text(
                jogador.bot
                    ? 'BOT'
                    : jogador.id == sessao.engine.anfitriaoId
                    ? 'anfitrião'
                    : jogador.conectado
                    ? '${jogador.pontosEncontro} pts'
                    : 'reconectar…',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _lobby(BuildContext context) {
    final engine = sessao.engine;
    return Column(
      children: [
        const SimboloShema(tamanho: 110),
        const SizedBox(height: 8),
        Text('Quem já chegou', style: estiloTitulo(22)),
        const SizedBox(height: 14),
        Expanded(child: Center(child: _jogadores())),
        if (sessao.souAnfitriao && !sessao.solo)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BotaoPrincipal(
              texto: 'Mostrar QR para a turma entrar',
              icone: Icons.qr_code_2,
              cor: ShemaColors.azul,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => QrSalaScreen(sessao: sessao),
                ),
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EditorPersonagemScreen(store: store),
                    ),
                  );
                  sessao.agir({
                    'tipo': 'personagem',
                    'nome': store.perfil.nome,
                    'estilo': store.perfil.estilo.codificar(),
                  });
                },
                icon: const Icon(Icons.face),
                label: const Text('Personagem'),
                style: _estiloBotaoVidro(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BotaoPrincipal(
                texto: sessao.eu?.pronto == true
                    ? 'Estou pronto ✓'
                    : 'Estou pronto',
                cor: ShemaColors.oliva,
                onPressed: () => sessao.agir({'tipo': 'pronto', 'valor': true}),
              ),
            ),
          ],
        ),
        if (sessao.souAnfitriao) ...[
          const SizedBox(height: 12),
          BotaoPrincipal(
            texto: 'Votar no roteiro do encontro',
            icone: Icons.how_to_vote,
            onPressed: () => sessao.agir({'tipo': 'abrir_roteiro'}),
          ),
          const SizedBox(height: 12),
          _botaoRecolhimento(),
        ],
        if (engine.jogadores.length < 2 && !sessao.solo)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text('Esperando a turma entrar pelo QR…'),
          ),
      ],
    );
  }

  Widget _botaoRecolhimento() {
    return FilledButton.icon(
      onPressed: () {
        ShemaSom.instancia.tocar('recolhimento');
        sessao.agir({
          'tipo': 'recolhimento',
          'valor': !sessao.engine.recolhimento,
        });
      },
      icon: const Icon(Icons.self_improvement),
      label: Text(
        sessao.engine.recolhimento
            ? 'Sair do recolhimento'
            : 'Modo recolhimento',
      ),
      style: _estiloBotaoVidro(),
    );
  }

  Widget _recolhimento(BuildContext context) {
    return Column(
      children: [
        const Spacer(),
        const SimboloShema(tamanho: 140),
        const SizedBox(height: 18),
        Text(
          'Recolhimento',
          style: estiloTitulo(34, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 10),
        const Text(
          'Recolhimento',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        BotaoPrincipal(
          texto: 'Ver a preparação',
          icone: Icons.checklist,
          cor: ShemaColors.oliva,
          onPressed: () => abrirArea(
            context,
            store,
            areaPorId('preparacao'),
            sessao: sessao,
          ),
        ),
        if (sessao.souAnfitriao) ...[
          const SizedBox(height: 12),
          _botaoRecolhimento(),
        ],
      ],
    );
  }

  Widget _roteiro(BuildContext context) {
    return _RoteiroVotacao(store: store, sessao: sessao);
  }

  Widget _atividade(BuildContext context) {
    final areaId = sessao.engine.atividadeAtual ?? 'mural';
    if (areaId == 'festival' || areaId == 'desafio') {
      return CompeticaoSalaView(store: store, sessao: sessao);
    }
    final area = areaPorId(areaId);
    return Column(
      children: [
        const Spacer(),
        Icon(area.icone, size: 84, color: area.cor),
        const SizedBox(height: 14),
        Text(area.nome, style: estiloTitulo(34, cor: area.cor)),
        const Spacer(),
        BotaoPrincipal(
          texto: 'Entrar em ${area.nome}',
          cor: area.cor,
          onPressed: () => abrirArea(context, store, area, sessao: sessao),
        ),
        if (sessao.souAnfitriao) ...[
          const SizedBox(height: 12),
          BotaoPrincipal(
            texto: 'Voltar ao ambiente',
            icone: Icons.home,
            cor: ShemaColors.oliva,
            onPressed: () => sessao.agir({'tipo': 'voltar_ambiente'}),
          ),
        ],
      ],
    );
  }

  Widget _entre(BuildContext context) {
    final engine = sessao.engine;
    final placar = engine.jogadores.values.toList()
      ..sort((a, b) => b.pontosEncontro.compareTo(a.pontosEncontro));
    return Column(
      children: [
        Text('Placar do encontro', style: estiloTitulo(24)),
        const SizedBox(height: 12),
        for (final jogador in placar.take(5))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ShemaCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  AvatarJogador(
                    estilo: EstiloAvatar.decodificar(jogador.estilo),
                    tamanho: 40,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      jogador.nome,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Selo(texto: '${jogador.pontosEncontro} pts'),
                ],
              ),
            ),
          ),
        const Spacer(),
        if (engine.fila.isNotEmpty) ...[
          Text(
            'Próximo da fila: ${nomesArea[engine.fila.first]}',
            style: estiloTitulo(19),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
        ],
        if (sessao.souAnfitriao) ...[
          if (engine.fila.isNotEmpty)
            BotaoPrincipal(
              texto: 'Começar ${nomesArea[engine.fila.first]}',
              icone: Icons.play_arrow,
              onPressed: () => _iniciarAtividade(context, engine.fila.first),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => sessao.agir({'tipo': 'abrir_roteiro'}),
                  style: _estiloBotaoVidro(),
                  child: const Text('Votar de novo'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => sessao.agir({'tipo': 'encerrar'}),
                  style: _estiloBotaoVidro(),
                  child: const Text('Encerrar encontro'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _botaoRecolhimento(),
        ] else
          const Text(
            'Esperando o anfitrião começar o próximo…',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
      ],
    );
  }

  void _iniciarAtividade(BuildContext context, String areaId) {
    String? tema;
    if (areaId == 'festival') {
      tema = temasFestival[math.Random().nextInt(temasFestival.length)];
    }
    if (areaId == 'desafio') {
      tema = temasDesafio[math.Random().nextInt(temasDesafio.length)];
    }
    sessao.agir({'tipo': 'iniciar_atividade', 'area': areaId, 'tema': tema});
    if (sessao.solo && (areaId == 'festival' || areaId == 'desafio')) {
      _botsEntramNaCompeticao(areaId);
    }
  }

  void _botsEntramNaCompeticao(String areaId) {
    // Entradas simuladas dos bots: áudio de tom cantado / foto desenhada,
    // gerados na hora para o solo funcionar de verdade.
    final entradas = <({String titulo, String base64})>[];
    for (var i = 0; i < 5; i++) {
      entradas.add((
        titulo: areaId == 'festival'
            ? 'Versão da turma ${i + 1}'
            : 'Foto ${i + 1}',
        base64: areaId == 'festival'
            ? base64Encode(_wavTom(220 + i * 55, 3))
            : base64Encode(_pngSimples(i)),
      ));
    }
    sessao.botsEnviarEntradas(entradas);
  }

  Widget _podio(BuildContext context) {
    final placar = sessao.engine.jogadores.values.toList()
      ..sort((a, b) => b.pontosEncontro.compareTo(a.pontosEncontro));
    return _PodioEncontro(store: store, sessao: sessao, placar: placar);
  }
}

class _PodioEncontro extends StatefulWidget {
  const _PodioEncontro({
    required this.store,
    required this.sessao,
    required this.placar,
  });

  final ShemaStore store;
  final SalaSessao sessao;
  final List<JogadorSala> placar;

  @override
  State<_PodioEncontro> createState() => _PodioEncontroState();
}

class _PodioEncontroState extends State<_PodioEncontro> {
  late final ConfettiController _confete = ConfettiController(
    duration: const Duration(seconds: 3),
  );
  bool _creditado = false;

  @override
  void initState() {
    super.initState();
    _confete.play();
    ShemaSom.instancia.tocar('vitoria');
    final eu = widget.sessao.eu;
    if (eu != null && !_creditado) {
      _creditado = true;
      final posicao = widget.placar.indexWhere((j) => j.id == eu.id);
      final posicaoLocal = posicao;
      // Sem moedas: só pontos leves de participação.
      if (posicaoLocal < 0) return;
      widget.store.perfil.ganhar(
        pontosGanhos: eu.pontosEncontro,
        area: 'encontro',
      );
      widget.store.atualizar();
    }
  }

  @override
  void dispose() {
    _confete.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Column(
          children: [
            const SimboloShema(tamanho: 120),
            Text(
              'Pódio do encontro',
              style: estiloTitulo(28, cor: ShemaColors.douradoClaro),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < widget.placar.length && i < 6; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: ShemaCard(
                  cor: i == 0
                      ? Color.lerp(
                          ShemaColors.pastelDourado,
                          ShemaColors.dourado,
                          .34,
                        )!
                      : ShemaColors.superficie,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      Text('${i + 1}º', style: estiloTitulo(20)),
                      const SizedBox(width: 12),
                      AvatarJogador(
                        estilo: EstiloAvatar.decodificar(
                          widget.placar[i].estilo,
                        ),
                        tamanho: 46,
                        animado: i == 0,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.placar[i].nome,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Selo(texto: '${widget.placar[i].pontosEncontro} pts'),
                    ],
                  ),
                ),
              ),
            const Spacer(),
            const Text('', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            BotaoPrincipal(
              texto: 'Voltar para a home',
              icone: Icons.home,
              cor: ShemaColors.oliva,
              onPressed: () {
                widget.sessao.dispose();
                Navigator.of(context).popUntil((rota) => rota.isFirst);
              },
            ),
          ],
        ),
        ConfettiWidget(
          confettiController: _confete,
          blastDirectionality: BlastDirectionality.explosive,
          colors: const [
            ShemaColors.dourado,
            ShemaColors.tijolo,
            ShemaColors.oliva,
            ShemaColors.azul,
          ],
        ),
      ],
    );
  }
}

class _RoteiroVotacao extends StatefulWidget {
  const _RoteiroVotacao({required this.store, required this.sessao});
  final ShemaStore store;
  final SalaSessao sessao;

  @override
  State<_RoteiroVotacao> createState() => _RoteiroVotacaoState();
}

class _RoteiroVotacaoState extends State<_RoteiroVotacao> {
  final Set<String> _escolhas = {};

  @override
  Widget build(BuildContext context) {
    final engine = widget.sessao.engine;
    final votaram = engine.votosRoteiro.length;
    final total = engine.jogadores.values.where((j) => j.conectado).length;
    return Column(
      children: [
        Text(
          'O que a turma quer fazer?',
          style: estiloTitulo(24),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text('Escolha até 3 · $votaram de $total', textAlign: TextAlign.center),
        const SizedBox(height: 14),
        Expanded(
          child: Column(
            children: [
              for (final areaId in areasRoteiro)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: ShemaCard(
                      cor: _escolhas.contains(areaId)
                          ? Color.lerp(
                              areaPorId(areaId).pastel,
                              areaPorId(areaId).cor,
                              .38,
                            )!
                          : ShemaColors.superficie,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      onTap: () {
                        setState(() {
                          if (_escolhas.contains(areaId)) {
                            _escolhas.remove(areaId);
                          } else if (_escolhas.length < 3) {
                            _escolhas.add(areaId);
                          }
                        });
                        widget.sessao.agir({
                          'tipo': 'votar_roteiro',
                          'areas': _escolhas.toList(),
                        });
                        ShemaSom.instancia.tocar('votar');
                      },
                      child: Row(
                        children: [
                          Icon(
                            areaPorId(areaId).icone,
                            size: 34,
                            color: areaPorId(areaId).cor,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  nomesArea[areaId]!,
                                  style: estiloTitulo(18),
                                ),
                              ],
                            ),
                          ),
                          if (_escolhas.contains(areaId))
                            const Icon(
                              Icons.check_circle,
                              color: ShemaColors.oliva,
                              size: 30,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (widget.sessao.souAnfitriao)
          BotaoPrincipal(
            texto: 'Fechar votação e montar a fila',
            icone: Icons.playlist_play,
            cor: ShemaColors.oliva,
            onPressed: () => widget.sessao.agir({'tipo': 'fechar_roteiro'}),
          )
        else
          const Text('', style: TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class QrSalaScreen extends StatelessWidget {
  const QrSalaScreen({super.key, required this.sessao});
  final SalaSessao sessao;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelDourado,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              const Cabecalho(titulo: 'QR da sala'),
              Expanded(
                child: PageView(
                  children: [
                    _PaginaQr(
                      tituloQr: '1. Instalar o Dabar',
                      texto: 'Instalar o Dabar',
                      dados: sessao.qrInstalar,
                    ),
                    _PaginaQr(
                      tituloQr: '2. Entrar na sala',
                      texto: 'Código da sala: ${sessao.engine.codigo}',
                      dados: sessao.qrEntrada,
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

class _PaginaQr extends StatelessWidget {
  const _PaginaQr({
    required this.tituloQr,
    required this.texto,
    required this.dados,
  });
  final String tituloQr;
  final String texto;
  final String dados;

  @override
  Widget build(BuildContext context) {
    final tela = MediaQuery.sizeOf(context);
    final ladoQr = (tela.height - 210).clamp(150.0, 250.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(tituloQr, style: estiloTitulo(tela.height < 520 ? 21 : 26)),
        SizedBox(height: tela.height < 520 ? 8 : 16),
        ShemaCard(
          // QR sempre sobre claro, para a câmera ler sem esforço.
          cor: Colors.white,
          padding: EdgeInsets.all(tela.height < 520 ? 10 : 18),
          child: QrImageView(
            data: dados,
            size: ladoQr,
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: ShemaColors.douradoClaro,
            ),
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: ShemaColors.douradoClaro,
            ),
          ),
        ),
        SizedBox(height: tela.height < 520 ? 8 : 16),
        Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Competição (Festival de cantos e Desafio de foto), na sala ou solo
// ---------------------------------------------------------------------------

class CompeticaoScreen extends StatefulWidget {
  const CompeticaoScreen({
    super.key,
    required this.store,
    required this.tipo,
    this.sessao,
  });

  final ShemaStore store;
  final SalaSessao? sessao;
  final String tipo; // festival | desafio

  @override
  State<CompeticaoScreen> createState() => _CompeticaoScreenState();
}

class _CompeticaoScreenState extends State<CompeticaoScreen> {
  SalaSessao? _sessaoSolo;

  @override
  void dispose() {
    _sessaoSolo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sessao != null) {
      return Scaffold(
        body: FundoShema(
          corCeu: areaPorId(widget.tipo).pastel,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
            child: Column(
              children: [
                Cabecalho(titulo: nomesArea[widget.tipo]!),
                Expanded(
                  child: CompeticaoSalaView(
                    store: widget.store,
                    sessao: widget.sessao!,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final area = areaPorId(widget.tipo);
    return Scaffold(
      body: FundoShema(
        corCeu: area.pastel,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              Cabecalho(titulo: nomesArea[widget.tipo]!),
              if (_sessaoSolo == null) ...[
                const Spacer(),
                Icon(area.icone, size: 88, color: area.cor),
                const SizedBox(height: 16),
                Text(
                  'Como você quer jogar?',
                  style: estiloTitulo(26),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Spacer(),
                BotaoPrincipal(
                  texto: 'Jogar sozinho, com bots',
                  icone: Icons.smart_toy,
                  cor: area.cor,
                  onPressed: () async {
                    final meuId = await _meuIdSala(widget.store);
                    final sessao = SalaSessao.soloSimulado(
                      meuId: meuId,
                      meuNome: widget.store.perfil.nome.isEmpty
                          ? 'Você'
                          : widget.store.perfil.nome,
                      meuEstilo: widget.store.perfil.estilo.codificar(),
                    );
                    final tema = widget.tipo == 'festival'
                        ? temasFestival[math.Random().nextInt(
                            temasFestival.length,
                          )]
                        : temasDesafio[math.Random().nextInt(
                            temasDesafio.length,
                          )];
                    sessao.agir({
                      'tipo': 'iniciar_atividade',
                      'area': widget.tipo,
                      'tema': tema,
                    });
                    // Bots entram com mídia simulada gerada na hora.
                    final entradas = <({String titulo, String base64})>[];
                    for (var i = 0; i < 5; i++) {
                      entradas.add((
                        titulo: widget.tipo == 'festival'
                            ? 'Versão da turma ${i + 1}'
                            : 'Foto ${i + 1}',
                        base64: widget.tipo == 'festival'
                            ? base64Encode(_wavTom(220 + i * 55, 3))
                            : base64Encode(_pngSimples(i)),
                      ));
                    }
                    sessao.botsEnviarEntradas(entradas);
                    setState(() => _sessaoSolo = sessao);
                  },
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CriarSalaScreen(store: widget.store),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_2),
                  label: const Text('Criar sala com a turma'),
                  style: _estiloBotaoVidro(),
                ),
              ] else
                Expanded(
                  child: CompeticaoSalaView(
                    store: widget.store,
                    sessao: _sessaoSolo!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Visão da competição dentro da sala/solo: enviar, votar, resultado.
class CompeticaoSalaView extends StatelessWidget {
  const CompeticaoSalaView({
    super.key,
    required this.store,
    required this.sessao,
  });
  final ShemaStore store;
  final SalaSessao sessao;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sessao,
      builder: (context, _) {
        final engine = sessao.engine;
        if (engine.competicao.isEmpty) {
          return const _Vazio(
            icone: Icons.emoji_events,
            texto: 'Nenhuma competição agora',
          );
        }
        return switch (engine.faseCompeticao) {
          'votar' => _votar(context),
          'resultado' => _resultado(context),
          _ => _enviar(context),
        };
      },
    );
  }

  Widget _cabecalhoTema() {
    final engine = sessao.engine;
    return Column(
      children: [
        Selo(
          texto: nomesArea[engine.competicao] ?? engine.competicao,
          cor: areaPorId(engine.competicao).pastel,
          icone: areaPorId(engine.competicao).icone,
        ),
        const SizedBox(height: 10),
        Text(
          engine.temaCompeticao,
          style: estiloTitulo(24),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _enviar(BuildContext context) {
    final engine = sessao.engine;
    final jaEnviei = engine.entradas.any((e) => e.autorId == sessao.meuId);
    final enviaram = engine.entradas.length;
    final total = engine.jogadores.values.where((j) => j.conectado).length;
    return Column(
      children: [
        _cabecalhoTema(),
        const SizedBox(height: 10),
        Text(
          '$enviaram de $total já enviaram',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: jaEnviei
              ? const _Vazio(
                  icone: Icons.check_circle,
                  texto: 'Enviado e travado.\nEsperando a turma…',
                )
              : engine.competicao == 'festival'
              ? ShemaCard(
                  cor: ShemaColors.superficie,
                  child: Center(
                    child: GravadorAudio(
                      textoEnviar: 'Enviar meu canto',
                      maxSegundos: 90,
                      onEnviar: (caminho, segundos) async {
                        final salvo = await store.guardarArquivo(
                          caminho,
                          'festival',
                        );
                        final base64 = await store.lerBase64(salvo ?? caminho);
                        if (base64 == null) return;
                        sessao.agir({
                          'tipo': 'enviar_entrada',
                          'titulo': engine.temaCompeticao,
                          'base64': base64,
                          'duracaoSegundos': segundos,
                        });
                        ShemaSom.instancia.tocar('confirmar');
                      },
                    ),
                  ),
                )
              : _EnviarFotoDesafio(store: store, sessao: sessao),
        ),
        const SizedBox(height: 14),
        if (sessao.souAnfitriao)
          BotaoPrincipal(
            texto: 'Abrir a votação',
            icone: Icons.how_to_vote,
            cor: ShemaColors.oliva,
            onPressed: engine.entradas.length < 2
                ? null
                : () => sessao.agir({'tipo': 'abrir_votacao'}),
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }

  Widget _votar(BuildContext context) {
    final engine = sessao.engine;
    final meuVoto = engine.votosCompeticao[sessao.meuId];
    return Column(
      children: [
        _cabecalhoTema(),
        const SizedBox(height: 8),
        const SizedBox(height: 12),
        Expanded(
          child: _GradeEntradas(
            entradas: engine.entradas,
            tipo: engine.competicao,
            selecionada: meuVoto,
            minhaEntrada: engine.entradas
                .where((e) => e.autorId == sessao.meuId)
                .map((e) => e.id)
                .firstOrNull,
            aoVotar: (entradaId) {
              sessao.agir({'tipo': 'votar_competicao', 'entradaId': entradaId});
              ShemaSom.instancia.tocar('votar');
            },
          ),
        ),
        const SizedBox(height: 12),
        if (sessao.souAnfitriao)
          BotaoPrincipal(
            texto: 'Fechar votação e revelar',
            icone: Icons.emoji_events,
            cor: ShemaColors.oliva,
            onPressed: () {
              sessao.agir({'tipo': 'fechar_votacao'});
              ShemaSom.instancia.tocar('vitoria');
            },
          )
        else
          Text(
            meuVoto == null
                ? 'Toque na sua escolha.'
                : 'Voto registrado. Esperando o anfitrião revelar…',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
      ],
    );
  }

  Widget _resultado(BuildContext context) {
    final engine = sessao.engine;
    final votosPorEntrada = <String, int>{};
    for (final entradaId in engine.votosCompeticao.values) {
      votosPorEntrada[entradaId] = (votosPorEntrada[entradaId] ?? 0) + 1;
    }
    final ordenadas = [...engine.entradas]
      ..sort(
        (a, b) =>
            (votosPorEntrada[b.id] ?? 0).compareTo(votosPorEntrada[a.id] ?? 0),
      );
    final vencedora = ordenadas.firstOrNull;
    return _ResultadoCompeticao(
      store: store,
      sessao: sessao,
      ordenadas: ordenadas,
      votosPorEntrada: votosPorEntrada,
      vencedora: vencedora,
    );
  }
}

class _ResultadoCompeticao extends StatefulWidget {
  const _ResultadoCompeticao({
    required this.store,
    required this.sessao,
    required this.ordenadas,
    required this.votosPorEntrada,
    required this.vencedora,
  });

  final ShemaStore store;
  final SalaSessao sessao;
  final List<EntradaCompeticao> ordenadas;
  final Map<String, int> votosPorEntrada;
  final EntradaCompeticao? vencedora;

  @override
  State<_ResultadoCompeticao> createState() => _ResultadoCompeticaoState();
}

class _ResultadoCompeticaoState extends State<_ResultadoCompeticao> {
  late final ConfettiController _confete = ConfettiController(
    duration: const Duration(seconds: 3),
  );
  bool _creditado = false;

  @override
  void initState() {
    super.initState();
    _confete.play();
    final engine = widget.sessao.engine;
    final minha = engine.entradas
        .where((e) => e.autorId == widget.sessao.meuId)
        .firstOrNull;
    if (minha != null && !_creditado) {
      _creditado = true;
      final votos = widget.votosPorEntrada[minha.id] ?? 0;
      final venceu = widget.vencedora?.id == minha.id && votos > 0;
      widget.store.perfil.ganhar(
        pontosGanhos: votos * 30 + 20 + (venceu ? 50 : 0),
        area: engine.competicao,
      );
      widget.store.atualizar();
    }
  }

  @override
  void dispose() {
    _confete.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.sessao.engine;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Column(
          children: [
            Text(
              'Resultado',
              style: estiloTitulo(28, cor: ShemaColors.douradoClaro),
            ),
            const SizedBox(height: 6),
            Text(engine.temaCompeticao, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            Expanded(
              child: Column(
                children: [
                  for (var i = 0; i < widget.ordenadas.length && i < 6; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: ShemaCard(
                          cor: i == 0
                              ? Color.lerp(
                                  ShemaColors.pastelDourado,
                                  ShemaColors.dourado,
                                  .34,
                                )!
                              : ShemaColors.superficie,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Text('${i + 1}º', style: estiloTitulo(20)),
                              const SizedBox(width: 12),
                              AvatarJogador(
                                estilo: EstiloAvatar.decodificar(
                                  widget.ordenadas[i].estiloAutor,
                                ),
                                tamanho: 46,
                                animado: i == 0,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      widget.ordenadas[i].autorNome,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      '${widget.votosPorEntrada[widget.ordenadas[i].id] ?? 0} voto(s)',
                                    ),
                                  ],
                                ),
                              ),
                              if (i == 0)
                                const Icon(
                                  Icons.emoji_events,
                                  color: ShemaColors.dourado,
                                  size: 34,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (widget.sessao.souAnfitriao)
              BotaoPrincipal(
                texto: 'Voltar ao ambiente',
                icone: Icons.home,
                cor: ShemaColors.oliva,
                onPressed: () =>
                    widget.sessao.agir({'tipo': 'voltar_ambiente'}),
              )
            else
              BotaoPrincipal(
                texto: 'Entendi, voltar',
                cor: ShemaColors.oliva,
                onPressed: () => widget.sessao.agir({'tipo': 'confirmar'}),
              ),
          ],
        ),
        ConfettiWidget(
          confettiController: _confete,
          blastDirectionality: BlastDirectionality.explosive,
          colors: const [
            ShemaColors.dourado,
            ShemaColors.tijolo,
            ShemaColors.oliva,
            ShemaColors.azul,
          ],
        ),
      ],
    );
  }
}

class _GradeEntradas extends StatelessWidget {
  const _GradeEntradas({
    required this.entradas,
    required this.tipo,
    required this.selecionada,
    required this.minhaEntrada,
    required this.aoVotar,
  });

  final List<EntradaCompeticao> entradas;
  final String tipo;
  final String? selecionada;
  final String? minhaEntrada;
  final void Function(String) aoVotar;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: tipo == 'desafio' ? 0.85 : 1.15,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < entradas.length; i++)
          ShemaCard(
            cor: selecionada == entradas[i].id
                ? Color.lerp(
                    ShemaColors.pastelDourado,
                    ShemaColors.dourado,
                    .42,
                  )!
                : ShemaColors.superficie,
            padding: const EdgeInsets.all(10),
            onTap: entradas[i].id == minhaEntrada
                ? null
                : () => aoVotar(entradas[i].id),
            child: Column(
              children: [
                Row(
                  children: [
                    Selo(texto: 'Nº ${i + 1}'),
                    const Spacer(),
                    if (entradas[i].id == minhaEntrada)
                      const Selo(texto: 'seu', cor: ShemaColors.pastelAzul),
                    if (selecionada == entradas[i].id)
                      const Icon(
                        Icons.check_circle,
                        color: ShemaColors.oliva,
                        size: 28,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: tipo == 'desafio'
                      ? MidiaView(
                          tipo: 'foto',
                          base64: entradas[i].base64,
                          altura: double.infinity,
                          // Concêntrico: card 24 menos respiro 10.
                          raio: 14,
                        )
                      : Center(
                          child: BotaoAudio(
                            base64: entradas[i].base64,
                            rotulo: 'Ouvir Nº ${i + 1}',
                            raio: 14,
                          ),
                        ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _EnviarFotoDesafio extends StatefulWidget {
  const _EnviarFotoDesafio({required this.store, required this.sessao});
  final ShemaStore store;
  final SalaSessao sessao;

  @override
  State<_EnviarFotoDesafio> createState() => _EnviarFotoDesafioState();
}

class _EnviarFotoDesafioState extends State<_EnviarFotoDesafio> {
  MidiaEscolhida? _foto;
  bool _consentimento = true;

  @override
  Widget build(BuildContext context) {
    if (_foto == null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt, size: 76, color: ShemaColors.terracota),
          const SizedBox(height: 14),
          BotaoPrincipal(
            texto: 'Tirar a foto do tema',
            icone: Icons.photo_camera,
            cor: ShemaColors.terracota,
            onPressed: () async {
              final foto = await tirarFoto();
              if (foto != null && mounted) setState(() => _foto = foto);
            },
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              final foto = await escolherFoto();
              if (foto != null && mounted) setState(() => _foto = foto);
            },
            icon: const Icon(Icons.photo_library),
            label: const Text('Escolher da galeria'),
            style: _estiloBotaoVidro(),
          ),
        ],
      );
    }
    return Column(
      children: [
        Expanded(
          child: MidiaView(
            tipo: 'foto',
            caminho: _foto!.caminho,
            altura: double.infinity,
          ),
        ),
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
            'Se aparece alguém, a pessoa permitiu.',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          value: _consentimento,
          onChanged: (v) => setState(() => _consentimento = v ?? false),
        ),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => setState(() => _foto = null),
                style: _estiloBotaoVidro(),
                child: const Text('Trocar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: BotaoPrincipal(
                texto: 'Enviar foto',
                icone: Icons.send,
                cor: ShemaColors.oliva,
                onPressed: !_consentimento
                    ? null
                    : () async {
                        final salvo = await widget.store.guardarArquivo(
                          _foto!.caminho,
                          'desafio',
                        );
                        final base64 = await widget.store.lerBase64(
                          salvo ?? _foto!.caminho,
                        );
                        if (base64 == null) return;
                        widget.sessao.agir({
                          'tipo': 'enviar_entrada',
                          'titulo': widget.sessao.engine.temaCompeticao,
                          'base64': base64,
                        });
                        ShemaSom.instancia.tocar('confirmar');
                      },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// WAV simples de um tom cantado simulado, para as entradas dos bots no solo.
List<int> _wavTom(int frequencia, int segundos) {
  const taxa = 22050;
  final amostras = taxa * segundos;
  final dados = ByteData(44 + amostras * 2);
  void texto(int offset, String valor) {
    for (var i = 0; i < valor.length; i++) {
      dados.setUint8(offset + i, valor.codeUnitAt(i));
    }
  }

  texto(0, 'RIFF');
  dados.setUint32(4, 36 + amostras * 2, Endian.little);
  texto(8, 'WAVEfmt ');
  dados.setUint32(16, 16, Endian.little);
  dados.setUint16(20, 1, Endian.little);
  dados.setUint16(22, 1, Endian.little);
  dados.setUint32(24, taxa, Endian.little);
  dados.setUint32(28, taxa * 2, Endian.little);
  dados.setUint16(32, 2, Endian.little);
  dados.setUint16(34, 16, Endian.little);
  texto(36, 'data');
  dados.setUint32(40, amostras * 2, Endian.little);
  for (var i = 0; i < amostras; i++) {
    final t = i / taxa;
    final envelope = math.min(1.0, math.min(t * 4, (segundos - t) * 4));
    final valor =
        (math.sin(2 * math.pi * frequencia * t) * 0.6 +
            math.sin(2 * math.pi * frequencia * 2 * t) * 0.25) *
        envelope *
        12000;
    dados.setInt16(44 + i * 2, valor.round(), Endian.little);
  }
  return dados.buffer.asUint8List();
}

/// PNG mínimo desenhado por código (sol sobre colina) para fotos dos bots.
List<int> _pngSimples(int variante) {
  // BMP é mais simples de gerar sem biblioteca e o Image.memory lê BMP.
  const largura = 240;
  const altura = 240;
  final coresCeu = [
    [247, 227, 176],
    [191, 214, 232],
    [243, 196, 180],
    [211, 226, 188],
    [235, 195, 204],
  ];
  final ceu = coresCeu[variante % coresCeu.length];
  final linhaBytes = largura * 3 + (4 - (largura * 3) % 4) % 4;
  final tamanhoDados = linhaBytes * altura;
  final dados = ByteData(54 + tamanhoDados);
  dados.setUint8(0, 0x42); // B
  dados.setUint8(1, 0x4D); // M
  dados.setUint32(2, 54 + tamanhoDados, Endian.little);
  dados.setUint32(10, 54, Endian.little);
  dados.setUint32(14, 40, Endian.little);
  dados.setInt32(18, largura, Endian.little);
  dados.setInt32(22, altura, Endian.little);
  dados.setUint16(26, 1, Endian.little);
  dados.setUint16(28, 24, Endian.little);
  dados.setUint32(34, tamanhoDados, Endian.little);
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      final offset = 54 + y * linhaBytes + x * 3;
      final dy = altura - y; // BMP é de baixo para cima
      final distSol = math.sqrt(math.pow(x - 120, 2) + math.pow(dy - 95, 2));
      List<int> cor;
      if (distSol < 42) {
        cor = [217, 164, 65];
      } else if (dy > 170 + 18 * math.sin(x / 38 + variante)) {
        cor = [107, 142, 78];
      } else {
        cor = ceu;
      }
      dados.setUint8(offset, cor[2]);
      dados.setUint8(offset + 1, cor[1]);
      dados.setUint8(offset + 2, cor[0]);
    }
  }
  return dados.buffer.asUint8List();
}
