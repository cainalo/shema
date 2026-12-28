/// Métricas do reconhecedor local de fichas (plano em
/// `~/workspace/shema-ia-ficha/RECONHECEDOR-LOCAL.md`).
///
/// Compara uma leitura (ML Kit hoje, PP-OCR amanhã) com o
/// gabarito aprovado da mesma ficha — a Digital conferida — e
/// devolve os números do critério de troca do plano: título
/// certo, caracteres dos versos, acordes certos na posição
/// certa, linhas inventadas/perdidas. Sem Flutter e sem UI:
/// roda em teste, em isolate e, um dia, em sombra no aparelho
/// sem substituir o resultado da IA/ponte.
library;

/// Distância de edição (Levenshtein) entre dois textos, por
/// caractere Unicode (acento conta como caractere próprio).
int distanciaEdicao(String a, String b) {
  final ra = a.runes.toList();
  final rb = b.runes.toList();
  if (ra.isEmpty) return rb.length;
  if (rb.isEmpty) return ra.length;
  var anterior = List<int>.generate(rb.length + 1, (i) => i);
  var atual = List<int>.filled(rb.length + 1, 0);
  for (var i = 1; i <= ra.length; i++) {
    atual[0] = i;
    for (var j = 1; j <= rb.length; j++) {
      final substituicao = anterior[j - 1] + (ra[i - 1] == rb[j - 1] ? 0 : 1);
      final remocao = anterior[j] + 1;
      final insercao = atual[j - 1] + 1;
      atual[j] = [
        substituicao,
        remocao,
        insercao,
      ].reduce((x, y) => x < y ? x : y);
    }
    final troca = anterior;
    anterior = atual;
    atual = troca;
  }
  return anterior[rb.length];
}

String _normalizarTexto(String texto) =>
    texto.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Taxa de erro de caractere: 0 = idêntico, 1 = tudo errado.
/// Espaço repetido/quebra de linha não conta como erro.
double taxaErroCaracteres(String gabarito, String lido) {
  final g = _normalizarTexto(gabarito);
  final l = _normalizarTexto(lido);
  if (g.isEmpty) return l.isEmpty ? 0 : 1;
  return distanciaEdicao(g, l) / g.runes.length;
}

/// Um acorde do gabarito ou da leitura, para comparação.
/// [verso] é o índice do verso (na ordem de leitura) a que o
/// acorde pertence; [posicao] é a fração 0..1 do verso onde ele
/// começa, mesma convenção de `AcordeDigital.posicao`.
class AcordeMedicao {
  const AcordeMedicao({
    required this.texto,
    required this.verso,
    required this.posicao,
  });

  final String texto;
  final int verso;
  final double posicao;
}

/// Grafia comparável do acorde: sem espaços, ♯/♭ viram #/b e o
/// acento do solfejo não distingue (Re = Ré, La = Lá) — a ficha
/// usa as duas grafias e a troca de tom já as trata como iguais.
String normalizarAcordeMedicao(String texto) => texto
    .replaceAll(RegExp(r'[\s\[\]]+'), '')
    .replaceAll('♯', '#')
    .replaceAll('♭', 'b')
    .replaceAll('—', '-')
    .replaceAll('–', '-')
    .toLowerCase()
    .replaceAll('ó', 'o')
    .replaceAll('é', 'e')
    .replaceAll('á', 'a');

/// Resultado da comparação de uma ficha lida com o gabarito.
class MedicaoFicha {
  const MedicaoFicha({
    required this.tituloCerto,
    required this.caracteresGabarito,
    required this.errosCaracteres,
    required this.versosGabarito,
    required this.versosExatos,
    required this.versosPerdidos,
    required this.versosInventados,
    required this.acordesGabarito,
    required this.acordesCertos,
    required this.acordesPosicaoCerta,
    required this.erroPosicaoMedio,
  });

  final bool tituloCerto;
  final int caracteresGabarito;
  final int errosCaracteres;
  final int versosGabarito;

  /// Versos lidos idênticos ao gabarito (na ordem, por alinhamento).
  final int versosExatos;

  /// Versos do gabarito sem correspondente na leitura.
  final int versosPerdidos;

  /// Versos lidos sem correspondente no gabarito.
  final int versosInventados;

  final int acordesGabarito;

  /// Acordes com texto certo no verso certo.
  final int acordesCertos;

  /// Dos certos, os que também estão na posição certa
  /// (dentro da tolerância pedida na medição).
  final int acordesPosicaoCerta;

  /// Erro médio de posição dos acordes certos, em fração do
  /// verso; `null` quando nenhum acorde casou.
  final double? erroPosicaoMedio;

  double get fracaoCaracteresCertos =>
      caracteresGabarito == 0 ? 1 : 1 - errosCaracteres / caracteresGabarito;

  double get fracaoAcordesCertos =>
      acordesGabarito == 0 ? 1 : acordesCertos / acordesGabarito;

  double get fracaoAcordesPosicaoCerta =>
      acordesGabarito == 0 ? 1 : acordesPosicaoCerta / acordesGabarito;

  bool get temLinhaInventadaOuPerdida =>
      versosPerdidos > 0 || versosInventados > 0;
}

/// Compara a leitura de uma ficha com o gabarito aprovado.
///
/// Versos são alinhados por distância de edição entre as listas
/// (verso substituído conta como perdido + inventado quando o
/// texto difere demais para ser o mesmo verso com erro de OCR:
/// acima de [limiarVersoDiferente] de erro de caractere).
/// Acordes casam um a um, no mesmo verso, pelo texto normalizado,
/// preferindo a posição mais próxima; posição certa é erro até
/// [toleranciaPosicao] do verso (padrão 0,04 ≈ uma sílaba curta).
MedicaoFicha medirFicha({
  required String tituloGabarito,
  required String tituloLido,
  required List<String> versosGabarito,
  required List<String> versosLidos,
  required List<AcordeMedicao> acordesGabarito,
  required List<AcordeMedicao> acordesLidos,
  double toleranciaPosicao = 0.04,
  double limiarVersoDiferente = 0.5,
}) {
  final gab = versosGabarito.map(_normalizarTexto).toList();
  final lidos = versosLidos.map(_normalizarTexto).toList();

  // Alinhamento de versos por programação dinâmica: casar,
  // perder (gabarito sem leitura) ou inventar (leitura sem
  // gabarito), minimizando o erro total de caracteres.
  final n = gab.length;
  final m = lidos.length;
  final custo = List.generate(n + 1, (_) => List<double>.filled(m + 1, 0));
  final acao = List.generate(n + 1, (_) => List<String>.filled(m + 1, ''));
  for (var i = 1; i <= n; i++) {
    custo[i][0] = i.toDouble();
    acao[i][0] = 'perder';
  }
  for (var j = 1; j <= m; j++) {
    custo[0][j] = j.toDouble();
    acao[0][j] = 'inventar';
  }
  for (var i = 1; i <= n; i++) {
    for (var j = 1; j <= m; j++) {
      final erro = taxaErroCaracteres(gab[i - 1], lidos[j - 1]);
      final casar = custo[i - 1][j - 1] + erro;
      final perder = custo[i - 1][j] + 1;
      final inventar = custo[i][j - 1] + 1;
      if (casar <= perder && casar <= inventar) {
        custo[i][j] = casar;
        acao[i][j] = 'casar';
      } else if (perder <= inventar) {
        custo[i][j] = perder;
        acao[i][j] = 'perder';
      } else {
        custo[i][j] = inventar;
        acao[i][j] = 'inventar';
      }
    }
  }
  var exatos = 0;
  var perdidos = 0;
  var inventados = 0;
  var errosCaracteres = 0;
  var i = n;
  var j = m;
  while (i > 0 || j > 0) {
    final passo = (i == 0)
        ? 'inventar'
        : (j == 0)
        ? 'perder'
        : acao[i][j];
    switch (passo) {
      case 'casar':
        final erro = taxaErroCaracteres(gab[i - 1], lidos[j - 1]);
        if (erro > limiarVersoDiferente) {
          perdidos++;
          inventados++;
          errosCaracteres += gab[i - 1].runes.length;
        } else {
          if (erro == 0) exatos++;
          errosCaracteres += distanciaEdicao(gab[i - 1], lidos[j - 1]);
        }
        i--;
        j--;
      case 'perder':
        perdidos++;
        errosCaracteres += gab[i - 1].runes.length;
        i--;
      default:
        inventados++;
        j--;
    }
  }

  // Acordes: casamento guloso um a um no mesmo verso.
  final restantes = [...acordesLidos];
  var certos = 0;
  var posicaoCerta = 0;
  var somaErroPosicao = 0.0;
  for (final esperado in acordesGabarito) {
    var melhor = -1;
    var melhorErro = double.infinity;
    for (var k = 0; k < restantes.length; k++) {
      final candidato = restantes[k];
      if (candidato.verso != esperado.verso) continue;
      if (normalizarAcordeMedicao(candidato.texto) !=
          normalizarAcordeMedicao(esperado.texto)) {
        continue;
      }
      final erro = (candidato.posicao - esperado.posicao).abs();
      if (erro < melhorErro) {
        melhorErro = erro;
        melhor = k;
      }
    }
    if (melhor < 0) continue;
    restantes.removeAt(melhor);
    certos++;
    somaErroPosicao += melhorErro;
    if (melhorErro <= toleranciaPosicao) posicaoCerta++;
  }

  return MedicaoFicha(
    tituloCerto:
        _normalizarTexto(tituloGabarito).toLowerCase() ==
        _normalizarTexto(tituloLido).toLowerCase(),
    caracteresGabarito: gab.fold(0, (soma, v) => soma + v.runes.length),
    errosCaracteres: errosCaracteres,
    versosGabarito: n,
    versosExatos: exatos,
    versosPerdidos: perdidos,
    versosInventados: inventados,
    acordesGabarito: acordesGabarito.length,
    acordesCertos: certos,
    acordesPosicaoCerta: posicaoCerta,
    erroPosicaoMedio: certos == 0 ? null : somaErroPosicao / certos,
  );
}

/// O que falta para o reconhecedor local virar o padrão, pelo
/// critério do plano. Lista vazia = critério atingido nas
/// fichas medidas (ainda falta o teste cego contra a IA e o
/// tempo no aparelho, que não são números desta medição).
List<String> faltasParaTrocarPadrao(List<MedicaoFicha> medicoes) {
  final faltas = <String>[];
  if (medicoes.length < 30) {
    faltas.add(
      'só ${medicoes.length} fichas medidas; o critério pede pelo menos 30',
    );
  }
  if (medicoes.isEmpty) return faltas;

  final titulosErrados = medicoes.where((m) => !m.tituloCerto).length;
  if (titulosErrados > 0) {
    faltas.add(
      'título errado em $titulosErrados ficha(s); o critério pede 100%',
    );
  }
  final caracteres = medicoes.fold(0, (s, m) => s + m.caracteresGabarito);
  final erros = medicoes.fold(0, (s, m) => s + m.errosCaracteres);
  final fracaoCaracteres = caracteres == 0 ? 1.0 : 1 - erros / caracteres;
  if (fracaoCaracteres < 0.99) {
    faltas.add(
      'caracteres dos versos certos em '
      '${(fracaoCaracteres * 100).toStringAsFixed(2)}%; o critério pede 99%',
    );
  }
  final acordes = medicoes.fold(0, (s, m) => s + m.acordesGabarito);
  final posicaoCerta = medicoes.fold(0, (s, m) => s + m.acordesPosicaoCerta);
  final fracaoAcordes = acordes == 0 ? 1.0 : posicaoCerta / acordes;
  if (fracaoAcordes < 0.98) {
    faltas.add(
      'acordes certos na posição certa em '
      '${(fracaoAcordes * 100).toStringAsFixed(2)}%; o critério pede 98%',
    );
  }
  final comLinhaErrada = medicoes
      .where((m) => m.temLinhaInventadaOuPerdida)
      .length;
  if (comLinhaErrada / medicoes.length > 0.02) {
    faltas.add(
      'linha inventada/perdida em $comLinhaErrada de ${medicoes.length} '
      'fichas; o critério pede no máximo 2%',
    );
  }
  return faltas;
}
