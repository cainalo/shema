/// Modo sombra do reconhecedor local de fichas (plano em
/// `~/workspace/shema-ia-ficha/RECONHECEDOR-LOCAL.md`).
///
/// Roda a leitura local (tokens do ML Kit + gramática de
/// acordes) ao lado do caminho principal — IA/ponte — e mede
/// o resultado contra a Digital aprovada, sem mostrar nem
/// substituir nada. É essa medição, acumulada ficha a ficha,
/// que um dia diz se o critério de troca do plano (30 fichas
/// reais, 99% dos caracteres, 98% dos acordes na posição) foi
/// atingido. Até lá, quem manda é a IA/ponte.
///
/// O que a sombra acrescenta sobre `analisarElementosFichaDigital`
/// puro, a partir do que as medições de 23–24/12 mostraram:
///
/// - acorde partido pelo OCR em vários tokens ("Fa" "maj" "7",
///   "Re-" "9", "[La-" "6]") volta a ser um acorde só, pela
///   gramática — sem isso "maj" e "7" viravam notas falsas;
/// - linha só de acordes pretos (A marcha é dura, Impropérios,
///   A Espada: acorde preto, só o título é vermelho) é
///   reconhecida pela gramática + geometria da faixa, inclusive
///   acorde nu ("Mi", "Sol"), que a análise pura descartava
///   por exigir sufixo no token preto;
/// - confusão de OCR corrigida pela gramática (M1- → Mi-) e
///   token vermelho não reconhecido entram na lista de revisão
///   focada, nunca em silêncio;
/// - token de verso/acorde com confiança baixa do ML Kit também
///   entra na revisão focada (2026-12-29, semana 4 do plano):
///   sem isso, erro de verso passava em silêncio — a revisão só
///   enxergava acorde. A revisão de confiança não carrega texto
///   de verso (só contagem e menor confiança), porque o registro
///   sobe pela ponte prometendo só números.
library;

import 'dart:math' as math;

import 'ficha_acordes_gramatica.dart';
import 'ficha_digital.dart';
import 'ficha_metricas.dart';

/// Resultado de uma rodada em sombra: a Digital que o caminho
/// local produziria, a medição contra o gabarito aprovado e o
/// que a revisão focada teria de conferir.
/// Abaixo disto, o token do ML Kit vai para a revisão focada.
/// O limiar é do plano (semana 4: confiança por linha/acorde);
/// a medição real em sombra é que vai dizer se 0,70 separa bem
/// erro de leitura certa nesta fonte impressa.
const limiarConfiancaRevisaoSombra = 0.70;

class ResultadoSombraLocal {
  const ResultadoSombraLocal({
    required this.digitalLocal,
    required this.medicao,
    required this.revisoes,
    required this.correcoesAplicadas,
    this.tokensBaixaConfianca = 0,
    this.faixasBaixaConfianca = 0,
  });

  final FichaDigital digitalLocal;
  final MedicaoFicha medicao;

  /// Trechos incertos (correção ambígua, token vermelho sem
  /// interpretação), curtos e em pt-BR.
  final List<String> revisoes;

  /// Quantos acordes a gramática corrigiu ou remontou.
  final int correcoesAplicadas;

  /// Tokens com confiança do OCR abaixo de
  /// [limiarConfiancaRevisaoSombra] e em quantas faixas
  /// (linhas) eles caem — o tamanho da revisão focada que a
  /// troca de padrão exigiria dele por ficha.
  final int tokensBaixaConfianca;
  final int faixasBaixaConfianca;

  /// Registro enxuto para guardar no aparelho e acumular a
  /// medição entre fichas — só números e revisões, sem texto
  /// de verso.
  Map<String, Object?> toJson() => {
    'tituloCerto': medicao.tituloCerto,
    'caracteresGabarito': medicao.caracteresGabarito,
    'errosCaracteres': medicao.errosCaracteres,
    'versosGabarito': medicao.versosGabarito,
    'versosExatos': medicao.versosExatos,
    'versosPerdidos': medicao.versosPerdidos,
    'versosInventados': medicao.versosInventados,
    'acordesGabarito': medicao.acordesGabarito,
    'acordesCertos': medicao.acordesCertos,
    'acordesPosicaoCerta': medicao.acordesPosicaoCerta,
    'erroPosicaoMedio': medicao.erroPosicaoMedio,
    'correcoesAplicadas': correcoesAplicadas,
    'tokensBaixaConfianca': tokensBaixaConfianca,
    'faixasBaixaConfianca': faixasBaixaConfianca,
    'revisoes': revisoes,
  };
}

/// Versos e acordes achatados na ordem de leitura (coluna,
/// bloco, linha), no formato que `medirFicha` compara.
(List<String>, List<AcordeMedicao>) achatarDigital(FichaDigital digital) {
  final versos = <String>[];
  final acordes = <AcordeMedicao>[];
  for (final coluna in digital.colunas) {
    for (final bloco in coluna) {
      for (final linha in bloco.linhas) {
        final indice = versos.length;
        versos.add(linha.texto);
        for (final acorde in linha.acordes) {
          acordes.add(
            AcordeMedicao(
              texto: acorde.texto,
              verso: indice,
              posicao: acorde.posicao,
            ),
          );
        }
      }
    }
  }
  return (versos, acordes);
}

/// Agrupa tokens por faixa horizontal dentro da mesma coluna:
/// mesma altura (centro Y próximo) e mesmo lado da divisória.
/// Sem divisória medida, a ficha inteira é uma coluna só.
List<List<ElementoVisualFicha>> _faixas(
  List<ElementoVisualFicha> elementos,
  double? divisoria,
) {
  final comCaixa =
      [
        for (final e in elementos)
          if (e.caixa != null && e.texto.trim().isNotEmpty) e,
      ]..sort((a, b) {
        final porY = a.caixa!.center.dy.compareTo(b.caixa!.center.dy);
        return porY != 0 ? porY : a.caixa!.left.compareTo(b.caixa!.left);
      });
  final faixas = <List<ElementoVisualFicha>>[];
  for (final elemento in comCaixa) {
    final caixa = elemento.caixa!;
    List<ElementoVisualFicha>? alvo;
    for (final faixa in faixas.reversed.take(4)) {
      final referencia = faixa.first.caixa!;
      final mesmaColuna =
          divisoria == null ||
          (referencia.center.dx < divisoria) == (caixa.center.dx < divisoria);
      if (!mesmaColuna) continue;
      final tolerancia = math.max(
        0.008,
        math.min(caixa.height, referencia.height) * 0.62,
      );
      if ((referencia.center.dy - caixa.center.dy).abs() <= tolerancia) {
        alvo = faixa;
        break;
      }
    }
    if (alvo == null) {
      faixas.add([elemento]);
    } else {
      alvo.add(elemento);
      alvo.sort((a, b) => a.caixa!.left.compareTo(b.caixa!.left));
    }
  }
  return faixas;
}

/// Tenta ler a faixa inteira como sequência de acordes,
/// remontando token partido ("Fa" "maj" "7"). Devolve os
/// acordes interpretados com o token inicial de cada um, ou
/// `null` se algum token não for acorde — verso não vira
/// faixa de acordes só porque começa com "Sol" ou "La".
List<(ElementoVisualFicha, AcordeInterpretado)>? _faixaDeAcordes(
  List<ElementoVisualFicha> faixa,
) {
  // Faixa de acordes é esparsa: muitos tokens curtos é verso.
  if (faixa.length > 12) return null;
  final acordes = <(ElementoVisualFicha, AcordeInterpretado)>[];
  var i = 0;
  while (i < faixa.length) {
    AcordeInterpretado? melhor;
    var consumidos = 0;
    // Maior junção primeiro: "Fa maj 7" antes de "Fa" sozinho.
    for (var n = math.min(3, faixa.length - i); n >= 1; n--) {
      final junto = faixa
          .sublist(i, i + n)
          .map((e) => e.texto.trim())
          .join(' ');
      final interpretado = interpretarAcordeOcr(junto, isolado: true);
      if (interpretado != null) {
        melhor = interpretado;
        consumidos = n;
        break;
      }
    }
    if (melhor == null) return null;
    acordes.add((faixa[i], melhor));
    i += consumidos;
  }
  return acordes;
}

/// Prepara os tokens para a análise local: remonta/corrige
/// acordes pela gramática e marca faixa de acordes pretos como
/// vermelha (é o sinal que a análise usa para "nota acima do
/// verso"). Token de verso passa intacto.
({
  List<ElementoVisualFicha> elementos,
  List<String> revisoes,
  int correcoes,
  int tokensBaixaConfianca,
  int faixasBaixaConfianca,
})
prepararElementosSombra(
  List<ElementoVisualFicha> elementos, {
  double? divisoria,
}) {
  final revisoes = <String>[];
  var correcoes = 0;
  var tokensBaixaConfianca = 0;
  var faixasBaixaConfianca = 0;
  final saida = <ElementoVisualFicha>[];
  // Token sem caixa não entra em faixa; passa como está.
  saida.addAll(elementos.where((e) => e.caixa == null));

  for (final faixa in _faixas(elementos, divisoria)) {
    // Confiança baixa vira revisão focada por faixa, sem texto
    // de verso: o registro sobe pela ponte só com números.
    // Token de 1 caractere (S./A., pontuação) não conta sozinho.
    final baixos = [
      for (final e in faixa)
        if (e.confianca != null &&
            e.confianca! < limiarConfiancaRevisaoSombra &&
            e.texto.trim().length >= 2)
          e,
    ];
    if (baixos.isNotEmpty) {
      tokensBaixaConfianca += baixos.length;
      faixasBaixaConfianca++;
      final menor = baixos
          .map((e) => e.confianca!)
          .reduce((a, b) => a < b ? a : b);
      revisoes.add(
        'confiança baixa do OCR numa faixa: ${baixos.length} '
        'token(s), menor ${menor.toStringAsFixed(2).replaceAll('.', ',')}',
      );
    }
    final acordes = _faixaDeAcordes(faixa);
    // Faixa de acordes de verdade: ou algum token já veio
    // vermelho, ou todos são acordes e pelo menos um tem
    // sufixo/acidente/correção — faixa preta só de solfejo nu
    // ("La la la") é verso cantado, não acorde.
    final faixaEhDeAcordes =
        acordes != null &&
        (faixa.any((e) => e.vermelho) ||
            acordes.any(
              (a) =>
                  a.$2.texto.length > 3 ||
                  a.$2.correcoes.isNotEmpty ||
                  RegExp(r'[-#b0-9\[]').hasMatch(a.$2.texto),
            ));
    if (faixaEhDeAcordes) {
      for (final (origem, acorde) in acordes) {
        final remontado = acorde.texto != origem.texto.trim();
        if (remontado || acorde.correcoes.isNotEmpty) correcoes++;
        if (acorde.precisaRevisao) {
          revisoes.add(
            'acorde "${origem.texto.trim()}" lido como '
            '"${acorde.texto}": ${acorde.correcoes.join('; ')}',
          );
        }
        saida.add(
          ElementoVisualFicha(
            acorde.texto,
            caixa: origem.caixa,
            vermelho: true,
            confianca: origem.confianca,
          ),
        );
      }
      continue;
    }
    // Faixa comum (verso, título, referência): só o token
    // vermelho isolado passa pela gramática; o resto intacto.
    for (final elemento in faixa) {
      if (!elemento.vermelho) {
        saida.add(elemento);
        continue;
      }
      final acorde = interpretarAcordeOcr(elemento.texto, isolado: true);
      if (acorde == null) {
        // Vermelho curto que a gramática não reconhece pode ser
        // acorde mal lido: marca para revisão em vez de sumir.
        // No cabeçalho (topo da ficha) vermelho é o título —
        // esperado, não é revisão.
        if (elemento.texto.trim().length <= 8 &&
            (elemento.caixa?.top ?? 1) > 0.12) {
          revisoes.add(
            'token vermelho não reconhecido: "${elemento.texto.trim()}"',
          );
        }
        saida.add(elemento);
        continue;
      }
      if (acorde.texto != elemento.texto.trim() ||
          acorde.correcoes.isNotEmpty) {
        correcoes++;
      }
      if (acorde.precisaRevisao) {
        revisoes.add(
          'acorde "${elemento.texto.trim()}" lido como '
          '"${acorde.texto}": ${acorde.correcoes.join('; ')}',
        );
      }
      saida.add(
        ElementoVisualFicha(
          acorde.texto,
          caixa: elemento.caixa,
          vermelho: true,
          confianca: elemento.confianca,
        ),
      );
    }
  }
  return (
    elementos: saida,
    revisoes: revisoes,
    correcoes: correcoes,
    tokensBaixaConfianca: tokensBaixaConfianca,
    faixasBaixaConfianca: faixasBaixaConfianca,
  );
}

/// Rodada em sombra completa: leitura local dos [elementos]
/// (tokens do ML Kit, caixa 0..1 na ficha) medida contra a
/// Digital aprovada [gabarito]. Não substitui resultado
/// nenhum — quem chama guarda só a medição.
ResultadoSombraLocal medirSombraLocal({
  required List<ElementoVisualFicha> elementos,
  required FichaDigital gabarito,
  double? divisoria,
  String tituloFallback = '',
  bool colunaUnica = false,
}) {
  final preparado = prepararElementosSombra(elementos, divisoria: divisoria);
  final digitalLocal = analisarElementosFichaDigital(
    preparado.elementos,
    divisoria: divisoria,
    tituloFallback: tituloFallback,
    colunaUnica: colunaUnica,
  );
  final (versosGabarito, acordesGabarito) = achatarDigital(gabarito);
  final (versosLidos, acordesLidos) = achatarDigital(digitalLocal);
  final medicao = medirFicha(
    tituloGabarito: gabarito.titulo,
    tituloLido: digitalLocal.titulo,
    versosGabarito: versosGabarito,
    versosLidos: versosLidos,
    acordesGabarito: acordesGabarito,
    acordesLidos: acordesLidos,
  );
  return ResultadoSombraLocal(
    digitalLocal: digitalLocal,
    medicao: medicao,
    revisoes: preparado.revisoes,
    correcoesAplicadas: preparado.correcoes,
    tokensBaixaConfianca: preparado.tokensBaixaConfianca,
    faixasBaixaConfianca: preparado.faixasBaixaConfianca,
  );
}

// ---------------------------------------------------------------------------
// Registro acumulado no aparelho
// ---------------------------------------------------------------------------

/// Um registro guardado: slug + assinatura da foto + origem
/// ('ponte' ou 'ia') + quando + tempo da leitura local + os
/// números de [ResultadoSombraLocal.toJson]. Só números e
/// revisões curtas — nenhum verso sai da medição.
typedef RegistroSombraLocal = Map<String, Object?>;

int _inteiroRegistro(RegistroSombraLocal registro, String chave) =>
    (registro[chave] as num?)?.toInt() ?? 0;

/// Reconstrói a medição de um registro guardado, para somar
/// fichas medidas em dias diferentes contra o critério.
MedicaoFicha medicaoDoRegistroSombra(RegistroSombraLocal registro) =>
    MedicaoFicha(
      tituloCerto: registro['tituloCerto'] == true,
      caracteresGabarito: _inteiroRegistro(registro, 'caracteresGabarito'),
      errosCaracteres: _inteiroRegistro(registro, 'errosCaracteres'),
      versosGabarito: _inteiroRegistro(registro, 'versosGabarito'),
      versosExatos: _inteiroRegistro(registro, 'versosExatos'),
      versosPerdidos: _inteiroRegistro(registro, 'versosPerdidos'),
      versosInventados: _inteiroRegistro(registro, 'versosInventados'),
      acordesGabarito: _inteiroRegistro(registro, 'acordesGabarito'),
      acordesCertos: _inteiroRegistro(registro, 'acordesCertos'),
      acordesPosicaoCerta: _inteiroRegistro(registro, 'acordesPosicaoCerta'),
      erroPosicaoMedio: (registro['erroPosicaoMedio'] as num?)?.toDouble(),
    );

/// A mesma foto da mesma ficha não mede duas vezes: salvar de
/// novo (retorno repetido da ponte, reabrir o app) não infla o
/// conjunto. Foto nova do mesmo canto mede de novo e fica no
/// histórico — o resumo é que conta só a mais recente por canto.
bool registroSombraJaExiste(
  List<RegistroSombraLocal> registros,
  String slug,
  String assinatura,
) => registros.any((r) => r['slug'] == slug && r['assinatura'] == assinatura);

/// Resumo do acumulado contra o critério de troca do plano.
/// Conta a medição mais recente de cada canto (reescanear o
/// mesmo canto não vira ficha variada nova) e devolve os
/// totais + o que falta, na mesma régua de
/// [faltasParaTrocarPadrao]. Enquanto [faltas] não esvaziar —
/// e faltam ainda o teste cego e o tempo no aparelho — quem
/// manda continua sendo a IA/ponte.
({
  int fichas,
  int titulosCertos,
  double fracaoCaracteresCertos,
  double fracaoAcordesPosicaoCerta,
  int fichasComLinhaErrada,
  int? tempoMedioMs,
  int tokensBaixaConfianca,
  int faixasBaixaConfianca,
  List<String> faltas,
})
resumoSombraLocal(List<RegistroSombraLocal> registros) {
  final recentes = <String, RegistroSombraLocal>{};
  for (final registro in registros) {
    final slug = '${registro['slug'] ?? ''}';
    if (slug.isEmpty) continue;
    recentes[slug] = registro;
  }
  final medicoes = [
    for (final registro in recentes.values) medicaoDoRegistroSombra(registro),
  ];
  final caracteres = medicoes.fold(0, (s, m) => s + m.caracteresGabarito);
  final erros = medicoes.fold(0, (s, m) => s + m.errosCaracteres);
  final acordes = medicoes.fold(0, (s, m) => s + m.acordesGabarito);
  final posicaoCerta = medicoes.fold(0, (s, m) => s + m.acordesPosicaoCerta);
  final tempos = [
    for (final registro in recentes.values)
      if (registro['tempoMs'] is num) (registro['tempoMs'] as num).toInt(),
  ];
  return (
    fichas: medicoes.length,
    titulosCertos: medicoes.where((m) => m.tituloCerto).length,
    fracaoCaracteresCertos: caracteres == 0 ? 1 : 1 - erros / caracteres,
    fracaoAcordesPosicaoCerta: acordes == 0 ? 1 : posicaoCerta / acordes,
    fichasComLinhaErrada: medicoes
        .where((m) => m.temLinhaInventadaOuPerdida)
        .length,
    tempoMedioMs: tempos.isEmpty
        ? null
        : tempos.fold(0, (s, t) => s + t) ~/ tempos.length,
    tokensBaixaConfianca: recentes.values.fold(
      0,
      (s, r) => s + _inteiroRegistro(r, 'tokensBaixaConfianca'),
    ),
    faixasBaixaConfianca: recentes.values.fold(
      0,
      (s, r) => s + _inteiroRegistro(r, 'faixasBaixaConfianca'),
    ),
    faltas: faltasParaTrocarPadrao(medicoes),
  );
}
