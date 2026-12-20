// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/camera_ficha.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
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

/// Prévia falsa: ficha branca sobre tecido, como a do Cainã.
class _PreviaFicha extends StatelessWidget {
  const _PreviaFicha();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PreviaPainter(), size: Size.infinite);
  }
}

class _PreviaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF8A7B66),
    );
    final ficha = Rect.fromLTWH(
      size.width * 0.17,
      size.height * 0.16,
      size.width * 0.66,
      size.height * 0.66,
    );
    canvas.drawRect(ficha, Paint()..color = const Color(0xFFF4F1EA));
    final titulo = TextPainter(
      text: const TextSpan(
        text: 'A CORDEIRA DE DEUS',
        style: TextStyle(
          color: Color(0xFF8E2434),
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    titulo.paint(
      canvas,
      Offset(ficha.center.dx - titulo.width / 2, ficha.top + 16),
    );
    final tinta = Paint()..color = const Color(0xFF2A2A2A);
    final acorde = Paint()..color = const Color(0xFF9E3B47);
    for (var coluna = 0; coluna < 2; coluna++) {
      final x = ficha.left + 22 + coluna * ficha.width * 0.48;
      for (var linha = 0; linha < 12; linha++) {
        final y = ficha.top + 64 + linha * 34.0;
        if (y > ficha.bottom - 24) break;
        canvas.drawRect(Rect.fromLTWH(x, y, 26, 7), acorde);
        canvas.drawRect(
          Rect.fromLTWH(x, y + 11, ficha.width * 0.34, 8),
          tinta,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PreviaPainter antigo) => false;
}

Uint8List _quadroComFicha() {
  const largura = 640;
  const altura = 480;
  final quadro = Uint8List(largura * altura)
    ..fillRange(0, largura * altura, 45);
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      final px = x / largura;
      final py = 1 - y / altura;
      if (px > 0.12 && px < 0.88 && py > 0.18 && py < 0.82) {
        var valor = 240;
        if ((px * 480) ~/ 7 % 3 == 0 && (py * 640) ~/ 22 % 2 == 0) {
          valor = 30;
        }
        quadro[y * largura + x] = valor;
      }
    }
  }
  return quadro;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await _fontes();
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final canal in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers',
    ]) {
      mensageiro.setMockMethodCallHandler(
        MethodChannel(canal),
        (chamada) async => null,
      );
    }
    mensageiro.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (chamada) async => Directory.systemTemp.path,
    );
    mensageiro.setMockStreamHandler(
      const EventChannel('xyz.luan/audioplayers.global/events'),
      MockStreamHandler.inline(onListen: (args, sink) {}),
    );
  });

  testWidgets('prints 2.2.0 para aprovação', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    ShemaSom.instancia.ligado = false;
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v220')
      ..createSync(recursive: true);

    Future<void> capturar(String nome) async {
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump();
      final boundary =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = boundary.toImage(pixelRatio: 2);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    Future<void> foto(
      Widget tela,
      String nome, [
      Size tamanho = const Size(390, 844),
    ]) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: tela,
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 900)),
      );
      await capturar(nome);
    }

    // Cantos: catálogo direto, sem gravar na principal.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        builder: (context, child) =>
            RepaintBoundary(key: chave, child: child),
        home: HomeScreen(store: store, agora: DateTime(2026, 12, 20)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.bySemanticsLabel('Cantos'));
    await capturar('01-cantos-catalogo');

    // Dentro do canto: gravar, ficha, letra oficial.
    final primeiro = find.byIcon(Icons.music_note).first;
    await tester.tap(primeiro);
    await capturar('02-pagina-do-canto');

    // Escaneamento ao vivo com a ficha detectada.
    await foto(
      CameraFichaScreen(
        previaTeste: const _PreviaFicha(),
        quadrosTeste: [for (var i = 0; i < 4; i++) (_quadroComFicha(), 640, 480)],
        cantosTeste: [
          Offset(0.17, 0.16),
          Offset(0.83, 0.16),
          Offset(0.83, 0.82),
          Offset(0.17, 0.82),
        ],
      ),
      '03-escaneando',
    );

    // Tela da ficha do canto.
    final base = Directory.systemTemp.createTempSync('shema_prints_v220');
    await foto(
      FichaCantoScreen(
        canto: const CantoCaminho(
          nome: 'A Cordeira de Deus',
          etapa: 'Pré-catecumenato',
          cor: 'Branco',
        ),
        base: base,
      ),
      '04-minha-ficha',
    );
  });
}
