// Prints da 2.4.0: escaneamento guiado por regiões — ele
// aproxima a câmera e passa cabeçalho e coluna por coluna
// enquanto o app coleta, monta e indica onde falta clareza.
// Prévia esquemática com ficha sintética, nenhuma letra real.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/camera_ficha.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/theme.dart';

FichaDigital _parcial() => const FichaDigital(
  titulo: 'CANTO DE TESTE',
  referencia: '(Ap 5, 6-14)',
  colunas: [
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(
            texto: 'Louvai ao Senhor,',
            acordes: [AcordeDigital(texto: 'Mi-')],
          ),
          LinhaDigital(
            texto: 'louvai do alto do céu,',
            acordes: [AcordeDigital(texto: 'Do')],
          ),
          LinhaDigital(texto: 'louvai com alegria'),
          LinhaDigital(texto: 'e com todo o coração.'),
        ],
      ),
    ],
    [
      BlocoDigital(
        indicacao: 'S.',
        linhas: [
          LinhaDigital(texto: 'Um canto novo se ouve,'),
          LinhaDigital(texto: 'na casa e no caminho,'),
        ],
      ),
    ],
  ],
);

Widget _previa() => Container(
  color: const Color(0xFF4A4034),
  alignment: Alignment.center,
  padding: const EdgeInsets.fromLTRB(26, 120, 26, 150),
  child: FichaDigitalView(ficha: _parcial(), corPapel: ShemaColors.marfim),
);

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
  });

  testWidgets('prints escaneamento guiado', (tester) async {
    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v240')
      ..createSync(recursive: true);

    Future<void> capturar(String nome) async {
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

    Future<void> montar(
      Size tamanho, {
      required EtapaGuiada etapa,
      required Map<EtapaGuiada, double> clarezas,
      required String recado,
    }) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          builder: (context, child) =>
              RepaintBoundary(key: chave, child: child),
          home: CameraFichaScreen(
            previaTeste: _previa(),
            etapasGuiadas: EtapaGuiada.values,
            conferirEtapa: (e, b, c, {recorte}) async =>
                const DecisaoEtapa(repetir: false, mensagem: 'Guardei'),
            etapaTeste: etapa,
            clarezasTeste: clarezas,
            parcialTeste: _parcial(),
            recadoTeste: recado,
          ),
        ),
      );
      await tester.pump();
    }

    await montar(
      const Size(390, 844),
      etapa: EtapaGuiada.cabecalho,
      clarezas: const {},
      recado: 'Aproxime do título',
    );
    expect(find.text('2/4 · Cabeçalho'), findsOneWidget);
    await capturar('01-guiado-cabecalho');

    await montar(
      const Size(390, 844),
      etapa: EtapaGuiada.colunaEsquerda,
      clarezas: const {
        EtapaGuiada.cabecalho: 0.93,
        EtapaGuiada.colunaEsquerda: 0.38,
      },
      recado: 'Falta clareza aqui. Passe de novo devagar',
    );
    expect(find.text('3/4 · Coluna esquerda'), findsOneWidget);
    await capturar('02-guiado-coluna-esquerda');

    await montar(
      const Size(390, 844),
      etapa: EtapaGuiada.colunaDireita,
      clarezas: const {
        EtapaGuiada.cabecalho: 0.93,
        EtapaGuiada.colunaEsquerda: 0.88,
        EtapaGuiada.colunaDireita: 0.62,
      },
      recado: 'Aproxime da coluna direita',
    );
    expect(find.text('4/4 · Coluna direita'), findsOneWidget);
    await capturar('03-guiado-coluna-direita');

    await montar(
      const Size(844, 390),
      etapa: EtapaGuiada.colunaEsquerda,
      clarezas: const {
        EtapaGuiada.cabecalho: 0.93,
        EtapaGuiada.colunaEsquerda: 0.38,
      },
      recado: 'Falta clareza aqui. Passe de novo devagar',
    );
    await capturar('04-guiado-deitado');
    addTearDown(tester.view.reset);
  });
}
