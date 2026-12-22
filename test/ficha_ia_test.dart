import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/ficha_canto.dart';
import 'package:shema/ficha_ia.dart';

void main() {
  test('config padrão chama o Lovable publicado, não o Netlify sem chave', () {
    expect(ConfigIa.atual.pronta, isTrue);
    expect(
      ConfigIa.atual.endpoint,
      'https://shema-song-sheet-scribe.lovable.app/api/public/reconstruir',
    );
    expect(ConfigIa.atual.supabaseKey, startsWith('sb_publishable_'));
  });

  test('sheet da IA vira ficha com notas/S-A e poema sem notas', () {
    final r = resultadoIaDeEvento({
      'sheet': {
        'title': 'A CORDEIRA DE DEUS',
        'reference': 'Mateus 1, 18ss',
        'columns': [
          [
            {
              'role': 'S.',
              'text': 'Escuta, Israel,',
              'chords': [
                {'label': 'Mi-', 'offset': 0},
              ],
            },
            {'role': '', 'text': '', 'chords': []},
            {
              'role': 'A.',
              'text': 'Amarás o Senhor',
              'chords': [
                {'label': 'La-', 'offset': 7},
              ],
            },
          ],
          [],
        ],
        'warnings': [],
      },
      'poem': 'Escuta, Israel,\n\nAmarás o Senhor',
    });
    expect(r.digital.titulo, 'A CORDEIRA DE DEUS');
    expect(r.digital.colunas.single.first.indicacao, 'S.');
    expect(
      r.digital.colunas.single.first.linhas.single.acordes.single.texto,
      'Mi-',
    );
    expect(r.digital.colunas.single.last.indicacao, 'A.');
    expect(r.poema, isNot(contains('Mi-')));
    expect(r.poema, isNot(contains('S.')));
  });

  test('foto tratada, reconstrução e poema ficam salvos juntos', () async {
    final base = await Directory.systemTemp.createTemp();
    final digital = fichaDigitalDaIa({
      'title': 'X',
      'reference': '',
      'warnings': [],
      'columns': [
        [
          {'role': '', 'text': 'verso', 'chords': []},
        ],
        [],
      ],
    });
    await guardarFicha(
      'Canto Teste',
      Uint8List.fromList([1, 2, 3]),
      'verso',
      base,
      digital,
    );
    final lida = await carregarFicha('Canto Teste', base);
    expect(lida?.imagemBytes, isNotNull);
    expect(lida?.digital?.titulo, 'X');
    expect(lida?.texto, 'verso');
  });
}
