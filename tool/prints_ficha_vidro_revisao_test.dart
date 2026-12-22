// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints: página do canto só versões + Gravar em vidro,
// revisão antes de salvar com ferramentas, configurações do
// canto e câmera com enquadramento verde + botão manual.
// Ficha sintética.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/camera_ficha.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';

const _digital = FichaDigital(
  titulo: 'CANTO DE TESTE',
  referencia: '(Sl 1, 1-6)',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'Feliz o homem que não segue o conselho dos ímpios,',
            acordes: [
              AcordeDigital(texto: 'Lá-'),
              AcordeDigital(texto: 'Mi7', posicao: .62),
            ],
          ),
          LinhaDigital(
            texto: 'nem se detém no caminho dos pecadores,',
            acordes: [AcordeDigital(texto: 'Ré-')],
          ),
        ],
      ),
      BlocoDigital(
        indicacao: 'A.',
        linhas: [
          LinhaDigital(
            texto: 'FELIZ O HOMEM QUE CONFIA NO SENHOR,',
            destaque: true,
            acordes: [AcordeDigital(texto: 'Dó')],
          ),
        ],
      ),
    ],
  ],
);

Uint8List _quadroSensor() {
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

Uint8List _fotoFicha({bool comVolta = false}) {
  final foto = img.Image(width: 700, height: 700);
  img.fill(
    foto,
    color: comVolta ? img.ColorRgb8(96, 84, 72) : img.ColorRgb8(246, 241, 226),
  );
  if (comVolta) {
    img.fillRect(
      foto,
      x1: 110,
      y1: 90,
      x2: 600,
      y2: 620,
      color: img.ColorRgb8(246, 241, 226),
    );
  }
  for (var i = 0; i < 12; i++) {
    final y = (comVolta ? 170 : 120) + i * 36;
    img.fillRect(
      foto,
      x1: comVolta ? 150 : 70,
      y1: y,
      x2: (comVolta ? 150 : 70) + 300 + (i % 3) * 40,
      y2: y + 9,
      color: img.ColorRgb8(60, 52, 44),
    );
  }
  return Uint8List.fromList(img.encodeJpg(foto));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    const dirFontes =
        '/home/hatch/workspace/flutter-sdk/bin/cache/artifacts/material_fonts';
    final roboto = FontLoader('Roboto')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File('$dirFontes/Roboto-Regular.ttf').readAsBytes(),
          ),
        ),
      )
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File('$dirFontes/Roboto-Bold.ttf').readAsBytes(),
          ),
        ),
      );
    await roboto.load();
    final serif = FontLoader('ShemaSerif')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File(
              '/home/hatch/workspace/shema/assets/fontes/NotoSerif-Bold.ttf',
            ).readAsBytes(),
          ),
        ),
      );
    await serif.load();
    final icones = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            await File('$dirFontes/MaterialIcons-Regular.otf').readAsBytes(),
          ),
        ),
      );
    await icones.load();
  });

  final dir = Directory('/home/hatch/workspace/shema-apk/prints-ficha-vidro')
    ..createSync(recursive: true);

  Future<void> capturar(
    WidgetTester tester,
    GlobalKey chave,
    String nome,
  ) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(tester.takeException(), isNull, reason: nome);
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

  testWidgets('prints página do canto e configurações', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    final chave = GlobalKey();
    final base = Directory.systemTemp.createTempSync('prints_vidro_canto');
    addTearDown(() => base.deleteSync(recursive: true));
    const canto = CantoCaminho(
      nome: 'Canto de teste',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    await tester.runAsync(() async {
      await guardarFicha(
        canto.nome,
        _fotoFicha(),
        transcricaoDaFichaDigital(_digital),
        base,
        _digital,
      );
    });
    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
          theme: shemaTheme(),
          home: CantoCaminhoScreen(canto: canto, store: store, baseFicha: base),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      if (find.text('Escaneada').evaluate().isNotEmpty) break;
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 800)),
    );
    await capturar(tester, chave, '01-pagina-canto-versoes-gravar-vidro');
    await tester.tap(find.byTooltip('Configurações do canto'));
    await tester.pumpAndSettle();
    await capturar(tester, chave, '02-configuracoes-do-canto');
  });

  testWidgets('print revisão antes de salvar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    final base = Directory.systemTemp.createTempSync('prints_vidro_revisao');
    addTearDown(() => base.deleteSync(recursive: true));
    final bytes = _fotoFicha(comVolta: true);
    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
          theme: shemaTheme(),
          home: EscanearFichaQualquerScreen(
            base: base,
            seletorFoto: (_) async => bytes,
            catalogo: const [
              CantoCaminho(
                nome: 'Canto de teste',
                etapa: 'Pré-catecumenato',
                cor: 'Branco',
              ),
            ],
            reconstrutorIa: (tratada, {aoStatus}) async =>
                const ResultadoIaFicha(digital: _digital, poema: 'versos'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Escanear'));
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Confere a ficha').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();
    await capturar(tester, chave, '03-revisao-antes-de-salvar');
    await tester.tap(find.text('Digital'));
    await tester.pumpAndSettle();
    await capturar(tester, chave, '04-revisao-digital');
    await tester.tap(find.text('Ajustar cantos'));
    await tester.pumpAndSettle();
    await capturar(tester, chave, '05-ajuste-manual-reserva');
  });

  testWidgets('print câmera verde botão manual', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: chave,
        child: MaterialApp(
          theme: shemaTheme(),
          home: CameraFichaScreen(
            previaTeste: Container(
              color: const Color(0xFF5A4A3A),
              alignment: Alignment.center,
              child: Container(
                width: 270,
                height: 560,
                color: const Color(0xFFF6F1E2),
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < 12; i++) ...[
                      Container(
                        width: 150 + (i % 3) * 35,
                        height: 8,
                        color: const Color(0xFF3C342C),
                      ),
                      const SizedBox(height: 26),
                    ],
                  ],
                ),
              ),
            ),
            cantosTeste: const [
              Offset(0.155, 0.17),
              Offset(0.845, 0.17),
              Offset(0.845, 0.83),
              Offset(0.155, 0.83),
            ],
            capturarTeste: () async => null,
            quadrosTeste: [
              for (var i = 0; i < 14; i++) (_quadroSensor(), 640, 480),
            ],
          ),
        ),
      ),
    );
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(find.text('Verde: toca para fotografar'), findsOneWidget);
    await capturar(tester, chave, '06-camera-verde-botao-manual');
  });
}
