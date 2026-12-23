// Prints da expansão de avatares 2.25: Semeadora e Vigia,
// molduras novas, cores novas, formato e fundo no editor.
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

  testWidgets('prints v2250 avatares', (tester) async {
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v2250')
      ..createSync(recursive: true);
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    store.perfil.estilo = const EstiloAvatar(
      personagem: 'semeadora',
      cor: 8,
      acessorio: 'terco',
      moldura: 'chamas',
      formato: 'escudo',
      resplendor: 'aurora',
    );
    ShemaSom.instancia.ligado = false;
    final chave = GlobalKey();

    void aparelho(Size tamanho) {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      final inset = tamanho.width > tamanho.height
          ? const FakeViewPadding(top: 24, left: 48, right: 48)
          : const FakeViewPadding(top: 28, bottom: 48);
      tester.view.padding = inset;
      tester.view.viewPadding = inset;
    }

    Future<void> foto(String nome) async {
      // Retratos decodificam em tempo real; alternar espera real
      // e frames até a imagem entrar na tela.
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

    Future<void> mostrar(Widget tela) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: tela,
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

    aparelho(const Size(390, 844));
    await mostrar(EditorPersonagemScreen(store: store));
    await foto('01-editor-avatar.png');
    await aba('Moldura');
    await foto('02-editor-moldura.png');
    await aba('Formato');
    await foto('03-editor-formato.png');
    await aba('Fundo');
    await foto('04-editor-fundo.png');
    await aba('Cor');
    await foto('05-editor-cor.png');

    // Folha de combinações: formatos, fundos e molduras novas.
    Widget celula(EstiloAvatar estilo, String rotulo) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AvatarJogador(estilo: estilo, tamanho: 104),
        const SizedBox(height: 6),
        Text(
          rotulo,
          style: const TextStyle(
            color: Color(0xFFF2E4C4),
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ],
    );
    await mostrar(
      Scaffold(
        backgroundColor: const Color(0xFF141210),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Wrap(
              spacing: 18,
              runSpacing: 18,
              alignment: WrapAlignment.center,
              children: [
                celula(
                  const EstiloAvatar(
                    personagem: 'semeadora',
                    moldura: 'trigo',
                    resplendor: 'vinha',
                  ),
                  'Semeadora · trigo',
                ),
                celula(
                  const EstiloAvatar(
                    personagem: 'vigia',
                    acessorio: 'vela',
                    moldura: 'cruzes',
                    formato: 'circulo',
                    resplendor: 'noite',
                    cor: 10,
                  ),
                  'Vigia · círculo',
                ),
                celula(
                  const EstiloAvatar(
                    personagem: 'semeadora',
                    acessorio: 'violao',
                    moldura: 'uvas',
                    formato: 'gota',
                    resplendor: 'mar',
                    cor: 8,
                  ),
                  'Gota · uvas',
                ),
                celula(
                  const EstiloAvatar(
                    personagem: 'vigia',
                    acessorio: 'livro',
                    moldura: 'chamas',
                    formato: 'quadrado',
                    resplendor: 'chama',
                    cor: 9,
                  ),
                  'Quadrado · chamas',
                ),
                celula(
                  const EstiloAvatar(
                    personagem: 'vigia',
                    acessorio: 'terco',
                    moldura: 'ouro',
                    formato: 'escudo',
                    resplendor: 'caverna',
                    cor: 11,
                  ),
                  'Escudo · caverna',
                ),
                celula(const EstiloAvatar(personagem: 'peregrina'), 'Clássico'),
              ],
            ),
          ),
        ),
      ),
    );
    await foto('06-combinacoes.png');

    aparelho(const Size(844, 390));
    await mostrar(EditorPersonagemScreen(store: store));
    await foto('07-editor-deitado.png');
    await aba('Fundo');
    await foto('08-editor-fundo-deitado.png');
  });
}
