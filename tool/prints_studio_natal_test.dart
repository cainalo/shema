// Prints do Studio de cartões de Natal (fora da suíte padrão).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/studio_cartoes.dart';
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
      '/usr/share/fonts/truetype/noto/NotoSerif-Regular.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-Italic.ttf',
      '/usr/share/fonts/truetype/noto/NotoSerif-BoldItalic.ttf',
    ],
    for (final (familia, arquivos) in <(String, List<String>)>[
      (
        'PlayfairDisplay',
        ['PlayfairDisplay-Regular.ttf', 'PlayfairDisplay-Bold.ttf'],
      ),
      ('GreatVibes', ['GreatVibes-Regular.ttf']),
      ('DancingScript', ['DancingScript-Bold.ttf']),
      ('MountainsOfChristmas', ['MountainsOfChristmas-Bold.ttf']),
      ('Cinzel', ['Cinzel-Bold.ttf']),
      (
        'CormorantGaramond',
        [
          'CormorantGaramond-SemiBold.ttf',
          'CormorantGaramond-SemiBoldItalic.ttf',
        ],
      ),
      ('Quicksand', ['Quicksand-Medium.ttf', 'Quicksand-Bold.ttf']),
      ('Oswald', ['Oswald-Medium.ttf', 'Oswald-SemiBold.ttf']),
      ('Montserrat', ['Montserrat-Regular.ttf', 'Montserrat-SemiBold.ttf']),
    ])
      familia: [
        for (final a in arquivos)
          '/home/hatch/workspace/shema/assets/fontes_b64/$a.b64',
      ],
  };
  for (final e in familias.entries) {
    final loader = FontLoader(e.key);
    var alguma = false;
    for (final caminho in e.value) {
      final f = File(caminho);
      if (!f.existsSync()) continue;
      final conteudo = await f.readAsBytes();
      final bytes = caminho.endsWith('.b64')
          ? base64Decode(
              String.fromCharCodes(conteudo).replaceAll(RegExp(r'\s'), ''),
            )
          : conteudo;
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
      alguma = true;
    }
    if (alguma) await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints studio natal', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-studio-natal',
    );
    dir.createSync(recursive: true);

    Future<void> foto(Widget tela, String nome, Size tamanho) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      final chave = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: RepaintBoundary(key: chave, child: tela),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2600)),
      );
      await tester.pump();
      await tester.runAsync(() async {
        final fronteira =
            chave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagem = await fronteira.toImage(pixelRatio: 2);
        final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(dados!.buffer.asUint8List());
      });
    }

    // Grade de estilos prontos ricos.
    await foto(
      Scaffold(
        body: FundoShema(
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 4 / 5,
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            children: [
              for (final estilo in estilosProntosNatal.take(6))
                CartaoNatalArte(
                  modelo: estilo.fundo.modelo ?? ModeloCartao.presepio,
                  fundo: estilo.fundo,
                  textura: estilo.textura,
                  titulo: 'Feliz Natal!',
                  mensagem: 'Que o Menino Jesus encha a nossa família de paz e alegria.',
                  assinatura: 'Com carinho, nossa família',
                  fonteTitulo: fonteCartaoPorNome(estilo.fonteTitulo),
                  fonteMensagem: fonteCartaoPorNome(estilo.fonteMensagem),
                  corTexto: estilo.corTexto,
                  ornamento: estilo.ornamento,
                  moldura: estilo.moldura,
                  posicaoElemento: estilo.posicao,
                  faixaTexto: estilo.faixa,
                ),
            ],
          ),
        ),
      ),
      '03-modelos.png',
      const Size(412, 1400),
    );

    // Página do Studio.
    await foto(
      const Scaffold(body: FundoShema(child: StudioScreen())),
      '01-studio.png',
      const Size(412, 915),
    );

    // Editor com o modelo Presépio.
    await foto(
      const EditorCartaoScreen(
        tema: TemaCartao(
          nome: 'Natal',
          tituloPadrao: 'Feliz Natal!',
          mensagemPadrao:
              'Que o Menino Jesus, nascido em Belém, encha a nossa '
              'família de paz, alegria e amor. Um Natal santo para '
              'todos vocês!',
          modelos: ModeloCartao.values,
        ),
      ),
      '02-editor.png',
      const Size(412, 915),
    );

    // Grade com os seis modelos vetoriais.
    await foto(
      Scaffold(
        body: FundoShema(
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 4 / 5,
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            children: [
              for (final modelo in ModeloCartao.values)
                CartaoNatalArte(
                  modelo: modelo,
                  titulo: 'Feliz Natal!',
                  mensagem:
                      'Que o Menino Jesus encha a nossa família '
                      'de paz e alegria.',
                  assinatura: 'Com carinho, nossa família',
                  corTexto: modelo.corTextoPadrao,
                ),
            ],
          ),
        ),
      ),
      '06-vetoriais.png',
      const Size(412, 1400),
    );

    // Ornamentos e molduras sobre modelos diferentes.
    await foto(
      Scaffold(
        body: FundoShema(
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 4 / 5,
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            children: const [
              CartaoNatalArte(
                modelo: ModeloCartao.estrela,
                titulo: 'Feliz Natal!',
                mensagem: 'Glória a Deus nas alturas e paz na terra!',
                assinatura: 'Com carinho, nossa família',
                corTexto: Color(0xFFFFF3DC),
                ornamento: OrnamentoCartao.anjo,
                moldura: MolduraCartao.dourada,
              ),
              CartaoNatalArte(
                modelo: ModeloCartao.verde,
                titulo: 'Feliz Natal!',
                mensagem: 'Que a luz de Cristo ilumine a nossa casa.',
                assinatura: 'Com carinho, nossa família',
                corTexto: Color(0xFFFFF3DC),
                ornamento: OrnamentoCartao.sino,
                moldura: MolduraCartao.neve,
              ),
              CartaoNatalArte(
                modelo: ModeloCartao.caverna,
                titulo: 'Feliz Natal!',
                mensagem: 'Na caverna de Belém nasceu a nossa esperança.',
                assinatura: 'Com carinho, nossa família',
                corTexto: Color(0xFFFFF3DC),
                ornamento: OrnamentoCartao.vela,
              ),
              CartaoNatalArte(
                modelo: ModeloCartao.dourado,
                titulo: 'Feliz Natal!',
                mensagem: 'Paz e alegria para toda a família!',
                assinatura: 'Com carinho, nossa família',
                corTexto: Color(0xFF4A2F14),
                ornamento: OrnamentoCartao.azevinho,
                moldura: MolduraCartao.simples,
              ),
            ],
          ),
        ),
      ),
      '05-ornamentos.png',
      const Size(412, 1000),
    );

    // Cartão pronto em tamanho de partilha.
    await foto(
      Scaffold(
        body: CartaoNatalArte(
          modelo: ModeloCartao.presepio,
          fundo: FundoCartao.imgPresepio,
          textura: TexturaCartao.brilho,
          ornamento: OrnamentoCartao.estrela,
          moldura: MolduraCartao.ornamentada,
          faixaTexto: true,
          titulo: 'Feliz Natal!',
          mensagem:
              'Que o Menino Jesus, nascido em Belém, encha a nossa '
              'família de paz, alegria e amor. Um Natal santo para '
              'todos vocês!',
          assinatura: 'Com carinho, nossa família',
          fonteTitulo: fonteCartaoPorNome('Caligráfica'),
          fonteMensagem: fonteCartaoPorNome('Delicada'),
          corTexto: Color(0xFFFFF3DC),
        ),
      ),
      '04-cartao-pronto.png',
      const Size(540, 675),
    );

    // Seletor de fontes: cada nome na própria fonte.
    await foto(
      Scaffold(
        body: FundoShema(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
            children: [
              const Text(
                'Fontes do cartão',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'ShemaSerif',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: ShemaColors.marfim,
                ),
              ),
              const SizedBox(height: 24),
              for (final fonte in fontesCartao)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .18),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          fonte.nome,
                          style: TextStyle(
                            fontFamily: fonte.familia,
                            fontSize: 27 * fonte.escalaMensagem.clamp(.92, 1.3),
                            fontWeight: FontWeight.w700,
                            letterSpacing: fonte.espacamentoTitulo * .6,
                            color: ShemaColors.marfim,
                          ),
                        ),
                      ),
                      Text(
                        'Feliz Natal!',
                        style: TextStyle(
                          fontFamily: fonte.familia,
                          fontSize: 20 * fonte.escalaMensagem.clamp(.92, 1.3),
                          fontWeight: FontWeight.w700,
                          color: ShemaColors.douradoClaro,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      '07-fontes.png',
      const Size(412, 1180),
    );

    // Cartões com fontes bem diferentes.
    await foto(
      Scaffold(
        body: FundoShema(
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 4 / 5,
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            children: [
              CartaoNatalArte(
                modelo: ModeloCartao.presepio,
                fundo: FundoCartao.imgPresepio,
                textura: TexturaCartao.brilho,
                titulo: 'Feliz Natal!',
                mensagem: 'Que o Menino Jesus encha a nossa família de paz e alegria.',
                assinatura: 'Com carinho, nossa família',
                fonteTitulo: fonteCartaoPorNome('Caligráfica'),
                fonteMensagem: fonteCartaoPorNome('Delicada'),
                corTexto: const Color(0xFFFFF3DC),
                ornamento: OrnamentoCartao.estrela,
                moldura: MolduraCartao.ornamentada,
                faixaTexto: true,
              ),
              CartaoNatalArte(
                modelo: ModeloCartao.estrela,
                fundo: FundoCartao.imgBelem,
                textura: TexturaCartao.estrelas,
                titulo: 'Feliz Natal!',
                mensagem: 'Glória a Deus nas alturas e paz na terra!',
                assinatura: 'Com carinho, nossa família',
                fonteTitulo: fonteCartaoPorNome('Solene'),
                fonteMensagem: fonteCartaoPorNome('Elegante'),
                corTexto: const Color(0xFFFFF3DC),
                ornamento: OrnamentoCartao.anjo,
                moldura: MolduraCartao.dourada,
                faixaTexto: true,
              ),
              CartaoNatalArte(
                modelo: ModeloCartao.verde,
                fundo: FundoCartao.imgPinheiro,
                textura: TexturaCartao.neve,
                titulo: 'Feliz Natal!',
                mensagem: 'Muita paz e alegria para toda a família!',
                assinatura: 'Com carinho, nossa família',
                fonteTitulo: fonteCartaoPorNome('Natalina'),
                fonteMensagem: fonteCartaoPorNome('Redonda'),
                corTexto: const Color(0xFFFFF3DC),
                ornamento: OrnamentoCartao.luzinhas,
                moldura: MolduraCartao.azevinho,
                posicaoElemento: PosicaoElemento.topo,
                faixaTexto: true,
              ),
              CartaoNatalArte(
                modelo: ModeloCartao.dourado,
                fundo: FundoCartao.vetDourado,
                textura: TexturaCartao.pergaminho,
                titulo: 'Feliz Natal!',
                mensagem: 'Que Maria guarde a nossa família neste Natal.',
                assinatura: 'Com carinho, nossa família',
                fonteTitulo: fonteCartaoPorNome('Manuscrita'),
                fonteMensagem: fonteCartaoPorNome('Editorial'),
                corTexto: const Color(0xFF4A2F14),
                ornamento: OrnamentoCartao.azevinho,
                moldura: MolduraCartao.ornamentada,
              ),
            ],
          ),
        ),
      ),
      '08-cartoes-fontes.png',
      const Size(412, 1060),
    );

    // Vinheta forte no máximo da intensidade.
    await foto(
      const Scaffold(
        body: CartaoNatalArte(
          modelo: ModeloCartao.estrela,
          fundo: FundoCartao.imgBelem,
          textura: TexturaCartao.vinheta,
          intensidadeTextura: 1,
          titulo: 'Feliz Natal!',
          mensagem: 'Glória a Deus nas alturas e paz na terra!',
          assinatura: 'Com carinho, nossa família',
          corTexto: Color(0xFFFFF3DC),
          moldura: MolduraCartao.dourada,
        ),
      ),
      '26-vinheta-forte.png',
      const Size(540, 675),
    );

    // Textura de estrelas com pontas de verdade.
    await foto(
      const Scaffold(
        body: CartaoNatalArte(
          modelo: ModeloCartao.estrela,
          fundo: FundoCartao.vetEstrela,
          textura: TexturaCartao.estrelas,
          intensidadeTextura: 1,
          titulo: 'Feliz Natal!',
          mensagem: 'Vimos a sua estrela no oriente.',
          assinatura: 'Com carinho, nossa família',
          corTexto: Color(0xFFFFF3DC),
          moldura: MolduraCartao.dourada,
        ),
      ),
      '27-textura-estrelas.png',
      const Size(540, 675),
    );

    // Sombra do texto bem forte.
    await foto(
      Scaffold(
        body: CartaoNatalArte(
          modelo: ModeloCartao.verde,
          fundo: FundoCartao.imgPinheiro,
          sombraTexto: 1,
          titulo: 'Feliz Natal!',
          mensagem: 'Que a luz de Cristo ilumine a nossa casa.',
          assinatura: 'Com carinho, nossa família',
          fonteTitulo: fonteCartaoPorNome('Natalina'),
          fonteMensagem: fonteCartaoPorNome('Redonda'),
          corTexto: const Color(0xFFFFF3DC),
          moldura: MolduraCartao.azevinho,
        ),
      ),
      '28-sombra-texto.png',
      const Size(540, 675),
    );
  });
  testWidgets('prints editor ferramentas', (tester) async {
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-studio-natal',
    );
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    // Aquece a decodificação do fundo do presépio.
    await tester.pumpWidget(
      const MaterialApp(
        home: CartaoNatalArte(
          modelo: ModeloCartao.presepio,
          fundo: FundoCartao.imgPresepio,
          titulo: '',
          mensagem: '',
          assinatura: '',
          corTexto: Color(0xFFFFF3DC),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 4000)),
    );
    await tester.pump();
    final chave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: RepaintBoundary(
          key: chave,
          child: const EditorCartaoScreen(
            tema: TemaCartao(
              nome: 'Natal',
              tituloPadrao: 'Feliz Natal!',
              mensagemPadrao:
                  'Que o Menino Jesus, nascido em Belém, encha a nossa '
                  'família de paz, alegria e amor. Um Natal santo para '
                  'todos vocês!',
              modelos: ModeloCartao.values,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2600)),
    );
    await tester.pump();

    Future<void> capturar(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1800)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() async {
        final fronteira =
            chave.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final imagem = await fronteira.toImage(pixelRatio: 2);
        final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(dados!.buffer.asUint8List());
      });
    }

    // Editor: cartão fixo + barra de ferramentas (Estilos).
    // Estilo vetorial nos prints: a decodificação das imagens
    // geradas não pinta no ambiente de teste do editor.
    await tester.ensureVisible(find.text('Festa em Família'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Festa em Família'));
    await tester.pumpAndSettle();
    await capturar('02-editor.png');
    // Página Fundo passando para o lado.
    await tester.tap(find.text('Fundo'));
    await tester.pumpAndSettle();
    await capturar('09-editor-fundo.png');
    // Textura/Moldura/Elementos: opções como cartãozinhos.
    await tester.tap(find.text('Textura'));
    await tester.pumpAndSettle();
    await capturar('13-editor-textura.png');
    await tester.tap(find.text('Moldura'));
    await tester.pumpAndSettle();
    await capturar('14-editor-moldura.png');
    await tester.tap(find.text('Elementos'));
    await tester.pumpAndSettle();
    await capturar('15-editor-elementos.png');
    // Página Fontes com cartãozinhos e o cartão visível.
    await tester.tap(find.text('Fontes'));
    await tester.pumpAndSettle();
    await capturar('10-editor-fontes.png');
    // Página Texto.
    await tester.tap(find.text('Texto').last);
    await tester.pumpAndSettle();
    await capturar('11-editor-texto.png');
    // Título arrastado para cima, separado da mensagem.
    final cartao = tester.getRect(find.byType(CartaoNatalArte).first);
    await tester.dragFrom(
      Offset(cartao.center.dx, cartao.top + cartao.height * .55),
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
    await capturar('12-texto-arrastado.png');
    // Pinça de dois dedos ampliando o título.
    final centroTitulo = Offset(
      cartao.center.dx,
      cartao.top + cartao.height * .24,
    );
    final dedo1 = await tester.startGesture(
      centroTitulo + const Offset(-25, 0),
    );
    final dedo2 = await tester.startGesture(centroTitulo + const Offset(25, 0));
    await tester.pump();
    await dedo1.moveBy(const Offset(-55, 0));
    await dedo2.moveBy(const Offset(55, 0));
    await tester.pump();
    await dedo1.up();
    await dedo2.up();
    await tester.pumpAndSettle();
    await capturar('16-pinca-titulo.png');
    // Tocar fora limpa a marcação: prévia igual ao cartão final.
    final cartao2 = tester.getRect(find.byType(CartaoNatalArte).first);
    await tester.tapAt(
      Offset(cartao2.center.dx, cartao2.top + cartao2.height * .04),
    );
    await tester.pumpAndSettle();
    await capturar('23-previa-limpa.png');
    // Tocar no título mostra a marcação só nele.
    await tester.tapAt(
      Offset(cartao2.center.dx, cartao2.top + cartao2.height * .24),
    );
    await tester.pumpAndSettle();
    await capturar('24-bloco-selecionado.png');
    // Barrinha da sombra do texto na página Texto, no máximo.
    await tester.tap(find.text('Texto').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sombra do texto'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider).at(2), const Offset(220, 0));
    await tester.pumpAndSettle();
    await capturar('25-sombra-texto.png');
    // Elementos soltos: adicionar sino e anjo, arrastar um,
    // marcação só no selecionado; depois prévia limpa com
    // vários elementos, texto por cima de todos.
    await tester.tap(find.text('Elementos'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sino'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sino'));
    await tester.pumpAndSettle();
    final alca = tester.getRect(find.byKey(const Key('alca-elemento')));
    await tester.dragFrom(alca.center, const Offset(-95, -55));
    await tester.pumpAndSettle();
    await capturar('29-elemento-selecionado.png');
    await tester.ensureVisible(find.text('Anjo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anjo'));
    await tester.pumpAndSettle();
    final alcaAnjo = tester.getRect(find.byKey(const Key('alca-elemento')));
    await tester.dragFrom(alcaAnjo.center, const Offset(95, 35));
    await tester.pumpAndSettle();
    final cartao3 = tester.getRect(find.byType(CartaoNatalArte).first);
    await tester.tapAt(
      Offset(
        cartao3.left + cartao3.width * .04,
        cartao3.top + cartao3.height * .04,
      ),
    );
    await tester.pumpAndSettle();
    await capturar('30-elementos-soltos.png');
  });
}
