import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';

/// Foto sintética: ficha branca inclinada sobre fundo escuro.
Uint8List fotoSintetica() {
  final foto = img.Image(width: 800, height: 1000);
  img.fill(foto, color: img.ColorRgb8(40, 36, 60));
  img.fillPolygon(
    foto,
    vertices: [
      img.Point(150, 120),
      img.Point(680, 190),
      img.Point(630, 880),
      img.Point(110, 800),
    ],
    color: img.ColorRgb8(245, 240, 225),
  );
  img.drawString(
    foto,
    'CANTO DE TESTE',
    font: img.arial48,
    x: 230,
    y: 380,
    color: img.ColorRgb8(20, 20, 20),
  );
  return Uint8List.fromList(img.encodeJpg(foto, quality: 92));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('slug estável do nome exato', () {
    expect(slugFicha('À vítima pascal'), 'a-vitima-pascal');
    expect(slugFicha('Shemá Israel'), 'shema-israel');
  });

  test('detecta os cantos da ficha inclinada', () {
    final cantos = detectarCantosBytes(fotoSintetica());
    // Cantos verdadeiros normalizados, com folga para o limiar.
    final esperado = [
      const Offset(150 / 800, 120 / 1000),
      const Offset(680 / 800, 190 / 1000),
      const Offset(630 / 800, 880 / 1000),
      const Offset(110 / 800, 800 / 1000),
    ];
    for (var i = 0; i < 4; i++) {
      expect((cantos[i] - esperado[i]).distance, lessThan(0.06), reason: '$i');
    }
  });

  test('recorta no formato da ficha e trata a imagem', () {
    final bytes = fotoSintetica();
    final tratada = processarFicha(bytes, detectarCantosBytes(bytes));
    final imagem = img.decodeImage(tratada)!;
    // Ficha em pé, mais alta que larga, sem o fundo escuro.
    expect(imagem.height, greaterThan(imagem.width));
    final centro = imagem.getPixel(imagem.width ~/ 2, imagem.height * 4 ~/ 5);
    expect(centro.r, greaterThan(200));
  });

  test('guarda, carrega e apaga só no aparelho', () async {
    final base = Directory.systemTemp.createTempSync('shema-ficha');
    addTearDown(() => base.deleteSync(recursive: true));
    expect(await carregarFicha('Shemá Israel', base), isNull);
    await guardarFicha(
      'Shemá Israel',
      Uint8List.fromList([1, 2, 3]),
      'texto da ficha',
      base,
    );
    final ficha = await carregarFicha('Shemá Israel', base);
    expect(ficha?.texto, 'texto da ficha');
    expect(await ficha!.imagem.exists(), isTrue);
    await apagarFicha('Shemá Israel', base);
    expect(await carregarFicha('Shemá Israel', base), isNull);
  });

  testWidgets('escanear, revisar e ler a ficha do canto', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final base = Directory.systemTemp.createTempSync('shema-ficha-ui');
    addTearDown(() => base.deleteSync(recursive: true));
    const canto = CantoCaminho(
      nome: 'Shemá Israel',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: FichaCantoScreen(
            canto: canto,
            base: base,
            seletorFoto: (_) async => fotoSintetica(),
            transcritor: (_) async => 'CANTO DE TESTE\nlinha dois',
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.text('Escaneia a tua ficha'), findsOneWidget);

    // Espera a tela seguinte aparecer (o CI é mais lento que o local;
    // espera fixa já fez este teste falhar lá).
    Future<void> espera(String texto, {bool contendo = false}) async {
      for (var i = 0; i < 75; i++) {
        final achou = contendo
            ? find.textContaining(texto).evaluate().isNotEmpty
            : find.text(texto).evaluate().isNotEmpty;
        if (achou) return;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.runAsync(() async {
      await tester.tap(find.text('Fotografar'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await espera('Ajusta os cantos');
    expect(find.text('Ajusta os cantos'), findsOneWidget);
    expect(find.text('Recortar assim'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Recortar assim'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await espera('Confere o texto');
    expect(find.text('Confere o texto'), findsOneWidget);
    await espera('CANTO DE TESTE\nlinha dois');
    expect(find.textContaining('CANTO DE TESTE'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Salvar minha ficha'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await espera('Ler o texto');
    expect(find.text('Ler o texto'), findsOneWidget);

    await tester.tap(find.text('Ler o texto'));
    await espera('linha dois', contendo: true);
    expect(find.textContaining('linha dois'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
