// ignore_for_file: invalid_use_of_visible_for_testing_member
// Harness de prints do tema escuro (fora da suíte padrão): gera goldens
// em ~/workspace/shema-apk/prints-tema-escuro/ para conferência visual.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/avatar.dart';
import 'package:shema/models.dart';
import 'package:shema/room.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';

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

  testWidgets('prints tema escuro', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    store.perfil.moedas = 340;
    store.perfil.pontos = 620;
    store.perfil.estilo = const EstiloAvatar(
      personagem: 'salmista',
      cor: 0,
      acessorio: 'violao',
      expressao: 'cantando',
      moldura: 'raios',
    );
    store.cantos = [
      Canto(
        id: 'c1',
        titulo: 'Canto de acolhida da turma',
        autor: 'Ana',
        estiloAutor: botsSolo[2].estilo.codificar(),
        momento: 'Acolhida',
      ),
      Canto(
        id: 'c2',
        titulo: 'Salmo da manhã',
        autor: 'João',
        estiloAutor: botsSolo[3].estilo.codificar(),
        momento: 'Salmo',
      ),
    ];

    Future<void> shot(
      String nome,
      Widget tela, [
      Size tamanho = const Size(390, 844),
    ]) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: shemaTheme(), home: tela));
      await tester.runAsync(() async {
        for (final caminho in [
          for (final a in areas) a.imagem,
          'assets/capas/advento.webp',
          'assets/capas/home.webp',
          'assets/capas/sala.webp',
        ]) {
          await precacheImage(
            AssetImage(caminho),
            tester.element(find.byType(MaterialApp)),
          );
        }
      });
      await tester.pump(const Duration(milliseconds: 600));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../shema-apk/prints-tema-escuro/$nome.png'),
      );
      final excecao = tester.takeException();
      if (excecao != null) {
        // ignore: avoid_print
        print('EXCECAO em $nome: $excecao');
      }
    }

    await shot(
      'depois-abertura-advento',
      AberturaShema(agora: DateTime(2026, 12, 19), aoEntrar: () {}),
    );
    await shot('depois-home', HomeScreen(store: store));
    await shot(
      'depois-home-deitada',
      HomeScreen(store: store),
      const Size(844, 390),
    );
    for (final a in areas) {
      await shot('depois-capa-${a.id}', CapaArea(area: a, aoEntrar: () {}));
    }
    await shot(
      'depois-capa-festival-deitada',
      CapaArea(area: areaPorId('festival'), aoEntrar: () {}),
      const Size(844, 390),
    );
    await shot(
      'depois-tempo-advento',
      TempoScreen(tempo: tempoLiturgico(DateTime(2026, 12, 19))!),
    );
    await shot('depois-editor', EditorPersonagemScreen(store: store));
    await shot('depois-mural', MuralScreen(store: store));
    await shot('depois-preparacao', PreparacaoScreen(store: store));
    await shot('depois-cantos', CantosScreen(store: store));
    await shot('depois-ranking', RankingScreen(store: store));
    await shot('depois-loja', LojaScreen(store: store));

    final sessao = SalaSessao.soloSimulado(
      meuId: 'eu',
      meuNome: 'Cainã',
      meuEstilo: store.perfil.estilo.codificar(),
    );
    addTearDown(sessao.dispose);
    await shot('depois-lobby-solo', SalaScreen(store: store, sessao: sessao));
    sessao.agir({'tipo': 'abrir_roteiro'});
    await shot('depois-roteiro', SalaScreen(store: store, sessao: sessao));
    sessao.agir({'tipo': 'fechar_roteiro'});
    sessao.agir({
      'tipo': 'iniciar_atividade',
      'area': 'festival',
      'tema': 'Canto de acolhida',
    });
    await shot(
      'depois-festival-enviar',
      SalaScreen(store: store, sessao: sessao),
    );
    sessao.agir({'tipo': 'recolhimento', 'valor': true});
    await shot('depois-recolhimento', SalaScreen(store: store, sessao: sessao));
    sessao.agir({'tipo': 'recolhimento', 'valor': false});
    sessao.agir({'tipo': 'encerrar'});
    await shot('depois-podio', SalaScreen(store: store, sessao: sessao));
  });
}
