/// Seleção de leitura atravessando capítulos e livros.
///
/// Algumas leituras pegam versículos de capítulos diferentes, e às
/// vezes trechos de livros diferentes. A seleção acumula trechos e
/// monta a referência completa e o texto, na ordem escolhida, para
/// a parte da celebração e para a arte do roteiro.
library;

class TrechoLeitura {
  TrechoLeitura({
    required this.livroAbrev,
    required this.capitulo,
    required this.textos,
  });

  final String livroAbrev;
  final int capitulo;

  /// Número do versículo -> texto.
  final Map<int, String> textos;

  List<int> get versiculos => textos.keys.toList()..sort();

  /// "1-3.5" a partir dos versículos escolhidos.
  String get faixas {
    final numeros = versiculos;
    if (numeros.isEmpty) return '';
    final partes = <String>[];
    var inicio = numeros.first;
    var anterior = numeros.first;
    for (final n in numeros.skip(1)) {
      if (n == anterior + 1) {
        anterior = n;
      } else {
        partes.add(inicio == anterior ? '$inicio' : '$inicio-$anterior');
        inicio = anterior = n;
      }
    }
    partes.add(inicio == anterior ? '$inicio' : '$inicio-$anterior');
    return partes.join('.');
  }

  String get referencia => '$livroAbrev $capitulo,$faixas';

  String get texto =>
      [for (final n in versiculos) '$n ${textos[n]!.trim()}'].join('\n');
}

class SelecaoLeitura {
  final List<TrechoLeitura> trechos = [];

  bool get vazia => trechos.every((t) => t.textos.isEmpty);

  int get totalVersiculos =>
      trechos.fold(0, (soma, t) => soma + t.textos.length);

  /// Junta o trecho; mesmo livro e capítulo funde os versículos.
  void adicionar(TrechoLeitura trecho) {
    if (trecho.textos.isEmpty) return;
    for (final existente in trechos) {
      if (existente.livroAbrev == trecho.livroAbrev &&
          existente.capitulo == trecho.capitulo) {
        existente.textos.addAll(trecho.textos);
        return;
      }
    }
    trechos.add(trecho);
  }

  /// Referência completa: "Is 11,1-3.5; 12,1-2; Lc 1,5-7".
  /// Capítulo seguinte do mesmo livro não repete a abreviatura.
  String get referencia {
    final partes = <String>[];
    String? livroAnterior;
    for (final trecho in trechos) {
      if (trecho.textos.isEmpty) continue;
      partes.add(
        trecho.livroAbrev == livroAnterior
            ? '${trecho.capitulo},${trecho.faixas}'
            : trecho.referencia,
      );
      livroAnterior = trecho.livroAbrev;
    }
    return partes.join('; ');
  }

  /// Texto completo. Com mais de um trecho, cada um leva a sua
  /// referência antes dos versículos, para ler sem se perder.
  String get texto {
    final validos = [
      for (final t in trechos)
        if (t.textos.isNotEmpty) t,
    ];
    if (validos.length <= 1) {
      return validos.isEmpty ? '' : validos.single.texto;
    }
    return [
      for (final trecho in validos) '${trecho.referencia}\n${trecho.texto}',
    ].join('\n\n');
  }
}
