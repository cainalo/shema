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

  testWidgets('print notificações', (tester) async {
    SharedPreferences.setMockInitialValues({
      'notif_liturgia': true,
      'notif_terco': true,
      'notif_exame': false,
    });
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
    expect(find.text('Liturgia do dia'), findsOneWidget);
    expect(find.text('Testar agora'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-notificacoes')
      ..createSync(recursive: true);
    final fronteira =
        chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final futuro = fronteira.toImage(pixelRatio: 2);
    await tester.runAsync(() async {
      final imagem = await futuro;
      final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
      await File('${dir.path}/01-notificacoes.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    });
  });
}
