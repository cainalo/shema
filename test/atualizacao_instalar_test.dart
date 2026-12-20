import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/update.dart';

/// Regressão do toque mudo em "Permitir e instalar" (2026-12-19):
/// permissão, instalador e erro precisam ser estados distintos, e
/// voltar da tela de permissão tenta instalar sozinho.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const canal = MethodChannel('br.com.cainalo.shema/partilha');

  test('resultado do instalador não mistura permissão com erro', () {
    expect(resultadoInstalarDe('instalador'), ResultadoInstalar.instalador);
    expect(resultadoInstalarDe('permissao'), ResultadoInstalar.permissao);
    expect(resultadoInstalarDe('erro'), ResultadoInstalar.erro);
    // Respostas antigas/inesperadas nunca viram "sem permissão".
    expect(resultadoInstalarDe(true), ResultadoInstalar.instalador);
    expect(resultadoInstalarDe(false), ResultadoInstalar.erro);
    expect(resultadoInstalarDe(null), ResultadoInstalar.erro);
  });

  Future<void> abrirModal(
    WidgetTester tester,
    List<Object?> respostas,
    List<MethodCall> chamadas,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var indice = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, (chamada) async {
          chamadas.add(chamada);
          return respostas[indice++];
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(canal, null),
    );
    final pasta = Directory.systemTemp.createTempSync('shema-atualizacao');
    addTearDown(() => pasta.deleteSync(recursive: true));
    await tester.pumpWidget(
      MaterialApp(
        home: ModalAtualizacao(
          agora: DateTime(2026, 12, 19),
          atualizacao: const AtualizacaoInfo(
            versao: '1.6.2+10',
            urlDownload: 'https://example.com/Shema.apk',
          ),
          pastaApk: pasta,
          baixadorApk: (url, destino, {aoProgresso}) async {
            aoProgresso?.call(10, 10);
            await destino.writeAsBytes([0x50, 0x4B, 0x03, 0x04]);
            return destino;
          },
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Próximo'));
    await tester.pump();
    // Download falso mexe em arquivo de verdade: toque e espera
    // fora do relógio falso do teste.
    await tester.runAsync(() async {
      await tester.tap(find.text('Baixar atualização'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump();
  }

  testWidgets('sem permissão: voltar da tela do Android instala sozinho', (
    tester,
  ) async {
    final chamadas = <MethodCall>[];
    await abrirModal(tester, ['permissao', 'instalador'], chamadas);
    expect(find.text('Permita instalar pelo Shemá'), findsOneWidget);
    expect(find.text('Permitir e instalar'), findsOneWidget);
    expect(chamadas, hasLength(1));
    expect(chamadas.single.method, 'instalarApk');
    expect(
      (chamadas.single.arguments as Map)['caminho'],
      endsWith('Shema-1.6.2+10.apk'),
    );

    // Concedeu a permissão e voltou: sem novo toque, abre o instalador.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(chamadas, hasLength(2));
    expect(find.text('Pronto para instalar'), findsOneWidget);
    expect(find.text('Instalar agora'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('erro ao instalar aparece e o toque tenta de novo', (
    tester,
  ) async {
    final chamadas = <MethodCall>[];
    await abrirModal(tester, ['erro', 'instalador'], chamadas);
    expect(find.text('Não deu para abrir o instalador'), findsOneWidget);
    expect(find.text('Tentar instalar de novo'), findsOneWidget);
    expect(find.text('Permitir e instalar'), findsNothing);

    await tester.tap(find.text('Tentar instalar de novo'));
    await tester.pump();
    await tester.pump();
    expect(chamadas, hasLength(2));
    expect(find.text('Pronto para instalar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
