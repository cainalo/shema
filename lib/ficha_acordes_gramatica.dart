/// Gramática de acordes do reconhecedor local de fichas
/// (plano em `~/workspace/shema-ia-ficha/RECONHECEDOR-LOCAL.md`,
/// item 6 da arquitetura).
///
/// O OCR lê a faixa de acordes token a token; esta gramática
/// decide se o token é um acorde musicalmente possível da
/// ficha do Ressuscitou e corrige só as confusões de leitura
/// sem ambiguidade razoável (M1- → Mi-, S1b → Sib, D0 → Do,
/// travessão → hífen, ♯/♭ → #/b). Correção ambígua (Si6, que
/// pode ser Sib mal lido ou Si6 de verdade) volta marcada com
/// confiança média para a revisão focada conferir — nunca é
/// aplicada em silêncio como se fosse certa. Token que não é
/// acorde possível volta `null`: verso não vira acorde.
///
/// Não substitui `ehAcordePlausivel` de `ficha_fusao.dart`
/// (votação entre leituras); esta é a camada de correção do
/// caminho local, ainda em sombra — a IA/ponte continua o
/// padrão até o critério do plano ser atingido em pelo menos
/// 30 fichas reais.
library;

/// Confiança da interpretação: [media] pede conferência na
/// revisão focada antes de salvar como certo.
enum ConfiancaAcorde { alta, media }

/// Acorde interpretado a partir de um token do OCR.
class AcordeInterpretado {
  const AcordeInterpretado({
    required this.texto,
    required this.confianca,
    this.correcoes = const [],
  });

  /// Grafia corrigida, no estilo da ficha (Mi-, Sib, Fa maj 7).
  final String texto;
  final ConfiancaAcorde confianca;

  /// Correções aplicadas, curtas e em pt-BR, para a revisão
  /// mostrar o que mudou ("1 lido no lugar do i").
  final List<String> correcoes;

  bool get precisaRevisao => confianca == ConfiancaAcorde.media;
}

const _raizes = {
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

// Raiz + acidente opcional + sufixo musical + baixo opcional.
// Sufixo: menor (-, m), maj7, dim, sus, extensões válidas
// (2, 4, 6, 7, 9, 11, 13) e o * que a ficha usa (Mi7*).
// Extensão impossível (3, 5, 8, 10, 12) não casa: rejeita.
final _regexAcorde = RegExp(
  r'^(sol|dó|do|ré|re|mi|fá|fa|lá|la|si)'
  r'([#b])?'
  r'((?:\s*(?:-|m|menor|maj\s*7|maj|dim|aum|aug|sus\s*[24]?|add\s*(?:9|11|13)|11|13|2|4|6|7|9|\+|°|ø))*)'
  r'(\/(?:sol|dó|do|ré|re|mi|fá|fa|lá|la|si)[#b]?-?)?'
  r'(\*)?$',
  caseSensitive: false,
);

/// Interpreta um token lido pelo OCR na faixa de acordes.
///
/// [isolado] = o token veio separado do verso (faixa vermelha
/// ou faixa esparsa acima do verso). Solfejo nu ("Mi", "La",
/// "Sol") só é acorde quando isolado: no meio do verso, "la"
/// e "sol" são palavras. Com sufixo ou acidente (Mi-, La7,
/// Sib) o token é acorde em qualquer contexto.
AcordeInterpretado? interpretarAcordeOcr(String bruto, {bool isolado = false}) {
  var texto = bruto.trim();
  if (texto.isEmpty) return null;
  final correcoes = <String>[];
  var media = false;

  // Colchetes da ficha ([La- 6]) fazem parte da grafia.
  var colchetes = false;
  if (texto.startsWith('[') && texto.endsWith(']') && texto.length > 2) {
    colchetes = true;
    texto = texto.substring(1, texto.length - 1).trim();
  }
  // Pontuação de borda que o OCR cola no token.
  texto = texto
      .replaceAll(RegExp(r'^[\s\.,:;!?\(\)\{\}"«»|·]+'), '')
      .replaceAll(RegExp(r'[\s\.,:;!?\(\)\{\}"«»|·]+$'), '');
  if (texto.isEmpty) return null;

  // Símbolos equivalentes: ♯/♭ e travessões viram #/b/-.
  final simbolos = texto
      .replaceAll('♯', '#')
      .replaceAll('♭', 'b')
      .replaceAll(RegExp(r'[—–−]'), '-');
  if (simbolos != texto) {
    correcoes.add('símbolo normalizado');
    texto = simbolos;
  }
  // Hífen do menor lido como ~ ou _ (Mi~ , La_).
  if (RegExp(r'[~_]').hasMatch(texto)) {
    texto = texto.replaceAll(RegExp(r'[~_]'), '-');
    correcoes.add('hífen do menor recuperado');
    media = true;
  }
  // Confusões de dígito na raiz: M1/S1 (1 por i), D0/S0l (0 por o).
  final raizCorrigida = texto
      .replaceFirst(RegExp(r'^[Mm]1'), 'Mi')
      .replaceFirst(RegExp(r'^[Ss]1'), 'Si')
      .replaceFirst(RegExp(r'^[Dd]0'), 'Do')
      .replaceFirst(RegExp(r'^[Ss]0[lL]'), 'Sol');
  if (raizCorrigida != texto) {
    correcoes.add('dígito lido no lugar de letra na raiz');
    media = true;
    texto = raizCorrigida;
  }
  // "rn" por "m" no sufixo (rnaj7, dirn).
  if (RegExp(r'rn', caseSensitive: false).hasMatch(texto)) {
    final corrigido = texto.replaceAll(
      RegExp(r'rn', caseSensitive: false),
      'm',
    );
    if (_regexAcorde.hasMatch(corrigido.replaceAll(' ', ' '))) {
      correcoes.add('"rn" lido no lugar do "m"');
      media = true;
      texto = corrigido;
    }
  }
  // Bemol lido como 6 logo após a raiz (Si6 por Sib): ambíguo,
  // porque Si6 também é acorde possível. Nas fichas do
  // conjunto dourado Sib é frequente e Si6 não aparece, então
  // sugere Sib — mas marcado para revisão, nunca em silêncio.
  final bemolSeis = RegExp(
    r'^(sol|dó|do|ré|re|mi|fá|fa|lá|la|si)6(\s*(?:7|9|11|13|-))?$',
    caseSensitive: false,
  ).firstMatch(texto);
  if (bemolSeis != null) {
    texto = '${bemolSeis.group(1)}b${bemolSeis.group(2) ?? ''}';
    correcoes.add('6 pode ser bemol mal lido; conferir');
    media = true;
  }

  final casamento = _regexAcorde.firstMatch(texto);
  if (casamento == null) return null;

  final raizBruta = casamento.group(1)!.toLowerCase();
  final raiz = _raizes[raizBruta];
  if (raiz == null) return null;
  final acidente = casamento.group(2) ?? '';
  var sufixo = (casamento.group(3) ?? '').replaceAll(RegExp(r'\s+'), ' ');
  // "maj7" colado e "maj 7" espaçado são a mesma grafia da
  // ficha; mantém o espaçamento lido, só apara as pontas.
  sufixo = sufixo.trim();
  final baixo = casamento.group(4) ?? '';
  final asterisco = casamento.group(5) ?? '';

  // Menor duplicado (Re--) é leitura quebrada, não acorde.
  if (RegExp(r'-\s*-').hasMatch(sufixo)) return null;

  // Palavras do verso que casam com solfejo + m: Mim, Dom, Sim.
  if (sufixo == 'm' && acidente.isEmpty && baixo.isEmpty) return null;

  final nu = acidente.isEmpty && sufixo.isEmpty && baixo.isEmpty;
  if (nu && !isolado) return null;

  // Reconstrói só com a raiz na grafia canônica, preservando
  // o espaçamento lido (Fa maj 7, Sol 7, Re- 9, Mi-, La7).
  // baixo/asterisco já estão no texto; as variáveis acima só
  // serviram para validar e decidir o solfejo nu.
  assert(baixo.isEmpty || texto.contains(baixo));
  assert(asterisco.isEmpty || texto.endsWith(asterisco));
  var resultado = raiz + texto.substring(raizBruta.length);
  if (colchetes) resultado = '[$resultado]';

  return AcordeInterpretado(
    texto: resultado,
    confianca: media ? ConfiancaAcorde.media : ConfiancaAcorde.alta,
    correcoes: correcoes,
  );
}
