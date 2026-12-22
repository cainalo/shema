// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints da montagem da arte: marfim com canto branco, painel com
// estilos/fundos/formato e arte inteira em tela cheia (fora da
// suíte padrão).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/roteiro_arte.dart';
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

const _roteiro = RoteiroCelebracao(
  titulo: 'Celebração do teminha',
  tema: 'A raiz de Jessé',
  dataHora: null,
  linhas: [
    LinhaRoteiro('Monição ambiental', 'Ana'),
    LinhaRoteiro('Canto de entrada', 'Ressuscitou · Pedro', 'canto', 'Branco'),
    LinhaRoteiro('Monição da 1ª leitura', 'Maria'),
    LinhaRoteiro('1ª leitura', 'Is 11,1-10 · Cainã', 'leitura'),
    LinhaRoteiro('Canto de resposta', 'Débora · Ana', 'canto-resposta', 'Azul'),
    LinhaRoteiro('Monição da 2ª leitura', 'Pedro'),
    LinhaRoteiro('2ª leitura', 'Rm 15,4-9 · Maria', 'leitura'),
    LinhaRoteiro(
      'Canto de resposta',
      'Amém, amém, amém · Todos',
      'canto-resposta',
      'Amarelo',
    ),
    LinhaRoteiro('Monição do Evangelho', 'Ana'),
    LinhaRoteiro('Evangelho', 'Mt 3,1-12 · José', 'evangelho'),
    LinhaRoteiro('Canto final', 'Ressuscitou · Todos', 'canto', 'Branco'),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints montagem da arte', (tester) async {
    Future<void> foto(String nome) async {
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
      );
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '/home/hatch/workspace/shema-apk/prints-arte-montagem/$nome.png',
        ),
      );
    }

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final marfim = estilosArte.firstWhere((e) => e.nome == 'Marfim');

    // 1) Marfim: canto branco branco de verdade, card geral tingido.
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: ArteRoteiro(roteiro: _roteiro, estilo: marfim),
        ),
      ),
    );
    await foto('01-marfim-canto-branco');

    // 2) Página com o painel Montar arte aberto sobre a arte.
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: const ArteRoteiroScreen(roteiro: _roteiro),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Montar arte'));
    await tester.pumpAndSettle();
    await foto('02-painel-montar-arte');

    // 3) Escolhe marfim + fundo Preparação no painel.
    await tester.tap(find.text('Marfim'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preparação'));
    await tester.pumpAndSettle();
    await foto('03-marfim-fundo-preparacao');

    // 4) Fecha o painel e toca na arte: arte inteira em tela cheia.
    await tester.tap(find.text('Montar arte'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ArteRoteiro));
    await tester.pumpAndSettle();
    await foto('04-arte-inteira');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    // 5) Painel com a seção TEXTURA.
    await tester.tap(find.text('Montar arte'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('TEXTURA'));
    await tester.pumpAndSettle();
    await foto('05-painel-textura');

    // 6) Marfim com textura de mármore.
    TexturaArte textura(String nome) =>
        texturasArte.firstWhere((t) => t.nome == nome);
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: ArteRoteiro(
            roteiro: _roteiro,
            estilo: marfim,
            textura: textura('Mármore'),
          ),
        ),
      ),
    );
    await foto('06-marfim-marmore');

    // 7) Dourado com textura de cruzes.
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          body: ArteRoteiro(
            roteiro: _roteiro,
            estilo: estilosArte.first,
            textura: textura('Cruzes'),
          ),
        ),
      ),
    );
    await foto('07-dourado-cruzes');

    // 8) Amostra de todas as texturas para escolher.
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          backgroundColor: ShemaColors.noite,
          body: Padding(
            padding: const EdgeInsets.all(14),
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
              children: [
                for (final t in texturasArte.skip(1))
                  Column(
                    children: [
                      Expanded(
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: marfim.fundo,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: TexturaFundoArte(textura: t, estilo: marfim),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t.nome,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: ShemaColors.marfim,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await foto('08-amostra-texturas');

    // 9) Painel com a seção ÉPOCA DO ANO (selo "agora" no Advento).
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: const ArteRoteiroScreen(roteiro: _roteiro),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Montar arte'));
    await tester.pumpAndSettle();
    await foto('09-painel-epoca-ano');

    // 10) Arte no tema Advento e 11) no tema Natal.
    TemaEpocaArte temaEpoca(String nome) =>
        temasEpocaArte.firstWhere((t) => t.nome == nome);
    for (final (nome, arquivo) in [
      ('Advento', '10-tema-advento'),
      ('Natal', '11-tema-natal'),
    ]) {
      final tema = temaEpoca(nome);
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: Scaffold(
            body: ArteRoteiro(
              roteiro: _roteiro,
              estilo: tema.estiloArte,
              temaEpoca: tema,
            ),
          ),
        ),
      );
      await foto(arquivo);
    }

    // 12) Amostra de todos os temas da época para escolher.
    await tester.pumpWidget(
      MaterialApp(
        theme: shemaTheme(),
        home: Scaffold(
          backgroundColor: ShemaColors.noite,
          body: Padding(
            padding: const EdgeInsets.all(14),
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
              children: [
                for (final tema in temasEpocaArte)
                  Column(
                    children: [
                      Expanded(
                        child: ArteRoteiro(
                          roteiro: const RoteiroCelebracao(
                            titulo: 'Celebração',
                            tema: 'A raiz de Jessé',
                            dataHora: null,
                            linhas: [
                              LinhaRoteiro('Monição ambiental', 'Ana'),
                              LinhaRoteiro(
                                'Canto de entrada',
                                'Ressuscitou',
                                'canto',
                                'Branco',
                              ),
                              LinhaRoteiro('Evangelho', 'Mt 3,1-12'),
                              LinhaRoteiro('Canto final', 'Todos'),
                            ],
                          ),
                          estilo: tema.estiloArte,
                          temaEpoca: tema,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tema.nome,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: ShemaColors.marfim,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await foto('12-amostra-temas-epoca');
  });
}
