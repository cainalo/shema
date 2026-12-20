// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/models.dart';
import 'package:shema/roteiro_arte.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/tempo_liturgico.dart';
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
    'ShemaSerif': [
      'assets/fontes/NotoSerif-Bold.ttf',
      'assets/fontes/NotoSerif-BoldItalic.ttf',
    ],
  };
  for (final e in familias.entries) {
    final loader = FontLoader(e.key);
    var alguma = false;
    for (final caminho in e.value) {
      final f = File(caminho);
      if (!f.existsSync()) continue;
      loader.addFont(
        Future.value(ByteData.sublistView(await f.readAsBytes())),
      );
      alguma = true;
    }
    if (alguma) await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints identidade 1.9.0', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-identidade2/depois')
      ..createSync(recursive: true);

    Future<void> foto(Widget tela, String nome, [Size tamanho = const Size(390, 844)]) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: RepaintBoundary(key: chave, child: tela),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final boundary =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagem = await boundary.toImage(pixelRatio: 2);
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png').writeAsBytes(
          bytes!.buffer.asUint8List(),
        );
      });
    }

    await foto(HomeScreen(store: store), '01-home');
    await foto(HomeScreen(store: store), '02-home-deitado', const Size(844, 390));
    await foto(HomeScreen(store: store, agora: DateTime(2026, 12, 25)), '03-home-natal');

    final decoracao = decoracaoDoDia(DateTime(2026, 12, 13));
    await foto(
      SantoScreen(store: store, decoracao: decoracao),
      '02-santo-capa',
    );
    await foto(HistoriaSantoScreen(decoracao: decoracao), '03-santo-historia');

    final biblia = await tester.runAsync(Biblia.carregar);
    final lucas = biblia!.livros.firstWhere((l) => l.nome.contains('Lucas'));
    await foto(
      LeituraBibliaScreen(
        titulo: 'Lucas 1',
        versiculos: lucas.versiculosDoCapitulo(1),
        livro: lucas,
        capitulo: 1,
      ),
      '04-biblia-rolagem',
    );
    await foto(const EscolherLeituraScreen(), '05-escolher-livro');

    final prep = Preparacao(
      id: 'p1',
      nome: 'Teminha',
      tipo: 'teminha',
      tema: 'A luz que vem',
      responsavelComunidade: 'Raimundo',
      celebracoes: [
        CelebracaoPreparacao(
          titulo: 'Celebração da Palavra',
          tipo: 'palavra',
          dataHora: DateTime(2026, 12, 20, 19, 30),
          partes: [
            PartePreparacao(
              nome: 'Canto de entrada',
              categoria: 'canto',
              responsavel: 'Ana',
              canto: 'Shemá Israel',
            ),
            PartePreparacao(
              nome: 'Primeira leitura',
              categoria: 'leitura',
              responsavel: 'Cainã',
              referencia: 'Is 11,1-3',
              textoLeitura:
                  '1 Um ramo sairá do tronco de Jessé. 2 Sobre ele repousará o Espírito do Senhor.',
            ),
            PartePreparacao(
              nome: 'Evangelho',
              categoria: 'evangelho',
              referencia: 'Lc 1,26-28',
              textoLeitura:
                  '26 O anjo Gabriel foi enviado a Nazaré. 28 Alegra-te, cheia de graça.',
            ),
          ],
        ),
      ],
    );
    final roteiro = roteiroDaCelebracao(prep, prep.celebracoes.first);
    await foto(
      ArteRoteiroScreen(roteiro: roteiro),
      '06-arte-cores-texto',
    );
  });
}
