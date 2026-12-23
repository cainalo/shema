import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shema/oracoes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('as 20 pinturas dos mistérios existem e decodificam', () async {
    for (final conjunto in ConjuntoMisterios.values) {
      for (var d = 1; d <= 5; d++) {
        final caminho = 'assets/misterios_b64/${conjunto.id}-$d.webp.b64';
        final b64 = await rootBundle.loadString(caminho);
        final bytes = base64Decode(b64.replaceAll(RegExp(r'\s'), ''));
        expect(bytes.length, greaterThan(10000), reason: caminho);
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        expect(frame.image.width, greaterThan(300), reason: caminho);
        expect(frame.image.height, greaterThan(300), reason: caminho);
        frame.image.dispose();
        codec.dispose();
      }
    }
  });
}
