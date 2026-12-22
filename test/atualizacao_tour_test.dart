import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/models.dart';
import 'package:shema/theme.dart';
import 'package:shema/update.dart';

/// Tour depois de atualizar (Cainã, 2026-12-22): stories só da
/// última versão, com pular, uma vez só — nunca o histórico de
/// todas as atualizações.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const novidades = [
    NovidadeAtualizacao(
      titulo: 'Ficha no teu tom',
      descricao: 'Todas as notas acompanham.',
      imagem: 'assets/intencoes/fe.webp',
    ),
    NovidadeAtualizacao(
      titulo: 'Canto limpo',
      descricao: 'Só as três versões e Gravar.',
      imagem: 'assets/intencoes/comunidade.webp',
    ),
  ];

  test('tour só quando a versão mudou e já houve versão vista', () {
    expect(deveMostrarTour(versaoVista: '', atual: '2.26.0+51'), isFalse);
    expect(
      deveMostrarTour(versaoVista: '2.26.0+51', atual: '2.26.0+51'),
      isFalse,
    );
    expect(
      deveMostrarTour(versaoVista: '2.25.0+50', atual: '2.26.0+51'),
      isTrue,
    );
  });

  test('novidades do tour são só da versão atual', () {
    // Guardadas ao baixar aquela atualização: vencem.
    expect(
      novidadesDoTour(
        atual: '2.26.0+51',
        tourPendenteVersao: '2.26.0+51',
        tourPendenteNovidades: novidades,
        release: const AtualizacaoInfo(
          versao: '2.27.0+52',
          urlDownload: 'https://example.com/Shema.apk',
          novidades: [NovidadeAtualizacao(titulo: 'Da próxima')],
        ),
      ),
      novidades,
    );
    // Instalação manual: release exatamente da versão atual.
    expect(
      novidadesDoTour(
        atual: '2.26.0+51',
        tourPendenteVersao: '',
        tourPendenteNovidades: const [],
        release: const AtualizacaoInfo(
          versao: '2.26.0+51',
          urlDownload: 'https://example.com/Shema.apk',
          novidades: novidades,
        ),
      ),
      novidades,
    );
    // Sem dados da versão: uma story só, sem histórico inventado.
    final reserva = novidadesDoTour(
      atual: '2.26.0+51',
      tourPendenteVersao: '2.25.0+50',
      tourPendenteNovidades: novidades,
    );
    expect(reserva, hasLength(1));
    expect(reserva.single.titulo, 'Dabar atualizado');
  });

  test('tour pendente sobrevive no perfil', () {
    final perfil = Perfil(
      versaoVista: '2.25.0+50',
      tourPendenteVersao: '2.26.0+51',
      tourPendenteNovidades: novidades,
    );
    final relido = Perfil.fromJson(perfil.toJson());
    expect(relido.tourPendenteVersao, '2.26.0+51');
    expect(relido.tourPendenteNovidades, novidades);
  });

  Future<void> abrirTour(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    fullscreenDialog: true,
                    builder: (_) => TourAtualizacao(
                      versao: '2.26.0',
                      novidades: novidades,
                      agora: DateTime(2026, 12, 22),
                    ),
                  ),
                ),
                child: const Text('Abrir tour'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir tour'));
    await tester.pumpAndSettle();
  }

  testWidgets('stories: próximo, começar e nada de histórico', (tester) async {
    await abrirTour(tester);
    expect(find.text('O que mudou'), findsOneWidget);
    expect(find.text('Versão 2.26.0'), findsOneWidget);
    expect(find.text('Ficha no teu tom'), findsOneWidget);
    expect(find.text('Pular'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.backgroundColor, ShemaColors.fundoLimpo);

    await tester.tap(find.text('Próximo'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Canto limpo'), findsOneWidget);
    expect(find.text('Começar'), findsOneWidget);

    await tester.tap(find.text('Começar'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir tour'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pular fecha o tour na hora', (tester) async {
    await abrirTour(tester);
    await tester.tap(find.text('Pular'));
    await tester.pumpAndSettle();
    expect(find.text('Abrir tour'), findsOneWidget);
    expect(find.text('O que mudou'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
