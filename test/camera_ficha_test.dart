import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/camera_ficha.dart';

/// Quadro do sensor (deitado) com uma ficha clara em pé na cena:
/// depois de endireitar, a ficha ocupa o meio do quadro.
Uint8List quadroComFicha() {
  const largura = 640;
  const altura = 480;
  final quadro = Uint8List(largura * altura);
  for (var i = 0; i < quadro.length; i++) {
    quadro[i] = 45;
  }
  // Em pé, a ficha vai de (0.18,0.12) a (0.82,0.88). No sensor
  // deitado isso é x em [0.12,0.88] da largura e y em [0.18,0.82]
  // invertido da altura.
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      final px = x / largura;
      final py = 1 - y / altura;
      if (px > 0.12 && px < 0.88 && py > 0.18 && py < 0.82) {
        quadro[y * largura + x] = 240;
      }
    }
  }
  return quadro;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('detecta as bordas da ficha no quadro ao vivo', () {
    final cantos = detectarCantosQuadro(quadroComFicha(), 640, 480);
    expect(cantos, isNotNull);
    final esperado = [
      const Offset(0.18, 0.12),
      const Offset(0.82, 0.12),
      const Offset(0.82, 0.88),
      const Offset(0.18, 0.88),
    ];
    for (var i = 0; i < 4; i++) {
      expect((cantos![i] - esperado[i]).distance, lessThan(0.07), reason: '$i');
    }
  });

  test('quadro sem ficha não inventa bordas', () {
    final vazio = Uint8List(640 * 480)..fillRange(0, 640 * 480, 60);
    expect(detectarCantosQuadro(vazio, 640, 480), isNull);
    expect(detectarCantosQuadro(Uint8List(10), 640, 480), isNull);
  });

  test('prévia cobre a tela e a moldura cabe nela', () {
    const tela = Size(390, 844);
    final previa = retanguloPrevia(tela, 3 / 4);
    expect(previa.width, greaterThanOrEqualTo(tela.width));
    expect(previa.height, greaterThanOrEqualTo(tela.height));
    expect(previa.center, const Offset(195, 422));
    final moldura = molduraFicha(tela);
    expect(moldura.left, greaterThan(0));
    expect(moldura.right, lessThan(tela.width));
    expect(moldura.top, greaterThan(0));
    expect(moldura.bottom, lessThan(tela.height));
    expect(moldura.height, greaterThan(moldura.width));
  });

  testWidgets('câmera do Shemá: moldura, bordas e captura dentro do app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ResultadoCameraFicha? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () async {
                resultado = await Navigator.of(context)
                    .push<ResultadoCameraFicha>(
                      MaterialPageRoute<ResultadoCameraFicha>(
                        builder: (_) => CameraFichaScreen(
                          previaTeste: Container(
                            color: const Color(0xFF3A3358),
                          ),
                          cantosTeste: const [
                            Offset(0.18, 0.14),
                            Offset(0.82, 0.14),
                            Offset(0.82, 0.86),
                            Offset(0.18, 0.86),
                          ],
                          capturarTeste: () async =>
                              Uint8List.fromList([1, 2, 3]),
                        ),
                      ),
                    );
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Enquadra a ficha'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Botão de captura: círculo grande embaixo, sem sair do app.
    await tester.tapAt(const Offset(195, 844 - 34 - 43));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(resultado?.bytesFoto, [1, 2, 3]);
    expect(resultado?.cantos, isNotNull);
    expect(resultado?.usarGaleria, isFalse);
  });
}
