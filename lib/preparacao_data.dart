/// Data, hora, contagem e avisos da preparação — lógica pura, testável.
///
/// A celebração guarda [CelebracaoPreparacao.dataHora] estruturado; o
/// campo antigo `Preparacao.data` (texto livre) continua existindo para
/// JSON antigo e sala QR de versões anteriores: na leitura, um texto que
/// dá para entender como data vira a data da primeira celebração; na
/// escrita, `data` sai como ISO da primeira celebração marcada.
library;

import 'models.dart';

const _diasSemana = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];
const _meses = [
  'jan',
  'fev',
  'mar',
  'abr',
  'mai',
  'jun',
  'jul',
  'ago',
  'set',
  'out',
  'nov',
  'dez',
];

String _dois(int n) => n.toString().padLeft(2, '0');

/// "19h" ou "19h30".
String formatarHora(DateTime d) =>
    d.minute == 0 ? '${d.hour}h' : '${d.hour}h${_dois(d.minute)}';

/// "sáb, 20 de dez · 19h" — título curto, sem letrinha.
String formatarDataHora(DateTime d) =>
    '${_diasSemana[d.weekday - 1]}, ${d.day} de ${_meses[d.month - 1]}'
    ' · ${formatarHora(d)}';

/// Entende o `data` antigo (implementação em models.dart, para a
/// migração valer já na leitura do JSON).
DateTime? interpretarDataAntiga(String texto, {DateTime? agora}) =>
    interpretarDataPreparacao(texto, agora: agora);

/// Contagem discreta para título/selo: "hoje às 19h", "amanhã às 19h",
/// "em 3 dias · sáb, 20 de dez · 19h", "em 2h30". Passou: "já passou".
String rotuloContagem(DateTime dataHora, {DateTime? agora}) {
  final agoraReal = agora ?? DateTime.now();
  final falta = dataHora.difference(agoraReal);
  if (falta.isNegative) {
    final hoje = DateTime(agoraReal.year, agoraReal.month, agoraReal.day);
    final dia = DateTime(dataHora.year, dataHora.month, dataHora.day);
    return dia == hoje ? 'já começou' : 'já passou';
  }
  if (falta < const Duration(hours: 12)) {
    final horas = falta.inHours;
    final minutos = falta.inMinutes % 60;
    if (horas == 0) return 'em ${falta.inMinutes} min';
    return minutos == 0 ? 'em ${horas}h' : 'em ${horas}h${_dois(minutos)}';
  }
  final hoje = DateTime(agoraReal.year, agoraReal.month, agoraReal.day);
  final dia = DateTime(dataHora.year, dataHora.month, dataHora.day);
  final dias = dia.difference(hoje).inDays;
  if (dias == 0) return 'hoje às ${formatarHora(dataHora)}';
  if (dias == 1) return 'amanhã às ${formatarHora(dataHora)}';
  return 'em $dias dias · ${formatarDataHora(dataHora)}';
}

/// Contagem curta para acompanhar um título: "em 7 dias", "amanhã 19h".
String contagemCurta(DateTime dataHora, {DateTime? agora}) {
  final agoraReal = agora ?? DateTime.now();
  final falta = dataHora.difference(agoraReal);
  if (falta.isNegative) return 'já passou';
  if (falta < const Duration(hours: 12)) {
    return rotuloContagem(dataHora, agora: agoraReal);
  }
  final hoje = DateTime(agoraReal.year, agoraReal.month, agoraReal.day);
  final dia = DateTime(dataHora.year, dataHora.month, dataHora.day);
  final dias = dia.difference(hoje).inDays;
  if (dias == 0) return 'hoje ${formatarHora(dataHora)}';
  if (dias == 1) return 'amanhã ${formatarHora(dataHora)}';
  return 'em $dias dias';
}

/// A próxima celebração marcada (ainda não passada) entre preparações.
({Preparacao preparacao, CelebracaoPreparacao celebracao})?
proximaCelebracaoMarcada(List<Preparacao> preparacoes, {DateTime? agora}) {
  final agoraReal = agora ?? DateTime.now();
  ({Preparacao preparacao, CelebracaoPreparacao celebracao})? melhor;
  for (final p in preparacoes) {
    for (final c in p.celebracoes) {
      final d = c.dataHora;
      if (d == null || d.isBefore(agoraReal)) continue;
      if (melhor == null || d.isBefore(melhor.celebracao.dataHora!)) {
        melhor = (preparacao: p, celebracao: c);
      }
    }
  }
  return melhor;
}

/// Um marco da preparação: o encontro para preparar ou uma celebração.
class MarcoPreparacao {
  const MarcoPreparacao({
    required this.preparacao,
    required this.titulo,
    required this.dataHora,
    required this.ehEncontro,
  });

  final Preparacao preparacao;

  /// "Encontro de preparação" ou o título da celebração.
  final String titulo;
  final DateTime dataHora;
  final bool ehEncontro;
}

/// O próximo marco entre preparações: encontro de preparação ou
/// celebração, o que estiver chegando primeiro.
MarcoPreparacao? proximoMarco(List<Preparacao> preparacoes, {DateTime? agora}) {
  final agoraReal = agora ?? DateTime.now();
  MarcoPreparacao? melhor;
  void considerar(MarcoPreparacao marco) {
    if (marco.dataHora.isBefore(agoraReal)) return;
    if (melhor == null || marco.dataHora.isBefore(melhor!.dataHora)) {
      melhor = marco;
    }
  }

  for (final p in preparacoes) {
    if (p.encontroDataHora != null) {
      considerar(
        MarcoPreparacao(
          preparacao: p,
          titulo: 'Encontro de preparação',
          dataHora: p.encontroDataHora!,
          ehEncontro: true,
        ),
      );
    }
    for (final c in p.celebracoes) {
      if (c.dataHora != null) {
        considerar(
          MarcoPreparacao(
            preparacao: p,
            titulo: c.titulo,
            dataHora: c.dataHora!,
            ehEncontro: false,
          ),
        );
      }
    }
  }
  return melhor;
}

/// Um aviso local a agendar no aparelho.
class MomentoAviso {
  const MomentoAviso(this.quando, this.rotulo);
  final DateTime quando;

  /// "amanhã" (1 dia antes) ou "daqui a pouco" (2h antes / em cima).
  final String rotulo;
}

/// Avisos de uma celebração: 1 dia antes e 2h antes. Se os dois já
/// passaram mas a celebração ainda vem, um aviso daqui a 1 minuto —
/// marcar a data em cima da hora também avisa.
List<MomentoAviso> momentosAviso(DateTime dataHora, {DateTime? agora}) {
  final agoraReal = agora ?? DateTime.now();
  if (!dataHora.isAfter(agoraReal)) return const [];
  final candidatos = [
    MomentoAviso(dataHora.subtract(const Duration(days: 1)), 'amanhã'),
    MomentoAviso(dataHora.subtract(const Duration(hours: 2)), 'daqui a pouco'),
  ];
  final futuros = [
    for (final m in candidatos)
      if (m.quando.isAfter(agoraReal)) m,
  ];
  if (futuros.isNotEmpty) return futuros;
  return [
    MomentoAviso(agoraReal.add(const Duration(minutes: 1)), 'daqui a pouco'),
  ];
}

/// Id estável da notificação: mesma preparação/celebração/momento gera
/// sempre o mesmo id, então reagendar substitui e desligar cancela.
int idAviso(String preparacaoId, int indiceCelebracao, int indiceMomento) {
  var hash = 0x2c1b3c4d;
  for (final c in preparacaoId.codeUnits) {
    // 26 bits: id final (x32 + índices) cabe no int32 do Android.
    hash = ((hash * 31) + c) & 0x03ffffff;
  }
  return hash * 32 + indiceCelebracao * 4 + indiceMomento;
}

/// Título do botão de escrever, conforme a parte.
String rotuloEscreverParte(PartePreparacao parte) {
  final escrita = parte.texto.trim().isNotEmpty;
  final base = switch (parte.categoria) {
    'monicao' || 'monicao-canto' => 'a monição',
    'catequese' => 'a catequese',
    'leitura' => 'a leitura',
    'evangelho' => 'o Evangelho',
    'canto' || 'canto-resposta' => 'o canto',
    'questionario' => 'o grupo',
    _ => 'minha parte',
  };
  return escrita ? 'Minha parte escrita' : 'Escrever $base';
}

/// Título da tela de escrita/leitura da parte.
String tituloTextoParte(PartePreparacao parte) => switch (parte.categoria) {
  'monicao' || 'monicao-canto' => 'Minha monição',
  'catequese' => 'Minha catequese',
  'leitura' => 'Minha leitura',
  'evangelho' => 'Evangelho',
  'canto' || 'canto-resposta' => 'Meu canto',
  'questionario' => 'Meu grupo',
  _ => 'Minha parte',
};

int contarPalavras(String texto) =>
    texto.trim().isEmpty ? 0 : texto.trim().split(RegExp(r'\s+')).length;

/// Pagina o texto para leitura em fonte grande, sem rolagem: corta em
/// fim de parágrafo, depois em fim de frase, depois em palavra — nunca
/// no meio de uma palavra (salvo palavra maior que a página).
List<String> paginarTexto(String texto, {required int maxCaracteres}) {
  final limpo = texto.trim();
  if (limpo.isEmpty) return const [''];
  if (maxCaracteres < 40) maxCaracteres = 40;
  final paginas = <String>[];
  var resto = limpo;
  while (resto.length > maxCaracteres) {
    var corte = resto.lastIndexOf('\n\n', maxCaracteres);
    if (corte < maxCaracteres ~/ 3) {
      corte = _ultimoFimDeFrase(resto, maxCaracteres);
    }
    if (corte < maxCaracteres ~/ 3) {
      corte = resto.lastIndexOf(' ', maxCaracteres);
    }
    if (corte <= 0) corte = maxCaracteres;
    paginas.add(resto.substring(0, corte).trim());
    resto = resto.substring(corte).trim();
  }
  if (resto.isNotEmpty) paginas.add(resto);
  return paginas.isEmpty ? const [''] : paginas;
}

int _ultimoFimDeFrase(String texto, int limite) {
  var melhor = -1;
  for (final fim in ['. ', '! ', '? ', '.\n', '!\n', '?\n']) {
    final i = texto.lastIndexOf(fim, limite);
    if (i > melhor) melhor = i + 1;
  }
  return melhor;
}
