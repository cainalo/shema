import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_acordes_gramatica.dart';

void main() {
  group('grafias reais do conjunto dourado (15 fichas, 591 acordes)', () {
    // Todas as grafias distintas das Digitais aprovadas em
    // assets/fichas_b64: a gramática tem de aceitar todas,
    // sem corrigir nada e com confiança alta.
    const grafias = [
      'Mi',
      'Re-',
      'La-',
      'Fa',
      'Mi-',
      'Do',
      'La7',
      'Mi7',
      'Si7',
      'La',
      'Sib',
      'Sol',
      'Sol-',
      'Mi7*',
      '[La- 6]',
      'Re- 9',
      'Fa maj 7',
      'Sol 7',
    ];
    for (final grafia in grafias) {
      test('aceita "$grafia" como está', () {
        final lido = interpretarAcordeOcr(grafia, isolado: true);
        expect(lido, isNotNull);
        expect(lido!.texto, grafia);
        expect(lido.confianca, ConfiancaAcorde.alta);
        expect(lido.correcoes, isEmpty);
      });
    }
  });

  group('formas gerais da ficha', () {
    test('acidentes, baixo, dim, sus e extensões', () {
      for (final grafia in [
        'Do#',
        'Fa#7',
        'Sib7',
        'Mib',
        'Do/Sol',
        'La-/Mi',
        'Si dim',
        'Re sus4',
        'Sol9',
        'La-11',
        'Re-13',
        'Fa maj7',
        'Lá-',
        'Ré-',
        'Dó',
        'Fá#',
      ]) {
        final lido = interpretarAcordeOcr(grafia, isolado: true);
        expect(lido?.texto, grafia, reason: grafia);
      }
    });

    test('caixa da raiz é canonizada sem baixar a confiança', () {
      expect(interpretarAcordeOcr('mi-')?.texto, 'Mi-');
      expect(interpretarAcordeOcr('LA7')?.texto, 'La7');
      expect(interpretarAcordeOcr('sol-')?.texto, 'Sol-');
      expect(interpretarAcordeOcr('mi-')?.confianca, ConfiancaAcorde.alta);
    });
  });

  group('confusões de OCR corrigidas', () {
    test('dígito no lugar de letra na raiz, marcado p/ revisão', () {
      final mi = interpretarAcordeOcr('M1-');
      expect(mi?.texto, 'Mi-');
      expect(mi?.precisaRevisao, isTrue);
      expect(interpretarAcordeOcr('S1b7')?.texto, 'Sib7');
      expect(interpretarAcordeOcr('D0', isolado: true)?.texto, 'Do');
      expect(interpretarAcordeOcr('S0l-')?.texto, 'Sol-');
    });

    test('símbolos equivalentes viram #/b/-', () {
      expect(interpretarAcordeOcr('Si♭7')?.texto, 'Sib7');
      expect(interpretarAcordeOcr('Fa♯')?.texto, 'Fa#');
      expect(interpretarAcordeOcr('La—')?.texto, 'La-');
      expect(interpretarAcordeOcr('Mi–7')?.texto, 'Mi-7');
    });

    test('hífen do menor lido como ~ ou _', () {
      final lido = interpretarAcordeOcr('La~');
      expect(lido?.texto, 'La-');
      expect(lido?.precisaRevisao, isTrue);
    });

    test('"rn" no lugar do "m" do sufixo', () {
      expect(interpretarAcordeOcr('Fa rnaj7')?.texto, 'Fa maj7');
      expect(interpretarAcordeOcr('Si dirn')?.texto, 'Si dim');
    });

    test('Si6 sugere Sib, mas só com revisão (é ambíguo)', () {
      final lido = interpretarAcordeOcr('Si6');
      expect(lido?.texto, 'Sib');
      expect(lido?.precisaRevisao, isTrue);
      expect(lido?.correcoes.join(), contains('bemol'));
    });
  });

  group('o que não é acorde volta null', () {
    test('palavras do verso', () {
      for (final palavra in [
        'Senhor',
        'Mim',
        'Dom',
        'Sim',
        'casa',
        'amado',
        'Deus',
        'ressuscitou',
        '',
      ]) {
        expect(
          interpretarAcordeOcr(palavra, isolado: true),
          isNull,
          reason: palavra,
        );
      }
    });

    test('solfejo nu no meio do verso não é acorde', () {
      expect(interpretarAcordeOcr('La'), isNull);
      expect(interpretarAcordeOcr('Sol'), isNull);
      expect(interpretarAcordeOcr('Mi'), isNull);
      // Isolado na faixa de acordes, é.
      expect(interpretarAcordeOcr('La', isolado: true)?.texto, 'La');
      // Com sufixo, é acorde em qualquer contexto.
      expect(interpretarAcordeOcr('La-')?.texto, 'La-');
      expect(interpretarAcordeOcr('Sib')?.texto, 'Sib');
    });

    test('acorde musicalmente impossível', () {
      for (final impossivel in ['Mi8', 'Do##', 'Re--', 'La10', 'Si3']) {
        expect(
          interpretarAcordeOcr(impossivel, isolado: true),
          isNull,
          reason: impossivel,
        );
      }
    });
  });
}
