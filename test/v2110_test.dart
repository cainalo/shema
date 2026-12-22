import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/avatar.dart';
import 'package:shema/oracoes.dart';
import 'package:shema/voz_leitura.dart';

void main() {
  group('avatares vivos', () {
    test('dezoito avatares com acessórios reais embutidos', () {
      expect(personagensAvatar.length, 18);
      for (final (id, _) in personagensAvatar) {
        expect(File(caminhoAvatar(id)).existsSync(), isTrue, reason: id);
        for (final acc in ['terco', 'vela', 'livro', 'violao']) {
          expect(
            File(caminhoAvatar(id, acc)).existsSync(),
            isTrue,
            reason: '$id-$acc',
          );
        }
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
    test('um narrador só: tudo gravado, pt e latim, Serena e Forte', () {
      for (final perfil in perfisVoz) {
        for (final idioma in IdiomaOracao.values) {
          for (final id in oracoesComVozGravada) {
            final caminho = caminhoVozGravada(
              perfil: perfil,
              idioma: idioma,
              oracaoId: id,
            );
            expect(caminho, isNotNull, reason: '${perfil.id} $idioma $id');
            expect(
              File('assets/$caminho').existsSync(),
              isTrue,
              reason: caminho,
            );
            expect(
              File('assets/$caminho').lengthSync(),
              greaterThan(3000),
              reason: caminho,
            );
          }
        }
      }
      // Catálogo inteiro dentro das gravações, exceto as
      // orações da Rotina (2026-12-22), ainda sem gravação do
      // narrador: nelas o botão de ouvir não lê (um narrador
      // só, nunca a voz do aparelho) até serem gravadas.
      const pendentesRotina = {
        'angelus',
        'regina-caeli',
        'oferecimento-do-dia',
        'hora-da-misericordia',
        'exame-da-noite',
      };
      for (final oracao in oracoesConhecidas) {
        if (pendentesRotina.contains(oracao.id)) continue;
        expect(oracoesComVozGravada, contains(oracao.id));
      }
    });

    test('todo passo do terço tem gravação do narrador do perfil', () {
      for (final conjunto in ConjuntoMisterios.values) {
        final passos = passosDoTerco(
          conjunto,
          intencoes: const ['Pela minha família'],
        );
        for (final passo in passos) {
          expect(passo.oracaoId, isNotNull, reason: passo.titulo);
          expect(
            oracoesComVozGravada,
            contains(passo.oracaoId),
            reason: passo.titulo,
          );
        }
      }
    });

    test('sem gravação não cai na voz do aparelho', () {
      expect(
        caminhoVozGravada(
          perfil: perfilVozPorId('serena'),
          idioma: IdiomaOracao.portugues,
          oracaoId: null,
        ),
        isNull,
      );
      expect(
        caminhoVozGravada(
          perfil: perfilVozPorId('forte'),
          idioma: IdiomaOracao.latim,
          oracaoId: 'ave-maria',
        ),
        'audio/oracoes_b64/forte-latim-ave-maria.b64',
      );
    });
  });
}
