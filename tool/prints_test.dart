// ignore_for_file: invalid_use_of_visible_for_testing_member
// Harness de prints da v1 (fora da suíte padrão): gera goldens em
// ~/workspace/shema-apk/prints-v1/ para conferência visual.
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

  Future<ShemaStore> storePronta() async {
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
    return store;
  }

  Future<void> printTela(
    WidgetTester tester,
    String nome,
    Widget tela, {
    Size tamanho = const Size(390, 844),
  }) async {
    tester.view.physicalSize = tamanho;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: shemaTheme(), home: tela));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../shema-apk/prints-v1/$nome.png'),
    );
    final excecao = tester.takeException();
    if (excecao != null) {
      // Registra sem esconder: overflow aparece no relatório do harness.
      // ignore: avoid_print
      print('EXCECAO em $nome: $excecao');
    }
  }

  setUpAll(_fontes);

  testWidgets('prints v1', (tester) async {
    final store = await storePronta();

    await printTela(tester, '01-home', HomeScreen(store: store));
    await printTela(
      tester,
      '02-capa-festival',
      CapaArea(area: areaPorId('festival'), aoEntrar: () {}),
    );
    await printTela(tester, '03-editor', EditorPersonagemScreen(store: store));
    await printTela(tester, '04-mural', MuralScreen(store: store));
    await printTela(tester, '05-preparacao', PreparacaoScreen(store: store));
    await printTela(tester, '06-cantos', CantosScreen(store: store));
    await printTela(tester, '07-ranking', RankingScreen(store: store));
    await printTela(tester, '08-loja', LojaScreen(store: store));

    final sessao = SalaSessao.soloSimulado(
      meuId: 'eu',
      meuNome: 'Cainã',
      meuEstilo: store.perfil.estilo.codificar(),
    );
    addTearDown(sessao.dispose);
    await printTela(
      tester,
      '09-lobby-solo',
      SalaScreen(store: store, sessao: sessao),
    );
    sessao.agir({'tipo': 'abrir_roteiro'});
    await printTela(
      tester,
      '10-roteiro',
      SalaScreen(store: store, sessao: sessao),
    );
    sessao.agir({'tipo': 'fechar_roteiro'});
    sessao.agir({
      'tipo': 'iniciar_atividade',
      'area': 'festival',
      'tema': 'Canto de acolhida',
    });
    await printTela(
      tester,
      '11-festival-enviar',
      SalaScreen(store: store, sessao: sessao),
    );
    sessao.agir({'tipo': 'recolhimento', 'valor': true});
    await printTela(
      tester,
      '12-recolhimento',
      SalaScreen(store: store, sessao: sessao),
    );
    await printTela(
      tester,
      '13-home-deitada',
      HomeScreen(store: store),
      tamanho: const Size(844, 390),
    );
  });
}
