// ignore_for_file: invalid_use_of_visible_for_testing_member
// Prints da arte do roteiro refeita (fora da suíte padrão).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/models.dart';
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

Preparacao _teminha() {
  final p = Preparacao.teminha(
    id: 't',
    nome: 'Teminha',
    tema: 'A raiz de Jessé',
    membros: ['Cainã', 'Ana', 'Pedro', 'Maria'],
  );
  p.responsavelComunidade = 'José';
  final c = p.celebracoes.single;
  c.dataHora = DateTime(2026, 12, 19, 19, 30);
  c.partes[0].responsavel = 'Ana';
  c.partes[1].canto = 'Vem, Espírito Santo';
  c.partes[1].responsavel = 'Pedro';
  c.partes[2].responsavel = 'Maria';
  c.partes[3].responsavel = 'Cainã';
  c.partes[3].referencia = 'Is 11,1-10';
  c.partes[4].canto = 'Naquele dia, a raiz de Jessé';
  c.partes[5].responsavel = 'Ana';
  c.partes[6].responsavel = 'Pedro';
  c.partes[6].referencia = 'Rm 15,4-9';
  c.partes[7].canto = 'Bendito seja Deus';
  c.partes[8].responsavel = 'Maria';
  c.partes[9].responsavel = 'Cainã';
  c.partes[9].referencia = 'Mt 3,1-12';
  c.partes[10].canto = 'Aleluia! Já chegou o reino';
  c.partes[11].responsavel = 'Ana';
  c.partes[12].responsavel = 'José';
  c.partes[12].referencia = 'Lc 1,5-25';
  c.partes[13].canto = 'Ressuscitou';
  return p;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fontes);

  testWidgets('prints arte do roteiro', (tester) async {
    final p = _teminha();
    final roteiro = roteiroDaCelebracao(p, p.celebracoes.single);

    Future<void> foto(Widget tela, String nome, Size tamanho) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(MaterialApp(theme: shemaTheme(), home: tela));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 800)),
      );
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '/home/hatch/workspace/shema-apk/prints-arte/$nome.png',
        ),
      );
    }

    // A arte como imagem: tela inteira vertical.
    await foto(
      ArteRoteiro(roteiro: roteiro),
      '01-arte-teminha',
      const Size(450, 800),
    );
    // A página com botões.
    await foto(
      ArteRoteiroScreen(roteiro: roteiro),
      '02-pagina-arte',
      const Size(390, 844),
    );
    // Temão 1ª celebração, com monição do canto.
    final temao = Preparacao.temao(
      id: 'tm',
      nome: 'Temão',
      tema: 'O Bom Pastor',
      membros: ['Cainã', 'Ana'],
      leiturasPrimeira: 4,
    );
    temao.celebracoes[0].dataHora = DateTime(2026, 6, 6, 19, 30);
    for (final parte in temao.celebracoes[0].partes) {
      parte.responsavel = 'Ana';
      if (parte.categoria.contains('canto') &&
          !parte.categoria.contains('monicao')) {
        parte.canto = 'O Senhor é meu pastor';
      }
      if (parte.categoria == 'leitura') parte.referencia = 'Ez 34,11-16';
    }
    await foto(
      ArteRoteiro(roteiro: roteiroDaCelebracao(temao, temao.celebracoes[0])),
      '03-arte-temao',
      const Size(450, 900),
    );
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
