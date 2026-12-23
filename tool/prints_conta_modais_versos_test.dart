// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shema/cantos_caminho.dart';
import 'package:shema/conta_dabar.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/screens.dart';
import 'package:shema/oracoes.dart';
import 'package:shema/store.dart';
import 'package:shema/voz_leitura.dart';
import 'package:shema/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      '/home/hatch/workspace/shema/assets/fontes/NotoSerif-Bold.ttf',
      '/home/hatch/workspace/shema/assets/fontes/NotoSerif-BoldItalic.ttf',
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

class _VozPrint implements VozLeitura {
  int paradas = 0;
  @override
  Future<List<VozDoAparelho>> vozes() async => const [];
  @override
  Future<ResultadoVoz> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String vozAparelho = '',
    String? oracaoId,
  }) async => ResultadoVoz.falando;
  @override
  Future<void> parar() async => paradas++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);
  testWidgets('prints conta modais versos', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory(
      '/home/hatch/workspace/shema-apk/prints-conta-modais-versos',
    )..createSync(recursive: true);
    final base = Directory.systemTemp.createTempSync('shema-prints-conta');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> foto(String nome) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() async {
        final f = tester.renderObject<RenderRepaintBoundary>(
          find.byType(RepaintBoundary).first,
        );
        final im = await f.toImage(pixelRatio: 2);
        final b = await im.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/$nome').writeAsBytesSync(b!.buffer.asUint8List());
      });
    }

    Widget moldura(Widget home) => RepaintBoundary(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: shemaTheme(),
        home: home,
      ),
    );

    // 01 conta na entrada (criar, login único)
    await tester.pumpWidget(moldura(ContaDabarScreen(aoEntrar: () {})));
    await foto('01-criar-conta-entrada.png');
    await tester.tap(find.text('Já tenho conta'));
    await tester.pump();
    await foto('02-entrar-conta.png');

    // 03 versos estilizados em cards, refrão delimitado
    const canto = CantoCaminho(
      nome: 'A cordeira de Deus',
      etapa: 'Pré-catecumenato',
      cor: 'Branco',
    );
    const digital = FichaDigital(
      titulo: 'A CORDEIRA DE DEUS',
      referencia: 'Mateus 1, 18ss; 2, 13s.18',
      colunas: [
        [
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(
                texto: 'Era a Virgem Maria prometida de José,',
                acordes: [AcordeDigital(texto: 'Mi-')],
              ),
              LinhaDigital(texto: 'quando antes de viverem juntos,'),
              LinhaDigital(texto: 'encontrou-se grávida'),
              LinhaDigital(
                texto: 'por obra do Espírito Santo.',
                acordes: [AcordeDigital(texto: 'Si7', posicao: .6)],
              ),
            ],
          ),
          BlocoDigital(
            indicacao: 'A.',
            linhas: [
              LinhaDigital(texto: 'QUE AMARGA É A ÁGUA, MARIA!'),
              LinhaDigital(texto: 'CORDEIRA DE DEUS, HUMILDE CORDEIRA'),
              LinhaDigital(texto: 'QUE NÃO RESISTIS AO MAL.'),
              LinhaDigital(texto: 'MÃE DE JESUS E MÃE NOSSA,'),
              LinhaDigital(texto: 'ROGAI POR NÓS, ROGAI POR NÓS.'),
            ],
          ),
          BlocoDigital(
            indicacao: 'S.',
            linhas: [
              LinhaDigital(texto: 'E Maria deu à luz o seu filho,'),
              LinhaDigital(texto: 'envolveu-o em faixas'),
              LinhaDigital(
                texto: 'porque não havia lugar para eles na hospedaria.',
              ),
            ],
          ),
        ],
      ],
    );
    await tester.runAsync(() async {
      final fotoFicha = img.Image(width: 800, height: 1000);
      img.fill(fotoFicha, color: img.ColorRgb8(245, 240, 225));
      await guardarFicha(
        canto.nome,
        Uint8List.fromList(img.encodeJpg(fotoFicha)),
        transcricaoDaFichaDigital(digital),
        base,
        digital,
      );
      await tester.pumpWidget(
        moldura(FichaCantoScreen(canto: canto, base: base)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump();
    await tester.tap(find.text('Transcrita'));
    await foto('03-versos-cards-refrao.png');
    // 04 corrigir frase nos versos
    await tester.tap(find.text('Corrigir frase'));
    await tester.pumpAndSettle();
    await foto('04-corrigir-frase-versos.png');
    await tester.tap(find.byIcon(Icons.arrow_back).last);
    await tester.pumpAndSettle();
    // 05 corrigir frase na digital
    await tester.tap(find.text('Digital'));
    await tester.pump();
    await foto('05-digital-botao-corrigir.png');
    await tester.tap(find.text('Corrigir frase'));
    await tester.pumpAndSettle();
    await foto('06-corrigir-frase-digital.png');
    await tester.tap(find.byIcon(Icons.arrow_back).last);
    await tester.pumpAndSettle();

    // Lista de cantos com botão flutuante de escanear qualquer
    // ficha; reconhece o canto e cai na página certa, com as
    // três versões e as configurações na engrenagem.
    Future<void> esperar(String texto) async {
      for (var i = 0; i < 40 && find.text(texto).evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)),
        );
        await tester.pump();
      }
    }

    await tester.pumpWidget(
      moldura(
        CantosScreen(
          store: ShemaStore(),
          baseFicha: base,
          seletorFotoFicha: (_) async => Uint8List.fromList(
            img.encodeJpg(
              img.fill(
                img.Image(width: 800, height: 1000),
                color: img.ColorRgb8(245, 240, 225),
              ),
            ),
          ),
          reconstrutorIa: (_, {aoStatus}) async => ResultadoIaFicha(
            digital: digital,
            poema: transcricaoDaFichaDigital(digital),
          ),
        ),
      ),
    );
    await tester.pump();
    await foto('07-lista-cantos-escanear.png');
    await tester.tap(find.bySemanticsLabel('Escanear ficha'));
    await tester.pumpAndSettle();
    await foto('08-escanear-qualquer.png');
    await tester.tap(find.text('Galeria'));
    await esperar('Tratar a ficha');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tratar a ficha'));
    await esperar('Reconstruir e reconhecer');
    await tester.pumpAndSettle();
    await foto('09-ficha-tratada.png');
    await tester.tap(find.text('Reconstruir e reconhecer'));
    await esperar('Canto reconhecido');
    await tester.pumpAndSettle();
    await foto('10-canto-reconhecido.png');
    await tester.tap(find.text('Salvar na página do canto'));
    await esperar('Escaneada');
    await tester.pumpAndSettle();
    await foto('11-canto-escaneada.png');
    await tester.tap(find.text('Digital'));
    await foto('12-canto-digital.png');
    await tester.tap(find.text('Transcrita'));
    await foto('13-canto-transcrita.png');
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await foto('14-canto-configuracoes.png');
    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();

    // 15 modal de confirmação no padrão novo
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      moldura(
        Builder(
          builder: (context) => Scaffold(
            body: FundoShema(
              child: Center(
                child: BotaoPrincipal(
                  texto: 'Excluir',
                  altura: 56,
                  cor: ShemaColors.tijolo,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => ModalDabar(
                      titulo: 'Excluir esta preparação?',
                      icone: Icons.delete_outline,
                      corIcone: ShemaColors.tijolo,
                      conteudo: const Text(
                        'Ela e tudo o que foi preparado nela serão '
                        'apagados deste celular. Não dá para desfazer.',
                        textAlign: TextAlign.justify,
                        style: TextStyle(fontSize: 15.5, height: 1.45),
                      ),
                      acoes: [
                        BotaoPrincipal(
                          texto: 'Excluir',
                          icone: Icons.delete_outline,
                          altura: 54,
                          cor: ShemaColors.tijolo,
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: BotaoModalTexto(
                            texto: 'Voltar',
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Excluir').first);
    await tester.pumpAndSettle();
    await foto('15-modal-confirmacao.png');
    // Vozes só no perfil: Serena feminina profunda e Forte
    // masculina profunda; ouvir, parar; terço sem configurar voz.
    final vozPrint = _VozPrint();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      moldura(VozesScreen(store: ShemaStore(), voz: vozPrint)),
    );
    await tester.pump();
    await foto('16-vozes-perfil.png');
    await tester.tap(find.text('Ouvir Ave Maria'));
    await tester.pump();
    await foto('17-vozes-parar.png');
    await tester.tap(find.text('Parar'));
    await tester.pump();
    expect(vozPrint.paradas, greaterThan(0));
    expect(find.text('Ouvir Ave Maria'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      moldura(
        TercoInicioScreen(
          store: ShemaStore(),
          agora: DateTime(2026, 12, 21),
          voz: vozPrint,
        ),
      ),
    );
    await tester.pump();
    await foto('18-terco-sem-configurar-voz.png');
    expect(find.text('Serena'), findsNothing);
    expect(find.text('Forte'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
