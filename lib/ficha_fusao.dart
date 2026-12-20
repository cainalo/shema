/// Motor puro de fusão e clareza do escaneamento guiado da ficha.
///
/// Várias leituras OCR da mesma região (cabeçalho, coluna
/// esquerda, coluna direita ou ficha inteira) são fundidas por
/// votação: linhas que concordam reforçam a confiança, linhas
/// que divergem ficam marcadas. Da fusão sai um mapa de clareza
/// por região — clara, quase ou falta clareza — com o motivo
/// curto em pt-BR e a ação a pedir a quem segura o celular.
/// O plano decide a próxima região (cabeçalho, depois esquerda,
/// depois direita) e nunca pede repassar região já clara.
/// A conferência estrutural aponta título/referência ausentes,
/// colunas vazias, acordes implausíveis, versos duplicados ou
/// quebrados e linhas suspeitas, com região e posição para a
/// tela destacar.
///
/// Sem Flutter e sem UI de propósito: só `dart:math`. Os tipos
/// aqui são próprios (não importam `ficha_digital.dart`, que
/// desenha a ficha) para o motor rodar em qualquer isolate e
/// ser testado sem aparelho. Quem chama converte o OCR
/// (ML Kit) em [LeituraRegiao] e, com o resultado fundido,
/// monta a ficha digital pelos caminhos que já existem.
library;

import 'dart:math' as math;

// ---------------------------------------------------------------------------
// Regiões e leitura bruta
// ---------------------------------------------------------------------------

/// Região da ficha pedida no escaneamento guiado.
enum RegiaoFicha { cabecalho, colunaEsquerda, colunaDireita, fichaInteira }

extension RegiaoFichaRotulo on RegiaoFicha {
  /// Nome curto para a tela ("coluna esquerda").
  String get rotulo => switch (this) {
    RegiaoFicha.cabecalho => 'cabeçalho',
    RegiaoFicha.colunaEsquerda => 'coluna esquerda',
    RegiaoFicha.colunaDireita => 'coluna direita',
    RegiaoFicha.fichaInteira => 'ficha inteira',
  };

  /// "do cabeçalho", "da coluna esquerda" — para montar frases.
  String get rotuloComPreposicao => switch (this) {
    RegiaoFicha.cabecalho => 'do cabeçalho',
    RegiaoFicha.colunaEsquerda => 'da coluna esquerda',
    RegiaoFicha.colunaDireita => 'da coluna direita',
    RegiaoFicha.fichaInteira => 'da ficha inteira',
  };

  /// Ordem do escaneamento guiado. A ficha inteira não entra na
  /// fila: ela substitui as três quando sai clara.
  int get ordem => switch (this) {
    RegiaoFicha.cabecalho => 0,
    RegiaoFicha.colunaEsquerda => 1,
    RegiaoFicha.colunaDireita => 2,
    RegiaoFicha.fichaInteira => 3,
  };
}

/// Caixa normalizada 0..1 na ficha endireitada (mesma convenção
/// das caixas do OCR em `ficha_canto.dart`, sem depender de
/// `Rect` do Flutter).
class CaixaNormalizada {
  const CaixaNormalizada({
    required this.esquerda,
    required this.topo,
    required this.direita,
    required this.base,
  });

  factory CaixaNormalizada.deCentro({
    required double centroX,
    required double centroY,
    double largura = 0.4,
    double altura = 0.03,
  }) => CaixaNormalizada(
    esquerda: centroX - largura / 2,
    topo: centroY - altura / 2,
    direita: centroX + largura / 2,
    base: centroY + altura / 2,
  ).clampada();

  final double esquerda;
  final double topo;
  final double direita;
  final double base;

  double get centroX => (esquerda + direita) / 2;
  double get centroY => (topo + base) / 2;
  double get largura => math.max(0, direita - esquerda);
  double get altura => math.max(0, base - topo);

  CaixaNormalizada clampada() {
    final e = esquerda.clamp(0.0, 1.0);
    final t = topo.clamp(0.0, 1.0);
    return CaixaNormalizada(
      esquerda: e,
      topo: t,
      direita: direita.clamp(e, 1.0),
      base: base.clamp(t, 1.0),
    );
  }

  @override
  String toString() => 'CaixaNormalizada($esquerda, $topo, $direita, $base)';
}

double _clamp01(double valor) =>
    valor.isNaN ? 0 : valor.clamp(0.0, 1.0).toDouble();

/// Uma linha de texto lida pelo OCR numa captura da região.
class LinhaLeitura {
  const LinhaLeitura(
    this.texto, {
    this.confianca = 0.75,
    this.caixa,
    this.vermelho = false,
  });

  final String texto;

  /// Confiança do OCR, 0..1 (valores fora da faixa são cortados
  /// ao usar, ver [confiancaEfetiva]).
  final double confianca;

  /// Posição normalizada na ficha, quando o OCR informa.
  final CaixaNormalizada? caixa;

  /// Lida do vermelho (título/nota), não da tinta preta.
  final bool vermelho;

  double get confiancaEfetiva => _clamp01(confianca);
}

/// Um acorde/nota detectado numa captura da região.
class AcordeLeitura {
  const AcordeLeitura(
    this.texto, {
    this.confianca = 0.75,
    this.caixa,
    this.posicao,
  });

  final String texto;
  final double confianca;
  final CaixaNormalizada? caixa;

  /// Fração 0..1 do verso onde a nota começa, quando conhecida
  /// (mesma convenção de `AcordeDigital.posicao`).
  final double? posicao;

  double get confiancaEfetiva => _clamp01(confianca);
}

/// Uma captura lida de uma região: o que o OCR viu, mais a
/// qualidade da captura. Várias [LeituraRegiao] da mesma região
/// são a matéria-prima da fusão por votação.
class LeituraRegiao {
  const LeituraRegiao({
    required this.regiao,
    this.linhas = const [],
    this.acordes = const [],
    this.nitidez,
    this.brilho,
    this.aproximacao = false,
    required this.timestamp,
  });

  final RegiaoFicha regiao;
  final List<LinhaLeitura> linhas;
  final List<AcordeLeitura> acordes;

  /// `true` = captura aproximada da própria região (a pessoa
  /// aproximou o celular daquela parte da ficha); `false` =
  /// voto derivado da ficha inteira, recortado para a região.
  /// Cabeçalho e colunas só clareiam com pelo menos uma leitura
  /// de aproximação: voto derivado, por mais nítido, pode vir
  /// contaminado da região vizinha sem ninguém ter olhado a
  /// região de perto.
  final bool aproximacao;

  /// Nitidez estimada da captura, 0..1 (1 = perfeitamente
  /// focada). `null` quando quem captura não mede.
  final double? nitidez;

  /// Brilho médio da captura, 0..1 (0 = escuro, 1 = estourado).
  /// `null` quando quem captura não mede.
  final double? brilho;

  final DateTime timestamp;

  /// Peso da captura na votação: leitura nítida e bem iluminada
  /// vota mais forte que leitura borrada ou escura.
  double get pesoCaptura {
    var peso = 1.0;
    if (nitidez != null) peso *= 0.55 + 0.45 * _clamp01(nitidez!);
    if (brilho != null) peso *= 0.7 + 0.3 * _pontuacaoBrilho(brilho!);
    return peso;
  }
}

/// Brilho bom para OCR fica no meio-alto: papel claro sem
/// estourar. Escuro demais e estourado pontuam baixo.
double _pontuacaoBrilho(double brilho) {
  final b = _clamp01(brilho);
  return (1 - (b - 0.62).abs() / 0.62).clamp(0.0, 1.0).toDouble();
}

// ---------------------------------------------------------------------------
// Normalização pt-BR e semelhança
// ---------------------------------------------------------------------------

const _semAcento = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
};

/// Forma de comparação pt-BR: minúsculas, sem acentos, sem
/// pontuação, espaços colapsados. "Louvai o Senhor!" e
/// "louvai o senhor" comparam iguais; a forma exibida continua
/// sendo a original mais confiável, nunca esta.
String normalizarTextoComparacao(String texto) {
  final buffer = StringBuffer();
  for (final caractere in texto.toLowerCase().split('')) {
    final limpo = _semAcento[caractere] ?? caractere;
    buffer.write(RegExp(r'[a-z0-9]').hasMatch(limpo) ? limpo : ' ');
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

List<String> _tokens(String texto) {
  final normalizado = normalizarTextoComparacao(texto);
  return normalizado.isEmpty ? const [] : normalizado.split(' ');
}

/// Distância de edição normalizada 0..1 (1 = idêntico).
double _semelhancaEdicao(String a, String b) {
  if (a == b) return 1;
  if (a.isEmpty || b.isEmpty) return 0;
  var anterior = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final atual = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final custo = a[i - 1] == b[j - 1] ? 0 : 1;
      atual[j] = math.min(
        math.min(atual[j - 1] + 1, anterior[j] + 1),
        anterior[j - 1] + custo,
      );
    }
    anterior = atual;
  }
  final distancia = anterior[b.length];
  return 1 - distancia / math.max(a.length, b.length);
}

/// Semelhança 0..1 entre duas leituras da "mesma" linha,
/// tolerando acento, caixa, pontuação e tropeços típicos do
/// OCR (letra trocada, palavra partida). Combina Dice de
/// tokens com edição de caracteres sobre a forma normalizada.
double semelhancaTextos(String a, String b) {
  final na = normalizarTextoComparacao(a);
  final nb = normalizarTextoComparacao(b);
  if (na.isEmpty || nb.isEmpty) return na == nb ? 1 : 0;
  if (na == nb) return 1;
  final tokensA = na.split(' ').toSet();
  final tokensB = nb.split(' ').toSet();
  final comuns = tokensA.intersection(tokensB).length;
  final dice = 2 * comuns / (tokensA.length + tokensB.length);
  // Linha quebrada: um lado contém o outro quase inteiro.
  final contencao = comuns / math.min(tokensA.length, tokensB.length);
  final edicao = _semelhancaEdicao(na, nb);
  return math.max(
    math.max(dice, edicao),
    contencao >= 0.99 && math.min(tokensA.length, tokensB.length) >= 2
        ? 0.82
        : 0,
  );
}

// ---------------------------------------------------------------------------
// Acordes plausíveis
// ---------------------------------------------------------------------------

final _regexAcordePlausivel = RegExp(
  r'^(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)'
  r'((#|b)(-|m|menor|men|maj7|maj|dim|aum|aug|sus4|sus2|sus|7|9|11|13|6|4|2|\+|°|ø)*'
  r'|(-|m|menor|men|maj7|maj|dim|aum|aug|sus4|sus2|sus|7|9|11|13|6|4|2|\+|°|ø)+'
  r'|\/(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)(#|b)?(-|m)?)'
  r'(\/(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)(#|b)?(-|m)?)?$',
  caseSensitive: false,
);
final _regexSolfejoNu = RegExp(
  r'^(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)$',
  caseSensitive: false,
);

String _tokenAcordeLimpo(String token) => token
    .replaceAll('—', '-')
    .replaceAll('–', '-')
    .replaceAll('♯', '#')
    .replaceAll('♭', 'b')
    .replaceAll(RegExp(r'^[\s\.,:;!?\(\)\[\]\{\}"«»|·]+'), '')
    .replaceAll(RegExp(r'[\s\.,:;!?\(\)\[\]\{\}"«»|·]+$'), '');

/// O texto é um acorde plausível da ficha (Mi-, La-, Do, Si7,
/// Ré, Sol, Fá#, Dó/Sol…)? Solfejo nu ("Do", "Sol") conta como
/// plausível aqui porque já veio separado como acorde; quem
/// decide se um token no meio do verso é nota é a análise
/// visual existente, não este motor.
bool ehAcordePlausivel(String texto) {
  final limpo = _tokenAcordeLimpo(texto).replaceAll(RegExp(r'\s+'), '');
  if (limpo.isEmpty) return false;
  if (const {'mim', 'dom'}.contains(limpo.toLowerCase())) return false;
  return _regexAcordePlausivel.hasMatch(limpo) ||
      _regexSolfejoNu.hasMatch(limpo);
}

/// Grafia canônica do acorde para comparar leituras: sem
/// espaços, travessão vira hífen, solfejo capitalizado sem
/// inventar acento ("mi—" e "Mi-" comparam iguais).
String normalizarAcordeComparacao(String texto) {
  var limpo = _tokenAcordeLimpo(texto).replaceAll(RegExp(r'\s+'), '');
  const grafias = {
    'sol': 'Sol',
    'dó': 'Dó',
    'do': 'Do',
    'ré': 'Ré',
    're': 'Re',
    'mi': 'Mi',
    'fá': 'Fá',
    'fa': 'Fa',
    'lá': 'Lá',
    'la': 'La',
    'si': 'Si',
  };
  for (final entrada in grafias.entries) {
    if (limpo.toLowerCase().startsWith(entrada.key)) {
      limpo = entrada.value + limpo.substring(entrada.key.length);
      break;
    }
  }
  return limpo;
}

// ---------------------------------------------------------------------------
// Fusão por votação
// ---------------------------------------------------------------------------

/// Divergência entre leituras numa mesma linha/acorde: o que foi
/// escolhido, o que as outras leituras viram e quão forte é o
/// desacordo. Serve para destacar na tela e para decidir
/// repassar a região.
class DivergenciaLeitura {
  const DivergenciaLeitura({
    required this.regiao,
    required this.textoEscolhido,
    required this.alternativas,
    required this.concordancia,
    this.caixa,
    this.indiceLinha,
  });

  final RegiaoFicha regiao;
  final String textoEscolhido;

  /// Formas divergentes lidas, da mais votada para a menos.
  final List<String> alternativas;

  /// Fração das leituras que apoiaram a forma escolhida, 0..1.
  final double concordancia;
  final CaixaNormalizada? caixa;
  final int? indiceLinha;

  String get motivo =>
      'Leituras divergem: "$textoEscolhido" contra '
      '${alternativas.map((a) => '"$a"').join(', ')}';
}

/// Linha consensual depois da votação entre leituras.
class LinhaConsensual {
  const LinhaConsensual({
    required this.texto,
    required this.confiancaFundida,
    required this.concordancia,
    required this.leiturasSuporte,
    required this.totalLeituras,
    this.caixa,
    this.alternativas = const [],
    this.vermelho = false,
  });

  /// Forma original mais confiável/frequente (nunca a forma
  /// normalizada de comparação).
  final String texto;

  /// Confiança depois da votação, 0..1: cresce com a
  /// concordância entre leituras e cai quando a linha só
  /// aparece numa minoria das capturas.
  final double confiancaFundida;

  /// Fração das leituras que viram esta linha na forma
  /// escolhida, 0..1.
  final double concordancia;

  /// Em quantas leituras a linha apareceu (em qualquer forma).
  final int leiturasSuporte;
  final int totalLeituras;
  final CaixaNormalizada? caixa;

  /// Formas divergentes, da mais votada para a menos.
  final List<String> alternativas;
  final bool vermelho;

  bool get divergente => alternativas.isNotEmpty || concordancia < 0.999;
}

/// Acorde consensual depois da votação.
class AcordeConsensual {
  const AcordeConsensual({
    required this.texto,
    required this.confiancaFundida,
    required this.concordancia,
    required this.leiturasSuporte,
    required this.totalLeituras,
    this.caixa,
    this.posicao,
    this.alternativas = const [],
  });

  final String texto;
  final double confiancaFundida;
  final double concordancia;
  final int leiturasSuporte;
  final int totalLeituras;
  final CaixaNormalizada? caixa;
  final double? posicao;
  final List<String> alternativas;

  bool get plausivel => ehAcordePlausivel(texto);
  bool get divergente => alternativas.isNotEmpty || concordancia < 0.999;
}

/// Resultado da fusão de todas as leituras de uma região.
class ResultadoFusaoRegiao {
  const ResultadoFusaoRegiao({
    required this.regiao,
    this.linhas = const [],
    this.acordes = const [],
    this.totalLeituras = 0,
    this.divergencias = const [],
  });

  final RegiaoFicha regiao;
  final List<LinhaConsensual> linhas;
  final List<AcordeConsensual> acordes;
  final int totalLeituras;
  final List<DivergenciaLeitura> divergencias;

  bool get vazia => linhas.isEmpty;

  /// Confiança média das linhas fundidas (0 sem linhas).
  double get confiancaMedia => linhas.isEmpty
      ? 0
      : linhas.fold(0.0, (s, l) => s + l.confiancaFundida) / linhas.length;

  /// Concordância média entre leituras. Com uma leitura só não
  /// há com quem concordar: vale neutro-baixo (0,55), para uma
  /// captura única não se passar por região confirmada.
  double get concordanciaMedia {
    if (linhas.isEmpty) return 0;
    if (totalLeituras <= 1) return 0.55;
    return linhas.fold(0.0, (s, l) => s + l.concordancia) / linhas.length;
  }
}

/// Confiança fundida: parte da confiança da forma escolhida,
/// sobe quando outra leitura confirma a mesma forma e cai um
/// pouco quando a linha só apareceu numa minoria das capturas.
///
/// A fórmula antiga multiplicava pela fração de apoio sobre o
/// TOTAL de leituras: com confiança neutra (ML Kit sem
/// confiança informada) e 80% das linhas idênticas entre a
/// ficha inteira e a aproximação, a região nunca clareava —
/// cada repasse aumentava o denominador e afastava a clareza,
/// mesmo lendo melhor. Quem decide é a concordância de forma
/// entre quem viu a linha, não a punição por repassar.
double _confiancaFundida(double base, int apoio, int suporte, int total) {
  final b = _clamp01(base);
  if (total <= 1) return b;
  final concordanciaForma = suporte == 0 ? 0.0 : apoio / suporte;
  // Duas leituras na mesma forma já confirmam; três saturam.
  final confirmacao = apoio >= 2 ? math.min(1.0, (apoio - 1) / 2) : 0.0;
  final presenca = suporte / total;
  return _clamp01(
    b * (0.82 + 0.18 * concordanciaForma) +
        (1 - b) * 0.55 * confirmacao * concordanciaForma -
        (1 - presenca) * 0.08,
  );
}

/// Qualidade da grafia original para desempatar formas que
/// comparam iguais: acento presente vale (OCR costuma perder
/// acento, raramente inventa), pontuação final vale pouco.
double _qualidadeGrafia(String texto) {
  final acentuadas = RegExp(r'[áàâãéèêíïóôõúüçÁÀÂÃÉÈÊÍÏÓÔÕÚÜÇ]')
      .allMatches(texto)
      .length;
  var qualidade = math.min(0.06, acentuadas * 0.02);
  if (RegExp(r'[.!?…:;,]$').hasMatch(texto.trim())) qualidade += 0.01;
  return qualidade;
}

class _VotoLinha {
  _VotoLinha(this.leitura, this.linha, this.yRelativo);
  final int leitura;
  final LinhaLeitura linha;

  /// Posição vertical para casar linhas entre leituras: centro
  /// da caixa quando há, senão a fração da ordem na leitura.
  final double yRelativo;
}

class _Agrupamento {
  _Agrupamento(this.votos);
  final List<_VotoLinha> votos;

  bool temLeitura(int leitura) => votos.any((v) => v.leitura == leitura);
  double get yMediano {
    final ys = [for (final v in votos) v.yRelativo]..sort();
    return ys[ys.length ~/ 2];
  }
}

/// Funde as leituras de uma região por votação.
///
/// Linhas são casadas entre leituras por semelhança de texto
/// (normalização pt-BR) e proximidade vertical; uma leitura
/// nunca vota duas vezes na mesma linha, então refrão repetido
/// continua sendo duas linhas. A forma exibida é a original
/// mais votada, pesando confiança do OCR, qualidade da captura
/// e grafia com acentos. Ruído que aparece numa leitura só,
/// com confiança baixa e havendo 3+ leituras, é descartado em
/// vez de virar verso inventado.
ResultadoFusaoRegiao fundirLeiturasRegiao(
  RegiaoFicha regiao,
  List<LeituraRegiao> leituras,
) {
  for (final leitura in leituras) {
    if (leitura.regiao != regiao) {
      throw ArgumentError(
        'Leitura de ${leitura.regiao.rotulo} passada para a fusão '
        'de ${regiao.rotulo}; separe por região antes de fundir.',
      );
    }
  }
  final total = leituras.length;
  if (total == 0) return ResultadoFusaoRegiao(regiao: regiao);

  // Agrupa linhas equivalentes entre leituras.
  final agrupamentos = <_Agrupamento>[];
  for (var i = 0; i < leituras.length; i++) {
    final linhas = [
      for (final linha in leituras[i].linhas)
        if (linha.texto.trim().isNotEmpty) linha,
    ];
    for (var j = 0; j < linhas.length; j++) {
      final linha = linhas[j];
      final y =
          linha.caixa?.centroY ??
          (linhas.length <= 1 ? 0.5 : j / (linhas.length - 1));
      _Agrupamento? melhor;
      var melhorPontos = -1.0;
      for (final agrupamento in agrupamentos) {
        if (agrupamento.temLeitura(i)) continue;
        var semelhanca = 0.0;
        for (final voto in agrupamento.votos) {
          semelhanca = math.max(
            semelhanca,
            semelhancaTextos(linha.texto, voto.linha.texto),
          );
        }
        final distanciaY = (y - agrupamento.yMediano).abs();
        final casa =
            semelhanca >= 0.72 || (distanciaY <= 0.035 && semelhanca >= 0.45);
        if (!casa) continue;
        final pontos = semelhanca - distanciaY * 1.5;
        if (pontos > melhorPontos) {
          melhorPontos = pontos;
          melhor = agrupamento;
        }
      }
      final voto = _VotoLinha(i, linha, y);
      if (melhor == null) {
        agrupamentos.add(_Agrupamento([voto]));
      } else {
        melhor.votos.add(voto);
      }
    }
  }
  agrupamentos.sort((a, b) {
    final porY = a.yMediano.compareTo(b.yMediano);
    if (porY != 0) return porY;
    double x(_Agrupamento g) => g.votos.first.linha.caixa?.esquerda ?? 0;
    return x(a).compareTo(x(b));
  });

  final linhas = <LinhaConsensual>[];
  final divergencias = <DivergenciaLeitura>[];
  for (final agrupamento in agrupamentos) {
    final suporte = agrupamento.votos.map((v) => v.leitura).toSet().length;
    final melhorConfianca = agrupamento.votos
        .map((v) => v.linha.confiancaEfetiva)
        .fold(0.0, math.max);
    // Ruído de uma leitura só não vira verso — mas verso que a
    // ficha inteira perdeu e a aproximação leu é exatamente o
    // que a aproximação existe para achar. Descartar toda
    // linha única (a regra antiga, confiança < 0,85) apagava
    // justamente as linhas novas do close-up e derrubava a
    // cobertura. Só fragmento, linha suspeita ou confiança
    // sabidamente baixa ficam de fora; o resto entra com a
    // confiança fundida menor que a falta de confirmação pede.
    if (total >= 2 && suporte == 1) {
      final textoUnico = agrupamento.votos.first.linha.texto;
      if (melhorConfianca < 0.45 ||
          !_linhaUtil(textoUnico) ||
          _motivoLinhaSuspeita(textoUnico) != null) {
        continue;
      }
    }

    // Votação por forma normalizada; dentro da forma, a grafia
    // original mais confiável e bem acentuada.
    final porForma = <String, List<_VotoLinha>>{};
    for (final voto in agrupamento.votos) {
      porForma
          .putIfAbsent(normalizarTextoComparacao(voto.linha.texto), () => [])
          .add(voto);
    }
    double pesoVoto(_VotoLinha voto) =>
        (0.35 + 0.65 * voto.linha.confiancaEfetiva) *
        leituras[voto.leitura].pesoCaptura;
    final formas = porForma.entries.toList()
      ..sort((a, b) {
        double peso(List<_VotoLinha> votos) =>
            votos.fold(0.0, (s, v) => s + pesoVoto(v));
        final porPeso = peso(b.value).compareTo(peso(a.value));
        return porPeso != 0
            ? porPeso
            : b.value.length.compareTo(a.value.length);
      });
    final vencedora = formas.first;
    final grafias = [...vencedora.value]
      ..sort((a, b) {
        double pontos(_VotoLinha v) =>
            pesoVoto(v) + _qualidadeGrafia(v.linha.texto);
        return pontos(b).compareTo(pontos(a));
      });
    final escolhida = grafias.first.linha;
    final apoioForma = vencedora.value.map((v) => v.leitura).toSet().length;
    // Concordância de forma entre as leituras que VIRAM a
    // linha: repassar a região não pode derrubar a concordância
    // das linhas já confirmadas só por aumentar o total.
    final concordancia = suporte == 0 ? 0.0 : apoioForma / suporte;
    final base =
        vencedora.value.fold(
          0.0,
          (s, v) => s + v.linha.confiancaEfetiva * pesoVoto(v),
        ) /
        vencedora.value.fold(0.0, (s, v) => s + pesoVoto(v));
    final alternativas = [
      for (final forma in formas.skip(1))
        (forma.value..sort((a, b) => pesoVoto(b).compareTo(pesoVoto(a))))
            .first
            .linha
            .texto
            .trim(),
    ];
    final caixas = [
      for (final voto in vencedora.value)
        if (voto.linha.caixa != null) voto.linha.caixa!,
    ];
    final caixa = caixas.isEmpty
        ? null
        : CaixaNormalizada(
            esquerda:
                caixas.fold(0.0, (s, c) => s + c.esquerda) / caixas.length,
            topo: caixas.fold(0.0, (s, c) => s + c.topo) / caixas.length,
            direita: caixas.fold(0.0, (s, c) => s + c.direita) / caixas.length,
            base: caixas.fold(0.0, (s, c) => s + c.base) / caixas.length,
          ).clampada();
    final indice = linhas.length;
    linhas.add(
      LinhaConsensual(
        texto: escolhida.texto.trim(),
        confiancaFundida: _confiancaFundida(base, apoioForma, suporte, total),
        concordancia: concordancia,
        leiturasSuporte: suporte,
        totalLeituras: total,
        caixa: caixa,
        alternativas: alternativas,
        vermelho:
            vencedora.value.where((v) => v.linha.vermelho).length * 2 >
            vencedora.value.length,
      ),
    );
    if (alternativas.isNotEmpty) {
      divergencias.add(
        DivergenciaLeitura(
          regiao: regiao,
          textoEscolhido: escolhida.texto.trim(),
          alternativas: alternativas,
          concordancia: concordancia,
          caixa: caixa,
          indiceLinha: indice,
        ),
      );
    }
  }

  return ResultadoFusaoRegiao(
    regiao: regiao,
    linhas: linhas,
    acordes: _fundirAcordes(regiao, leituras),
    totalLeituras: total,
    divergencias: divergencias,
  );
}

List<AcordeConsensual> _fundirAcordes(
  RegiaoFicha regiao,
  List<LeituraRegiao> leituras,
) {
  final total = leituras.length;
  // Agrupa por grafia canônica + vizinhança de posição: o mesmo
  // Mi- em dois versos diferentes são dois acordes, não um.
  final grupos = <(String, List<(int, AcordeLeitura)>)>[];
  double yDe(AcordeLeitura acorde) => acorde.caixa?.centroY ?? -1;
  for (var i = 0; i < leituras.length; i++) {
    for (final acorde in leituras[i].acordes) {
      if (acorde.texto.trim().isEmpty) continue;
      final canonico = normalizarAcordeComparacao(acorde.texto);
      (String, List<(int, AcordeLeitura)>)? alvo;
      for (final grupo in grupos) {
        if (grupo.$1 != canonico) continue;
        if (grupo.$2.any((v) => v.$1 == i)) continue;
        final yGrupo = grupo.$2
            .map((v) => yDe(v.$2))
            .where((y) => y >= 0)
            .fold<double?>(null, (s, y) => s == null ? y : (s + y) / 2);
        final y = yDe(acorde);
        final perto = y < 0 || yGrupo == null || (y - yGrupo).abs() <= 0.06;
        final posicaoPerto =
            acorde.posicao == null ||
            grupo.$2.every(
              (v) =>
                  v.$2.posicao == null ||
                  (v.$2.posicao! - acorde.posicao!).abs() <= 0.25,
            );
        if (perto && posicaoPerto) {
          alvo = grupo;
          break;
        }
      }
      if (alvo == null) {
        grupos.add((canonico, [(i, acorde)]));
      } else {
        alvo.$2.add((i, acorde));
      }
    }
  }
  final acordes = <AcordeConsensual>[];
  for (final (canonico, votos) in grupos) {
    final suporte = votos.map((v) => v.$1).toSet().length;
    final melhorConfianca = votos
        .map((v) => v.$2.confiancaEfetiva)
        .fold(0.0, math.max);
    // Nota que só a aproximação viu é o ganho da aproximação:
    // só sai com confiança sabidamente baixa.
    if (total >= 2 && suporte == 1 && melhorConfianca < 0.45) continue;
    final base =
        votos.fold(0.0, (s, v) => s + v.$2.confiancaEfetiva) / votos.length;
    final posicoes = [
      for (final voto in votos)
        if (voto.$2.posicao != null) _clamp01(voto.$2.posicao!),
    ];
    final caixas = [
      for (final voto in votos)
        if (voto.$2.caixa != null) voto.$2.caixa!,
    ];
    acordes.add(
      AcordeConsensual(
        texto: canonico,
        confiancaFundida: _confiancaFundida(base, suporte, suporte, total),
        concordancia: suporte / total,
        leiturasSuporte: suporte,
        totalLeituras: total,
        caixa: caixas.isEmpty
            ? null
            : CaixaNormalizada(
                esquerda:
                    caixas.fold(0.0, (s, c) => s + c.esquerda) / caixas.length,
                topo: caixas.fold(0.0, (s, c) => s + c.topo) / caixas.length,
                direita:
                    caixas.fold(0.0, (s, c) => s + c.direita) / caixas.length,
                base: caixas.fold(0.0, (s, c) => s + c.base) / caixas.length,
              ).clampada(),
        posicao: posicoes.isEmpty
            ? null
            : posicoes.reduce((a, b) => a + b) / posicoes.length,
      ),
    );
  }
  acordes.sort((a, b) {
    final ya = a.caixa?.centroY ?? 0;
    final yb = b.caixa?.centroY ?? 0;
    final porY = ya.compareTo(yb);
    return porY != 0 ? porY : (a.posicao ?? 0).compareTo(b.posicao ?? 0);
  });
  return acordes;
}

/// Funde leituras de várias regiões de uma vez, separando por
/// região. Região sem leitura não aparece no mapa.
Map<RegiaoFicha, ResultadoFusaoRegiao> fundirLeituras(
  List<LeituraRegiao> leituras,
) {
  final porRegiao = <RegiaoFicha, List<LeituraRegiao>>{};
  for (final leitura in leituras) {
    porRegiao.putIfAbsent(leitura.regiao, () => []).add(leitura);
  }
  return {
    for (final entrada in porRegiao.entries)
      entrada.key: fundirLeiturasRegiao(entrada.key, entrada.value),
  };
}

// ---------------------------------------------------------------------------
// Clareza por região
// ---------------------------------------------------------------------------

/// Estado de clareza de uma região no mapa do escaneamento.
enum EstadoClareza { clara, quase, faltaClareza }

/// O que pedir a quem segura o celular para a região clarear.
enum AcaoEscaneamento {
  nenhuma,
  aproximar,
  enquadrar,
  passarDeNovoDevagar,
  segurarFirme,
  maisLuz,
  evitarReflexo,
}

/// Clareza de uma região: pontuação 0..1 combinando confiança
/// do OCR, concordância entre leituras, nitidez, brilho e
/// cobertura, com estado, motivo curto em pt-BR e ação sugerida.
class ClarezaRegiao {
  const ClarezaRegiao({
    required this.regiao,
    required this.pontuacao,
    required this.estado,
    required this.motivo,
    required this.acao,
    this.confiancaOcr = 0,
    this.concordancia = 0,
    this.nitidez = 0,
    this.cobertura = 0,
    this.totalLeituras = 0,
    this.linhasUteis = 0,
  });

  final RegiaoFicha regiao;

  /// 0..1. Clara só a partir de 0,80 e com todos os requisitos
  /// de [avaliarClarezaDaFusao] (concordância, confiança,
  /// cobertura, 2+ leituras e aproximação); fora disso a
  /// pontuação é segurada abaixo de 0,80 para o número nunca
  /// dizer "clara" quando o estado diz "quase".
  final double pontuacao;
  final EstadoClareza estado;

  /// Motivo curto para a tela: "Aproxime da coluna esquerda",
  /// "Passe de novo devagar", "Mais luz aqui"…
  final String motivo;
  final AcaoEscaneamento acao;

  /// Componentes da pontuação, para a tela/depuração.
  final double confiancaOcr;
  final double concordancia;
  final double nitidez;
  final double cobertura;
  final int totalLeituras;

  /// Linhas fundidas com pelo menos 3 letras (fragmento não
  /// conta como linha útil nem infla a cobertura).
  final int linhasUteis;

  bool get clara => estado == EstadoClareza.clara;

  ClarezaRegiao copyWith({
    double? pontuacao,
    EstadoClareza? estado,
    String? motivo,
    AcaoEscaneamento? acao,
    double? confiancaOcr,
    double? concordancia,
    double? nitidez,
    double? cobertura,
    int? totalLeituras,
    int? linhasUteis,
  }) => ClarezaRegiao(
    regiao: regiao,
    pontuacao: pontuacao ?? this.pontuacao,
    estado: estado ?? this.estado,
    motivo: motivo ?? this.motivo,
    acao: acao ?? this.acao,
    confiancaOcr: confiancaOcr ?? this.confiancaOcr,
    concordancia: concordancia ?? this.concordancia,
    nitidez: nitidez ?? this.nitidez,
    cobertura: cobertura ?? this.cobertura,
    totalLeituras: totalLeituras ?? this.totalLeituras,
    linhasUteis: linhasUteis ?? this.linhasUteis,
  );
}

/// Quantas letras a linha tem (fragmento de OCR tem 0–2).
int _quantidadeLetras(String texto) =>
    RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿ]').allMatches(texto).length;

/// Linha útil para cobertura: pelo menos 3 letras. Fragmento
/// ("a", "—", "S.") não é verso e não pode inflar cobertura.
/// Referência bíblica curta ("Sl 148, 1-2" tem 2 letras) é
/// linha útil do cabeçalho, não fragmento — sem a exceção o
/// cabeçalho com referência nunca clarearia.
bool _linhaUtil(String texto) =>
    _quantidadeLetras(texto) >= 3 || _pareceReferencia(texto);

/// Linhas esperadas por região para estimar cobertura quando
/// quem chama não informa. É estimativa de ficha típica (duas
/// colunas densas), não verdade: coluna curta de verdade pede
/// [avaliarClarezaRegiao] com `linhasEsperadas` menor, senão a
/// cobertura segura a região em "quase" — de propósito, melhor
/// repassar uma vez que montar faltando verso.
int _linhasEsperadasPadrao(RegiaoFicha regiao) => switch (regiao) {
  RegiaoFicha.cabecalho => 2,
  RegiaoFicha.colunaEsquerda => 8,
  RegiaoFicha.colunaDireita => 8,
  RegiaoFicha.fichaInteira => 16,
};

/// Avalia a clareza de uma região a partir das suas leituras
/// (funde por dentro). Sem leitura nenhuma, pontuação zero e
/// o pedido é aproximar daquela região.
ClarezaRegiao avaliarClarezaRegiao(
  RegiaoFicha regiao,
  List<LeituraRegiao> leituras, {
  int? linhasEsperadas,
}) {
  if (leituras.isEmpty) {
    return ClarezaRegiao(
      regiao: regiao,
      pontuacao: 0,
      estado: EstadoClareza.faltaClareza,
      motivo: 'Aproxime ${regiao.rotuloComPreposicao}',
      acao: AcaoEscaneamento.aproximar,
    );
  }
  final fusao = fundirLeiturasRegiao(regiao, leituras);
  return avaliarClarezaDaFusao(
    fusao,
    leituras,
    linhasEsperadas: linhasEsperadas,
  );
}

/// Mesma avaliação, reaproveitando uma fusão já feita.
ClarezaRegiao avaliarClarezaDaFusao(
  ResultadoFusaoRegiao fusao,
  List<LeituraRegiao> leituras, {
  int? linhasEsperadas,
}) {
  final regiao = fusao.regiao;
  if (leituras.isEmpty || fusao.totalLeituras == 0) {
    return ClarezaRegiao(
      regiao: regiao,
      pontuacao: 0,
      estado: EstadoClareza.faltaClareza,
      motivo: 'Aproxime ${regiao.rotuloComPreposicao}',
      acao: AcaoEscaneamento.aproximar,
    );
  }

  final confianca = fusao.confiancaMedia;
  final concordancia = fusao.concordanciaMedia;

  final nitidezes = [
    for (final leitura in leituras)
      if (leitura.nitidez != null) _clamp01(leitura.nitidez!),
  ];
  // Sem medida de nitidez, neutro: nem premia nem pune.
  final nitidez = nitidezes.isEmpty
      ? 0.65
      : nitidezes.reduce((a, b) => a + b) / nitidezes.length;

  final brilhos = [
    for (final leitura in leituras)
      if (leitura.brilho != null) _clamp01(leitura.brilho!),
  ];
  final brilhoMedio = brilhos.isEmpty
      ? null
      : brilhos.reduce((a, b) => a + b) / brilhos.length;
  final pontuacaoBrilho = brilhoMedio == null
      ? 0.7
      : _pontuacaoBrilho(brilhoMedio);

  final esperadas = math.max(
    1,
    linhasEsperadas ?? _linhasEsperadasPadrao(regiao),
  );
  // Cobertura conta só linha útil (>= 3 letras): fragmento de
  // OCR não é verso e contaminação não pode saturar a cobertura.
  final linhasUteis = fusao.linhas.where((l) => _linhaUtil(l.texto)).length;
  var cobertura = math.min(1.0, linhasUteis / esperadas);
  // Cobertura também é alcance vertical: linhas só no topo da
  // coluna sugerem enquadramento cortado embaixo.
  final centrosY = [
    for (final linha in fusao.linhas)
      if (linha.caixa != null && _linhaUtil(linha.texto)) linha.caixa!.centroY,
  ];
  if (centrosY.length >= 3 && regiao != RegiaoFicha.cabecalho) {
    final alcance = centrosY.reduce(math.max) - centrosY.reduce(math.min);
    cobertura *= (0.55 + 0.45 * math.min(1.0, alcance / 0.55));
  }

  // Tetos por contaminação/lixo. Todos os tetos seguram a
  // pontuação; o motivo mostrado é o do primeiro teto na ordem
  // de especificidade abaixo (cabeçalho misturado com versos
  // também é excesso, mas o pedido certo é o do cabeçalho).
  // Sem isto, texto errado mas nítido e concordante — título
  // misturado com versos, coluna contaminada — clareava.
  var tetoVigente = 1.0;
  String? motivoTeto;
  var acaoTeto = AcaoEscaneamento.passarDeNovoDevagar;
  void aplicarTeto(double teto, String motivo, AcaoEscaneamento acao) {
    tetoVigente = math.min(tetoVigente, teto);
    if (motivoTeto == null) {
      motivoTeto = motivo;
      acaoTeto = acao;
    }
  }

  final totalLinhas = fusao.linhas.length;
  // Cabeçalho inválido: marcador de verso (S./A.) ou 2+ linhas
  // com cara de verso (começa em minúscula ou frase longa) —
  // o título veio misturado com os versos.
  if (regiao == RegiaoFicha.cabecalho && totalLinhas > 0) {
    final temMarcador = fusao.linhas.any(
      (l) => RegExp(r'^\s*[SA]\s*[.)]').hasMatch(l.texto),
    );
    final comCaraDeVerso = fusao.linhas.where((l) {
      final texto = l.texto.trim();
      if (_pareceReferencia(texto)) return false;
      return RegExp(r'^[a-zà-öø-ÿ]').hasMatch(texto) || texto.length > 45;
    }).length;
    if (temMarcador || comCaraDeVerso >= 2) {
      aplicarTeto(
        0.55,
        'Aproxime só do título, sem os versos',
        AcaoEscaneamento.aproximar,
      );
    }
  }
  // Excesso de linhas ÚTEIS é contaminação, não cobertura.
  // Contar toda linha fundida punia o cabeçalho legítimo
  // (título + referência + página + título vermelho agrupado
  // = 4 linhas para 2 esperadas: teto de 0,50 e o título
  // NUNCA clareava no aparelho) e a coluna com marcadores
  // S./A. em linha própria. Fragmento tem teto próprio abaixo.
  final limiteExcessoForte = regiao == RegiaoFicha.cabecalho
      ? math.max(esperadas * 2.0, 5.0)
      : esperadas * 1.85;
  final limiteExcesso = regiao == RegiaoFicha.cabecalho
      ? math.max(esperadas * 1.5, 4.0)
      : esperadas * 1.5;
  if (linhasUteis > limiteExcessoForte) {
    aplicarTeto(
      0.50,
      'Apareceu texto demais: aproxime mais',
      AcaoEscaneamento.aproximar,
    );
  } else if (regiao == RegiaoFicha.cabecalho
      ? linhasUteis > limiteExcesso
      : linhasUteis >= limiteExcesso) {
    aplicarTeto(
      0.68,
      'Apareceu texto demais: aproxime mais',
      AcaoEscaneamento.aproximar,
    );
  }
  // Fragmentos (<= 2 letras ou só pontuação/símbolos) e linhas
  // suspeitas em proporção alta são OCR tropeçando, não ficha.
  if (totalLinhas > 0) {
    // Referência curta e número da página não são fragmento
    // nem linha suspeita: são cabeçalho legítimo.
    bool pagina(String texto) => RegExp(r'^\d{1,3}$').hasMatch(texto.trim());
    final fragmentos = fusao.linhas
        .where(
          (l) =>
              _quantidadeLetras(l.texto) <= 2 &&
              !_pareceReferencia(l.texto) &&
              !pagina(l.texto),
        )
        .length;
    if (fragmentos / totalLinhas > 0.25) {
      aplicarTeto(
        0.55,
        'Texto quebrado: passe de novo devagar',
        AcaoEscaneamento.passarDeNovoDevagar,
      );
    }
    final suspeitas = fusao.linhas
        .where(
          (l) =>
              _motivoLinhaSuspeita(l.texto) != null &&
              !_pareceReferencia(l.texto) &&
              !pagina(l.texto),
        )
        .length;
    if (suspeitas / totalLinhas > 0.20) {
      aplicarTeto(
        0.60,
        'Texto estranho: passe de novo devagar',
        AcaoEscaneamento.passarDeNovoDevagar,
      );
    }
  }

  // Concordância entre capturas independentes (ficha inteira x
  // aproximação) é a evidência mais forte de leitura certa e
  // pesa como tal; nitidez/brilho são condições da captura,
  // não da leitura, e pesam menos — com os pesos antigos, uma
  // região com 80% das linhas idênticas entre as duas capturas
  // ficava abaixo do limiar de clara para sempre.
  var pontuacao = _clamp01(
    0.36 * confianca +
        0.30 * concordancia +
        0.12 * nitidez +
        0.16 * cobertura +
        0.06 * pontuacaoBrilho,
  );
  // Tetos por componente: média ponderada sozinha deixaria
  // região escura, borrada ou cortada sair "clara" se o OCR
  // concordasse consigo mesmo. Cobertura curta, nitidez baixa
  // e brilho extremo seguram a pontuação em "quase" no máximo.
  pontuacao = math.min(pontuacao, 0.45 + 0.55 * cobertura);
  pontuacao = math.min(pontuacao, 0.55 + 0.45 * nitidez);
  if (brilhoMedio != null && (brilhoMedio < 0.32 || brilhoMedio > 0.93)) {
    pontuacao = math.min(pontuacao, 0.68);
  }
  pontuacao = math.min(pontuacao, tetoVigente);

  // Clara só com TODOS os requisitos: pontuação, concordância,
  // confiança, cobertura, 2+ leituras e — para cabeçalho e
  // colunas — pelo menos uma captura aproximada da própria
  // região (a ficha inteira é isenta). Voto derivado da ficha
  // inteira, por mais nítido, fica no máximo em "quase".
  final semAproximacao =
      regiao != RegiaoFicha.fichaInteira && !leituras.any((l) => l.aproximacao);
  final clara =
      pontuacao >= 0.80 &&
      concordancia >= 0.60 &&
      confianca >= 0.62 &&
      cobertura >= 0.65 &&
      fusao.totalLeituras >= 2 &&
      !semAproximacao;
  if (!clara) {
    // O número acompanha o estado: nada de pontuação de
    // "clara" com estado "quase" para a tela pintar verde.
    pontuacao = math.min(pontuacao, 0.79);
  }
  final estado = clara
      ? EstadoClareza.clara
      : pontuacao >= 0.58
      ? EstadoClareza.quase
      : EstadoClareza.faltaClareza;

  // Motivo/ação: primeiro o teto que segurou a região (o mais
  // específico), depois a falta de aproximação, depois o
  // componente mais fraco que a pessoa consegue corrigir.
  final String motivo;
  final AcaoEscaneamento acao;
  if (estado == EstadoClareza.clara) {
    motivo =
        '${regiao.rotulo[0].toUpperCase()}${regiao.rotulo.substring(1)} clara';
    acao = AcaoEscaneamento.nenhuma;
  } else if (fusao.linhas.isEmpty) {
    motivo = 'Aproxime ${regiao.rotuloComPreposicao}';
    acao = AcaoEscaneamento.aproximar;
  } else if (motivoTeto != null) {
    motivo = motivoTeto!;
    acao = acaoTeto;
  } else if (semAproximacao) {
    motivo = 'Aproxime ${regiao.rotuloComPreposicao}';
    acao = AcaoEscaneamento.aproximar;
  } else if (brilhoMedio != null && brilhoMedio < 0.32) {
    motivo = 'Mais luz aqui';
    acao = AcaoEscaneamento.maisLuz;
  } else if (brilhoMedio != null && brilhoMedio > 0.93) {
    motivo = 'Evite o reflexo na ficha';
    acao = AcaoEscaneamento.evitarReflexo;
  } else if (cobertura < 0.55) {
    motivo = regiao == RegiaoFicha.cabecalho
        ? 'Enquadre o cabeçalho inteiro'
        : 'Enquadre a ${regiao.rotulo} inteira';
    acao = AcaoEscaneamento.enquadrar;
  } else if (nitidez < 0.45) {
    motivo = 'Passe de novo devagar';
    acao = AcaoEscaneamento.passarDeNovoDevagar;
  } else if (concordancia < 0.60) {
    motivo = 'Passe de novo devagar';
    acao = AcaoEscaneamento.passarDeNovoDevagar;
  } else if (confianca < 0.65) {
    motivo = 'Aproxime ${regiao.rotuloComPreposicao}';
    acao = AcaoEscaneamento.aproximar;
  } else if (estado == EstadoClareza.quase) {
    motivo = 'Quase lá: passe de novo devagar';
    acao = AcaoEscaneamento.passarDeNovoDevagar;
  } else {
    motivo = 'Segure firme sobre a ${regiao.rotulo}';
    acao = AcaoEscaneamento.segurarFirme;
  }

  return ClarezaRegiao(
    regiao: regiao,
    pontuacao: pontuacao,
    estado: estado,
    motivo: motivo,
    acao: acao,
    confiancaOcr: confianca,
    concordancia: concordancia,
    nitidez: nitidez,
    cobertura: cobertura,
    totalLeituras: fusao.totalLeituras,
    linhasUteis: linhasUteis,
  );
}

/// Mapa de clareza das quatro regiões (região sem leitura entra
/// com pontuação zero, para a tela pintar o mapa inteiro).
///
/// Além da clareza de cada região, confere a contaminação entre
/// as colunas: linhas úteis normalizadas compartilhadas entre
/// esquerda e direita acima de 35% da menor coluna (refrão
/// legítimo repete pouco) seguram as duas em 0,55 — as colunas
/// se misturaram e nenhuma das duas pode clarear assim.
Map<RegiaoFicha, ClarezaRegiao> avaliarClarezas(
  List<LeituraRegiao> leituras, {
  Map<RegiaoFicha, int> linhasEsperadas = const {},
}) {
  final porRegiao = <RegiaoFicha, List<LeituraRegiao>>{};
  for (final leitura in leituras) {
    porRegiao.putIfAbsent(leitura.regiao, () => []).add(leitura);
  }
  final fusoes = <RegiaoFicha, ResultadoFusaoRegiao>{
    for (final entrada in porRegiao.entries)
      entrada.key: fundirLeiturasRegiao(entrada.key, entrada.value),
  };
  final clarezas = <RegiaoFicha, ClarezaRegiao>{
    for (final regiao in RegiaoFicha.values)
      regiao: fusoes[regiao] == null
          ? avaliarClarezaRegiao(regiao, const [])
          : avaliarClarezaDaFusao(
              fusoes[regiao]!,
              porRegiao[regiao]!,
              linhasEsperadas: linhasEsperadas[regiao],
            ),
  };

  // Contaminação entre colunas (multiconjunto de linhas úteis
  // normalizadas: refrão repetido conta pelas repetições, mas
  // marcador/fragmento compartilhado não entra).
  Map<String, int> contagemUteis(RegiaoFicha regiao) {
    final contagem = <String, int>{};
    for (final linha in fusoes[regiao]?.linhas ?? const <LinhaConsensual>[]) {
      if (!_linhaUtil(linha.texto)) continue;
      final chave = normalizarTextoComparacao(linha.texto);
      if (chave.isEmpty) continue;
      contagem[chave] = (contagem[chave] ?? 0) + 1;
    }
    return contagem;
  }

  final esquerda = contagemUteis(RegiaoFicha.colunaEsquerda);
  final direita = contagemUteis(RegiaoFicha.colunaDireita);
  final totalEsquerda = esquerda.values.fold(0, (s, n) => s + n);
  final totalDireita = direita.values.fold(0, (s, n) => s + n);
  final menorColuna = math.min(totalEsquerda, totalDireita);
  if (menorColuna > 0) {
    var compartilhadas = 0;
    for (final entrada in esquerda.entries) {
      compartilhadas += math.min(entrada.value, direita[entrada.key] ?? 0);
    }
    if (compartilhadas / menorColuna > 0.35) {
      for (final regiao in const [
        RegiaoFicha.colunaEsquerda,
        RegiaoFicha.colunaDireita,
      ]) {
        final clareza = clarezas[regiao]!;
        final pontuacao = math.min(clareza.pontuacao, 0.55);
        clarezas[regiao] = clareza.copyWith(
          pontuacao: pontuacao,
          estado: pontuacao >= 0.58
              ? EstadoClareza.quase
              : EstadoClareza.faltaClareza,
          motivo: 'As colunas se misturaram: passe uma de cada vez',
          acao: AcaoEscaneamento.enquadrar,
        );
      }
    }
  }
  return clarezas;
}

// ---------------------------------------------------------------------------
// Plano do escaneamento guiado
// ---------------------------------------------------------------------------

/// Decisão do escaneamento guiado: próxima região a pedir, se
/// já pode montar a ficha e o que falta/repassar. Região clara
/// nunca entra em pendente nem em repassar.
class PlanoEscaneamento {
  const PlanoEscaneamento({
    required this.proximaRegiao,
    required this.podeMontar,
    required this.regioesPendentes,
    required this.regioesRepassar,
    required this.regioesClaras,
    required this.clarezas,
    required this.mensagem,
  });

  /// Próxima região a pedir (cabeçalho, depois esquerda, depois
  /// direita). `null` quando já pode montar.
  final RegiaoFicha? proximaRegiao;
  final bool podeMontar;

  /// Regiões exigidas ainda não claras, na ordem guiada.
  final List<RegiaoFicha> regioesPendentes;

  /// Das pendentes, as que já foram tentadas e precisam
  /// repassar (pendente sem leitura é "falta", não "repassar").
  final List<RegiaoFicha> regioesRepassar;

  final List<RegiaoFicha> regioesClaras;
  final Map<RegiaoFicha, ClarezaRegiao> clarezas;

  /// Frase curta para a tela guiar a pessoa.
  final String mensagem;

  ClarezaRegiao? get clarezaProxima =>
      proximaRegiao == null ? null : clarezas[proximaRegiao];
}

/// Decide o próximo passo a partir do mapa de clareza.
///
/// Ficha inteira clara substitui as três regiões: pode montar
/// sem pedir mais nada. Com [permitirQuase], regiões "quase"
/// contam para montar (a revisão final continua sendo da
/// pessoa); sem ele, só região clara libera a montagem.
PlanoEscaneamento planejarEscaneamento(
  Map<RegiaoFicha, ClarezaRegiao> clarezas, {
  bool exigirCabecalho = true,
  bool exigirDuasColunas = true,
  bool permitirQuase = false,
}) {
  final exigidas = <RegiaoFicha>[
    if (exigirCabecalho) RegiaoFicha.cabecalho,
    RegiaoFicha.colunaEsquerda,
    if (exigirDuasColunas) RegiaoFicha.colunaDireita,
  ];
  bool liberada(RegiaoFicha regiao) {
    final clareza = clarezas[regiao];
    if (clareza == null) return false;
    return clareza.clara ||
        (permitirQuase && clareza.estado == EstadoClareza.quase);
  }

  final inteiraLiberada = liberada(RegiaoFicha.fichaInteira);
  final claras = [
    for (final regiao in RegiaoFicha.values)
      if (clarezas[regiao]?.clara ?? false) regiao,
  ];
  final pendentes = inteiraLiberada
      ? const <RegiaoFicha>[]
      : [
          for (final regiao in exigidas)
            if (!liberada(regiao)) regiao,
        ];
  final podeMontar = pendentes.isEmpty;
  final repassar = [
    for (final regiao in pendentes)
      if ((clarezas[regiao]?.totalLeituras ?? 0) > 0) regiao,
  ];
  final proxima = podeMontar ? null : pendentes.first;
  final mensagem = podeMontar
      ? 'Pronto para montar a ficha'
      : (clarezas[proxima]?.motivo ??
            'Aproxime ${proxima!.rotuloComPreposicao}');
  return PlanoEscaneamento(
    proximaRegiao: proxima,
    podeMontar: podeMontar,
    regioesPendentes: pendentes,
    regioesRepassar: repassar,
    regioesClaras: claras,
    clarezas: clarezas,
    mensagem: mensagem,
  );
}

/// Atalho: leituras brutas -> clarezas -> plano.
PlanoEscaneamento planejarDeLeituras(
  List<LeituraRegiao> leituras, {
  bool exigirCabecalho = true,
  bool exigirDuasColunas = true,
  bool permitirQuase = false,
  Map<RegiaoFicha, int> linhasEsperadas = const {},
}) => planejarEscaneamento(
  avaliarClarezas(leituras, linhasEsperadas: linhasEsperadas),
  exigirCabecalho: exigirCabecalho,
  exigirDuasColunas: exigirDuasColunas,
  permitirQuase: permitirQuase,
);

// ---------------------------------------------------------------------------
// Conferência estrutural automática
// ---------------------------------------------------------------------------

enum TipoProblemaFicha {
  tituloAusente,
  referenciaAusente,
  colunaVazia,
  colunaCurta,
  acordeImplausivel,
  versoDuplicado,
  versoQuebrado,
  linhaSuspeita,
  confiancaBaixa,
  divergencia,
}

enum GravidadeProblema { info, aviso, erro }

/// Um problema achado na conferência, com região e posição para
/// a tela destacar onde ele está.
class ProblemaFicha {
  const ProblemaFicha({
    required this.tipo,
    required this.gravidade,
    required this.regiao,
    required this.mensagem,
    this.caixa,
    this.indiceLinha,
    this.texto,
  });

  final TipoProblemaFicha tipo;
  final GravidadeProblema gravidade;
  final RegiaoFicha regiao;
  final String mensagem;
  final CaixaNormalizada? caixa;

  /// Índice da linha fundida dentro da região, quando é linha.
  final int? indiceLinha;
  final String? texto;
}

/// Resultado da conferência estrutural da ficha fundida.
class ConferenciaFicha {
  const ConferenciaFicha({
    required this.problemas,
    this.titulo,
    this.referencia,
    this.versosColunaEsquerda = 0,
    this.versosColunaDireita = 0,
    this.acordesPlausiveis = 0,
    this.acordesImplausiveis = 0,
  });

  final List<ProblemaFicha> problemas;
  final String? titulo;
  final String? referencia;
  final int versosColunaEsquerda;
  final int versosColunaDireita;
  final int acordesPlausiveis;
  final int acordesImplausiveis;

  bool get temTitulo => titulo != null && titulo!.trim().isNotEmpty;
  bool get temReferencia => referencia != null && referencia!.trim().isNotEmpty;
  bool get temErro =>
      problemas.any((p) => p.gravidade == GravidadeProblema.erro);

  /// Sem erro estrutural: pode montar (avisos vão para a
  /// revisão da pessoa, não travam).
  bool get estruturalmenteOk => !temErro;

  List<ProblemaFicha> get linhasSuspeitas => [
    for (final problema in problemas)
      if (problema.tipo == TipoProblemaFicha.linhaSuspeita ||
          problema.tipo == TipoProblemaFicha.confiancaBaixa)
        problema,
  ];

  List<ProblemaFicha> problemasDaRegiao(RegiaoFicha regiao) => [
    for (final problema in problemas)
      if (problema.regiao == regiao) problema,
  ];
}

final _regexReferencia = RegExp(
  r'^\(?\s*(?:[123]\s*)?[A-ZÀ-Ú][a-zà-ú]{0,20}\.?\s+\d+\s*[,.:;]\s*\d+',
);
final _regexReferenciaParentese = RegExp(r'^\([^)]*\d[^)]*\)$');

bool _pareceReferencia(String texto) {
  final limpo = texto.trim();
  if (limpo.length > 80) return false;
  return _regexReferencia.hasMatch(limpo) ||
      _regexReferenciaParentese.hasMatch(limpo);
}

bool _pareceTitulo(String texto) {
  final limpo = texto.trim();
  if (limpo.length < 3 || limpo.length > 90) return false;
  if (_pareceReferencia(limpo)) return false;
  final letras = RegExp(r'[A-Za-zÀ-ú]').allMatches(limpo).length;
  return letras >= 3;
}

/// Linha suspeita: muito símbolo, dígito misturado em palavra,
/// quase nenhuma vogal — cara de OCR tropeçando, não de verso.
String? _motivoLinhaSuspeita(String texto) {
  final limpo = texto.trim();
  if (limpo.isEmpty) return 'Linha vazia';
  final caracteres = limpo.replaceAll(RegExp(r'\s+'), '');
  if (caracteres.isEmpty) return 'Linha vazia';
  final letras = RegExp(r'[A-Za-zÀ-ú]').allMatches(caracteres).length;
  final simbolos =
      caracteres.length -
      letras -
      RegExp(r'[0-9]').allMatches(caracteres).length;
  if (letras == 0) return 'Linha sem letras';
  if (simbolos / caracteres.length > 0.35) return 'Muitos símbolos';
  if (RegExp(r'[A-Za-zÀ-ú][0-9]|[0-9][A-Za-zÀ-ú]').hasMatch(limpo) &&
      !_pareceReferencia(limpo)) {
    return 'Número misturado na palavra';
  }
  final vogais = RegExp(r'[aeiouáàâãéèêíïóôõúüAEIOUÁÀÂÃÉÈÊÍÏÓÔÕÚÜ]')
      .allMatches(limpo)
      .length;
  if (letras >= 8 && vogais / letras < 0.18) return 'Quase sem vogais';
  return null;
}

/// Confere a estrutura da ficha fundida: título e referência no
/// cabeçalho, versos nas colunas, acordes plausíveis, versos
/// duplicados/quebrados e linhas suspeitas ou de confiança
/// baixa — tudo com região e posição para destacar na tela.
///
/// Sem fusão das colunas, usa a ficha inteira separando pelo
/// centro horizontal (cabeçalho é o topo). Referência ausente é
/// aviso, não erro: nem toda ficha traz referência. Verso
/// repetido longe um do outro é só informação (pode ser
/// refrão); duplicado colado é aviso (cara de leitura dupla).
ConferenciaFicha conferirEstruturaFicha(
  Map<RegiaoFicha, ResultadoFusaoRegiao> fusoes, {
  int versosMinimosColuna = 3,
  double confiancaMinimaLinha = 0.55,
}) {
  final problemas = <ProblemaFicha>[];

  // --- Cabeçalho: título e referência ---
  final cabecalho = fusoes[RegiaoFicha.cabecalho];
  final inteira = fusoes[RegiaoFicha.fichaInteira];
  final linhasCabecalho = <(RegiaoFicha, int, LinhaConsensual)>[
    if (cabecalho != null)
      for (var i = 0; i < cabecalho.linhas.length; i++)
        (RegiaoFicha.cabecalho, i, cabecalho.linhas[i]),
    if (cabecalho == null && inteira != null)
      for (var i = 0; i < inteira.linhas.length; i++)
        if ((inteira.linhas[i].caixa?.centroY ?? 0) < 0.17)
          (RegiaoFicha.fichaInteira, i, inteira.linhas[i]),
  ];
  String? titulo;
  String? referencia;
  for (final (_, _, linha) in linhasCabecalho) {
    if (referencia == null && _pareceReferencia(linha.texto)) {
      referencia = linha.texto.trim();
    } else if (titulo == null && _pareceTitulo(linha.texto)) {
      titulo = linha.texto.trim();
    }
  }
  if (titulo == null) {
    problemas.add(
      const ProblemaFicha(
        tipo: TipoProblemaFicha.tituloAusente,
        gravidade: GravidadeProblema.erro,
        regiao: RegiaoFicha.cabecalho,
        mensagem: 'Título não encontrado no cabeçalho',
      ),
    );
  }
  if (referencia == null) {
    problemas.add(
      const ProblemaFicha(
        tipo: TipoProblemaFicha.referenciaAusente,
        gravidade: GravidadeProblema.aviso,
        regiao: RegiaoFicha.cabecalho,
        mensagem: 'Referência não encontrada no cabeçalho',
      ),
    );
  }

  // --- Colunas de versos ---
  List<(RegiaoFicha, int, LinhaConsensual)> versosDe(RegiaoFicha regiao) {
    final fusao = fusoes[regiao];
    if (fusao != null) {
      return [
        for (var i = 0; i < fusao.linhas.length; i++)
          (regiao, i, fusao.linhas[i]),
      ];
    }
    if (inteira == null) return const [];
    final esquerda = regiao == RegiaoFicha.colunaEsquerda;
    return [
      for (var i = 0; i < inteira.linhas.length; i++)
        if ((inteira.linhas[i].caixa?.centroY ?? 1) >= 0.17 &&
            ((inteira.linhas[i].caixa?.centroX ?? 0.25) < 0.5) == esquerda)
          (RegiaoFicha.fichaInteira, i, inteira.linhas[i]),
    ];
  }

  final colunas = {
    RegiaoFicha.colunaEsquerda: versosDe(RegiaoFicha.colunaEsquerda),
    RegiaoFicha.colunaDireita: versosDe(RegiaoFicha.colunaDireita),
  };
  for (final entrada in colunas.entries) {
    if (entrada.value.isEmpty) {
      problemas.add(
        ProblemaFicha(
          tipo: TipoProblemaFicha.colunaVazia,
          gravidade: GravidadeProblema.erro,
          regiao: entrada.key,
          mensagem: 'Nenhum verso na ${entrada.key.rotulo}',
        ),
      );
    } else if (entrada.value.length < versosMinimosColuna) {
      problemas.add(
        ProblemaFicha(
          tipo: TipoProblemaFicha.colunaCurta,
          gravidade: GravidadeProblema.aviso,
          regiao: entrada.key,
          mensagem:
              'Só ${entrada.value.length} verso(s) na ${entrada.key.rotulo}',
        ),
      );
    }
  }

  // --- Linhas: suspeitas, confiança, duplicados, quebrados ---
  final vistos = <String, (RegiaoFicha, int)>{};
  for (final entrada in colunas.entries) {
    final versos = entrada.value;
    for (var i = 0; i < versos.length; i++) {
      final (regiaoLinha, indice, linha) = versos[i];
      void adicionar(
        TipoProblemaFicha tipo,
        GravidadeProblema gravidade,
        String mensagem,
      ) => problemas.add(
        ProblemaFicha(
          tipo: tipo,
          gravidade: gravidade,
          regiao: regiaoLinha,
          mensagem: mensagem,
          caixa: linha.caixa,
          indiceLinha: indice,
          texto: linha.texto,
        ),
      );

      final suspeita = _motivoLinhaSuspeita(linha.texto);
      if (suspeita != null) {
        adicionar(
          TipoProblemaFicha.linhaSuspeita,
          GravidadeProblema.aviso,
          '$suspeita: "${linha.texto}"',
        );
      }
      if (linha.confiancaFundida < confiancaMinimaLinha) {
        adicionar(
          TipoProblemaFicha.confiancaBaixa,
          GravidadeProblema.aviso,
          'Confiança baixa nesta linha: "${linha.texto}"',
        );
      }
      if (linha.divergente && linha.alternativas.isNotEmpty) {
        adicionar(
          TipoProblemaFicha.divergencia,
          GravidadeProblema.info,
          'Leituras divergem aqui: "${linha.texto}" contra '
          '${linha.alternativas.map((a) => '"$a"').join(', ')}',
        );
      }

      final chave = normalizarTextoComparacao(linha.texto);
      if (chave.isNotEmpty && _tokens(linha.texto).length >= 2) {
        final anterior = vistos[chave];
        if (anterior != null) {
          final colado =
              anterior.$1 == regiaoLinha && (indice - anterior.$2).abs() <= 1;
          adicionar(
            TipoProblemaFicha.versoDuplicado,
            colado ? GravidadeProblema.aviso : GravidadeProblema.info,
            colado
                ? 'Verso duplicado colado: "${linha.texto}"'
                : 'Verso repetido (refrão?): "${linha.texto}"',
          );
        } else {
          vistos[chave] = (regiaoLinha, indice);
        }
      }

      // Verso quebrado: hífen no fim, ou linha curtíssima
      // seguida de continuação em minúscula.
      final texto = linha.texto.trim();
      final proxima = i + 1 < versos.length
          ? versos[i + 1].$3.texto.trim()
          : null;
      final quebrado =
          texto.endsWith('-') ||
          (_tokens(texto).length <= 2 &&
              proxima != null &&
              RegExp(r'^[a-zà-ú]').hasMatch(proxima) &&
              !RegExp(r'[.!?…:;]$').hasMatch(texto));
      if (quebrado) {
        adicionar(
          TipoProblemaFicha.versoQuebrado,
          GravidadeProblema.aviso,
          'Verso parece quebrado: "$texto"',
        );
      }
    }
  }

  // --- Acordes ---
  var plausiveis = 0;
  var implausiveis = 0;
  for (final fusao in fusoes.values) {
    for (final acorde in fusao.acordes) {
      if (acorde.plausivel) {
        plausiveis++;
      } else {
        implausiveis++;
        problemas.add(
          ProblemaFicha(
            tipo: TipoProblemaFicha.acordeImplausivel,
            gravidade: GravidadeProblema.aviso,
            regiao: fusao.regiao,
            mensagem: 'Acorde estranho: "${acorde.texto}"',
            caixa: acorde.caixa,
            texto: acorde.texto,
          ),
        );
      }
    }
  }

  return ConferenciaFicha(
    problemas: problemas,
    titulo: titulo,
    referencia: referencia,
    versosColunaEsquerda: colunas[RegiaoFicha.colunaEsquerda]!.length,
    versosColunaDireita: colunas[RegiaoFicha.colunaDireita]!.length,
    acordesPlausiveis: plausiveis,
    acordesImplausiveis: implausiveis,
  );
}

/// Atalho: leituras brutas -> fusões -> conferência.
ConferenciaFicha conferirDeLeituras(List<LeituraRegiao> leituras) =>
    conferirEstruturaFicha(fundirLeituras(leituras));
