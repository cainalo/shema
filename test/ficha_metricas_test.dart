import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_metricas.dart';

MedicaoFicha medir({
  String tituloLido = 'A CABANA DOS PASTORES',
  List<String> versosLidos = const [
    'Que me beijes com beijos de sua boca!',
    'Melhores que o vinho são teus amores;',
  ],
  List<AcordeMedicao> acordesLidos = const [
    AcordeMedicao(texto: 'Re-', verso: 0, posicao: 0),
    AcordeMedicao(texto: 'Sib', verso: 1, posicao: 0.05),
    AcordeMedicao(texto: 'La', verso: 1, posicao: 0.81),
  ],
}) => medirFicha(
  tituloGabarito: 'A CABANA DOS PASTORES',
  tituloLido: tituloLido,
  versosGabarito: const [
    'Que me beijes com beijos de sua boca!',
    'Melhores que o vinho são teus amores;',
  ],
  versosLidos: versosLidos,
  acordesGabarito: const [
    AcordeMedicao(texto: 'Re-', verso: 0, posicao: 0),
    AcordeMedicao(texto: 'Sib', verso: 1, posicao: 0.054),
    AcordeMedicao(texto: 'La', verso: 1, posicao: 0.811),
  ],
  acordesLidos: acordesLidos,
);

void main() {
  group('distanciaEdicao e taxaErroCaracteres', () {
    test('idêntico é zero, troca de acento é um erro', () {
      expect(distanciaEdicao('amores', 'amores'), 0);
      expect(distanciaEdicao('são', 'sao'), 1);
      expect(taxaErroCaracteres('são teus', 'sao teus'), closeTo(1 / 8, 1e-9));
    });

    test('espaço repetido não conta como erro', () {
      expect(taxaErroCaracteres('a  b\n c', 'a b c'), 0);
    });
  });

  group('medirFicha', () {
    test('leitura perfeita acerta tudo', () {
      final m = medir();
      expect(m.tituloCerto, isTrue);
      expect(m.fracaoCaracteresCertos, 1);
      expect(m.versosExatos, 2);
      expect(m.versosPerdidos, 0);
      expect(m.versosInventados, 0);
      expect(m.acordesCertos, 3);
      expect(m.acordesPosicaoCerta, 3);
      expect(m.erroPosicaoMedio, lessThan(0.01));
    });

    test('erro de OCR num verso conta caractere, não perde o verso', () {
      final m = medir(
        versosLidos: const [
          'Que me beijes com beijos de sua boca!',
          'Melhores que o vinho sao teus amores;',
        ],
      );
      expect(m.versosExatos, 1);
      expect(m.versosPerdidos, 0);
      expect(m.errosCaracteres, 1);
      expect(m.fracaoCaracteresCertos, greaterThan(0.98));
    });

    test('verso perdido e verso inventado são contados', () {
      final m = medir(
        versosLidos: const [
          'Que me beijes com beijos de sua boca!',
          'Uma linha que não existe na ficha',
        ],
      );
      expect(m.versosPerdidos, 1);
      expect(m.versosInventados, 1);
      expect(m.temLinhaInventadaOuPerdida, isTrue);
    });

    test('acorde no verso errado ou deslocado não conta como certo', () {
      final m = medir(
        acordesLidos: const [
          AcordeMedicao(texto: 'Ré-', verso: 0, posicao: 0),
          AcordeMedicao(texto: 'Sib', verso: 0, posicao: 0.05),
          AcordeMedicao(texto: 'La', verso: 1, posicao: 0.5),
        ],
      );
      // Ré- casa com Re- (acento não distingue); Sib está no
      // verso errado; La está certo mas fora da posição.
      expect(m.acordesCertos, 2);
      expect(m.acordesPosicaoCerta, 1);
      expect(m.fracaoAcordesPosicaoCerta, closeTo(1 / 3, 1e-9));
    });

    test('título diferente é título errado', () {
      expect(medir(tituloLido: 'A CABANA').tituloCerto, isFalse);
    });
  });

  group('faltasParaTrocarPadrao', () {
    test('poucas fichas já é falta, mesmo perfeitas', () {
      final faltas = faltasParaTrocarPadrao([medir(), medir()]);
      expect(faltas, hasLength(1));
      expect(faltas.single, contains('30'));
    });

    test('30 fichas perfeitas atingem o critério numérico', () {
      expect(faltasParaTrocarPadrao(List.filled(30, medir())), isEmpty);
    });

    test('acorde deslocado em toda ficha reprova nos 98%', () {
      final deslocada = medir(
        acordesLidos: const [
          AcordeMedicao(texto: 'Re-', verso: 0, posicao: 0.3),
          AcordeMedicao(texto: 'Sib', verso: 1, posicao: 0.05),
          AcordeMedicao(texto: 'La', verso: 1, posicao: 0.81),
        ],
      );
      final faltas = faltasParaTrocarPadrao(List.filled(30, deslocada));
      expect(faltas.single, contains('98%'));
    });
  });
}
