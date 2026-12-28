// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/notificacoes.dart';
import 'package:shema/theme.dart';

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

  Future<void> capturar(
    WidgetTester tester,
    GlobalKey chave,
    String nome,
  ) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-notif-atualizacao',
    )..createSync(recursive: true);
    final fronteira =
        chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final futuro = fronteira.toImage(pixelRatio: 2);
    await tester.runAsync(() async {
      final imagem = await futuro;
      final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
      await File('${dir.path}/$nome').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('print configurações com atualização', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: RepaintBoundary(key: chave, child: const NotificacoesScreen()),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Rola até a seção nova aparecer inteira.
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -320),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Atualização disponível'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await capturar(tester, chave, '01-configuracoes-atualizacao.png');
  });

  testWidgets('prévia do aviso de atualização', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final chave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: RepaintBoundary(
          key: chave,
          child: Scaffold(
            body: FundoShema(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 54, 14, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Como o Android mostra: app, título e corpo.
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1B16),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: ShemaColors.dourado.withValues(alpha: .5),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: ShemaColors.dourado.withValues(alpha: .18),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.system_update,
                              color: ShemaColors.dourado,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dabar · agora',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFFB9AE9C),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Atualização disponível',
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Versão 2.32.0 do Dabar',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    color: Color(0xFFE8DFCE),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Tocando no aviso, abre a tela de atualização',
                      textAlign: TextAlign.center,
                      style: estiloTitulo(19, cor: ShemaColors.douradoClaro),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Atualização disponível'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await capturar(tester, chave, '02-aviso-atualizacao.png');
  });
}
