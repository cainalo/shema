// Conferência visual de TODAS as fichas embutidas (2026-12-22,
// pedido de Cainã depois do defeito em "A ti levanto meus
// olhos"): cada Digital ao lado da escaneada correspondente,
// uma imagem por canto em ~/workspace/shema-apk/prints-fichas-conferencia/.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/ficha_digital.dart';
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
  setUpAll(_fontes);

  testWidgets('prints de conferência das 15 fichas', (tester) async {
    tester.view.physicalSize = const Size(860, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-fichas-conferencia',
    )..createSync(recursive: true);
    final manifesto =
        jsonDecode(
              File('assets/fichas_b64/manifest.json').readAsStringSync(),
            )
            as Map<String, Object?>;
    final fichas = (manifesto['fichas'] as List).cast<Map<String, Object?>>();
    expect(fichas.length, 15);

    for (final info in fichas) {
      final slug = info['slug'] as String;
      final digital = FichaDigital.fromJsonString(
        File('assets/fichas_b64/$slug.json').readAsStringSync(),
      )!;
      final foto = base64Decode(
        File('assets/fichas_b64/$slug.jpg.b64').readAsStringSync().replaceAll(RegExp(r'\s+'), ''),
      );
      final chave = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          builder: (c, child) => RepaintBoundary(key: chave, child: child),
          home: Scaffold(
            backgroundColor: const Color(0xFF14100C),
            body: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'ESCANEADA',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Image.memory(foto, fit: BoxFit.contain),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'DIGITAL',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(child: FichaDigitalView(ficha: digital)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await precacheImage(
          MemoryImage(foto),
          chave.currentContext!,
        );
      });
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(
        tester.takeException(),
        isNull,
        reason: 'overflow/erro renderizando $slug',
      );
      final fronteira =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = fronteira.toImage(pixelRatio: 1.6);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(
          format: ui.ImageByteFormat.png,
        );
        File(
          '${dir.path}/$slug.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
