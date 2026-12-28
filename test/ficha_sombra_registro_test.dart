import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/ponte_fichas.dart';

const _digital = FichaDigital(
  titulo: 'CANTO',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'Verso reconstruído.',
            acordes: [AcordeDigital(texto: 'La-', posicao: 0.1)],
          ),
        ],
      ),
    ],
  ],
);

/// Leitura local perfeita simulada (o ML Kit de verdade só se
/// mede no aparelho): título, acorde vermelho e verso.
Future<LeituraCapturaFicha> _leituraPerfeita(Uint8List bytes) async =>
    const LeituraCapturaFicha(
      linhas: [],
      elementos: [
        ElementoVisualFicha(
          'CANTO',
          caixa: Rect.fromLTWH(0.3, 0.04, 0.4, 0.03),
          vermelho: true,
        ),
        ElementoVisualFicha(
          'La-',
          caixa: Rect.fromLTWH(0.07, 0.18, 0.05, 0.025),
          vermelho: true,
        ),
        ElementoVisualFicha('S.', caixa: Rect.fromLTWH(0.03, 0.21, 0.03, 0.03)),
        ElementoVisualFicha(
          'Verso',
          caixa: Rect.fromLTWH(0.07, 0.21, 0.12, 0.03),
        ),
        ElementoVisualFicha(
          'reconstruído.',
          caixa: Rect.fromLTWH(0.20, 0.21, 0.25, 0.03),
        ),
      ],
    );

class _PontePronta implements PonteFichas {
  final sombras = <List<Map<String, Object?>>>[];
  @override
  Future<void> enviarPendente({
    required String slug,
    required String nome,
    required String assinatura,
    required Uint8List imagemTratada,
  }) async {}

  @override
  Future<void> enviarPronta({
    required String slug,
    required String nome,
    required String assinatura,
    Uint8List? imagemTratada,
    required FichaDigital digital,
    required String poema,
  }) async {}

  @override
  Future<void> enviarSombra({
    required String assinatura,
    required List<Map<String, Object?>> registros,
  }) async {
    sombras.add(registros);
  }

  @override
  Future<ResultadoIaFicha?> buscarResultado({
    required String slug,
    required String assinatura,
  }) async =>
      const ResultadoIaFicha(digital: _digital, poema: 'Verso reconstruído.');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory base;
  setUp(() async {
    base = await Directory.systemTemp.createTemp('dabar-sombra-');
  });
  tearDown(() async {
    if (await base.exists()) await base.delete(recursive: true);
  });

  test('retorno da ponte salva a ficha e guarda a medição da sombra', () async {
    await guardarFicha('Canto um', Uint8List.fromList([1, 2, 3]), '', base);
    final resumo = await FilaFichasIa.instancia.processar(
      base: base,
      ponteFichas: _PontePronta(),
      leitorSombra: _leituraPerfeita,
    );
    expect(resumo.concluidas, 1);
    final ficha = await carregarFicha('Canto um', base);
    expect(ficha!.digital!.titulo, 'CANTO');

    final registros = await lerRegistrosSombraLocal(base);
    expect(registros, hasLength(1));
    final registro = registros.single;
    expect(registro['slug'], 'canto-um');
    expect(registro['origem'], 'ponte');
    expect(registro['versosGabarito'], 1);
    expect(registro['acordesGabarito'], 1);
    expect(registro['tempoMs'], isA<int>());
    expect(registro['tituloCerto'], isTrue);
    expect(registro['acordesCertos'], 1);
    expect(registro['acordesPosicaoCerta'], 1);
    expect(registro['revisoes'], isEmpty);
    // Só números: nenhum verso guardado no registro.
    expect(registro.values.join(' '), isNot(contains('reconstruído')));
  });

  test('mesma foto não mede duas vezes; foto nova mede e o resumo '
      'conta só a mais recente do canto', () async {
    final pasta = await pastaFichas(base);
    for (final bytes in [
      Uint8List.fromList([1, 2, 3]),
      Uint8List.fromList([1, 2, 3]),
      Uint8List.fromList([4, 5, 6, 7]),
    ]) {
      await medirSombraAoSalvarFicha(
        pasta: pasta,
        slug: 'canto-um',
        imagemTratada: bytes,
        gabarito: _digital,
        origem: 'ia',
        leitor: _leituraPerfeita,
      );
    }
    final registros = await lerRegistrosSombraLocal(base);
    expect(registros, hasLength(2));
    final resumo = resumoSombraLocal(registros);
    expect(resumo.fichas, 1);
    expect(resumo.faltas.join(' '), contains('pelo menos 30'));
  });

  test('falha da leitura local nunca desfaz a ficha salva pela IA', () async {
    await guardarFicha('Canto um', Uint8List.fromList([1, 2, 3]), '', base);
    final resumo = await FilaFichasIa.instancia.processar(
      base: base,
      reconstrutorIa: (bytes, {aoStatus}) async => const ResultadoIaFicha(
        digital: _digital,
        poema: 'Verso reconstruído.',
      ),
      leitorSombra: (bytes) async => throw StateError('ML Kit caiu'),
    );
    expect(resumo.concluidas, 1);
    expect(resumo.restantes, 0);
    final ficha = await carregarFicha('Canto um', base);
    expect(ficha!.digital!.titulo, 'CANTO');
    expect(await lerRegistrosSombraLocal(base), isEmpty);
  });

  test('resumo soma cantos diferentes e aponta o que falta', () {
    RegistroSombraLocal registro(String slug, {int erros = 0}) => {
      'slug': slug,
      'assinatura': 'a-$slug',
      'tituloCerto': true,
      'caracteresGabarito': 100,
      'errosCaracteres': erros,
      'versosGabarito': 10,
      'versosExatos': 10,
      'versosPerdidos': 0,
      'versosInventados': 0,
      'acordesGabarito': 20,
      'acordesCertos': 20,
      'acordesPosicaoCerta': 20,
      'tempoMs': 800,
    };
    final resumo = resumoSombraLocal([
      registro('canto-um', erros: 50),
      // Reescaneado: a medição nova substitui a velha no resumo.
      registro('canto-um'),
      registro('canto-dois'),
    ]);
    expect(resumo.fichas, 2);
    expect(resumo.titulosCertos, 2);
    expect(resumo.fracaoCaracteresCertos, 1);
    expect(resumo.fracaoAcordesPosicaoCerta, 1);
    expect(resumo.tempoMedioMs, 800);
    expect(resumo.faltas, hasLength(1));
    expect(resumo.faltas.single, contains('só 2 fichas'));
  });

  test('acumulado da sombra sobe uma vez por conjunto, só números',
      () async {
    final pasta = await pastaFichas(base);
    await medirSombraAoSalvarFicha(
      pasta: pasta,
      slug: 'canto-um',
      imagemTratada: Uint8List.fromList([1, 2, 3]),
      gabarito: _digital,
      origem: 'ponte',
      leitor: _leituraPerfeita,
    );
    final ponte = _PontePronta();
    expect(await sincronizarSombraPonte(base: base, ponte: ponte), 1);
    expect(ponte.sombras, hasLength(1));
    expect(ponte.sombras.single.single['slug'], 'canto-um');
    expect(
      ponte.sombras.single.single.values.join(' '),
      isNot(contains('reconstruído')),
    );
    // Mesmo conjunto não reenvia; medição nova sobe de novo.
    expect(await sincronizarSombraPonte(base: base, ponte: ponte), 0);
    await medirSombraAoSalvarFicha(
      pasta: pasta,
      slug: 'canto-dois',
      imagemTratada: Uint8List.fromList([4, 5, 6]),
      gabarito: _digital,
      origem: 'ia',
      leitor: _leituraPerfeita,
    );
    expect(await sincronizarSombraPonte(base: base, ponte: ponte), 1);
    expect(ponte.sombras.last, hasLength(2));
  });

  test('sem medição, nada sobe', () async {
    final ponte = _PontePronta();
    expect(await sincronizarSombraPonte(base: base, ponte: ponte), 0);
    expect(ponte.sombras, isEmpty);
  });
}
