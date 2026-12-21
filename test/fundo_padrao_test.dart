// Fundo padrão de todas as páginas (Cainã, 2026-12-21): a
// mesma caverna preta/escura de Minhas intenções em todo o
// app, sem o roxo do tempo litúrgico nas laterais dos Cantos
// e sem cor própria de página tingindo o fundo.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/theme.dart';

void main() {
  testWidgets('fundo igual sob paleta roxa e dourada, com corCeu '
      'diferente', (tester) async {
    Future<List<int>> capturar({
      required PaletaLiturgica paleta,
      required Color corCeu,
    }) async {
      final chave = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: TemaLiturgicoScope(
            paleta: paleta,
            child: RepaintBoundary(
              key: chave,
              child: FundoShema(corCeu: corCeu, child: const SizedBox.expand()),
            ),
          ),
        ),
      );
      // Fundo agora é imagem (caverna do story, aprovado pelo
      // Cainã): esperar o asset carregar antes de capturar,
      // senão a primeira captura sai sem a imagem.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      final fronteira =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final imagem = await fronteira.toImage(pixelRatio: 0.25);
        final dados = await imagem.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        return dados!.buffer.asUint8List().toList();
      });
      return bytes!;
    }

    final cantosNoAdvento = await capturar(
      paleta: PaletaLiturgica.roxa,
      corCeu: ShemaColors.pastelAzul,
    );
    final intencoes = await capturar(
      paleta: PaletaLiturgica.dourada,
      corCeu: ShemaColors.pastelVinho,
    );
    expect(cantosNoAdvento, intencoes);
  });
}
