part of 'screens.dart';

// ---------------------------------------------------------------------------
// Ranking leve de participação (sem loja nem moedas)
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
                  TagsSimetricas(
                    larguraMinima: 78,
                    espaco: 8,
                    espacoFileiras: 8,
                    children: [
                      for (var i = 0; i < _filtros.length; i++)
                        ChoiceChip(
                          label: SizedBox(
                            width: double.infinity,
                            child: Text(
                              _filtros[i].$2,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          selected: _area == _filtros[i].$1,
                          backgroundColor: ShemaColors.superficie.withValues(
                            alpha: .72,
                          ),
                          selectedColor: Color.lerp(
                            ShemaColors.pastelOliva,
                            ShemaColors.oliva,
                            .42,
                          ),
                          side: BorderSide.none,
                          elevation: 3,
                          shadowColor: const Color(0x66000000),
                          selectedShadowColor: ShemaColors.oliva.withValues(
                            alpha: .8,
                          ),
                          showCheckmark: false,
                          shape: const StadiumBorder(),
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 2,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 7,
                          ),
                          checkmarkColor: ShemaColors.douradoClaro,
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
                          ),
                          onSelected: (_) =>
                              setState(() => _area = _filtros[i].$1),
                        ),
                    ],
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
