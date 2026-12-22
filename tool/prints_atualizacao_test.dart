// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

  testWidgets('prints atualização: permissão, erro e pronto', (tester) async {
    const canal = MethodChannel('br.com.cainalo.shema/partilha');
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-atualizacao')
      ..createSync(recursive: true);
    final chave = GlobalKey();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> foto(String resposta, String nome) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(canal, (chamada) async => resposta);
      final pasta = Directory.systemTemp.createTempSync('shema-print');
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: RepaintBoundary(
            key: chave,
            child: TelaAtualizacao(
              key: UniqueKey(),
              agora: DateTime(2026, 12, 19),
              atualizacao: const AtualizacaoInfo(
                versao: '1.6.2+10',
                urlDownload: 'https://example.com/Shema.apk',
              ),
              pastaApk: pasta,
              baixadorApk: (url, destino, {aoProgresso}) async {
                await destino.writeAsBytes([0x50, 0x4B, 0x03, 0x04]);
                return destino;
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Próximo'));
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.text('Baixar atualização'));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(() async {
        final fronteira =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagem = await fronteira.toImage(pixelRatio: 2);
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
      pasta.deleteSync(recursive: true);
    }

    await foto('permissao', '01-permitir-e-instalar.png');
    await foto('erro', '02-erro-instalar.png');
    await foto('instalador', '03-pronto-para-instalar.png');
    expect(tester.takeException(), isNull);
  });
}
