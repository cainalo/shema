/// Ficha do canto reconstruída de verdade em código.
///
/// A foto escaneada é só a fonte da análise visual. O que o app
/// mostra e guarda é este modelo digital — título, referência,
/// página, duas colunas, blocos, versos, indicações S./A. e notas
/// vermelhas nas posições — redesenhado por [FichaDigitalView],
/// nunca a foto tratada. A transcrição separada continua sendo só
/// os versos, como um poema (ver `ficha_canto.dart`).
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Um acorde/nota acima de um verso. [posicao] é a fração 0..1 do
/// verso onde ele começa — a sílaba, não um x absoluto da foto —
/// para a nota acompanhar o texto ao editar e ao dar zoom.
class AcordeDigital {
  const AcordeDigital({required this.texto, this.posicao = 0});

  final String texto;
  final double posicao;

  Map<String, Object?> toJson() => {'texto': texto, 'posicao': posicao};

  factory AcordeDigital.fromJson(Map<String, Object?> json) => AcordeDigital(
    texto: json['texto'] as String? ?? '',
    posicao: (json['posicao'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0,
  );
}

/// Um verso da ficha digital, com as notas que ficam acima dele.
class LinhaDigital {
  const LinhaDigital({
    required this.texto,
    this.acordes = const [],
    this.destaque = false,
  });

  final String texto;
  final List<AcordeDigital> acordes;

  /// Refrão/resposta em caixa alta e negrito, como na ficha.
  final bool destaque;

  LinhaDigital copyWith({
    String? texto,
    List<AcordeDigital>? acordes,
    bool? destaque,
  }) => LinhaDigital(
    texto: texto ?? this.texto,
    acordes: acordes ?? this.acordes,
    destaque: destaque ?? this.destaque,
  );

  Map<String, Object?> toJson() => {
    'texto': texto,
    'destaque': destaque,
    'acordes': [for (final a in acordes) a.toJson()],
  };

  factory LinhaDigital.fromJson(Map<String, Object?> json) => LinhaDigital(
    texto: json['texto'] as String? ?? '',
    destaque: json['destaque'] as bool? ?? false,
    acordes: [
      for (final a in (json['acordes'] as List? ?? const []))
        if (a is Map) AcordeDigital.fromJson(a.cast<String, Object?>()),
    ],
  );
}

/// Uma estrofe/resposta: indicação de quem canta e seus versos.
class BlocoDigital {
  const BlocoDigital({this.indicacao, required this.linhas});

  /// `S.` ou `A.`, quando a ficha traz a indicação.
  final String? indicacao;
  final List<LinhaDigital> linhas;

  Map<String, Object?> toJson() => {
    'indicacao': indicacao,
    'linhas': [for (final l in linhas) l.toJson()],
  };

  factory BlocoDigital.fromJson(Map<String, Object?> json) => BlocoDigital(
    indicacao: json['indicacao'] as String?,
    linhas: [
      for (final l in (json['linhas'] as List? ?? const []))
        if (l is Map) LinhaDigital.fromJson(l.cast<String, Object?>()),
    ],
  );
}

/// A ficha inteira redesenhada: cabeçalho e colunas de blocos.
class FichaDigital {
  const FichaDigital({
    required this.titulo,
    this.referencia,
    this.pagina,
    required this.colunas,
    this.confianca,
    this.semitonsTransposicao = 0,
    this.bracadeira = 0,
  });

  final String titulo;
  final String? referencia;
  final String? pagina;

  /// Uma ou duas colunas, na ordem de leitura.
  final List<List<BlocoDigital>> colunas;

  /// Confiança média do OCR (0..1), quando o aparelho informa.
  final double? confianca;

  /// Quanto o tom foi mudado em relação à ficha escaneada, em
  /// semitons (positivo = mais agudo). Os acordes guardados
  /// são os originais; a exibição transpõe na hora ([exibida]).
  final int semitonsTransposicao;

  /// Braçadeira (capo) marcada: 0 = sem, 1 = 1ª casa/traste…
  /// Só marca na folha; as notas continuam as da ficha, porque
  /// quem sobe o tom é a braçadeira, não a mão.
  final int bracadeira;

  bool get vazia =>
      colunas.every((coluna) => coluna.every((bloco) => bloco.linhas.isEmpty));

  int get totalVersos => colunas.fold(
    0,
    (soma, coluna) =>
        soma + coluna.fold(0, (s, bloco) => s + bloco.linhas.length),
  );

  FichaDigital copyWith({
    String? titulo,
    String? referencia,
    String? pagina,
    List<List<BlocoDigital>>? colunas,
    double? confianca,
    int? semitonsTransposicao,
    int? bracadeira,
  }) => FichaDigital(
    titulo: titulo ?? this.titulo,
    referencia: referencia ?? this.referencia,
    pagina: pagina ?? this.pagina,
    colunas: colunas ?? this.colunas,
    confianca: confianca ?? this.confianca,
    semitonsTransposicao: semitonsTransposicao ?? this.semitonsTransposicao,
    bracadeira: bracadeira ?? this.bracadeira,
  );

  /// A mesma ficha em outro tom. As notas guardadas continuam
  /// as da ficha escaneada; só o deslocamento muda, então
  /// voltar ao tom original é exato, sem deriva de grafia, e
  /// nada é recriado nem reenviado para a IA.
  FichaDigital transpostaPara(int semitons) =>
      copyWith(semitonsTransposicao: semitons.clamp(-11, 11));

  /// A ficha como aparece na tela: notas já transpostas pelo
  /// deslocamento guardado.
  FichaDigital get exibida {
    if (semitonsTransposicao == 0) return this;
    return copyWith(
      colunas: [
        for (final coluna in colunas)
          [
            for (final bloco in coluna)
              BlocoDigital(
                indicacao: bloco.indicacao,
                linhas: [
                  for (final linha in bloco.linhas)
                    linha.copyWith(
                      acordes: [
                        for (final acorde in linha.acordes)
                          AcordeDigital(
                            texto: transporAcorde(
                              acorde.texto,
                              semitonsTransposicao,
                            ),
                            posicao: acorde.posicao,
                          ),
                      ],
                    ),
                ],
              ),
          ],
      ],
    );
  }

  /// Marca (ou tira) a braçadeira, sem mexer nas notas.
  FichaDigital comBracadeira(int casa) =>
      copyWith(bracadeira: casa.clamp(0, 9));

  String toJsonString() => jsonEncode({
    'versao': 1,
    'titulo': titulo,
    'referencia': referencia,
    'pagina': pagina,
    'confianca': confianca,
    'semitonsTransposicao': semitonsTransposicao,
    'bracadeira': bracadeira,
    'colunas': [
      for (final coluna in colunas)
        [for (final bloco in coluna) bloco.toJson()],
    ],
  });

  static FichaDigital? fromJsonString(String fonte) {
    try {
      final json = jsonDecode(fonte);
      if (json is! Map) return null;
      final mapa = json.cast<String, Object?>();
      final colunas = <List<BlocoDigital>>[];
      for (final coluna in (mapa['colunas'] as List? ?? const [])) {
        if (coluna is! List) continue;
        colunas.add([
          for (final bloco in coluna)
            if (bloco is Map)
              BlocoDigital.fromJson(bloco.cast<String, Object?>()),
        ]);
      }
      if (colunas.isEmpty) return null;
      return FichaDigital(
        titulo: mapa['titulo'] as String? ?? '',
        referencia: mapa['referencia'] as String?,
        pagina: mapa['pagina'] as String?,
        confianca: (mapa['confianca'] as num?)?.toDouble(),
        semitonsTransposicao:
            (mapa['semitonsTransposicao'] as num?)?.toInt() ?? 0,
        // 'abracadeira' era a grafia antiga gravada no aparelho.
        bracadeira:
            (mapa['bracadeira'] as num?)?.toInt() ??
            (mapa['abracadeira'] as num?)?.toInt() ??
            0,
        colunas: colunas,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Um elemento visual lido da ficha escaneada: palavra ou linha do
/// OCR, com a caixa normalizada 0..1 na ficha endireitada e a cor
/// medida na imagem ([vermelho] = título ou nota, não verso).
class ElementoVisualFicha {
  const ElementoVisualFicha(
    this.texto, {
    this.caixa,
    this.vermelho = false,
    this.confianca,
  });

  final String texto;
  final Rect? caixa;
  final bool vermelho;
  final double? confianca;
}

// ---------------------------------------------------------------------------
// Reconhecimento de acordes (compartilhado com a transcrição)
// ---------------------------------------------------------------------------

final _regexAcorde = RegExp(
  r'^(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)'
  r'((#|b)(-|m|menor|men|maj7|maj|dim|aum|aug|sus4|sus2|sus|7|9|11|13|6|4|2|\+|°|ø)*'
  r'|(-|m|menor|men|maj7|maj|dim|aum|aug|sus4|sus2|sus|7|9|11|13|6|4|2|\+|°|ø)+'
  r'|\/(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)(#|b)?(-|m)?)'
  r'(\/(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)(#|b)?(-|m)?)?$',
  caseSensitive: false,
);
final _regexAcordeNu = RegExp(
  r'^(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)$',
  caseSensitive: false,
);

String tokenAcordeLimpo(String token) => token
    .replaceAll('—', '-')
    .replaceAll('–', '-')
    .replaceAll('♯', '#')
    .replaceAll('♭', 'b')
    .replaceAll(RegExp(r'^[\s\.,:;!?\(\)\[\]\{\}"«»|·]+'), '')
    .replaceAll(RegExp(r'[\s\.,:;!?\(\)\[\]\{\}"«»|·]+$'), '');

/// O token é um acorde da ficha (Mi-, La-, Do, Si7, Ré, Sol, Fá#,
/// Dó/Sol…)? Com [exigirSufixo], só acordes inconfundíveis (com
/// -, 7, #, m…): "do", "lá", "sol" nus também são palavras da
/// letra e não podem sumir do meio de uma frase.
bool ehTokenAcordeDigital(String token, {bool exigirSufixo = false}) {
  final limpo = tokenAcordeLimpo(token);
  if (limpo.isEmpty) return false;
  if (const {'mim', 'dom'}.contains(limpo.toLowerCase())) return false;
  if (_regexAcorde.hasMatch(limpo)) return true;
  if (exigirSufixo) return false;
  return _regexAcordeNu.hasMatch(limpo);
}

/// Grafia limpa do acorde para a ficha digital: travessão do OCR
/// vira hífen, espaços somem e a capitalização do solfejo é
/// normalizada sem inventar acento que a ficha não tinha.
String normalizarAcorde(String token) {
  var limpo = tokenAcordeLimpo(token).replaceAll(RegExp(r'\s+'), '');
  const grafias = {
    'do': 'Do',
    'dó': 'Dó',
    're': 'Re',
    'ré': 'Ré',
    'mi': 'Mi',
    'fa': 'Fa',
    'fá': 'Fá',
    'sol': 'Sol',
    'la': 'La',
    'lá': 'Lá',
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
// Transposição de tom (configurável na ficha digital)
// ---------------------------------------------------------------------------

/// Semitom de cada nota natural do solfejo (Dó = 0).
const _semitomNatural = {
  'dó': 0,
  'do': 0,
  'ré': 2,
  're': 2,
  'mi': 4,
  'fá': 5,
  'fa': 5,
  'sol': 7,
  'lá': 9,
  'la': 9,
  'si': 11,
};

/// Grafia de cada semitom subindo (sustenidos) e descendo
/// (bemóis), com e sem acento — a ficha do Ressuscitou usa as
/// duas grafias, então a transposta acompanha a original.
const _grafiaSustenido = [
  'Dó',
  'Dó#',
  'Ré',
  'Ré#',
  'Mi',
  'Fá',
  'Fá#',
  'Sol',
  'Sol#',
  'Lá',
  'Lá#',
  'Si',
];
const _grafiaBemol = [
  'Dó',
  'Réb',
  'Ré',
  'Mib',
  'Mi',
  'Fá',
  'Solb',
  'Sol',
  'Láb',
  'Lá',
  'Sib',
  'Si',
];
String _semAcento(String texto) =>
    texto.replaceAll('ó', 'o').replaceAll('é', 'e').replaceAll('á', 'a');

final _regexRaizAcorde = RegExp(
  r'^(dó|do|ré|re|mi|fá|fa|sol|lá|la|si)(#|b)?(.*)$',
  caseSensitive: false,
);

/// Transpõe uma nota/raiz solta; `null` se não é nota conhecida.
String? _transporRaiz(String raiz, int semitons, {bool? comAcento}) {
  final casamento = _regexRaizAcorde.firstMatch(raiz.trim());
  if (casamento == null || (casamento.group(3) ?? '').isNotEmpty) {
    return null;
  }
  final nome = casamento.group(1)!;
  final base = _semitomNatural[nome.toLowerCase()];
  if (base == null) return null;
  final acidente = switch (casamento.group(2)) {
    '#' => 1,
    'b' => -1,
    _ => 0,
  };
  final alvo = (base + acidente + semitons) % 12;
  final grafia = (semitons < 0 ? _grafiaBemol : _grafiaSustenido)[alvo];
  final tinhaAcento =
      comAcento ?? RegExp(r'[óéá]').hasMatch(nome.toLowerCase());
  return tinhaAcento ? grafia : _semAcento(grafia);
}

/// Transpõe um acorde inteiro da ficha (Lá- → Mi-, Dó/Sol →
/// Ré/Lá, Fá#7 → Sol#7…) preservando o sufixo (-, 7, maj7,
/// sus4, dim…) e o baixo depois da barra. O que não for acorde
/// reconhecido volta como está, sem inventar nota.
String transporAcorde(String acorde, int semitons) {
  final limpo = acorde.trim();
  if (semitons % 12 == 0 || limpo.isEmpty) return acorde;
  final casamento = _regexRaizAcorde.firstMatch(limpo);
  if (casamento == null) return acorde;
  // A grafia acompanha a da ficha: se ela acentua (Dó, Lá),
  // a transposta acentua também, baixo incluído (Ré/Lá).
  final comAcento = RegExp(r'[óéá]').hasMatch(limpo.toLowerCase());
  final raiz = _transporRaiz(
    '${casamento.group(1)}${casamento.group(2) ?? ''}',
    semitons,
    comAcento: comAcento,
  );
  if (raiz == null) return acorde;
  var resto = casamento.group(3) ?? '';
  // Baixo invertido: Dó/Sol, Lá-/Mi — transpõe também.
  final barra = resto.lastIndexOf('/');
  if (barra >= 0) {
    final baixo = _transporRaiz(
      resto.substring(barra + 1),
      semitons,
      comAcento: comAcento,
    );
    if (baixo != null) {
      resto = '${resto.substring(0, barra + 1)}$baixo';
    }
  }
  return '$raiz$resto';
}

/// Rótulo curto do deslocamento de tom para a tela.
String rotuloTransposicao(int semitons) => switch (semitons) {
  0 => 'Tom original',
  1 => '+1 semitom',
  -1 => '−1 semitom',
  > 0 => '+$semitons semitons',
  _ => '−${-semitons} semitons',
};

bool _pareceTituloDigital(String texto) {
  final limpo = texto.trim();
  if (limpo.length > 90) return false;
  final letras = RegExp(r'[A-Za-zÀ-ú]').allMatches(limpo).length;
  if (letras < 3) return false;
  final maiusculas = RegExp(r'[A-ZÀ-Ú]').allMatches(limpo).length;
  return maiusculas / letras >= 0.75;
}

bool _pareceReferenciaDigital(String texto) {
  final limpo = texto.trim();
  if (limpo.length > 80) return false;
  if (limpo.startsWith('(') && RegExp(r'\d').hasMatch(limpo)) return true;
  return RegExp(r'^(?:[123]\s*)?[A-ZÀ-Ú][a-zà-ú]{1,20}\s+\d+\s*[,.:;]')
      .hasMatch(limpo);
}

bool _destaque(String texto) {
  final letras = RegExp(r'[A-Za-zÀ-ú]').allMatches(texto).length;
  if (letras < 4) return false;
  final maiusculas = RegExp(r'[A-ZÀ-Ú]').allMatches(texto).length;
  return maiusculas / letras >= 0.82;
}

final _regexIndicacao = RegExp(
  r'^(?:\(\s*([SA])\s*[\.:;]?\s*\)|\[\s*([SA])\s*[\.:;]?\s*\]|([SA])\s*[\.:;])\s*',
  caseSensitive: false,
);

/// Linha visual já agrupada por altura, dentro de uma coluna.
class _LinhaVisual {
  _LinhaVisual(this.elementos);
  final List<ElementoVisualFicha> elementos;

  double get topo => elementos
      .map((e) => e.caixa?.top ?? 0)
      .fold(1.0, (a, b) => math.min(a, b));
  double get base => elementos
      .map((e) => e.caixa?.bottom ?? 0)
      .fold(0.0, (a, b) => math.max(a, b));
  double get centroY => (topo + base) / 2;
  String get texto => elementos.map((e) => e.texto.trim()).join(' ').trim();
}

List<_LinhaVisual> _agruparLinhas(List<ElementoVisualFicha> elementos) {
  final ordenados = [...elementos]
    ..sort((a, b) {
      final ca = a.caixa;
      final cb = b.caixa;
      if (ca == null || cb == null) return 0;
      final porY = ca.center.dy.compareTo(cb.center.dy);
      return porY != 0 ? porY : ca.left.compareTo(cb.left);
    });
  final linhas = <_LinhaVisual>[];
  for (final elemento in ordenados) {
    final caixa = elemento.caixa;
    _LinhaVisual? alvo;
    if (caixa != null) {
      for (final linha in linhas.reversed.take(3)) {
        final tolerancia = math.max(
          0.012,
          math.min(caixa.height, linha.base - linha.topo) * 0.62,
        );
        if ((linha.centroY - caixa.center.dy).abs() <= tolerancia) {
          alvo = linha;
          break;
        }
      }
    }
    if (alvo == null) {
      linhas.add(_LinhaVisual([elemento]));
    } else {
      alvo.elementos.add(elemento);
      alvo.elementos.sort(
        (a, b) => (a.caixa?.left ?? 0).compareTo(b.caixa?.left ?? 0),
      );
    }
  }
  linhas.sort((a, b) => a.topo.compareTo(b.topo));
  return linhas;
}

/// Análise visual completa: elementos lidos da ficha escaneada
/// viram a ficha digital estruturada.
///
/// - título e referência saem do cabeçalho centrado; sem título
///   legível, vale [tituloFallback] (o nome exato do canto);
/// - número de página no canto é guardado à parte;
/// - as colunas são separadas pela [divisoria] medida na imagem
///   (vale da projeção) ou estimada pelo vão entre os centros;
/// - linha só de notas vermelhas vira os acordes do verso
///   seguinte, cada um na posição horizontal medida;
/// - indicação S./A. abre bloco novo e fica na ficha digital;
/// - salto vertical grande também abre bloco (estrofe nova).
///
/// Nada é inventado: elemento vermelho curto acima de um verso é
/// tratado como nota mesmo se o OCR tropeçou na grafia, para a
/// revisão mostrar o problema em vez de escondê-lo.
FichaDigital analisarElementosFichaDigital(
  List<ElementoVisualFicha> elementos, {
  double? divisoria,
  String tituloFallback = '',
}) {
  final uteis = [
    for (final e in elementos)
      if (e.texto.trim().isNotEmpty) e,
  ];
  final confiancas = [
    for (final e in uteis)
      if (e.confianca != null) e.confianca!,
  ];
  final confianca = confiancas.isEmpty
      ? null
      : confiancas.reduce((a, b) => a + b) / confiancas.length;

  // Página: número solto num canto superior.
  String? pagina;
  final semPagina = <ElementoVisualFicha>[];
  for (final e in uteis) {
    final caixa = e.caixa;
    final numero = RegExp(r'^\d{1,3}$').hasMatch(e.texto.trim());
    final noCanto =
        caixa != null &&
        caixa.top < 0.10 &&
        (caixa.left < 0.14 || caixa.right > 0.86);
    if (numero && noCanto && pagina == null) {
      pagina = e.texto.trim();
    } else {
      semPagina.add(e);
    }
  }

  // Cabeçalho: linhas do topo centradas (título vermelho e/ou
  // referência), antes das colunas começarem.
  final linhasTopo = _agruparLinhas([
    for (final e in semPagina)
      if ((e.caixa?.top ?? 1) < 0.17) e,
  ]);
  String? titulo;
  String? referencia;
  final consumidos = <ElementoVisualFicha>{};
  for (final linha in linhasTopo) {
    final caixaEsquerda = linha.elementos
        .map((e) => e.caixa?.left ?? 0)
        .fold(1.0, (a, b) => math.min(a, b));
    final caixaDireita = linha.elementos
        .map((e) => e.caixa?.right ?? 0)
        .fold(0.0, (a, b) => math.max(a, b));
    final centro = (caixaEsquerda + caixaDireita) / 2;
    final centrada = (centro - 0.5).abs() < 0.13;
    final texto = linha.texto;
    if (titulo == null &&
        centrada &&
        (_pareceTituloDigital(texto) ||
            linha.elementos.any((e) => e.vermelho))) {
      titulo = texto;
      consumidos.addAll(linha.elementos);
    } else if (referencia == null &&
        centrada &&
        _pareceReferenciaDigital(texto)) {
      referencia = texto;
      consumidos.addAll(linha.elementos);
    }
  }
  // Título duplicado pela leitura do vermelho: a mesma linha lida
  // duas vezes (preto e vermelho) não pode virar verso.
  if (titulo != null) {
    final tituloNorm = titulo.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    for (final linha in linhasTopo) {
      if (linha.elementos.every(consumidos.contains)) continue;
      if (linha.texto.toLowerCase().replaceAll(RegExp(r'\s+'), ' ') ==
          tituloNorm) {
        consumidos.addAll(linha.elementos);
      }
    }
  }

  final corpo = [
    for (final e in semPagina)
      if (!consumidos.contains(e)) e,
  ];

  // Divisória: a medida na imagem manda; sem ela, o maior vão
  // entre centros na faixa central; sem vão, coluna única.
  var corte = divisoria?.clamp(0.35, 0.65);
  if (corte == null) {
    final centros = [
      for (final e in corpo)
        if (e.caixa != null) e.caixa!.center.dx,
    ]..sort();
    var maiorVao = 0.0;
    double? melhor;
    for (var i = 1; i < centros.length; i++) {
      final meio = (centros[i - 1] + centros[i]) / 2;
      final vao = centros[i] - centros[i - 1];
      if (meio > 0.36 && meio < 0.64 && vao > maiorVao) {
        maiorVao = vao;
        melhor = meio;
      }
    }
    if (maiorVao > 0.10) corte = melhor;
  }

  List<List<ElementoVisualFicha>> porColuna;
  if (corte == null) {
    porColuna = [corpo];
  } else {
    final esquerda = [
      for (final e in corpo)
        if ((e.caixa?.center.dx ?? 0) < corte) e,
    ];
    final direita = [
      for (final e in corpo)
        if ((e.caixa?.center.dx ?? 0) >= corte) e,
    ];
    porColuna = (esquerda.length >= 2 && direita.length >= 2)
        ? [esquerda, direita]
        : [corpo];
    if (porColuna.length == 1) corte = null;
  }

  final colunas = <List<BlocoDigital>>[];
  for (var c = 0; c < porColuna.length; c++) {
    final x0 = porColuna.length == 1 ? 0.03 : (c == 0 ? 0.03 : corte! + 0.015);
    final x1 = porColuna.length == 1 ? 0.97 : (c == 0 ? corte! - 0.015 : 0.97);
    colunas.add(_montarColuna(porColuna[c], x0, x1));
  }

  return FichaDigital(
    titulo: (titulo == null || titulo.isEmpty)
        ? tituloFallback.toUpperCase()
        : titulo,
    referencia: referencia,
    pagina: pagina,
    colunas: colunas,
    confianca: confianca,
  );
}

List<BlocoDigital> _montarColuna(
  List<ElementoVisualFicha> elementos,
  double x0,
  double x1,
) {
  final linhas = _agruparLinhas(elementos);
  // Passo típico entre linhas da coluna, para reconhecer o salto
  // de estrofe sem confundir com o espaço da nota acima do verso.
  final passos = <double>[];
  for (var i = 1; i < linhas.length; i++) {
    final passo = linhas[i].topo - linhas[i - 1].topo;
    if (passo > 0.01 && passo < 0.16) passos.add(passo);
  }
  passos.sort();
  final passoTipico = passos.isEmpty
      ? 0.055
      : passos[((passos.length - 1) * 0.8).floor()];

  final blocos = <BlocoDigital>[];
  var linhasBloco = <LinhaDigital>[];
  String? indicacaoBloco;
  var acordesPendentes = <AcordeDigital>[];
  double? topoAnterior;

  void fecharBloco() {
    if (linhasBloco.isNotEmpty) {
      blocos.add(BlocoDigital(indicacao: indicacaoBloco, linhas: linhasBloco));
    }
    linhasBloco = <LinhaDigital>[];
    indicacaoBloco = null;
  }

  double posicao(ElementoVisualFicha e) =>
      (((e.caixa?.left ?? x0) - x0) / math.max(0.05, x1 - x0)).clamp(0.0, 0.92);

  for (final linha in linhas) {
    // Tokens da linha: elemento pode ser palavra ou linha inteira.
    final tokens = <(String, ElementoVisualFicha)>[];
    for (final elemento in linha.elementos) {
      final partes = elemento.texto.trim().split(RegExp(r'\s+'));
      for (var i = 0; i < partes.length; i++) {
        if (partes[i].isEmpty) continue;
        // Posição estimada do token dentro do elemento-linha.
        final caixa = elemento.caixa;
        final fracao = partes.length == 1 ? 0.0 : i / partes.length;
        final caixaToken = caixa == null
            ? null
            : Rect.fromLTWH(
                caixa.left + caixa.width * fracao,
                caixa.top,
                caixa.width / partes.length,
                caixa.height,
              );
        tokens.add((
          partes[i],
          ElementoVisualFicha(
            partes[i],
            caixa: caixaToken,
            vermelho: elemento.vermelho,
            confianca: elemento.confianca,
          ),
        ));
      }
    }
    if (tokens.isEmpty) continue;

    bool ehNota((String, ElementoVisualFicha) token) {
      final (texto, elemento) = token;
      if (elemento.vermelho) {
        // Vermelho curto é nota; vermelho longo é título/refrão
        // que escapou do cabeçalho e não some.
        return texto.length <= 8 &&
            (ehTokenAcordeDigital(texto) || !texto.contains(' '));
      }
      return ehTokenAcordeDigital(texto, exigirSufixo: true);
    }

    final notas = tokens.where(ehNota).toList();
    final resto = tokens.where((t) => !ehNota(t)).toList();

    // Linha só de notas: ficam pendentes para o verso seguinte,
    // cada uma na posição medida.
    if (resto.isEmpty) {
      acordesPendentes = [
        ...acordesPendentes,
        for (final nota in notas)
          AcordeDigital(
            texto: normalizarAcorde(nota.$1),
            posicao: posicao(nota.$2),
          ),
      ];
      topoAnterior = linha.topo;
      continue;
    }

    var texto = resto.map((t) => t.$1).join(' ').trim();
    String? indicacao;
    final marcador = _regexIndicacao.firstMatch(texto);
    if (marcador != null) {
      final letra = marcador.group(1) ?? marcador.group(2) ?? marcador.group(3);
      indicacao = '${letra!.toUpperCase()}.';
      texto = texto.substring(marcador.end).trimLeft();
    }
    if (texto.isEmpty) {
      // Indicação sozinha: o bloco novo começa no próximo verso.
      fecharBloco();
      indicacaoBloco = indicacao;
      topoAnterior = linha.topo;
      continue;
    }

    final salto =
        topoAnterior != null && linha.topo - topoAnterior > passoTipico * 1.9;
    if (indicacao != null || (salto && linhasBloco.isNotEmpty)) {
      fecharBloco();
    }
    if (indicacao != null) indicacaoBloco = indicacao;

    // Da posição na coluna para a âncora no verso: a nota fica
    // sobre a sílaba mesmo se o texto for editado depois.
    final esquerdaVerso = resto
        .map((t) => posicao(t.$2))
        .fold(1.0, (a, b) => math.min(a, b));
    final direitaVerso = resto
        .map((t) {
          final caixa = t.$2.caixa;
          return caixa == null
              ? posicao(t.$2)
              : ((caixa.right - x0) / math.max(0.05, x1 - x0)).clamp(0.0, 1.0);
        })
        .fold(0.0, (a, b) => math.max(a, b));
    final larguraVerso = math.max(0.08, direitaVerso - esquerdaVerso);
    double ancora(double posicaoColuna) =>
        ((posicaoColuna - esquerdaVerso) / larguraVerso).clamp(0.0, 0.92);
    final acordes = [
      for (final acorde in acordesPendentes)
        AcordeDigital(texto: acorde.texto, posicao: ancora(acorde.posicao)),
      for (final nota in notas)
        AcordeDigital(
          texto: normalizarAcorde(nota.$1),
          posicao: ancora(posicao(nota.$2)),
        ),
    ]..sort((a, b) => a.posicao.compareTo(b.posicao));
    acordesPendentes = [];
    linhasBloco.add(
      LinhaDigital(texto: texto, acordes: acordes, destaque: _destaque(texto)),
    );
    topoAnterior = linha.topo;
  }

  // Notas no fim da coluna (refrão com reticências): ficam na
  // última linha em vez de sumirem.
  if (acordesPendentes.isNotEmpty && linhasBloco.isNotEmpty) {
    final ultima = linhasBloco.last;
    linhasBloco[linhasBloco.length - 1] = ultima.copyWith(
      acordes: [...ultima.acordes, ...acordesPendentes]
        ..sort((a, b) => a.posicao.compareTo(b.posicao)),
    );
  }
  fecharBloco();
  return blocos;
}

/// Ficha digital a partir da transcrição-poema já revisada, quando
/// a análise visual não trouxe estrutura: título/referência do
/// cabeçalho, estrofes pelos parágrafos, sem notas inventadas.
FichaDigital fichaDigitalDaTranscricao(
  String transcricao, {
  String tituloFallback = '',
}) {
  final linhas = transcricao.split('\n');
  var titulo = tituloFallback.toUpperCase();
  String? referencia;
  var inicio = 0;
  final uteis = [
    for (var i = 0; i < linhas.length; i++)
      if (linhas[i].trim().isNotEmpty) i,
  ];
  if (uteis.isNotEmpty && _pareceTituloDigital(linhas[uteis.first].trim())) {
    titulo = linhas[uteis.first].trim();
    inicio = uteis.first + 1;
    final proxima = uteis.length > 1 ? uteis[1] : null;
    if (proxima != null &&
        proxima <= inicio + 1 &&
        _pareceReferenciaDigital(linhas[proxima].trim())) {
      referencia = linhas[proxima].trim();
      inicio = proxima + 1;
    }
  }
  final blocos = <BlocoDigital>[];
  var atual = <LinhaDigital>[];
  void fechar() {
    if (atual.isNotEmpty) blocos.add(BlocoDigital(linhas: atual));
    atual = <LinhaDigital>[];
  }

  for (var i = inicio; i < linhas.length; i++) {
    final texto = linhas[i].trim();
    if (texto.isEmpty) {
      fechar();
    } else {
      atual.add(LinhaDigital(texto: texto, destaque: _destaque(texto)));
    }
  }
  fechar();
  // Duas colunas como na ficha: primeira metade dos blocos à
  // esquerda, resto à direita, sem partir bloco.
  if (blocos.length >= 4) {
    final total = blocos.fold(0, (s, b) => s + b.linhas.length);
    var acumulado = 0;
    var corteBloco = 1;
    for (var i = 0; i < blocos.length - 1; i++) {
      acumulado += blocos[i].linhas.length;
      corteBloco = i + 1;
      if (acumulado >= total / 2) break;
    }
    return FichaDigital(
      titulo: titulo,
      referencia: referencia,
      colunas: [blocos.sublist(0, corteBloco), blocos.sublist(corteBloco)],
    );
  }
  return FichaDigital(
    titulo: titulo,
    referencia: referencia,
    colunas: [blocos],
  );
}

/// Aplica a transcrição-poema editada sobre a ficha digital:
/// os versos revisados substituem os lidos, na ordem de leitura,
/// preservando notas, indicações e colunas. Se a quantidade de
/// versos mudou, a estrutura é remontada do poema e as notas são
/// reaproveitadas por ordem onde couberem.
FichaDigital aplicarTranscricaoEditada(FichaDigital ficha, String transcricao) {
  final editada = fichaDigitalDaTranscricao(
    transcricao,
    tituloFallback: ficha.titulo,
  );
  final versosEditados = [
    for (final coluna in editada.colunas)
      for (final bloco in coluna)
        for (final linha in bloco.linhas) linha.texto,
  ];
  if (versosEditados.length != ficha.totalVersos || versosEditados.isEmpty) {
    // Quantidade mudou: poema manda no texto; notas e indicações
    // antigas voltam por posição de verso, sem inventar o resto.
    final notasAntigas = [
      for (final coluna in ficha.colunas)
        for (final bloco in coluna)
          for (final linha in bloco.linhas) linha.acordes,
    ];
    var indice = 0;
    final colunas = [
      for (final coluna in editada.colunas)
        [
          for (final bloco in coluna)
            BlocoDigital(
              indicacao: bloco.indicacao,
              linhas: [
                for (final linha in bloco.linhas)
                  linha.copyWith(
                    acordes: indice < notasAntigas.length
                        ? notasAntigas[indice++]
                        : const [],
                  ),
              ],
            ),
        ],
    ];
    return ficha.copyWith(
      titulo: editada.titulo,
      referencia: editada.referencia ?? ficha.referencia,
      colunas: colunas,
    );
  }
  var indice = 0;
  final colunas = [
    for (final coluna in ficha.colunas)
      [
        for (final bloco in coluna)
          BlocoDigital(
            indicacao: bloco.indicacao,
            linhas: [
              for (final linha in bloco.linhas)
                linha.copyWith(
                  texto: versosEditados[indice],
                  destaque: _destaque(versosEditados[indice++]),
                ),
            ],
          ),
      ],
  ];
  return ficha.copyWith(
    titulo: editada.titulo,
    referencia: editada.referencia ?? ficha.referencia,
    colunas: colunas,
  );
}

// ---------------------------------------------------------------------------
// Revisão estruturada: texto editável da ficha digital
// ---------------------------------------------------------------------------

/// Notação de revisão de uma coluna: bloco separado por linha em
/// branco, indicação no começo e notas entre colchetes antes do
/// verso — `[Mi-] S. Louvai…`, `[Do] louvai [Si7] com alegria`.
/// A posição da nota é a fração do verso onde o colchete aparece.
String colunaParaRevisao(List<BlocoDigital> coluna) {
  final blocos = <String>[];
  for (final bloco in coluna) {
    final linhas = <String>[];
    for (var i = 0; i < bloco.linhas.length; i++) {
      final linha = bloco.linhas[i];
      final buffer = StringBuffer();
      if (i == 0 && bloco.indicacao != null) {
        buffer.write('${bloco.indicacao} ');
      }
      final acordes = [...linha.acordes]
        ..sort((a, b) => a.posicao.compareTo(b.posicao));
      var cursor = 0;
      for (final acorde in acordes) {
        var alvo = (acorde.posicao * linha.texto.length).round().clamp(
          cursor,
          linha.texto.length,
        );
        // A nota cai sobre uma sílaba, mas na notação editável ela
        // entra na fronteira de palavra mais perto, sem partir o
        // verso no meio ("Se [La-] nhor" não).
        if (alvo > cursor && alvo < linha.texto.length) {
          final antes = linha.texto.lastIndexOf(' ', alvo - 1);
          final depois = linha.texto.indexOf(' ', alvo);
          final candidatos = [
            if (antes >= cursor) antes + 1,
            if (depois >= 0) depois + 1,
          ];
          if (candidatos.isNotEmpty) {
            alvo = candidatos.reduce(
              (a, b) => (a - alvo).abs() <= (b - alvo).abs() ? a : b,
            );
          }
        }
        buffer.write(linha.texto.substring(cursor, alvo));
        if (alvo > 0 && !buffer.toString().endsWith(' ')) buffer.write(' ');
        buffer.write('[${acorde.texto}] ');
        cursor = alvo;
      }
      buffer.write(linha.texto.substring(cursor));
      linhas.add(buffer.toString().trim());
    }
    blocos.add(linhas.join('\n'));
  }
  return blocos.join('\n\n');
}

/// O caminho de volta da notação de revisão.
List<BlocoDigital> colunaDaRevisao(String fonte) {
  final blocos = <BlocoDigital>[];
  for (final trecho in fonte.split(RegExp(r'\n\s*\n'))) {
    final linhasFonte = trecho
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (linhasFonte.isEmpty) continue;
    String? indicacao;
    final linhas = <LinhaDigital>[];
    for (var i = 0; i < linhasFonte.length; i++) {
      var texto = linhasFonte[i];
      if (i == 0) {
        final marcador = _regexIndicacao.firstMatch(texto);
        if (marcador != null) {
          final letra =
              marcador.group(1) ?? marcador.group(2) ?? marcador.group(3);
          indicacao = '${letra!.toUpperCase()}.';
          texto = texto.substring(marcador.end).trimLeft();
        }
      }
      final acordes = <AcordeDigital>[];
      final limpo = StringBuffer();
      var resto = texto;
      while (true) {
        final abre = resto.indexOf('[');
        final fecha = abre < 0 ? -1 : resto.indexOf(']', abre);
        if (abre < 0 || fecha < 0) {
          limpo.write(resto);
          break;
        }
        limpo.write(resto.substring(0, abre));
        final nota = resto.substring(abre + 1, fecha).trim();
        if (nota.isNotEmpty) {
          acordes.add(
            AcordeDigital(
              texto: normalizarAcorde(nota),
              posicao: 0, // ajustada abaixo, com o verso limpo pronto
            ),
          );
          // Guarda onde a nota caiu no verso limpo.
          acordes[acordes.length - 1] = AcordeDigital(
            texto: acordes.last.texto,
            posicao: limpo.length.toDouble(),
          );
        }
        resto = resto.substring(fecha + 1).trimLeft();
        if (resto.isNotEmpty && limpo.isNotEmpty) limpo.write(' ');
      }
      final verso = limpo.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (verso.isEmpty && acordes.isEmpty) continue;
      linhas.add(
        LinhaDigital(
          texto: verso,
          destaque: _destaque(verso),
          acordes: [
            for (final acorde in acordes)
              AcordeDigital(
                texto: acorde.texto,
                posicao: verso.isEmpty
                    ? 0
                    : (acorde.posicao / verso.length).clamp(0.0, 0.92),
              ),
          ],
        ),
      );
    }
    if (linhas.isNotEmpty) {
      blocos.add(BlocoDigital(indicacao: indicacao, linhas: linhas));
    }
  }
  return blocos;
}

// ---------------------------------------------------------------------------
// A ficha redesenhada
// ---------------------------------------------------------------------------

const _vermelhoFicha = Color(0xFFA61E1E);
const _tintaFicha = Color(0xFF1B1B1B);
const _papelFicha = Color(0xFFFFFEF9);

/// A ficha digital desenhada em código, como uma ficha nova:
/// papel claro, título vermelho centrado, referência, página no
/// canto, colunas com versos, indicações e notas vermelhas acima
/// dos versos nas posições lidas. Escala para caber inteira sem
/// corte; [zoom] permite aproximar para ler.
class FichaDigitalView extends StatefulWidget {
  const FichaDigitalView({
    super.key,
    required this.ficha,
    this.zoom = false,
    this.corPapel,
  });

  final FichaDigital ficha;
  final bool zoom;

  /// Papel na cor do cartão da etapa, clareado por quem chama.
  final Color? corPapel;

  @override
  State<FichaDigitalView> createState() => _FichaDigitalViewState();
}

class _FichaDigitalViewState extends State<FichaDigitalView> {
  final _zoomControle = TransformationController();
  bool _ampliada = false;

  @override
  void dispose() {
    _zoomControle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ficha = widget.ficha.exibida;
    final corPapel = widget.corPapel;
    final folha = LayoutBuilder(
      builder: (context, limites) {
        // A folha cabe inteira no espaço: em paisagem quem manda
        // é a altura, em retrato a largura.
        final larguraMax = limites.maxWidth.isFinite
            ? limites.maxWidth
            : 1000.0;
        final alturaMax = limites.maxHeight.isFinite
            ? limites.maxHeight
            : 980.0;
        final larguraFolha = math.min(larguraMax, alturaMax * 1.02);
        return Center(
          child: SizedBox(
            width: larguraFolha,
            height: larguraFolha / 1.02,
            child: AspectRatio(
              aspectRatio: 1.02,
              child: LayoutBuilder(
                builder: (context, limites) {
                  final largura = limites.maxWidth;
                  final escala = largura / 1000;
                  final colunas = ficha.colunas.isEmpty
                      ? const [<BlocoDigital>[]]
                      : ficha.colunas;
                  // Fonte do verso medida de verdade: maior tamanho em
                  // que a coluna mais alta cabe na folha, contando a
                  // quebra de linha de cada verso na largura real.
                  final larguraColuna =
                      (largura -
                          92 * escala -
                          54 * escala * (colunas.length - 1)) /
                      colunas.length;
                  final alturaUtil = largura / 1.02 - 220 * escala;
                  double alturaColuna(List<BlocoDigital> coluna, double fonte) {
                    var total = 0.0;
                    for (var b = 0; b < coluna.length; b++) {
                      if (b > 0) total += fonte * 0.85;
                      for (final linha in coluna[b].linhas) {
                        final medidor =
                            TextPainter(
                              text: TextSpan(
                                text: linha.texto,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: fonte,
                                  height: 1.12,
                                  fontWeight: linha.destaque
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                ),
                              ),
                              textDirection: TextDirection.ltr,
                              textScaler: TextScaler.noScaling,
                            )..layout(
                              maxWidth: math.max(
                                20,
                                larguraColuna - fonte * 1.55,
                              ),
                            );
                        total +=
                            fonte * 0.92 + medidor.size.height + fonte * 0.34;
                      }
                    }
                    return total;
                  }

                  var fonteMin = 11.0 * escala;
                  var fonteMax = 31.0 * escala;
                  for (var i = 0; i < 18; i++) {
                    final meio = (fonteMin + fonteMax) / 2;
                    final cabe = colunas.every(
                      (coluna) =>
                          alturaColuna(coluna, meio) <= alturaUtil * 0.90,
                    );
                    if (cabe) {
                      fonteMin = meio;
                    } else {
                      fonteMax = meio;
                    }
                  }
                  final fonte = fonteMin;
                  return Container(
                    // Folha de papel flutuando: sem borda nenhuma,
                    // só a sombra macia descolando do fundo.
                    decoration: BoxDecoration(
                      color: corPapel ?? _papelFicha,
                      borderRadius: BorderRadius.circular(6 * escala + 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x4D000000),
                          blurRadius: 28,
                          spreadRadius: -4,
                          offset: Offset(0, 12),
                        ),
                        BoxShadow(
                          color: Color(0x2EFFB81F),
                          blurRadius: 34,
                          spreadRadius: -8,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.fromLTRB(
                      46 * escala,
                      34 * escala,
                      46 * escala,
                      30 * escala,
                    ),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 60 * escala,
                                ),
                                child: Text(
                                  ficha.titulo,
                                  textAlign: TextAlign.center,
                                  textScaler: TextScaler.noScaling,
                                  style: TextStyle(
                                    fontFamily: 'ShemaSerif',
                                    fontSize: 43 * escala,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6 * escala,
                                    color: _vermelhoFicha,
                                  ),
                                ),
                              ),
                            ),
                            if (ficha.bracadeira > 0 ||
                                ficha.semitonsTransposicao != 0)
                              Positioned(
                                left: 0,
                                top: 0,
                                child: Text(
                                  [
                                    if (ficha.bracadeira > 0)
                                      'Braçadeira ${ficha.bracadeira}ª casa',
                                    if (ficha.semitonsTransposicao != 0)
                                      rotuloTransposicao(
                                        ficha.semitonsTransposicao,
                                      ),
                                  ].join('\n'),
                                  textScaler: TextScaler.noScaling,
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 21 * escala,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                    color: _vermelhoFicha,
                                  ),
                                ),
                              ),
                            if (ficha.pagina != null)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Text(
                                  ficha.pagina!,
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 34 * escala,
                                    fontWeight: FontWeight.w600,
                                    color: _tintaFicha,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (ficha.referencia != null)
                          Padding(
                            padding: EdgeInsets.only(top: 4 * escala),
                            child: Text(
                              ficha.referencia!,
                              textAlign: TextAlign.center,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                fontFamily: 'ShemaSerif',
                                fontStyle: FontStyle.italic,
                                fontSize: 25 * escala,
                                fontWeight: FontWeight.w700,
                                color: _tintaFicha,
                              ),
                            ),
                          ),
                        SizedBox(height: 26 * escala),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var c = 0; c < colunas.length; c++) ...[
                                if (c > 0) SizedBox(width: 54 * escala),
                                Expanded(
                                  child: _ColunaFicha(
                                    blocos: colunas[c],
                                    fonte: fonte,
                                    escala: escala,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
    if (!widget.zoom) return folha;
    // Sem ampliar, arrastar para o lado troca a versão da ficha
    // (Escaneada/Digital/Transcrita); ampliada, arrastar move a folha.
    return InteractiveViewer(
      transformationController: _zoomControle,
      minScale: 1,
      maxScale: 3.2,
      panEnabled: _ampliada,
      onInteractionUpdate: (_) {
        final ampliada = _zoomControle.value.getMaxScaleOnAxis() > 1.01;
        if (ampliada != _ampliada) setState(() => _ampliada = ampliada);
      },
      child: folha,
    );
  }
}

class _ColunaFicha extends StatelessWidget {
  const _ColunaFicha({
    required this.blocos,
    required this.fonte,
    required this.escala,
  });

  final List<BlocoDigital> blocos;
  final double fonte;
  final double escala;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var b = 0; b < blocos.length; b++) ...[
          if (b > 0) SizedBox(height: fonte * 0.85),
          for (var i = 0; i < blocos[b].linhas.length; i++)
            _VersoFicha(
              linha: blocos[b].linhas[i],
              indicacao: i == 0 ? blocos[b].indicacao : null,
              recuo: blocos[b].indicacao != null,
              fonte: fonte,
              escala: escala,
            ),
        ],
      ],
    );
  }
}

class _VersoFicha extends StatelessWidget {
  const _VersoFicha({
    required this.linha,
    required this.indicacao,
    required this.recuo,
    required this.fonte,
    required this.escala,
  });

  final LinhaDigital linha;
  final String? indicacao;
  final bool recuo;
  final double fonte;
  final double escala;

  @override
  Widget build(BuildContext context) {
    final larguraIndicacao = fonte * 1.55;
    return Padding(
      padding: EdgeInsets.only(bottom: fonte * 0.34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: fonte * 0.92,
            child: LayoutBuilder(
              builder: (context, limites) {
                final larguraUtil = limites.maxWidth - larguraIndicacao;
                // Largura real do verso desenhado: a nota ancora na
                // fração do texto, não no fim da coluna.
                final medidor = TextPainter(
                  text: TextSpan(
                    text: linha.texto,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      letterSpacing: 0,
                      fontSize: fonte,
                      fontWeight: linha.destaque
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                  textDirection: TextDirection.ltr,
                )..layout(maxWidth: larguraUtil);
                final larguraVerso = math.min(larguraUtil, medidor.size.width);
                // Notas perto uma da outra não se sobrepõem:
                // mede cada uma, empurra para a direita o
                // mínimo para caber com respiro, e se passar da
                // coluna puxa de volta — encolhendo a fonte da
                // nota quando nem assim cabe.
                final acordes = [...linha.acordes]
                  ..sort((a, b) => a.posicao.compareTo(b.posicao));
                var fonteNota = fonte * 0.82;
                double larguraNota(String texto, double tamanho) {
                  final m = TextPainter(
                    text: TextSpan(
                      text: texto,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        letterSpacing: 0,
                        fontSize: tamanho,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    textDirection: TextDirection.ltr,
                    textScaler: TextScaler.noScaling,
                  )..layout();
                  return m.size.width;
                }

                final respiro = fonte * 0.28;
                var larguras = [
                  for (final a in acordes) larguraNota(a.texto, fonteNota),
                ];
                final totalNotas =
                    larguras.fold(0.0, (soma, l) => soma + l) +
                    respiro * math.max(0, acordes.length - 1);
                if (totalNotas > larguraUtil && totalNotas > 0) {
                  final fator = math.max(0.55, larguraUtil / totalNotas);
                  fonteNota *= fator;
                  larguras = [
                    for (final a in acordes) larguraNota(a.texto, fonteNota),
                  ];
                }
                final esquerdas = <double>[];
                for (var i = 0; i < acordes.length; i++) {
                  final ancora =
                      larguraIndicacao +
                      acordes[i].posicao.clamp(0.0, 0.92) * larguraVerso;
                  final minima = i == 0
                      ? larguraIndicacao
                      : esquerdas[i - 1] + larguras[i - 1] + respiro;
                  esquerdas.add(math.max(ancora, minima));
                }
                final limite = larguraIndicacao + larguraUtil;
                for (var i = acordes.length - 1; i >= 0; i--) {
                  final maxima = i == acordes.length - 1
                      ? limite - larguras[i]
                      : esquerdas[i + 1] - respiro - larguras[i];
                  if (esquerdas[i] > maxima) esquerdas[i] = maxima;
                }
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < acordes.length; i++)
                      Positioned(
                        left: esquerdas[i],
                        top: 0,
                        child: Text(
                          acordes[i].texto,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            letterSpacing: 0,
                            fontSize: fonteNota,
                            height: 1,
                            fontWeight: FontWeight.w700,
                            color: _vermelhoFicha,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: larguraIndicacao,
                child: indicacao == null
                    ? null
                    : Text(
                        indicacao!,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          letterSpacing: 0,
                          fontSize: fonte,
                          height: 1.12,
                          fontWeight: FontWeight.w800,
                          color: _tintaFicha,
                        ),
                      ),
              ),
              Expanded(
                child: Text(
                  linha.texto,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    letterSpacing: 0,
                    fontSize: fonte,
                    height: 1.12,
                    fontWeight: linha.destaque
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: _tintaFicha,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Transcrição-poema derivada da ficha digital: título e
/// referência como cabeçalho, versos e estrofes na ordem de
/// leitura, sem notas e sem indicações.
String transcricaoDaFichaDigital(FichaDigital ficha) {
  final partes = <String>[
    if (ficha.titulo.isNotEmpty) ficha.titulo,
    if (ficha.referencia != null && ficha.referencia!.isNotEmpty)
      ficha.referencia!,
  ];
  final estrofes = <String>[
    for (final coluna in ficha.colunas)
      for (final bloco in coluna)
        if (bloco.linhas.isNotEmpty)
          bloco.linhas.map((linha) => linha.texto).join('\n'),
  ];
  if (estrofes.isNotEmpty) {
    if (partes.isNotEmpty) partes.add('');
    partes.add(estrofes.join('\n\n'));
  }
  return partes.join('\n').trim();
}
