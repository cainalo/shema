// Print da expansão de avatares 2.34.0 (rotina 2026-12-25):
// Oleiro e Faroleira com as molduras, formatos, resplendores e
// fundos novos.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/avatar.dart';

void main() {
  testWidgets('print avatares 2.34', (tester) async {
    tester.view.physicalSize = const Size(1080, 1350);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const estilos = [
      EstiloAvatar(personagem: 'oleiro'),
      EstiloAvatar(
        personagem: 'faroleira',
        acessorio: 'vela',
        moldura: 'ancoras',
        formato: 'oval',
        resplendor: 'natal',
        fundoImagem: 'esmeralda',
      ),
      EstiloAvatar(
        personagem: 'oleiro',
        acessorio: 'terco',
        moldura: 'palmas',
        formato: 'hexagono',
        resplendor: 'oliveira',
        fundoImagem: 'ametista',
        cor: 12,
      ),
      EstiloAvatar(
        personagem: 'faroleira',
        acessorio: 'violao',
        moldura: 'palmas',
        formato: 'arco',
        fundoImagem: 'azul',
        cor: 13,
      ),
      EstiloAvatar(personagem: 'oleiro', acessorio: 'livro', formato: 'oval'),
      EstiloAvatar(
        personagem: 'faroleira',
        acessorio: 'terco',
        moldura: 'ancoras',
        formato: 'hexagono',
        resplendor: 'natal',
      ),
    ];
    final chave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFF17171A),
          body: RepaintBoundary(
            key: chave,
            child: GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.all(24),
              mainAxisSpacing: 24,
              crossAxisSpacing: 24,
              children: [
                for (final e in estilos)
                  Center(child: AvatarJogador(estilo: e, tamanho: 300)),
              ],
            ),
          ),
        ),
      ),
    );
    // Deixa as imagens embutidas decodificarem.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    final fronteira =
        chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final imagem = await tester.runAsync(
      () => fronteira.toImage(pixelRatio: 1),
    );
    final bytes = await tester.runAsync(
      () => imagem!.toByteData(format: ui.ImageByteFormat.png),
    );
    final dir = Directory('/home/hatch/workspace/dabar-avatares-2026-12-25');
    File(
      '${dir.path}/print-avatares-2340.png',
    ).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
