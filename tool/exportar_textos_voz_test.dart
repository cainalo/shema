import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shema/biblia.dart';
import 'package:shema/oracoes.dart';

void main() {
  test('exporta textos fixos da voz', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final biblia = await Biblia.carregar();
    final itens = <Map<String, String>>[];
    void add(String chave, String pt, String la) {
      itens.add({'chave': chave, 'idioma': 'pt', 'texto': pt});
      itens.add({'chave': chave, 'idioma': 'la', 'texto': la});
    }

    for (final o in oracoesConhecidas) {
      add(o.id, o.portugues, o.latim);
    }
    final passos = passosDoTerco(ConjuntoMisterios.gozosos);
    PassoTerco passo(TipoPassoTerco tipo) =>
        passos.firstWhere((p) => p.tipo == tipo);
    add(
      'oferecimento',
      passo(TipoPassoTerco.oferecimento).texto,
      passo(TipoPassoTerco.oferecimento).textoLatim,
    );
    final angelus = passos
        .where((p) => p.tipo == TipoPassoTerco.aveMaria && p.dezena == null)
        .toList();
    for (var i = 0; i < angelus.length; i++) {
      add('angelus-${i + 1}', angelus[i].texto, angelus[i].textoLatim);
    }
    add('oh-meu-jesus-terco', textoOhMeuJesusTerco, textoOhMeuJesusTercoLatim);
    add(
      'infinitas-gracas',
      passo(TipoPassoTerco.agradecimento).texto,
      passo(TipoPassoTerco.agradecimento).textoLatim,
    );
    add('intencoes', 'Intenções.', 'Intentiones.');
    for (final conjunto in ConjuntoMisterios.values) {
      final misterios = misteriosDoTerco[conjunto]!;
      for (var i = 0; i < misterios.length; i++) {
        final m = misterios[i];
        final dezena = i + 1;
        add(
          'misterio-${conjunto.id}-$dezena',
          '$dezenaº mistério. ${m.titulo}. ${m.explicacao} '
              'Fruto do mistério: ${m.fruto}.',
          'Mysterium $dezena. ${m.tituloLatim}. ${m.explicacaoLatim} '
              'Fructus mysterii: ${m.frutoLatim}.',
        );
        add(
          'leitura-misterio-${conjunto.id}-$dezena',
          biblia.resolver(m.referencia).map((v) => v.texto).join(' '),
          m.leituraLatim,
        );
      }
    }
    await File('/tmp/dabar-voz-manifest.json')
        .writeAsString(const JsonEncoder.withIndent('  ').convert(itens));
    // ignore: avoid_print
    print('VOZ_MANIFEST ${itens.length}');
  });
}
