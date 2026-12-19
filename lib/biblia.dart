/// Bíblia católica completa no aparelho: Bíblia Portuguesa Mundial
/// (eBible.org), domínio público, rascunho ainda em revisão e sem
/// aprovação eclesiástica verificada. 73 livros, Ester e Daniel nas
/// formas gregas. Créditos completos na página de créditos.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

class LivroBiblia {
  const LivroBiblia({
    required this.codigo,
    required this.nome,
    required this.abrev,
    required this.capitulos,
  });

  final String codigo;
  final String nome;
  final String abrev;

  /// capitulos[capítulo-1][versículo-1]
  final List<List<String>> capitulos;
}

class Versiculo {
  const Versiculo(this.capitulo, this.numero, this.texto);
  final int capitulo;
  final int numero;
  final String texto;
}

class Biblia {
  Biblia(this.livros);
  final List<LivroBiblia> livros;

  static Biblia? _cache;

  static Future<Biblia> carregar() async {
    if (_cache != null) return _cache!;
    final bytes = await rootBundle.load('assets/biblia/bpm.json.gz');
    final texto = utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
    final dados = (jsonDecode(texto) as Map).cast<String, dynamic>();
    _cache = Biblia([
      for (final l in (dados['livros'] as List))
        LivroBiblia(
          codigo: (l as Map)['codigo'] as String,
          nome: l['nome'] as String,
          abrev: l['abrev'] as String,
          capitulos: [
            for (final c in (l['capitulos'] as List))
              [for (final v in (c as List)) '$v'],
          ],
        ),
    ]);
    return _cache!;
  }

  LivroBiblia? porAbrev(String abrev) {
    final limpa = abrev.replaceAll('.', '').trim();
    for (final livro in livros) {
      if (livro.abrev == limpa) return livro;
    }
    return null;
  }

  /// Resolve uma referência litúrgica ("Jz 13,2-7.24-25a",
  /// "Sl 70(71),3-4a.5-6ab", "Lc 1,5-25") nos versículos do texto.
  /// Numeração de salmo entre parênteses é a da Vulgata; vale a primeira.
  List<Versiculo> resolver(String referencia) {
    final casamento = RegExp(r'^\s*([1-3]?\s?[A-Za-zÀ-ÿ]{1,4})\.?\s+(.+)$')
        .firstMatch(referencia.trim());
    if (casamento == null) return const [];
    final livro = porAbrev(casamento.group(1)!.replaceAll(' ', ''));
    if (livro == null) return const [];
    var resto = casamento.group(2)!;
    // Salmo com numeração dupla: Sl 70(71),... usa o capítulo da BPM (71
    // na numeração hebraica quando a referência traz 70(71) a BPM segue
    // a hebraica, que é o número entre parênteses).
    final salmoDuplo = RegExp(r'^(\d+)\((\d+)\)').firstMatch(resto);
    if (livro.codigo == 'PSA' && salmoDuplo != null) {
      resto = resto.replaceFirst(RegExp(r'^\d+\(\d+\)'), salmoDuplo.group(2)!);
    }
    final resultado = <Versiculo>[];
    int? capituloAtual;
    for (final trecho in resto.split('.')) {
      final limpo = trecho.trim();
      if (limpo.isEmpty) continue;
      // Capítulo novo: "13,2-7" ou só versículos "24-25a" no mesmo capítulo,
      // ou capítulo inteiro "Sl 23".
      final comCapitulo = RegExp(r'^(\d+)(?:,(\d+)[a-z]*(?:-(\d+)[a-z]*)?)?$')
          .firstMatch(limpo);
      final soVersiculos = RegExp(r'^(\d+)[a-z]*(?:-(\d+)[a-z]*)?$')
          .firstMatch(limpo);
      int inicio;
      int fim;
      if (comCapitulo != null && limpo.contains(',')) {
        capituloAtual = int.parse(comCapitulo.group(1)!);
        inicio = int.parse(comCapitulo.group(2)!);
        fim = int.tryParse(comCapitulo.group(3) ?? '') ?? inicio;
      } else if (comCapitulo != null && capituloAtual == null) {
        capituloAtual = int.parse(comCapitulo.group(1)!);
        inicio = 1;
        fim = 999;
      } else if (soVersiculos != null && capituloAtual != null) {
        inicio = int.parse(soVersiculos.group(1)!);
        fim = int.tryParse(soVersiculos.group(2) ?? '') ?? inicio;
      } else {
        continue;
      }
      if (capituloAtual < 1 || capituloAtual > livro.capitulos.length) {
        continue;
      }
      final versiculos = livro.capitulos[capituloAtual - 1];
      for (var v = inicio; v <= fim && v <= versiculos.length; v++) {
        final texto = versiculos[v - 1].trim();
        if (texto.isNotEmpty) {
          resultado.add(Versiculo(capituloAtual, v, texto));
        }
      }
    }
    return resultado;
  }
}
