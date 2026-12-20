// Medição de desempenho da casca principal (frente 2.8.0): quantos
// BackdropFilter (desfoque de vidro) ficam vivos em cada página e no
// meio do gesto lateral, qual a área total desfocada e quantos
// elementos cada página constrói. Rodar:
//   flutter test tool/perf_medicao_test.dart
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/biblia.dart';
import 'package:shema/models.dart';
import 'package:shema/screens.dart';
import 'package:shema/sound.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';

void _relato(String rotulo, WidgetTester tester) {
  var elementos = 0;
  var filtros = 0;
  var areaFiltros = 0.0;
  var vidros = 0;
  var cards = 0;
  var pinturas = 0;
  var sombras = 0;
  void visita(Element e) {
    elementos++;
    final w = e.widget;
    if (w is BackdropFilter) {
      filtros++;
      final ro = e.renderObject;
      if (ro is RenderBox && ro.hasSize) {
        areaFiltros += ro.size.width * ro.size.height;
      }
    }
    if (w is Vidro) vidros++;
    if (w is ShemaCard) cards++;
    if (w is CustomPaint) pinturas++;
    if (w is Container && w.decoration is BoxDecoration) {
      sombras += (w.decoration! as BoxDecoration).boxShadow?.length ?? 0;
    }
    e.visitChildren(visita);
  }

  tester.binding.rootElement!.visitChildren(visita);
  final telas = <String>[];
  void achaTelas(Element e) {
    final nome = e.widget.runtimeType.toString();
    if (nome.endsWith('Screen')) telas.add(nome);
    e.visitChildren(achaTelas);
  }

  tester.binding.rootElement!.visitChildren(achaTelas);
  const tela = 412.0 * 915.0;
  // ignore: avoid_print
  print(
    'PERF $rotulo: elementos=$elementos backdropFilters=$filtros '
    'areaDesfocada=${(areaFiltros / tela).toStringAsFixed(2)}xTela '
    'vidros=$vidros cards=$cards customPaints=$pinturas sombras=$sombras '
    'telas=$telas',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (chamada) async => Directory.systemTemp.path,
    );
    for (final canal in [
      'xyz.luan/audioplayers.global',
      'xyz.luan/audioplayers',
      'dev.steenbakker.mobile_scanner/scanner/method',
      'dev.steenbakker.mobile_scanner/scanner',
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
    for (final canal in [
      'dev.steenbakker.mobile_scanner/scanner/deviceOrientation',
      'dev.steenbakker.mobile_scanner/scanner/event',
    ]) {
      mensageiro.setMockStreamHandler(
        EventChannel(canal),
        MockStreamHandler.inline(onListen: (args, sink) {}),
      );
    }
  });

  testWidgets('medição casca principal', (tester) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final store = ShemaStore();
    await store.carregar();
    store.perfil.nome = 'Cainã';
    store.preparacoes = [
      Preparacao.teminha(
        id: 'p1',
        nome: 'Teminha — O Bom Pastor',
        tema: 'O Bom Pastor',
        membros: const ['Cainã', 'Maria', 'José'],
      ),
      Preparacao.temao(
        id: 'p2',
        nome: 'Temão — A videira',
        tema: 'A videira',
        membros: const ['Cainã', 'Maria', 'José'],
      ),
    ];
    ShemaSom.instancia.ligado = false;

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Como no aparelho: a Bíblia já foi adiantada na abertura.
    final cargaBiblia = Stopwatch()..start();
    await tester.runAsync(() => Biblia.carregar());
    // ignore: avoid_print
    print('PERF cargaBiblia=${cargaBiblia.elapsedMilliseconds}ms');

    final relogio = Stopwatch()..start();
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: HomeScreen(store: store, agora: DateTime(2026, 12, 20)),
      ),
    );
    await tester.pump();
    // ignore: avoid_print
    print('PERF primeiraPagina build+layout=${relogio.elapsedMilliseconds}ms');
    _relato('liturgia parada', tester);
    // Repouso na Liturgia (~2,5s de quadros): é quando a casca
    // pré-constrói as páginas vizinhas fora do gesto.
    final repouso = Stopwatch()..start();
    for (var f = 0; f < 150; f++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // ignore: avoid_print
    print('PERF repouso 150 quadros=${repouso.elapsedMilliseconds}ms');
    _relato('liturgia apos repouso', tester);

    const nomes = ['preparacao', 'cantos', 'biblia'];
    for (var i = 0; i < nomes.length; i++) {
      // Meio do gesto: arrasta metade da tela e segura.
      final gesto = await tester.startGesture(const Offset(380, 760));
      final temposFrame = <int>[];
      for (var passo = 1; passo <= 5; passo++) {
        await gesto.moveBy(const Offset(-41, 0));
        final r = Stopwatch()..start();
        await tester.pump(const Duration(milliseconds: 16));
        temposFrame.add(r.elapsedMicroseconds);
      }
      // ignore: avoid_print
      print(
        'PERF frames gesto -> ${nomes[i]} (build+layout+paint, us): '
        '$temposFrame',
      );
      _relato('meio do gesto -> ${nomes[i]}', tester);
      for (var passo = 0; passo < 3; passo++) {
        await gesto.moveBy(const Offset(-41, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesto.up();
      // Sem pumpAndSettle: o avatar animado repete para sempre e a
      // árvore nunca "assenta" (achado da medição).
      for (var f = 0; f < 30; f++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      _relato('${nomes[i]} parada', tester);
    }

    // Volta (Bíblia -> Liturgia): gesto já aquecido, páginas prontas.
    for (var i = 0; i < 3; i++) {
      final gesto = await tester.startGesture(const Offset(32, 760));
      final temposFrame = <int>[];
      for (var passo = 1; passo <= 8; passo++) {
        await gesto.moveBy(const Offset(41, 0));
        final r = Stopwatch()..start();
        await tester.pump(const Duration(milliseconds: 16));
        temposFrame.add(r.elapsedMicroseconds);
      }
      // ignore: avoid_print
      print('PERF frames volta $i (us): $temposFrame');
      await gesto.up();
      for (var f = 0; f < 30; f++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }
    _relato('liturgia de volta', tester);

    // Raster da tela inteira em resolução de aparelho (DPR 2,625):
    // aproxima o custo de compor vidro + caverna num frame.
    final fronteira = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    for (var vez = 0; vez < 3; vez++) {
      final r = Stopwatch()..start();
      final imagem = await fronteira.toImage(pixelRatio: 2.625);
      // ignore: avoid_print
      print(
        'PERF raster fronteira ${imagem.width}x${imagem.height} '
        'vez$vez=${r.elapsedMilliseconds}ms',
      );
      imagem.dispose();
    }
  });
}
