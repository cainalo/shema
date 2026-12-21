import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/avatar.dart';
import 'package:shema/oracoes.dart';
import 'package:shema/voz_leitura.dart';

void main() {
  group('avatares vivos', () {
    test('oito avatares gerados embutidos', () {
      expect(personagensAvatar.length, 8);
      for (final (id, _) in personagensAvatar) {
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
      }
    });

    test('personagem antigo vira avatar vivo próximo', () {
      expect(personagemVivo('cordeiro'), 'guardiao');
      expect(personagemVivo('pomba'), 'anjo');
      expect(EstiloAvatar.decodificar('v1|p=sol').personagem, 'salmista');
      expect(
        EstiloAvatar.decodificar('v1|p=desconhecido').personagem,
        'peregrina',
      );
    });
  });

  group('vozes gravadas', () {
    test('serena e forte têm as 12 orações gravadas em português', () {
      for (final perfil in perfisVoz.where(
        (p) => perfisComVozGravada.contains(p.id),
      )) {
        for (final oracao in oracoesConhecidas.where(
          (o) => oracoesComVozGravada.contains(o.id),
        )) {
          final caminho = caminhoVozGravada(
            perfil: perfil,
            idioma: IdiomaOracao.portugues,
            oracaoId: oracao.id,
          );
          expect(caminho, isNotNull);
          expect(File('assets/$caminho').existsSync(), isTrue, reason: caminho);
        }
      }
    });

    test('oração sem gravação usa a voz do aparelho', () {
      for (final id in ['imaculada', 'providencia-santissima']) {
        expect(
          caminhoVozGravada(
            perfil: perfilVozPorId('serena'),
            idioma: IdiomaOracao.portugues,
            oracaoId: id,
          ),
          isNull,
          reason: id,
        );
      }
    });

    test('latim usa a voz do aparelho', () {
      expect(
        caminhoVozGravada(
          perfil: perfilVozPorId('serena'),
          idioma: IdiomaOracao.latim,
          oracaoId: 'ave-maria',
        ),
        isNull,
      );
    });

    test('passos do terço apontam para a oração gravada', () {
      final passos = passosDoTerco(ConjuntoMisterios.gozosos);
      expect(
        passos.where((p) => p.oracaoId == 'ave-maria').length,
        greaterThanOrEqualTo(50),
      );
      expect(passos.first.oracaoId, 'sinal-da-cruz');
    });
  });
}
