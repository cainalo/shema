// Prints da 2.6.0: fundo de caverna vetorizado e conferência
// página por página, em pé e deitado, com insets de aparelho real
// (barra de status + navegação do Android) para pegar sobreposição
// de botão com barras flutuantes.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/models.dart';
import 'package:shema/roteiro_arte.dart';
import 'package:shema/screens.dart';
import 'package:shema/sound.dart';
import 'package:shema/store.dart';
import 'package:shema/tempo_liturgico.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await _fontes();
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

  testWidgets('prints 2.6.0 página por página', (tester) async {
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
    store.cantos = [
      Canto(
        id: 'g1',
        titulo: 'A cabana dos pastores',
        autor: 'Cainã',
        estiloAutor: '',
      ),
    ];
    ShemaSom.instancia.ligado = false;

    final chave = GlobalKey();
    final dir = Directory('/home/hatch/workspace/shema-apk/prints-v260')
      ..createSync(recursive: true);
    final agora = DateTime(2026, 12, 20);
    final defeitos = <String>[];

    void aparelho(Size tamanho) {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      // Insets como no aparelho do Cainã: em pé, status em cima e
      // navegação de 3 botões embaixo; deitado, navegação na lateral.
      final deitado = tamanho.width > tamanho.height;
      final inset = deitado
          ? const FakeViewPadding(top: 24, left: 48, right: 48)
          : const FakeViewPadding(top: 28, bottom: 48);
      tester.view.padding = inset;
      tester.view.viewPadding = inset;
    }

    Future<void> assentar([int vezes = 18]) async {
      for (var i = 0; i < vezes; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await tester.pump();
    }

    Future<void> capturar(String nome) async {
      await assentar();
      final excecao = tester.takeException();
      if (excecao != null) defeitos.add('$nome: $excecao');
      final boundary =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final futuro = boundary.toImage(pixelRatio: 1.6);
      await tester.runAsync(() async {
        final imagem = await futuro;
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        await File('${dir.path}/$nome.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    Future<void> montar(Widget tela, Size tamanho) async {
      aparelho(tamanho);
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(decoracaoDoDia(agora).paleta),
          builder: (context, child) => TemaLiturgicoScope(
            paleta: decoracaoDoDia(agora).paleta,
            child: RepaintBoundary(key: chave, child: child),
          ),
          home: tela,
        ),
      );
      await assentar();
    }

    Future<void> foto(Widget tela, String nome, Size tamanho) async {
      await montar(tela, tamanho);
      await capturar(nome);
    }

    const pe = Size(390, 844);
    const deitado = Size(844, 390);

    // Abertura e páginas principais da casca, nos dois sentidos.
    await foto(AberturaShema(agora: agora, aoEntrar: () {}), '01-abertura', pe);
    await foto(
      AberturaShema(agora: agora, aoEntrar: () {}),
      '02-abertura-deitado',
      deitado,
    );

    for (final (sufixo, tamanho) in [('pe', pe), ('deitado', deitado)]) {
      await montar(HomeScreen(store: store, agora: agora), tamanho);
      // O botão da página não pode encostar na barra inferior.
      final botao = tester.getRect(find.text('Entrar na liturgia'));
      expect(
        botao.bottom,
        lessThan(tamanho.height - (sufixo == 'pe' ? 48 : 0) - 52),
        reason: 'Entrar na liturgia sobre a barra inferior ($sufixo)',
      );
      await capturar('03-liturgia-$sufixo');
      for (final (rotulo, nome) in [
        ('Preparação', '04-preparacao'),
        ('Cantos', '05-cantos'),
        ('Bíblia', '06-biblia'),
      ]) {
        await tester.tap(find.bySemanticsLabel(rotulo));
        await capturar('$nome-$sufixo');
      }
    }

    // Liturgia em si, tempo, santo e história.
    await montar(HomeScreen(store: store, agora: agora), pe);
    await tester.tap(find.text('Entrar na liturgia'));
    await capturar('07-liturgia-em-si-pe');
    aparelho(deitado);
    await capturar('08-liturgia-em-si-deitado');

    await foto(TempoScreen(store: store, agora: agora), '09-tempo-pe', pe);
    await foto(
      TempoScreen(store: store, agora: agora),
      '10-tempo-deitado',
      deitado,
    );
    final decoracao = decoracaoDoDia(agora);
    await foto(
      SantoScreen(store: store, decoracao: decoracao),
      '11-santo-pe',
      pe,
    );
    await foto(
      HistoriaSantoScreen(decoracao: decoracao),
      '12-historia-santo-pe',
      pe,
    );
    await foto(
      HistoriaSantoScreen(decoracao: decoracao),
      '13-historia-santo-deitado',
      deitado,
    );

    // Perfil, personagem e créditos.
    await foto(PerfilScreen(store: store), '14-perfil-pe', pe);
    await foto(PerfilScreen(store: store), '15-perfil-deitado', deitado);
    await foto(EditorPersonagemScreen(store: store), '16-personagem-pe', pe);
    await foto(
      EditorPersonagemScreen(store: store),
      '17-personagem-deitado',
      deitado,
    );
    await foto(const CreditosScreen(), '18-creditos-pe', pe);
    await foto(const CreditosScreen(), '19-creditos-deitado', deitado);

    // Preparação: lista, celebração do teminha e uma parte.
    await montar(PreparacaoScreen(store: store), pe);
    await capturar('20-preparacao-lista-pe');
    aparelho(deitado);
    await capturar('21-preparacao-lista-deitado');
    aparelho(pe);
    await tester.tap(find.textContaining('Teminha — O Bom Pastor'));
    await capturar('22-celebracao-teminha-pe');
    aparelho(deitado);
    await capturar('23-celebracao-teminha-deitado');
    aparelho(pe);
    await tester.tap(find.textContaining('Monição ambiental').first);
    await capturar('24-parte-preparacao-pe');
    aparelho(deitado);
    await capturar('25-parte-preparacao-deitado');

    // Temão: página das quatro celebrações.
    await montar(PreparacaoScreen(store: store), pe);
    await tester.tap(find.textContaining('Temão — A videira'));
    await capturar('26-temao-pe');
    aparelho(deitado);
    await capturar('27-temao-deitado');

    // Cantos: catálogo, página do canto (sem Ressuscitou/site),
    // gravar e ficha.
    await montar(CantosScreen(store: store), pe);
    await capturar('28-cantos-catalogo-pe');
    await tester.tap(find.text('A cabana dos pastores'));
    await capturar('29-pagina-canto-pe');
    expect(find.text('Letra oficial'), findsNothing);
    expect(find.text('App Ressuscitou'), findsNothing);
    aparelho(deitado);
    await capturar('30-pagina-canto-deitado');
    aparelho(pe);
    await tester.tap(find.text('Gravar'));
    await capturar('31-gravar-canto-pe');
    aparelho(deitado);
    await capturar('32-gravar-canto-deitado');

    final canto = cantoDoCatalogo('A cabana dos pastores')!;
    await foto(
      FichaCantoScreen(canto: canto, base: Directory.systemTemp),
      '33-ficha-canto-pe',
      pe,
    );
    await foto(
      FichaCantoScreen(canto: canto, base: Directory.systemTemp),
      '34-ficha-canto-deitado',
      deitado,
    );

    // Bíblia: livros e leitura de um capítulo.
    await montar(const BibliaScreen(), pe);
    await capturar('35-biblia-livros-pe');
    aparelho(deitado);
    await capturar('36-biblia-livros-deitado');

    // Sala: criar e entrar.
    await foto(CriarSalaScreen(store: store), '37-criar-sala-pe', pe);
    await foto(CriarSalaScreen(store: store), '38-criar-sala-deitado', deitado);
    await foto(EntrarSalaScreen(store: store), '39-entrar-sala-pe', pe);
    await foto(
      EntrarSalaScreen(store: store),
      '40-entrar-sala-deitado',
      deitado,
    );

    // Arte do roteiro com 14 partes.
    final roteiro = RoteiroCelebracao(
      titulo: 'Celebração do teminha',
      tema: 'O Bom Pastor',
      dataHora: DateTime(2026, 12, 26, 19, 30),
      linhas: [
        for (var i = 1; i <= 14; i++)
          LinhaRoteiro(
            'Parte $i da celebração',
            i.isEven ? 'Canto de resposta · Cainã' : 'Monição · Maria',
            i.isEven ? 'canto-resposta' : 'monicao',
            i.isEven ? 'Branco' : '',
          ),
      ],
    );
    await foto(ArteRoteiroScreen(roteiro: roteiro), '41-arte-roteiro-pe', pe);
    await foto(
      ArteRoteiroScreen(roteiro: roteiro),
      '42-arte-roteiro-deitado',
      deitado,
    );

    expect(defeitos, isEmpty, reason: defeitos.join('\n'));
    addTearDown(tester.view.reset);
  });
}
