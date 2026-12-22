// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints tempo litúrgico + atualização (fora da suíte padrão).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/models.dart';
import 'package:shema/roteiro_arte.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/tempo_liturgico.dart';
import 'package:shema/theme.dart';
import 'package:shema/update.dart';

Future<void> _fontes() async {
  const dir =
      '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
  final familias = <String, List<String>>{
    'Roboto': [
      '$dir/Roboto-Regular.ttf',
      '$dir/Roboto-Medium.ttf',
      '$dir/Roboto-Bold.ttf',
      '$dir/Roboto-Black.ttf',
    ],
    'MaterialIcons': ['$dir/MaterialIcons-Regular.otf'],
  };
  for (final e in familias.entries) {
    final loader = FontLoader(e.key);
    var alguma = false;
    for (final caminho in e.value) {
      final f = File(caminho);
      if (!f.existsSync()) continue;
      loader.addFont(Future.value(ByteData.sublistView(await f.readAsBytes())));
      alguma = true;
    }
    if (alguma) await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints tempo litúrgico', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    store.preparacoes = [
      Preparacao.temao(
        id: 'print-temao',
        nome: 'Temão — O Bom Pastor',
        tema: 'O Bom Pastor',
        membros: ['Cainã', 'Ana', 'Pedro'],
        leiturasPrimeira: 4,
      ),
      Preparacao.teminha(
        id: 'print-teminha',
        nome: 'Teminha — A raiz de Jessé',
        tema: 'A raiz de Jessé',
        membros: ['Cainã', 'Ana'],
      ),
    ];

    Future<void> foto(
      Widget tela,
      String nome, {
      bool deitado = false,
      DateTime? data,
    }) async {
      tester.view.physicalSize = deitado
          ? const Size(844, 390)
          : const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      final paleta = data == null
          ? PaletaLiturgica.dourada
          : decoracaoDoDia(data).paleta;
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(paleta),
          builder: (context, child) =>
              TemaLiturgicoScope(paleta: paleta, child: child!),
          home: tela,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '/home/hatch/workspace/shema-apk/prints-tempo-liturgico/$nome.png',
        ),
      );
    }

    final advento = DateTime(2026, 12, 19);
    final natal = DateTime(2026, 12, 25);
    final comum = DateTime(2026, 6, 1);
    final quaresma = DateTime(2026, 2, 23);
    final pascoa = DateTime(2026, 4, 5);
    final pentecostes = DateTime(2026, 5, 24);

    await foto(
      AberturaShema(agora: advento, aoEntrar: () {}),
      '01-abertura-advento',
      data: advento,
    );
    await foto(
      HomeScreen(store: store, agora: advento),
      '02-home-advento-roxo',
      data: advento,
    );
    await foto(
      AberturaShema(agora: natal, aoEntrar: () {}),
      '03-abertura-natal',
      data: natal,
    );
    await foto(
      HomeScreen(store: store, agora: natal),
      '04-home-natal-branco',
      data: natal,
    );
    await foto(
      HomeScreen(store: store, agora: comum),
      '05-home-comum-verde',
      data: comum,
    );
    await foto(
      AberturaShema(agora: quaresma, aoEntrar: () {}),
      '06-abertura-quaresma',
      data: quaresma,
    );
    await foto(
      HomeScreen(store: store, agora: quaresma),
      '07-home-quaresma-deserto',
      data: quaresma,
    );
    await foto(
      AberturaShema(agora: pascoa, aoEntrar: () {}),
      '08-abertura-pascoa',
      data: pascoa,
    );
    await foto(
      TempoScreen(store: store, agora: pentecostes),
      '09-pentecostes',
      data: pentecostes,
    );
    await foto(
      SantoScreen(
        store: store,
        decoracao: decoracaoDoDia(DateTime(2026, 12, 26)),
      ),
      '10-santo-estevao',
      data: DateTime(2026, 12, 26),
    );
    await foto(
      TelaAtualizacao(
        agora: natal,
        atualizacao: const AtualizacaoInfo(
          versao: '1.6.0+8',
          urlDownload: 'https://example.com/Shema.apk',
          novidades: [
            NovidadeAtualizacao(titulo: 'A cor do tempo'),
            NovidadeAtualizacao(titulo: 'Festas decoradas'),
            NovidadeAtualizacao(titulo: 'Santo do dia'),
          ],
        ),
      ),
      '11-atualizacao-previa',
      data: natal,
    );
    await foto(PreparacaoScreen(store: store), '12-preparacoes', data: advento);
    await foto(
      HomeScreen(store: store, agora: advento),
      '13-home-advento-deitada',
      deitado: true,
      data: advento,
    );
    final temao = store.preparacoes.first;
    temao.perguntas.setAll(0, [
      'Quem é Jesus para ti?',
      'O que te impede?',
      'E agora?',
    ]);
    temao.celebracoes[0].dataHora = DateTime(2026, 12, 20, 19, 30);
    temao.celebracoes[0].partes[0].responsavel = 'Ana';
    temao.celebracoes[0].partes[3].responsavel = 'Cainã';
    temao.celebracoes[0].partes[3].referencia = 'Ez 34,11-16';
    await foto(
      ArteRoteiroScreen(
        roteiro: roteiroDaCelebracao(temao, temao.celebracoes[0]),
      ),
      '14-arte-roteiro-temao',
      data: advento,
    );
    await foto(
      ArteRoteiroScreen(
        roteiro: roteiroDaCelebracao(temao, temao.celebracoes[2]),
      ),
      '15-arte-roteiro-questionario',
      data: advento,
    );
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
