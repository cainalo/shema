/// Bíblia católica completa no aparelho: Bíblia Portuguesa Mundial
/// (eBible.org), domínio público, rascunho ainda em revisão e sem
/// aprovação eclesiástica verificada. 73 livros, Ester e Daniel nas
/// formas gregas. Créditos completos na página de créditos.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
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

  /// Versículos de um capítulo (1-based), já com o livro preenchido,
  /// para marcações e citações saberem de onde vieram.
  List<Versiculo> versiculosDoCapitulo(int capitulo) {
    if (capitulo < 1 || capitulo > capitulos.length) return const [];
    return [
      for (var v = 0; v < capitulos[capitulo - 1].length; v++)
        if (capitulos[capitulo - 1][v].trim().isNotEmpty)
          Versiculo(
            capitulo,
            v + 1,
            capitulos[capitulo - 1][v].trim(),
            livroCodigo: codigo,
            livroNome: nome,
            livroAbrev: abrev,
          ),
    ];
  }
}

class Versiculo {
  const Versiculo(
    this.capitulo,
    this.numero,
    this.texto, {
    this.livroCodigo = '',
    this.livroNome = '',
    this.livroAbrev = '',
  });
  final int capitulo;
  final int numero;
  final String texto;

  /// Livro de origem. Vazio só em versículos montados à mão sem livro;
  /// capítulo, liturgia, busca e marcações sempre preenchem.
  final String livroCodigo;
  final String livroNome;
  final String livroAbrev;

  /// Chave estável da marcação: a mesma onde o versículo aparecer
  /// (capítulo, Liturgia, preparação, busca).
  String get chave => '$livroCodigo|$capitulo|$numero';

  bool get temLivro => livroCodigo.isNotEmpty;

  /// "Lucas 1,5" (ou "1,5" sem livro).
  String get referencia =>
      livroNome.isEmpty ? '$capitulo,$numero' : '$livroNome $capitulo,$numero';

  /// Citação pronta para copiar e partilhar.
  String get citacao => '“${texto.trim()}” — $referencia';
}

/// Minúsculas sem acento, para busca e comparação de nomes de livro.
String normalizarTexto(String texto) {
  const comAcento = 'àáâãäåèéêëìíîïòóôõöùúûüçñýÿ';
  const semAcento = 'aaaaaaeeeeiiiiooooouuuucnyy';
  final buffer = StringBuffer();
  for (final letra in texto.toLowerCase().split('')) {
    final i = comAcento.indexOf(letra);
    buffer.write(i >= 0 ? semAcento[i] : letra);
  }
  return buffer.toString();
}

/// Interpreta o arquivo da Bíblia. Função de topo para rodar em
/// outro isolate via [compute], sem travar a interface.
List<LivroBiblia> _interpretarBiblia(Uint8List bytes) {
  final texto = utf8.decode(gzip.decode(bytes));
  final dados = (jsonDecode(texto) as Map).cast<String, dynamic>();
  return [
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
  ];
}

class Biblia {
  Biblia(this.livros);
  final List<LivroBiblia> livros;

  static Biblia? _cache;

  static Future<Biblia>? _carregando;

  static Future<Biblia> carregar() {
    if (_cache != null) return Future.value(_cache);
    // Chamadas simultâneas (adiantar na abertura + página da Bíblia)
    // dividem a mesma leitura em vez de interpretar duas vezes.
    // Na zona raiz para a leitura adiantada não ficar presa à zona
    // de quem chamou primeiro (em teste, a zona falsa do relógio).
    return _carregando ??= Zone.root
        .run(() async {
          final bytes = await rootBundle.load('assets/biblia/bpm.json.gz');
          // Descompressão + interpretação fora da thread da interface:
          // são megabytes de texto e travavam um quadro inteiro quando
          // aconteciam no meio do gesto para a página da Bíblia.
          final livros = await compute(
            _interpretarBiblia,
            bytes.buffer.asUint8List(),
          );
          return _cache = Biblia(livros);
        })
        .catchError((Object erro) {
          // Falhou: limpar para a próxima tentativa poder reler.
          _carregando = null;
          throw erro;
        });
  }

  LivroBiblia? porAbrev(String abrev) {
    var limpa = abrev.replaceAll('.', '').trim();
    // Abreviaturas alternativas comuns nas referências do Lecionário.
    limpa =
        const {
          'Sir': 'Eclo',
          'Ecli': 'Eclo',
          'Cant': 'Ct',
          'Habac': 'Hab',
          '1Coríntios': '1Cor',
        }[limpa] ??
        limpa;
    for (final livro in livros) {
      if (livro.abrev == limpa) return livro;
    }
    return null;
  }

  LivroBiblia? porCodigo(String codigo) {
    for (final livro in livros) {
      if (livro.codigo == codigo) return livro;
    }
    return null;
  }

  /// Livro pelo nome completo ou abreviatura, sem acento nem caixa:
  /// "Lucas", "lucas", "Lc", "1 Coríntios", "1Cor".
  LivroBiblia? porNomeOuAbrev(String nome) {
    final limpo = normalizarTexto(nome).replaceAll(RegExp(r'[\s.]'), '');
    if (limpo.isEmpty) return null;
    for (final livro in livros) {
      if (normalizarTexto(livro.nome).replaceAll(' ', '') == limpo ||
          normalizarTexto(livro.abrev) == limpo) {
        return livro;
      }
    }
    return null;
  }

  Versiculo? versiculo(String livroCodigo, int capitulo, int numero) {
    final livro = porCodigo(livroCodigo);
    if (livro == null || capitulo < 1 || capitulo > livro.capitulos.length) {
      return null;
    }
    final versiculos = livro.capitulos[capitulo - 1];
    if (numero < 1 || numero > versiculos.length) return null;
    final texto = versiculos[numero - 1].trim();
    if (texto.isEmpty) return null;
    return Versiculo(
      capitulo,
      numero,
      texto,
      livroCodigo: livro.codigo,
      livroNome: livro.nome,
      livroAbrev: livro.abrev,
    );
  }

  List<({Versiculo versiculo, String normalizado})>? _indiceBusca;

  /// Busca por palavras no texto inteiro, sem acento nem caixa.
  /// Devolve no máximo [limite] versículos e o total encontrado.
  ({List<Versiculo> versiculos, int total}) buscarTexto(
    String termo, {
    int limite = 200,
  }) {
    final busca = normalizarTexto(termo).trim();
    if (busca.length < 2) return (versiculos: const [], total: 0);
    _indiceBusca ??= [
      for (final livro in livros)
        for (var c = 1; c <= livro.capitulos.length; c++)
          for (final v in livro.versiculosDoCapitulo(c))
            (versiculo: v, normalizado: normalizarTexto(v.texto)),
    ];
    final achados = <Versiculo>[];
    var total = 0;
    for (final item in _indiceBusca!) {
      if (item.normalizado.contains(busca)) {
        total++;
        if (achados.length < limite) achados.add(item.versiculo);
      }
    }
    return (versiculos: achados, total: total);
  }

  /// Resolve uma referência litúrgica ("Jz 13,2-7.24-25a",
  /// "Sl 70(71),3-4a.5-6ab", "Lc 1,5-25"), com o nome do livro
  /// ("Lucas 1,5", "1 Coríntios 13") ou com vários trechos de
  /// capítulos e livros ("Is 11,1-3.5; 12,1-2; Lc 1,5-7", como a
  /// seleção da preparação monta) nos versículos do texto.
  List<Versiculo> resolver(String referencia) {
    final resultado = <Versiculo>[];
    LivroBiblia? livroAtual;
    // Referência do Lecionário pode trazer o refrão "(R. ...)" e
    // leitura alternativa com "ou": fica a primeira forma, que é a
    // proclamada quando não se escolhe a alternativa.
    var limpa = referencia.replaceAll(RegExp(r'\(R\.[^)]*\)'), '').trim();
    final alternativa = limpa.indexOf(' ou ');
    if (alternativa > 0) limpa = limpa.substring(0, alternativa).trim();
    // Cântico responsorial citado como salmo: "Sl Lc 1,46-50",
    // "Sl Is 12,2-6", "Sl 1Sm 2,1-8" — o livro é o segundo nome.
    limpa = limpa.replaceFirstMapped(
      RegExp(r'^Sl\s+([1-3]?[A-Za-zÀ-ÿ]{1,4})\s+(\d)'),
      (m) => '${m.group(1)} ${m.group(2)}',
    );
    // Ester C (acréscimo grego da oração) mora em Ester 4,18ss na
    // Bíblia embutida: desloca os versículos +17.
    if (limpa.startsWith('Est C,')) {
      limpa =
          'Est 4,${limpa.substring(6).replaceAllMapped(RegExp(r'\d+'), (m) => '${int.parse(m.group(0)!) + 17}')}';
    }
    for (final segmentoBruto in limpa.split(';')) {
      var segmento = segmentoBruto.trim();
      if (segmento.isEmpty) continue;
      // Trecho pode trazer o livro ("Lc 1,5-7") ou só o capítulo
      // ("12,1-2", mesmo livro do trecho anterior).
      final casamento = RegExp(r'^([1-3]?\s?[A-Za-zÀ-ÿ]{1,4})\.?\s+(\d.*)$')
          .firstMatch(segmento);
      if (casamento != null) {
        final livro = porAbrev(casamento.group(1)!.replaceAll(' ', ''));
        if (livro != null) {
          livroAtual = livro;
          segmento = casamento.group(2)!;
        }
      }
      if (livroAtual == null) {
        // Nome completo do livro: tudo antes do primeiro número solto.
        final porNome = RegExp(r'^(.+?)\s+(\d.*)$').firstMatch(segmento);
        if (porNome == null) continue;
        livroAtual = porNomeOuAbrev(porNome.group(1)!);
        if (livroAtual == null) continue;
        segmento = porNome.group(2)!;
      }
      final livro = livroAtual;
      var resto = segmento;
      // Salmo com numeração dupla: Sl 70(71),... a BPM segue a
      // numeração hebraica, o número entre parênteses.
      final salmoDuplo = RegExp(r'^(\d+)[AB]?\((\d+)\)').firstMatch(resto);
      if (livro.codigo == 'PSA' && salmoDuplo != null) {
        resto = resto.replaceFirst(
          RegExp(r'^\d+[AB]?\(\d+\)'),
          salmoDuplo.group(2)!,
        );
      }
      // Diferenças de numeração entre o Lecionário (Vulgata) e a
      // Bíblia embutida: Joel 4 = Joel 3; Malaquias 3,19ss =
      // Malaquias 4,1ss; Zacarias 2,14-17 = Zacarias 2,10-13;
      // Ester C (acréscimo grego) mora em Ester 4,18ss na BPM;
      // livro de capítulo único (Fm, 2Jo, 3Jo, Jd) vem sem
      // capítulo: "Fm 7-20" é Filêmon 1,7-20.
      if (livro.codigo == 'JOL') {
        resto = resto.replaceFirst(RegExp(r'^4,'), '3,');
      } else if (livro.codigo == 'MAL') {
        resto = resto.replaceFirstMapped(RegExp(r'^3,(\d+)(?:-(\d+))?'), (m) {
          final ini = int.parse(m.group(1)!);
          if (ini <= 18) return m.group(0)!;
          final fim = m.group(2) == null
              ? ''
              : '-${int.parse(m.group(2)!) - 18}';
          return '4,${ini - 18}$fim';
        });
      } else if (livro.codigo == 'ZEC') {
        resto = resto.replaceFirstMapped(RegExp(r'^2,(\d+)(?:-(\d+))?'), (m) {
          final ini = int.parse(m.group(1)!);
          if (ini <= 13) return m.group(0)!;
          final fim = m.group(2) == null
              ? ''
              : '-${int.parse(m.group(2)!) - 4}';
          return '2,${ini - 4}$fim';
        });
      } else if (livro.codigo == 'ESG' && resto.startsWith('C,')) {
        // Todos os versículos são do acréscimo C: desloca +17.
        resto =
            '4,${resto.substring(2).replaceAllMapped(RegExp(r'\d+'), (m) => '${int.parse(m.group(0)!) + 17}')}';
      }
      if (livro.capitulos.length == 1 && !resto.contains(',')) {
        resto = '1,$resto';
      }
      int? capituloAtual;
      for (final trecho in resto.split('.')) {
        final limpo = trecho.trim();
        if (limpo.isEmpty) continue;
        // Capítulo novo: "13,2-7" ou só versículos "24-25a" no mesmo
        // capítulo, ou capítulo inteiro "Sl 23".
        // Faixa atravessando capítulos: "Is 52,13–53,12",
        // "Jo 18,1–19,42", "1Ts 3,12–4,2".
        final entreCapitulos = RegExp(
          r'^(\d+),(\d+)[a-z]*[-–](\d+),(\d+)[a-z]*$',
        ).firstMatch(limpo);
        if (entreCapitulos != null) {
          final capIni = int.parse(entreCapitulos.group(1)!);
          final verIni = int.parse(entreCapitulos.group(2)!);
          final capFim = int.parse(entreCapitulos.group(3)!);
          final verFim = int.parse(entreCapitulos.group(4)!);
          for (var cap = capIni; cap <= capFim; cap++) {
            if (cap < 1 || cap > livro.capitulos.length) continue;
            final versos = livro.capitulos[cap - 1];
            final de = cap == capIni ? verIni : 1;
            final ate = cap == capFim ? verFim : versos.length;
            for (var v = de; v <= ate && v <= versos.length; v++) {
              final texto = versos[v - 1].trim();
              if (texto.isNotEmpty) {
                resultado.add(
                  Versiculo(
                    cap,
                    v,
                    texto,
                    livroCodigo: livro.codigo,
                    livroNome: livro.nome,
                    livroAbrev: livro.abrev,
                  ),
                );
              }
            }
          }
          capituloAtual = capFim;
          continue;
        }
        final comCapitulo = RegExp(
          r'^(\d+)(?:,(\d+)[a-z]*(?:[-–](\d+)[a-z]*)?)?$',
        ).firstMatch(limpo);
        final soVersiculos = RegExp(r'^(\d+)[a-z]*(?:[-–](\d+)[a-z]*)?$')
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
        // Salmo com título contado como versículo na numeração do
        // Lecionário: desloca para caber no texto embutido.
        if (livro.codigo == 'PSA' && inicio > versiculos.length) {
          inicio -= 2;
          fim -= 2;
        }
        for (var v = inicio; v <= fim && v <= versiculos.length; v++) {
          final texto = versiculos[v - 1].trim();
          if (texto.isNotEmpty) {
            resultado.add(
              Versiculo(
                capituloAtual,
                v,
                texto,
                livroCodigo: livro.codigo,
                livroNome: livro.nome,
                livroAbrev: livro.abrev,
              ),
            );
          }
        }
      }
    }
    return resultado;
  }
}
