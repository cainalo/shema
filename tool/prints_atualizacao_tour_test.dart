// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/models.dart';
import 'package:shema/theme.dart';
import 'package:shema/update.dart';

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
  // Serifada da marca/títulos, como no aparelho.
  final serif = FontLoader('ShemaSerif')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          await File('assets/fontes/NotoSerif-Bold.ttf').readAsBytes(),
        ),
      ),
    );
  await serif.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  const novidades = [
    NovidadeAtualizacao(
      titulo: 'Ficha no teu tom',
      descricao:
          'Troca o tom e todas as notas acompanham; a braçadeira '
          'marca a casa sem recriar a ficha.',
      imagem: 'assets/novidades/ficha-tom-bracadeira.webp',
    ),
    NovidadeAtualizacao(
      titulo: 'Escaneia e confere',
      descricao:
          'Foto no teu toque, recorte automático e a ficha tratada, '
          'reconstruída e transcrita para conferir antes de salvar.',
      imagem: 'assets/novidades/ficha-revisao.webp',
    ),
    NovidadeAtualizacao(
      titulo: 'Canto limpo, botões de vidro',
      descricao:
          'Na página do canto ficam só Escaneada, Digital, '
          'Transcrita e Gravar.',
      imagem: 'assets/novidades/canto-vidro.webp',
    ),
    NovidadeAtualizacao(
      titulo: 'Atualização em tela inteira',
      descricao:
          'As novidades aparecem antes de baixar e o tour mostra '
          'só o que mudou nesta versão.',
      imagem: 'assets/intencoes/fe.webp',
    ),
  ];
  final agora = DateTime(2026, 12, 22);

  testWidgets('prints atualização tela inteira e tour stories', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-atualizacao-tour',
    )..createSync(recursive: true);
    final chave = GlobalKey();

    Future<void> foto(String nome) async {
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(() async {
        final fronteira =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagem = await fronteira.toImage(pixelRatio: 2);
        final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> abrir(Widget tela, Size tamanho) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: RepaintBoundary(key: chave, child: tela),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await tester.pump(const Duration(milliseconds: 700));
    }

    addTearDown(tester.view.reset);
    const pe = Size(390, 844);
    const deitado = Size(844, 390);

    // Atualização: stories das novidades, baixar sempre visível.
    await abrir(
      TelaAtualizacao(
        key: UniqueKey(),
        agora: agora,
        atualizacao: const AtualizacaoInfo(
          versao: '2.26.0+51',
          urlDownload: 'https://example.com/Shema.apk',
          novidades: novidades,
        ),
      ),
      pe,
    );
    await foto('01-atualizacao-story-1.png');
    await tester.tapAt(const Offset(340, 420));
    await foto('02-atualizacao-story-2.png');

    // Baixando: progresso real sobre a caverna, sem sair da tela.
    final pasta = Directory.systemTemp.createTempSync('shema-print-tour');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final trava = Completer<File>();
    await abrir(
      TelaAtualizacao(
        key: UniqueKey(),
        agora: agora,
        atualizacao: const AtualizacaoInfo(
          versao: '2.26.0+51',
          urlDownload: 'https://example.com/Shema.apk',
          novidades: novidades,
        ),
        pastaApk: pasta,
        baixadorApk: (url, destino, {aoProgresso}) {
          aoProgresso?.call(62 * 1024 * 1024, 169 * 1024 * 1024);
          return trava.future;
        },
      ),
      pe,
    );
    await tester.runAsync(() async {
      await tester.tap(find.text('Baixar atualização'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await foto('03-atualizacao-baixando.png');
    trava.complete(File('${pasta.path}/Shema.apk'));
    await tester.pump(const Duration(milliseconds: 300));

    // Tour da primeira abertura: só esta versão, com Pular.
    await abrir(
      TourAtualizacao(
        key: UniqueKey(),
        versao: '2.26.0',
        novidades: novidades,
        agora: agora,
      ),
      pe,
    );
    await foto('04-tour-story-1.png');
    await tester.tap(find.text('Próximo'));
    await foto('05-tour-story-2.png');

    // Deitado: imagem à esquerda, texto à direita, sem corte.
    await abrir(
      TourAtualizacao(
        key: UniqueKey(),
        versao: '2.26.0',
        novidades: novidades,
        agora: agora,
      ),
      deitado,
    );
    await foto('06-tour-deitado.png');
    await abrir(
      TelaAtualizacao(
        key: UniqueKey(),
        agora: agora,
        atualizacao: const AtualizacaoInfo(
          versao: '2.26.0+51',
          urlDownload: 'https://example.com/Shema.apk',
          novidades: novidades,
        ),
      ),
      deitado,
    );
    await foto('07-atualizacao-deitada.png');
    expect(tester.takeException(), isNull);
  });
}
