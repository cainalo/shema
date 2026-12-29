// Prints da expansão de avatares 2.38.0 (28/12/2026): Lenhador e
// Costureira na tela Meu avatar, molduras Candeias/Sementes,
// formatos Torre/Barco, resplendores Floresta/Linho e fundos
// Musgo/Anil.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/avatar.dart';
import 'package:shema/screens.dart';
import 'package:shema/sound.dart';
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
      loader.addFont(Future.value(ByteData.sublistView(await f.readAsBytes())));
      alguma = true;
    }
    if (alguma) await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await _fontes();
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (chamada) async => Directory.systemTemp.path,
    );
    for (final canal in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers',
    ]) {
      mensageiro.setMockMethodCallHandler(
        MethodChannel(canal),
        (chamada) async => null,
      );
    }
    mensageiro.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (args, sink) {}),
    );
  });

  testWidgets('prints avatares 28/12', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-avatares-28-12',
    )..createSync(recursive: true);
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;
    final chave = GlobalKey();
    tester.view.physicalSize = const Size(412, 919);
    tester.view.devicePixelRatio = 1;
    const inset = FakeViewPadding(top: 28, bottom: 48);
    tester.view.padding = inset;
    tester.view.viewPadding = inset;

    Future<void> foto(String nome) async {
      for (var volta = 0; volta < 6; volta++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 600)),
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 90));
        }
      }
      await tester.pump();
      var fronteira =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      for (var i = 0; i < 30 && fronteira.debugNeedsPaint; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        fronteira =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      }
      final futuro = fronteira.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> mostrar(EstiloAvatar estilo) async {
      store.perfil.estilo = estilo;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: EditorPersonagemScreen(store: store),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> aba(String nome) async {
      await tester.tap(find.text(nome).first);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    // Lenhador com machado, lista de personagens (novos no fim).
    await mostrar(const EstiloAvatar(personagem: 'lenhador'));
    await foto('01-lenhador.png');
    await tester.ensureVisible(find.text('Costureira').first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('02-personagens-novos.png');

    // Costureira: vela, Candeias, Torre, Floresta, Anil.
    await mostrar(
      const EstiloAvatar(
        personagem: 'costureira',
        acessorio: 'vela',
        moldura: 'candeias',
        formato: 'torre',
        resplendor: 'floresta',
        fundoImagem: 'anil',
        cor: 19,
      ),
    );
    await foto('03-costureira-candeias-torre.png');
    await aba('Moldura');
    await tester.ensureVisible(find.text('Sementes').first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('04-molduras-candeias-sementes.png');

    // Lenhador: terço, Sementes, Barco, Linho, Musgo.
    await mostrar(
      const EstiloAvatar(
        personagem: 'lenhador',
        acessorio: 'terco',
        moldura: 'sementes',
        formato: 'barco',
        resplendor: 'linho',
        fundoImagem: 'musgo',
        cor: 18,
      ),
    );
    await foto('05-lenhador-sementes-barco.png');
    await aba('Fundo');
    await tester.ensureVisible(find.text('Anil').first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('06-fundos-musgo-anil.png');
    // Remonta para as abas voltarem ao topo antes de trocar.
    await mostrar(
      const EstiloAvatar(
        personagem: 'lenhador',
        acessorio: 'terco',
        moldura: 'sementes',
        formato: 'barco',
        resplendor: 'linho',
        fundoImagem: 'musgo',
        cor: 18,
      ),
    );
    await aba('Resplendor');
    await tester.ensureVisible(find.text('Linho').first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('07-resplendores-floresta-linho.png');
  });
}
