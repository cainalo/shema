// Prints da tela Meu avatar com rolagem vertical, aba Fundo
// (fundo real da imagem em várias cores) e aba Resplendor
// (antigo 'fundo'), pedidos do Cainã em 2026-12-23.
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

  testWidgets('prints meu avatar rolagem e fundo', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-meu-avatar')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    // Como no print dele: Guardião, moldura de cruzes, círculo.
    store.perfil.estilo = const EstiloAvatar(
      personagem: 'guardiao',
      acessorio: 'vela',
      moldura: 'cruzes',
      formato: 'circulo',
      resplendor: 'noite',
    );
    ShemaSom.instancia.ligado = false;
    final chave = GlobalKey();

    // Aparelho dele: 918x2048 físicos, ~412x919 lógicos.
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

    Future<void> mostrar() async {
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

    Future<void> rolarAteSalvar() async {
      await tester.ensureVisible(find.text('Salvar avatar'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await mostrar();
    await foto('01-avatar-topo.png');
    await rolarAteSalvar();
    await foto('02-avatar-fim-rolagem-salvar.png');

    // Fundo real da imagem: Guardião com fundo azul.
    await mostrar();
    await aba('Fundo');
    await tester.tap(find.text('Azul').first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await foto('03-fundo-guardiao-azul.png');
    await rolarAteSalvar();
    await foto('04-fundo-cores-salvar.png');

    // Segundo personagem, outra cor: troca na aba Avatar e volta.
    await mostrar();
    store.perfil.estilo = const EstiloAvatar(
      personagem: 'anjo',
      moldura: 'estrelas',
      formato: 'arco',
      fundoImagem: 'vinho',
    );
    await mostrar();
    await aba('Fundo');
    await foto('05-fundo-anjo-vinho.png');

    // Resplendor: o antigo 'fundo', com nome novo.
    await aba('Resplendor');
    await foto('06-resplendor.png');

    // Deitado também rola, sem espremer.
    tester.view.physicalSize = const Size(844, 390);
    const insetDeitado = FakeViewPadding(top: 24, left: 48, right: 48);
    tester.view.padding = insetDeitado;
    tester.view.viewPadding = insetDeitado;
    store.perfil.estilo = const EstiloAvatar(
      personagem: 'guardiao',
      acessorio: 'vela',
      moldura: 'cruzes',
      formato: 'circulo',
      fundoImagem: 'turquesa',
    );
    await mostrar();
    await foto('07-deitado-turquesa.png');
  });
}
