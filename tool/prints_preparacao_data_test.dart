// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints da preparação com data/aviso/escrita (fora da suíte padrão):
// goldens em ~/workspace/shema-apk/prints-preparacao-data/.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/models.dart';
import 'package:shema/screens.dart';
import 'package:shema/screens_preparacao_data.dart';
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

  testWidgets('prints preparação data', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    final temao = Preparacao.temao(
      id: 'temao-print',
      nome: 'Temão — O Bom Pastor',
      tema: 'O Bom Pastor',
      membros: ['Cainã', 'Ana', 'Pedro', 'Marta'],
      leiturasPrimeira: 4,
    );
    final daqui7 = DateTime.now().add(const Duration(days: 7));
    temao.marcarData(0, DateTime(daqui7.year, daqui7.month, daqui7.day, 19));
    final daqui3 = DateTime.now().add(const Duration(days: 3));
    temao.encontroDataHora = DateTime(
      daqui3.year,
      daqui3.month,
      daqui3.day,
      19,
      30,
    );
    temao.encontroTarefas.addAll([
      TarefaEncontro(tarefa: 'Levar a Bíblia', responsavel: 'Ana'),
      TarefaEncontro(tarefa: 'Preparar o ambiente', responsavel: 'Pedro'),
      TarefaEncontro(tarefa: 'Avisar a comunidade'),
    ]);
    temao.partes.first.texto =
        'Irmãos, nesta noite o Senhor nos reúne como pastor que conhece '
        'cada ovelha pelo nome. Preparemos o coração para escutar a '
        'Palavra e responder com a vida.';
    store.preparacoes = [temao];

    Future<void> printTela(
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
        matchesGoldenFile('../../shema-apk/prints-preparacao-data/$nome.png'),
      );
      final excecao = tester.takeException();
      if (excecao != null) {
        // ignore: avoid_print
        print('EXCECAO em $nome: $excecao');
      }
    }

    await printTela('01-home-contagem', HomeScreen(store: store));
    await printTela(
      '02-home-contagem-deitada',
      HomeScreen(store: store),
      tamanho: const Size(844, 390),
    );
    await printTela('03-preparacao', PreparacaoScreen(store: store));
    await printTela(
      '04-preparacao-deitada',
      PreparacaoScreen(store: store),
      tamanho: const Size(844, 390),
    );
    await printTela(
      '05-datas-marcos',
      DataCelebracaoScreen(preparacao: temao, aoSalvar: () {}),
    );
    await printTela(
      '05b-encontro',
      EncontroPreparacaoScreen(preparacao: temao, aoSalvar: () {}),
    );
    await printTela(
      '05c-encontro-deitado',
      EncontroPreparacaoScreen(preparacao: temao, aoSalvar: () {}),
      tamanho: const Size(844, 390),
    );
    await printTela(
      '06-data-temao-deitada',
      DataCelebracaoScreen(preparacao: temao, aoSalvar: () {}),
      tamanho: const Size(844, 390),
    );
    await printTela(
      '07-editor-monicao',
      EditorTextoScreen(
        titulo: 'Minha monição',
        textoInicial: temao.partes.first.texto,
        aoMudar: (_) {},
      ),
    );
    await printTela(
      '08-leitura',
      LeituraParteScreen(
        titulo: 'Minha monição',
        texto: List.filled(6, temao.partes.first.texto).join('\n\n'),
      ),
    );
    await printTela(
      '09-leitura-deitada',
      LeituraParteScreen(
        titulo: 'Minha monição',
        texto: List.filled(6, temao.partes.first.texto).join('\n\n'),
      ),
      tamanho: const Size(844, 390),
    );
  });
}
