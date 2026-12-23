part of 'screens.dart';

// ---------------------------------------------------------------------------
// Liturgia Diária — página inicial do app (decisão do Cainã, 2026-12-20,
// reforçada em 2026-12-21): clicar na Liturgia Diária abre direto a
// liturgia completa, sem página intermediária e sem botão de entrar.
// Leituras e Evangelho inteiros nesta página, texto justificado, vindo
// da Bíblia embutida do app (a referência do Lecionário resolvida no
// texto do Dabar, nunca copiado da internet). Tocar numa leitura leva
// ao capítulo na Bíblia, para continuar lendo e ver os comentários.
// Sem link externo, sem botão de intenção e sem botão de abrir a
// Bíblia: só a liturgia do dia e o botão do santo do dia.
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

  /// Liturgia sem card nenhum (aprovado pelo Cainã em
  /// 2026-12-21): só o conteúdo sobre o fundo.
  Widget _caixa({
    required Widget child,
    required EdgeInsets padding,
    VoidCallback? onTap,
    bool dourado = false,
  }) {
    final conteudo = Padding(padding: padding, child: child);
    return onTap == null
        ? conteudo
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: conteudo,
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

  Widget _cabecalho(LiturgiaDia l, bool deitado) {
    final cor = _corLiturgica(l.cor);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sem logo grande acima do título (Cainã, 2026-12-22):
        // a logo da casca já está no topo.
        Text(
          l.titulo,
          textAlign: TextAlign.center,
          style: estiloTitulo(deitado ? 24 : 30, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 4),
        Text(
          l.dataFormatada,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: ShemaColors.areia,
          ),
        ),
        const SizedBox(height: 10),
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
        if (l.antifonaEspecial.isNotEmpty) ...[
          const SizedBox(height: 10),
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
        if (l.santo.isNotEmpty) ...[
          const SizedBox(height: 12),
          _caixa(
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
                    'Santo do dia · ${l.santo}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Uma leitura inteira: rótulo, referência e o texto da Bíblia do
  /// app, justificado, com o número de cada versículo em dourado.
  /// Tocar leva ao capítulo na Bíblia, no primeiro versículo dela.
  Widget _leitura(Biblia biblia, LeituraLiturgica leitura) {
    final versiculos = biblia.resolver(leitura.referencia);
    final evangelho =
        leitura.rotulo.contains('Evangelho') ||
        leitura.rotulo.contains('Paixão');
    return _caixa(
      dourado: evangelho,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      onTap: versiculos.isEmpty
          ? null
          : () {
              ShemaSom.instancia.tocar('abrir_area');
              ShemaSom.instancia.vibrarLeve();
              _abrirVersiculo(context, versiculos.first, store: widget.store);
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            leitura.rotulo,
            textAlign: TextAlign.center,
            style: estiloTitulo(21, cor: ShemaColors.douradoClaro),
          ),
          const SizedBox(height: 2),
          Text(
            leitura.titulo.isEmpty
                ? leitura.referencia
                : '${leitura.titulo} · ${leitura.referencia}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: ShemaColors.areia,
            ),
          ),
          const SizedBox(height: 10),
          if (versiculos.isEmpty)
            const Text(
              'Texto desta passagem ainda não entrou na Bíblia do app.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.5, height: 1.4),
            )
          else
            Text.rich(
              TextSpan(
                children: [
                  for (final v in versiculos) ...[
                    TextSpan(
                      text: '${v.numero} ',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: ShemaColors.douradoClaro,
                      ),
                    ),
                    TextSpan(text: '${v.texto.trim()} '),
                  ],
                ],
              ),
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontFamily: 'ShemaSerif',
                fontSize: 17,
                height: 1.5,
                color: ShemaColors.marfim,
              ),
            ),
        ],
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

  Widget _antifonas(LiturgiaDia l) {
    return _caixa(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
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
    );
  }

  Widget _reflexao(LiturgiaDia l) {
    return _caixa(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Reflexão',
            textAlign: TextAlign.center,
            style: estiloTitulo(20, cor: ShemaColors.douradoClaro),
          ),
          const SizedBox(height: 8),
          Text(
            l.reflexao,
            textAlign: TextAlign.justify,
            style: const TextStyle(fontSize: 15.5, height: 1.4),
          ),
          const SizedBox(height: 8),
          _linha('Propósito de hoje', l.proposito, Icons.flag),
        ],
      ),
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
          seguroTopo: false,
          child: Stack(
            children: [
              const ArteFundoKiko('pantocrator-livro', opacidade: .55),
              RolagemFlutuante(
                // Setas e Hoje/data saíram do topo: ficam logo
                // acima da barra inferior, esquerda na extremidade
                // esquerda, direita na extremidade direita e a
                // data centralizada com pequeno espaço (Cainã).
                margem: 14,
                deslocBase: 88,
                // Sem topo próprio, o respiro compensa a casca
                // (logo/perfil/configurações) para o título não
                // nascer atrás da logo.
                respiroTopo: 96,
                folgaTopoInicial: 124,
                folgaBaseInicial: 170,
                // Degradê da altura das setas/Hoje para baixo,
                // atrás delas e da data (nunca tampando).
                alturaDegradeBase: 152,
                base: Row(
                  children: [
                    _chipDia(
                      const Icon(Icons.chevron_left, size: 24),
                      tooltip: 'Dia anterior',
                      onTap: () => _mudarDia(-1),
                    ),
                    Expanded(
                      child: Center(
                        child: _chipDia(
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: deitado ? 380 : 228,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _ehHoje ? 'Hoje' : l.dataFormatada,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: ShemaColors.douradoClaro,
                                ),
                              ),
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
                    ),
                    _chipDia(
                      const Icon(Icons.chevron_right, size: 24),
                      tooltip: 'Dia seguinte',
                      onTap: () => _mudarDia(1),
                    ),
                  ],
                ),
                builder: (context, folgaTopo, folgaBase) =>
                    FutureBuilder<Biblia>(
                      future: Biblia.carregar(),
                      builder: (context, foto) {
                        final biblia = foto.data;
                        return ListView(
                          // As leituras passam atrás das setas/data e
                          // da barra inferior ao rolar.
                          padding: EdgeInsets.fromLTRB(
                            18,
                            folgaTopo,
                            18,
                            folgaBase,
                          ),
                          children: [
                            _cabecalho(l, deitado),
                            const SizedBox(height: 16),
                            if (biblia == null)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 32),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: ShemaColors.dourado,
                                  ),
                                ),
                              )
                            else
                              for (final leitura in l.leituras) ...[
                                _leitura(biblia, leitura),
                                const SizedBox(height: 12),
                              ],
                            _antifonas(l),
                            const SizedBox(height: 12),
                            _reflexao(l),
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
  }
}
