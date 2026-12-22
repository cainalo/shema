import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/avatar.dart';

void main() {
  group('expansão de avatares 2.25', () {
    test('Semeadora e Vigia com os quatro acessórios reais', () {
      for (final id in ['semeadora', 'vigia']) {
        expect(personagensAvatar.map((p) => p.$1), contains(id));
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
        for (final acc in ['terco', 'vela', 'livro', 'violao']) {
          final arquivo = File(caminhoAvatar(id, acc));
          expect(arquivo.existsSync(), isTrue, reason: '$id-$acc');
          expect(arquivo.lengthSync(), greaterThan(20000), reason: '$id-$acc');
        }
      }
    });

    test('catálogos cresceram sem id repetido', () {
      expect(coresAvatar.length, 12);
      expect(moldurasAvatar.length, 11);
      expect(formatosAvatar.length, 5);
      expect(fundosAvatar.length, 7);
      for (final lista in [
        personagensAvatar,
        acessoriosAvatar,
        moldurasAvatar,
        formatosAvatar,
        fundosAvatar,
      ]) {
        final ids = lista.map((e) => e.$1).toList();
        expect(ids.toSet().length, ids.length, reason: '$ids');
      }
      // Todo fundo com degradê tem cores; nenhum é o único sem.
      for (final (id, _) in fundosAvatar) {
        if (id == 'nenhum') {
          expect(coresFundoAvatar.containsKey(id), isFalse);
        } else {
          expect(coresFundoAvatar[id]!.length, 2, reason: id);
        }
      }
    });

    test('formato e fundo viajam no código e voltam', () {
      const estilo = EstiloAvatar(
        personagem: 'semeadora',
        acessorio: 'violao',
        moldura: 'chamas',
        formato: 'escudo',
        fundo: 'aurora',
      );
      final volta = EstiloAvatar.decodificar(estilo.codificar());
      expect(volta.personagem, 'semeadora');
      expect(volta.acessorio, 'violao');
      expect(volta.moldura, 'chamas');
      expect(volta.formato, 'escudo');
      expect(volta.fundo, 'aurora');
    });

    test('código antigo e valores estranhos caem no padrão', () {
      final antigo = EstiloAvatar.decodificar('v1|p=vigia|c=3|a=terco|m=ouro');
      expect(antigo.formato, 'arco');
      expect(antigo.fundo, 'nenhum');
      final estranho = EstiloAvatar.decodificar('v1|f=hexagono|fu=arco-iris');
      expect(estranho.formato, 'arco');
      expect(estranho.fundo, 'nenhum');
    });

    test('cada formato desenha dentro do quadrado', () {
      for (final (id, _) in formatosAvatar) {
        final caminho = caminhoFormatoAvatar(
          id,
          const Rect.fromLTWH(0, 0, 100, 100),
        );
        final limites = caminho.getBounds();
        expect(limites.left, greaterThanOrEqualTo(-0.5), reason: id);
        expect(limites.top, greaterThanOrEqualTo(-4.5), reason: id);
        expect(limites.right, lessThanOrEqualTo(100.5), reason: id);
        expect(limites.bottom, lessThanOrEqualTo(100.5), reason: id);
        expect(limites.width, greaterThan(80), reason: id);
      }
    });
  });
}
