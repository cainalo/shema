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

    test('Oleiro e Faroleira com os quatro acessórios reais', () {
      for (final id in ['oleiro', 'faroleira']) {
        expect(personagensAvatar.map((p) => p.$1), contains(id));
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
        for (final acc in ['terco', 'vela', 'livro', 'violao']) {
          final arquivo = File(caminhoAvatar(id, acc));
          expect(arquivo.existsSync(), isTrue, reason: '$id-$acc');
          expect(arquivo.lengthSync(), greaterThan(20000), reason: '$id-$acc');
        }
      }
    });

    test('Ferreiro e Hortelã com os quatro acessórios reais', () {
      for (final id in ['ferreiro', 'hortela']) {
        expect(personagensAvatar.map((p) => p.$1), contains(id));
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
        for (final acc in ['terco', 'vela', 'livro', 'violao']) {
          final arquivo = File(caminhoAvatar(id, acc));
          expect(arquivo.existsSync(), isTrue, reason: '$id-$acc');
          expect(arquivo.lengthSync(), greaterThan(20000), reason: '$id-$acc');
        }
      }
    });

    test('Padeiro e Apicultora com os quatro acessórios reais', () {
      for (final id in ['padeiro', 'apicultora']) {
        expect(personagensAvatar.map((p) => p.$1), contains(id));
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
        for (final acc in ['terco', 'vela', 'livro', 'violao']) {
          final arquivo = File(caminhoAvatar(id, acc));
          expect(arquivo.existsSync(), isTrue, reason: '$id-$acc');
          expect(arquivo.lengthSync(), greaterThan(20000), reason: '$id-$acc');
        }
      }
    });

    test('Lenhador e Costureira com os quatro acessórios reais', () {
      for (final id in ['lenhador', 'costureira']) {
        expect(personagensAvatar.map((p) => p.$1), contains(id));
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
        for (final acc in ['terco', 'vela', 'livro', 'violao']) {
          final arquivo = File(caminhoAvatar(id, acc));
          expect(arquivo.existsSync(), isTrue, reason: '$id-$acc');
          expect(arquivo.lengthSync(), greaterThan(20000), reason: '$id-$acc');
        }
      }
    });

    test('Moleiro e Marinheira com os quatro acessórios reais', () {
      for (final id in ['moleiro', 'marinheira']) {
        expect(personagensAvatar.map((p) => p.$1), contains(id));
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
        for (final acc in ['terco', 'vela', 'livro', 'violao']) {
          final arquivo = File(caminhoAvatar(id, acc));
          expect(arquivo.existsSync(), isTrue, reason: '$id-$acc');
          expect(arquivo.lengthSync(), greaterThan(20000), reason: '$id-$acc');
        }
      }
    });

    test('Vidreiro e Rendeira com os quatro acessórios reais', () {
      for (final id in ['vidreiro', 'rendeira']) {
        expect(personagensAvatar.map((p) => p.$1), contains(id));
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
        for (final acc in ['terco', 'vela', 'livro', 'violao']) {
          final arquivo = File(caminhoAvatar(id, acc));
          expect(arquivo.existsSync(), isTrue, reason: '$id-$acc');
          expect(arquivo.lengthSync(), greaterThan(20000), reason: '$id-$acc');
        }
      }
      expect(personagensAvatar.length, 32);
    });

    test('catálogos cresceram sem id repetido', () {
      expect(coresAvatar.length, greaterThanOrEqualTo(24));
      expect(moldurasAvatar.length, greaterThanOrEqualTo(25));
      expect(formatosAvatar.length, greaterThanOrEqualTo(19));
      expect(resplendoresAvatar.length, greaterThanOrEqualTo(21));
      for (final lista in [
        personagensAvatar,
        acessoriosAvatar,
        moldurasAvatar,
        formatosAvatar,
        resplendoresAvatar,
      ]) {
        final ids = lista.map((e) => e.$1).toList();
        expect(ids.toSet().length, ids.length, reason: '$ids');
      }
      // Todo resplendor com degradê tem cores; nenhum é o único sem.
      for (final (id, _) in resplendoresAvatar) {
        if (id == 'nenhum') {
          expect(coresResplendorAvatar.containsKey(id), isFalse);
        } else {
          expect(coresResplendorAvatar[id]!.length, 2, reason: id);
        }
      }
    });

    test('formato, resplendor e fundo da imagem viajam no código', () {
      const estilo = EstiloAvatar(
        personagem: 'semeadora',
        acessorio: 'violao',
        moldura: 'chamas',
        formato: 'escudo',
        resplendor: 'aurora',
        fundoImagem: 'azul',
      );
      final volta = EstiloAvatar.decodificar(estilo.codificar());
      expect(volta.personagem, 'semeadora');
      expect(volta.acessorio, 'violao');
      expect(volta.moldura, 'chamas');
      expect(volta.formato, 'escudo');
      expect(volta.resplendor, 'aurora');
      expect(volta.fundoImagem, 'azul');
      // Código antigo, sem 'fi': resplendor preservado e fundo da
      // imagem no dourado de origem.
      final antigo = EstiloAvatar.decodificar(
        'v1|p=guardiao|c=0|a=nenhum|e=feliz|m=cruzes|pe=1|ca=0|ro=0|f=circulo|fu=noite',
      );
      expect(antigo.resplendor, 'noite');
      expect(antigo.fundoImagem, 'dourado');
      // Toda cor de fundo da imagem tem degradê próprio.
      expect(fundosImagemAvatar.length, greaterThanOrEqualTo(12));
      for (final (id, _) in fundosImagemAvatar) {
        expect(coresFundoImagemAvatar[id]!.length, 2, reason: id);
      }
    });

    test('código antigo e valores estranhos caem no padrão', () {
      final antigo = EstiloAvatar.decodificar('v1|p=vigia|c=3|a=terco|m=ouro');
      expect(antigo.formato, 'arco');
      expect(antigo.resplendor, 'nenhum');
      final estranho = EstiloAvatar.decodificar('v1|f=triangulo|fu=arco-iris');
      expect(estranho.formato, 'arco');
      expect(estranho.resplendor, 'nenhum');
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
