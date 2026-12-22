/// Modelos do Dabar: perfil, mural, cantos, preparação, ranking e bots.
library;

import 'dart:convert';

import 'avatar.dart';

/// Intenção anotada para o terço: aparece depois do primeiro
/// mistério enquanto não for marcada como já foi nem excluída.
class IntencaoTerco {
  IntencaoTerco({
    required this.texto,
    this.feita = false,
    this.categoria = 'familia',
    String? imagem,
    this.cor = 0,
  }) : imagem = imagem ?? categoria;

  String texto;
  bool feita;

  /// Categoria do cartão: familia, saude, fe, trabalho-estudos,
  /// comunidade, gratidao, almas ou paz-protecao.
  String categoria;

  /// Arte escolhida para o cartão. Começa sendo a da categoria, mas
  /// pode ser trocada por qualquer uma das artes das intenções.
  String imagem;

  /// Cor de destaque do cartão, na paleta das intenções.
  int cor;

  Map<String, dynamic> toJson() => {
    'texto': texto,
    'feita': feita,
    'categoria': categoria,
    'imagem': imagem,
    'cor': cor,
  };

  static IntencaoTerco fromJson(Map<String, dynamic> j) {
    final categoria = j['categoria'] as String? ?? 'familia';
    return IntencaoTerco(
      texto: j['texto'] as String? ?? '',
      feita: j['feita'] as bool? ?? false,
      categoria: categoria,
      imagem: j['imagem'] as String? ?? categoria,
      cor: (j['cor'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Uma novidade de UMA versão: é o que a tela de atualização mostra
/// antes de baixar e o que o tour em stories mostra na primeira
/// abertura depois de instalar. Nunca acumula versões antigas.
class NovidadeAtualizacao {
  const NovidadeAtualizacao({
    required this.titulo,
    this.descricao = '',
    this.imagem = '',
  });

  final String titulo;
  final String descricao;

  /// Print da tela nova: caminho de asset (`assets/novidades/...`,
  /// embutido na versão nova e buscado no GitHub pela versão antiga
  /// na prévia) ou URL https. Vazio usa arte da casa de reserva.
  final String imagem;

  Map<String, dynamic> toJson() => {
    'titulo': titulo,
    'descricao': descricao,
    'imagem': imagem,
  };

  static NovidadeAtualizacao fromJson(Map<String, dynamic> j) =>
      NovidadeAtualizacao(
        titulo: j['titulo'] as String? ?? '',
        descricao: j['descricao'] as String? ?? '',
        imagem: j['imagem'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      other is NovidadeAtualizacao &&
      other.titulo == titulo &&
      other.descricao == descricao &&
      other.imagem == imagem;

  @override
  int get hashCode => Object.hash(titulo, descricao, imagem);
}

class Perfil {
  Perfil({
    this.nome = '',
    this.estilo = const EstiloAvatar(),
    this.pontos = 0,
    this.titulo = 'Chegando agora',
    this.sequenciaDias = 0,
    this.ultimoDia = '',
    Set<String>? favoritos,
    Map<String, int>? pontosPorArea,
    this.somLigado = true,
    this.vozPerfil = 'serena',
    this.vozAparelho = '',
    this.vozAutomaticaTerco = false,
    this.tercoConjunto = '',
    this.tercoPasso = 0,
    this.tercoIdioma = 'portugues',
    this.versaoVista = '',
    this.tourPendenteVersao = '',
    List<NovidadeAtualizacao>? tourPendenteNovidades,
    this.areasVisitadas = const {},
    List<IntencaoTerco>? intencoesTerco,
  }) : favoritos = favoritos ?? {},
       pontosPorArea = pontosPorArea ?? {},
       intencoesTerco = intencoesTerco ?? [],
       tourPendenteNovidades = tourPendenteNovidades ?? [];

  String nome;
  EstiloAvatar estilo;
  int pontos;
  String titulo;
  int sequenciaDias;
  String ultimoDia;
  final Set<String> favoritos;
  final Map<String, int> pontosPorArea;
  bool somLigado;
  String vozPerfil;
  String vozAparelho;
  bool vozAutomaticaTerco;
  String tercoConjunto;
  int tercoPasso;
  String tercoIdioma;
  String versaoVista;

  /// Tour guardado ao baixar uma atualização: na primeira abertura
  /// daquela versão ele aparece uma vez e é apagado. Só as
  /// novidades daquela versão, nunca o histórico inteiro.
  String tourPendenteVersao;
  List<NovidadeAtualizacao> tourPendenteNovidades;
  Set<String> areasVisitadas;
  final List<IntencaoTerco> intencoesTerco;

  /// Intenções que ainda entram no terço.
  List<String> get intencoesAtivas => [
    for (final i in intencoesTerco)
      if (!i.feita && i.texto.trim().isNotEmpty) i.texto.trim(),
  ];

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'estilo': estilo.codificar(),
    'pontos': pontos,
    'titulo': titulo,
    'sequenciaDias': sequenciaDias,
    'ultimoDia': ultimoDia,
    'favoritos': favoritos.toList(),
    'pontosPorArea': pontosPorArea,
    'somLigado': somLigado,
    'vozPerfil': vozPerfil,
    'vozAparelho': vozAparelho,
    'vozAutomaticaTerco': vozAutomaticaTerco,
    'tercoConjunto': tercoConjunto,
    'tercoPasso': tercoPasso,
    'tercoIdioma': tercoIdioma,
    'versaoVista': versaoVista,
    'tourPendenteVersao': tourPendenteVersao,
    'tourPendenteNovidades': [
      for (final n in tourPendenteNovidades) n.toJson(),
    ],
    'areasVisitadas': areasVisitadas.toList(),
    'intencoesTerco': [for (final i in intencoesTerco) i.toJson()],
  };

  static Perfil fromJson(Map<String, dynamic> j) => Perfil(
    nome: j['nome'] as String? ?? '',
    estilo: EstiloAvatar.decodificar(j['estilo'] as String?),
    pontos: (j['pontos'] as num?)?.toInt() ?? 0,
    titulo: j['titulo'] as String? ?? 'Chegando agora',
    sequenciaDias: (j['sequenciaDias'] as num?)?.toInt() ?? 0,
    ultimoDia: j['ultimoDia'] as String? ?? '',
    favoritos: {...?(j['favoritos'] as List?)?.map((e) => '$e')},
    pontosPorArea: {
      for (final e in ((j['pontosPorArea'] as Map?) ?? {}).entries)
        '${e.key}': (e.value as num).toInt(),
    },
    somLigado: j['somLigado'] as bool? ?? true,
    vozPerfil: j['vozPerfil'] as String? ?? 'serena',
    vozAparelho: j['vozAparelho'] as String? ?? '',
    vozAutomaticaTerco: j['vozAutomaticaTerco'] as bool? ?? false,
    tercoConjunto: j['tercoConjunto'] as String? ?? '',
    tercoPasso: (j['tercoPasso'] as num?)?.toInt() ?? 0,
    tercoIdioma: j['tercoIdioma'] as String? ?? 'portugues',
    versaoVista: j['versaoVista'] as String? ?? '',
    tourPendenteVersao: j['tourPendenteVersao'] as String? ?? '',
    tourPendenteNovidades: [
      for (final e in (j['tourPendenteNovidades'] as List?) ?? const [])
        if (e is Map)
          NovidadeAtualizacao.fromJson(Map<String, dynamic>.from(e)),
    ],
    areasVisitadas: {...?(j['areasVisitadas'] as List?)?.map((e) => '$e')},
    intencoesTerco: [
      for (final e in (j['intencoesTerco'] as List?) ?? const [])
        if (e is Map) IntencaoTerco.fromJson(Map<String, dynamic>.from(e)),
    ],
  );

  /// Registra o dia de uso (sequência), sem moeda nem recompensa.
  bool registrarDia(DateTime agora) {
    final hoje =
        '${agora.year}-${agora.month.toString().padLeft(2, '0')}-${agora.day.toString().padLeft(2, '0')}';
    if (ultimoDia == hoje) return false;
    final ontem = agora.subtract(const Duration(days: 1));
    final ontemStr =
        '${ontem.year}-${ontem.month.toString().padLeft(2, '0')}-${ontem.day.toString().padLeft(2, '0')}';
    sequenciaDias = ultimoDia == ontemStr ? sequenciaDias + 1 : 1;
    ultimoDia = hoje;
    return true;
  }

  void ganhar({int pontosGanhos = 0, String area = ''}) {
    pontos += pontosGanhos;
    if (area.isNotEmpty && pontosGanhos != 0) {
      pontosPorArea[area] = (pontosPorArea[area] ?? 0) + pontosGanhos;
    }
    titulo = tituloPorPontos(pontos, tituloAtual: titulo);
  }
}

String tituloPorPontos(int pontos, {String tituloAtual = ''}) {
  const escada = <(int, String)>[
    (0, 'Chegando agora'),
    (80, 'Amigo da casa'),
    (200, 'Cantor de chuveiro'),
    (450, 'Salmista em formação'),
    (900, 'Guardião do álbum'),
    (1600, 'Voz da comunidade'),
    (2800, 'Peregrino fiel'),
    (4500, 'Filho da manhã de Páscoa'),
  ];
  var atual = escada.first.$2;
  for (final (limite, nome) in escada) {
    if (pontos >= limite) atual = nome;
  }
  // Título escolhido no perfil não é sobrescrito pela escada automática.
  if (tituloAtual.isNotEmpty &&
      !escada.any((e) => e.$2 == tituloAtual) &&
      tituloAtual != 'Chegando agora') {
    return tituloAtual;
  }
  return atual;
}

/// Item partilhado no mural/álbum. Mídia fica em arquivo local ([caminho])
/// ou, vinda da sala, em base64 ([base64]) até ser guardada no aparelho.
class Partilha {
  Partilha({
    required this.id,
    required this.tipo, // foto | video | audio
    required this.autor,
    required this.estiloAutor,
    this.legenda = '',
    this.categoria = 'Convivência',
    this.caminho,
    this.base64,
    this.consentimento = false,
    Set<String>? reacoes,
    DateTime? criadaEm,
  }) : reacoes = reacoes ?? {},
       criadaEm = criadaEm ?? DateTime.now();

  final String id;
  final String tipo;
  final String autor;
  final String estiloAutor;
  String legenda;
  String categoria;
  String? caminho;
  String? base64;
  bool consentimento;
  final Set<String> reacoes;
  final DateTime criadaEm;

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'id': id,
    'tipo': tipo,
    'autor': autor,
    'estiloAutor': estiloAutor,
    'legenda': legenda,
    'categoria': categoria,
    'caminho': caminho,
    if (comMidia) 'base64': base64,
    'consentimento': consentimento,
    'reacoes': reacoes.toList(),
    'criadaEm': criadaEm.toIso8601String(),
  };

  static Partilha fromJson(Map<String, dynamic> j) => Partilha(
    id: j['id'] as String,
    tipo: j['tipo'] as String? ?? 'foto',
    autor: j['autor'] as String? ?? '',
    estiloAutor: j['estiloAutor'] as String? ?? '',
    legenda: j['legenda'] as String? ?? '',
    categoria: j['categoria'] as String? ?? 'Convivência',
    caminho: j['caminho'] as String?,
    base64: j['base64'] as String?,
    consentimento: j['consentimento'] as bool? ?? false,
    reacoes: {...?(j['reacoes'] as List?)?.map((e) => '$e')},
    criadaEm:
        DateTime.tryParse(j['criadaEm'] as String? ?? '') ?? DateTime.now(),
  );
}

/// Canto partilhado: gravação de quem enviou, sem letra/gravação de terceiros.
class Canto {
  Canto({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.estiloAutor,
    this.momento = 'Acolhida',
    this.caminho,
    this.base64,
    this.duracaoSegundos = 0,
    Set<String>? reacoes,
    DateTime? criadoEm,
  }) : reacoes = reacoes ?? {},
       criadoEm = criadoEm ?? DateTime.now();

  final String id;
  String titulo;
  final String autor;
  final String estiloAutor;
  String momento;
  String? caminho;
  String? base64;
  int duracaoSegundos;
  final Set<String> reacoes;
  final DateTime criadoEm;

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'id': id,
    'titulo': titulo,
    'autor': autor,
    'estiloAutor': estiloAutor,
    'momento': momento,
    'caminho': caminho,
    if (comMidia) 'base64': base64,
    'duracaoSegundos': duracaoSegundos,
    'reacoes': reacoes.toList(),
    'criadoEm': criadoEm.toIso8601String(),
  };

  static Canto fromJson(Map<String, dynamic> j) => Canto(
    id: j['id'] as String,
    titulo: j['titulo'] as String? ?? 'Canto sem título',
    autor: j['autor'] as String? ?? '',
    estiloAutor: j['estiloAutor'] as String? ?? '',
    momento: j['momento'] as String? ?? 'Acolhida',
    caminho: j['caminho'] as String?,
    base64: j['base64'] as String?,
    duracaoSegundos: (j['duracaoSegundos'] as num?)?.toInt() ?? 0,
    reacoes: {...?(j['reacoes'] as List?)?.map((e) => '$e')},
    criadoEm:
        DateTime.tryParse(j['criadoEm'] as String? ?? '') ?? DateTime.now(),
  );
}

const momentosCanto = [
  'Acolhida',
  'Salmo',
  'Paz',
  'Comunhão',
  'Saída',
  'Convivência',
];

const categoriasMural = [
  'Tudo',
  'Celebração',
  'Preparação',
  'Convivência',
  'Missão',
  'Família',
  'Liturgia',
];

/// Parte de uma celebração preparada: monição, canto, leitura, catequese…
/// [responsavel] é quem faz; [canto] é o nome escolhido no catálogo do
/// Caminho; [referencia] guarda a leitura (ex.: "Is 11,1-10").
class PartePreparacao {
  PartePreparacao({
    required this.nome,
    this.categoria = 'parte',
    this.responsavel = '',
    this.estiloResponsavel = '',
    this.estado = 'a fazer',
    this.nota = '',
    this.texto = '',
    this.canto = '',
    this.referencia = '',
    this.textoLeitura = '',
    this.audioCaminho,
    this.audioBase64,
  });

  String nome;
  String categoria;
  String responsavel;
  String estiloResponsavel;
  String estado;
  String nota;

  /// A parte escrita por quem faz: monição, catequese, anotações da
  /// leitura/canto. Campo novo; JSON antigo sem ele lê vazio, e a
  /// [nota] curta continua existindo e sincronizando como antes.
  String texto;
  String canto;
  String referencia;

  /// Texto dos versículos escolhidos no menu da Bíblia.
  String textoLeitura;
  String? audioCaminho;
  String? audioBase64;

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'nome': nome,
    'categoria': categoria,
    'responsavel': responsavel,
    'estiloResponsavel': estiloResponsavel,
    'estado': estado,
    'nota': nota,
    'texto': texto,
    'canto': canto,
    'referencia': referencia,
    'textoLeitura': textoLeitura,
    'audioCaminho': audioCaminho,
    if (comMidia) 'audioBase64': audioBase64,
  };

  static PartePreparacao fromJson(Map<String, dynamic> j) => PartePreparacao(
    nome: j['nome'] as String? ?? '',
    categoria: j['categoria'] as String? ?? 'parte',
    responsavel: j['responsavel'] as String? ?? '',
    estiloResponsavel: j['estiloResponsavel'] as String? ?? '',
    estado: j['estado'] as String? ?? 'a fazer',
    nota: j['nota'] as String? ?? '',
    texto: j['texto'] as String? ?? '',
    canto: j['canto'] as String? ?? '',
    referencia: j['referencia'] as String? ?? '',
    textoLeitura: j['textoLeitura'] as String? ?? '',
    audioCaminho: j['audioCaminho'] as String?,
    audioBase64: j['audioBase64'] as String?,
  );
}

/// Uma celebração dentro da preparação (teminha tem 1; temão tem 4).
class CelebracaoPreparacao {
  CelebracaoPreparacao({
    required this.titulo,
    this.tipo = 'celebracao',
    List<PartePreparacao>? partes,
    this.dataHora,
  }) : partes = partes ?? [];

  String titulo;
  String tipo; // celebracao | catequeses | questionario
  final List<PartePreparacao> partes;

  /// Quando esta celebração acontece (teminha: a única; temão: cada uma
  /// das quatro tem a sua). Null = ainda sem data marcada.
  DateTime? dataHora;

  int get prontas => partes.where((p) => p.estado == 'pronto').length;

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'titulo': titulo,
    'tipo': tipo,
    'dataHora': dataHora?.toIso8601String(),
    'partes': [for (final p in partes) p.toJson(comMidia: comMidia)],
  };

  static CelebracaoPreparacao fromJson(Map<String, dynamic> j) =>
      CelebracaoPreparacao(
        titulo: j['titulo'] as String? ?? 'Celebração',
        tipo: j['tipo'] as String? ?? 'celebracao',
        dataHora: DateTime.tryParse(j['dataHora'] as String? ?? ''),
        partes: [
          for (final p in (j['partes'] as List? ?? []))
            PartePreparacao.fromJson((p as Map).cast<String, dynamic>()),
        ],
      );
}

PartePreparacao _parte(String nome, String categoria) =>
    PartePreparacao(nome: nome, categoria: categoria);

/// Estrutura do teminha, como o Cainã explicou: monição ambiental, canto
/// de entrada, 3 leituras (monição + leitor + canto de resposta),
/// Evangelho (monição + responsável da comunidade, sem canto de
/// resposta) e canto final.
List<PartePreparacao> partesTeminha() => [
  _parte('Monição ambiental', 'monicao'),
  _parte('Canto de entrada', 'canto'),
  for (var i = 1; i <= 3; i++) ...[
    _parte('Monição da $iª leitura', 'monicao'),
    _parte('$iª leitura', 'leitura'),
    _parte('Canto de resposta da $iª leitura', 'canto-resposta'),
  ],
  _parte('Monição do Evangelho', 'monicao'),
  _parte('Evangelho — responsável da comunidade', 'evangelho'),
  _parte('Canto final', 'canto'),
];

/// 1ª celebração do temão: quantidade de leituras escolhida, sem
/// Evangelho fixo no fim, e canto de resposta também com monição.
List<PartePreparacao> partesTemaoPrimeira(int leituras) => [
  _parte('Monição ambiental', 'monicao'),
  _parte('Canto de entrada', 'canto'),
  for (var i = 1; i <= leituras; i++) ...[
    _parte('Monição da $iª leitura', 'monicao'),
    _parte('$iª leitura', 'leitura'),
    _parte('Monição do canto de resposta da $iª leitura', 'monicao-canto'),
    _parte('Canto de resposta da $iª leitura', 'canto-resposta'),
  ],
  _parte('Canto final', 'canto'),
];

/// Estrutura da Eucaristia do domingo, com as referências da
/// liturgia daquele dia já preenchidas nas leituras, no salmo e no
/// Evangelho.
List<PartePreparacao> partesEucaristia({
  String primeira = '',
  String salmo = '',
  String segunda = '',
  String evangelho = '',
}) => [
  _parte('Monição ambiental', 'monicao'),
  _parte('Canto de entrada', 'canto'),
  _parte('Monição da 1ª leitura', 'monicao'),
  PartePreparacao(
    nome: '1ª leitura',
    categoria: 'leitura',
    referencia: primeira,
  ),
  PartePreparacao(
    nome: 'Salmo responsorial',
    categoria: 'salmo',
    referencia: salmo,
  ),
  _parte('Monição da 2ª leitura', 'monicao'),
  PartePreparacao(
    nome: '2ª leitura',
    categoria: 'leitura',
    referencia: segunda,
  ),
  _parte('Monição do Evangelho', 'monicao'),
  PartePreparacao(
    nome: 'Evangelho',
    categoria: 'evangelho',
    referencia: evangelho,
  ),
  _parte('Preces', 'preces'),
  _parte('Canto do pão', 'canto'),
  _parte('Canto da paz', 'canto'),
  _parte('Canto do vinho', 'canto'),
  _parte('Canto final', 'canto'),
];

/// Entende o `data` antigo: ISO, "20/12/2026", "20/12/2026 19:30",
/// "20/12 19h". Texto livre ("sábado que vem") devolve null.
DateTime? interpretarDataPreparacao(String texto, {DateTime? agora}) {
  final t = texto.trim();
  if (t.isEmpty) return null;
  final iso = DateTime.tryParse(t);
  if (iso != null) return iso;
  final m = RegExp(
    r'^(\d{1,2})/(\d{1,2})(?:/(\d{2,4}))?'
    r'(?:[ ,·-]+(?:às\s*)?(\d{1,2})(?:[:h](\d{2})?)?h?)?$',
  ).firstMatch(t);
  if (m == null) return null;
  final dia = int.parse(m.group(1)!);
  final mes = int.parse(m.group(2)!);
  var ano = m.group(3) == null
      ? (agora ?? DateTime.now()).year
      : int.parse(m.group(3)!);
  if (ano < 100) ano += 2000;
  final hora = m.group(4) == null ? 19 : int.parse(m.group(4)!);
  final minuto = m.group(5) == null ? 0 : int.parse(m.group(5)!);
  if (mes < 1 || mes > 12 || dia < 1 || dia > 31 || hora > 23 || minuto > 59) {
    return null;
  }
  final d = DateTime(ano, mes, dia, hora, minuto);
  // DateTime transborda dia inválido (31/02 vira março): rejeita.
  if (d.day != dia || d.month != mes) return null;
  return d;
}

/// Quem faz o quê no encontro de preparação (levar a Bíblia, preparar
/// o ambiente, avisar a comunidade…).
class TarefaEncontro {
  TarefaEncontro({required this.tarefa, this.responsavel = ''});

  String tarefa;
  String responsavel;

  Map<String, dynamic> toJson() => {
    'tarefa': tarefa,
    'responsavel': responsavel,
  };

  static TarefaEncontro fromJson(Map<String, dynamic> j) => TarefaEncontro(
    tarefa: j['tarefa'] as String? ?? '',
    responsavel: j['responsavel'] as String? ?? '',
  );
}

class Preparacao {
  Preparacao({
    required this.id,
    required this.nome,
    this.tipo = 'teminha', // teminha | temao | livre
    this.tema = '',
    this.data = '',
    this.avisoLigado = true,
    this.encontroDataHora,
    this.avisoEncontroLigado = true,
    List<TarefaEncontro>? encontroTarefas,
    List<String>? membros,
    this.responsavelComunidade = '',
    List<CelebracaoPreparacao>? celebracoes,
    List<String>? perguntas,
    Map<String, String>? gruposQuestionario,
    DateTime? criadaEm,
  }) : membros = membros ?? [],
       celebracoes =
           celebracoes ??
           [
             CelebracaoPreparacao(
               titulo: 'Celebração',
               partes: partesTeminha(),
             ),
           ],
       encontroTarefas = encontroTarefas ?? [],
       perguntas = perguntas ?? ['', '', ''],
       gruposQuestionario = gruposQuestionario ?? {},
       criadaEm = criadaEm ?? DateTime.now();

  factory Preparacao.teminha({
    required String id,
    required String nome,
    String tema = '',
    List<String> membros = const [],
  }) => Preparacao(
    id: id,
    nome: nome,
    tipo: 'teminha',
    tema: tema,
    membros: [...membros],
    celebracoes: [
      CelebracaoPreparacao(
        titulo: 'Celebração do teminha',
        partes: partesTeminha(),
      ),
    ],
  );

  factory Preparacao.eucaristia({
    required String id,
    required String nome,
    String tema = '',
    List<String> membros = const [],
    DateTime? dataCelebracao,
    String primeira = '',
    String salmo = '',
    String segunda = '',
    String evangelho = '',
  }) => Preparacao(
    id: id,
    nome: nome,
    tipo: 'eucaristia',
    tema: tema,
    membros: [...membros],
    celebracoes: [
      CelebracaoPreparacao(
        titulo: 'Eucaristia',
        dataHora: dataCelebracao,
        partes: partesEucaristia(
          primeira: primeira,
          salmo: salmo,
          segunda: segunda,
          evangelho: evangelho,
        ),
      ),
    ],
  );

  factory Preparacao.temao({
    required String id,
    required String nome,
    String tema = '',
    List<String> membros = const [],
    int leiturasPrimeira = 3,
  }) => Preparacao(
    id: id,
    nome: nome,
    tipo: 'temao',
    tema: tema,
    membros: [...membros],
    celebracoes: [
      CelebracaoPreparacao(
        titulo: '1ª celebração',
        partes: partesTemaoPrimeira(leiturasPrimeira),
      ),
      CelebracaoPreparacao(
        titulo: '2ª celebração — catequeses',
        tipo: 'catequeses',
        partes: [
          for (final m in membros)
            PartePreparacao(
              nome: 'Catequese de $m',
              categoria: 'catequese',
              responsavel: m,
            ),
          if (membros.isEmpty)
            PartePreparacao(nome: 'Catequese 1', categoria: 'catequese'),
        ],
      ),
      CelebracaoPreparacao(
        titulo: '3ª celebração — questionário',
        tipo: 'questionario',
        partes: [
          for (final m in membros)
            PartePreparacao(
              nome: 'Grupo na casa de $m',
              categoria: 'questionario',
              responsavel: m,
            ),
          if (membros.isEmpty)
            PartePreparacao(nome: 'Grupo 1', categoria: 'questionario'),
        ],
      ),
      CelebracaoPreparacao(titulo: '4ª celebração', partes: partesTeminha()),
    ],
  );

  final String id;
  String nome;
  String tipo;
  String tema;

  /// Campo antigo (texto). Continua gravado como ISO da primeira
  /// celebração marcada, para versões antigas e sala QR entenderem;
  /// a fonte da verdade hoje é [CelebracaoPreparacao.dataHora].
  String data;

  /// Avisar no aparelho quando a celebração estiver chegando
  /// (1 dia antes e 2h antes). Desliga por preparação.
  bool avisoLigado;

  /// Encontro de preparação em si: quando o grupo se reúne para
  /// preparar, antes da celebração. Null = ainda sem data marcada.
  DateTime? encontroDataHora;

  /// Avisar quando o encontro de preparação estiver chegando
  /// (1 dia antes e 2h antes), independente do aviso da celebração.
  bool avisoEncontroLigado;

  /// Quem do grupo faz o quê no encontro de preparação.
  final List<TarefaEncontro> encontroTarefas;
  final List<String> membros;
  String responsavelComunidade;
  final List<CelebracaoPreparacao> celebracoes;

  /// As três perguntas do questionário (3ª celebração do temão).
  final List<String> perguntas;

  /// Membro do grupo → irmãos da comunidade no grupo da casa dele.
  final Map<String, String> gruposQuestionario;
  final DateTime criadaEm;

  /// Todas as partes, para checklist e compatibilidade com a sala.
  List<PartePreparacao> get partes => [
    for (final c in celebracoes) ...c.partes,
  ];

  int get prontas => partes.where((p) => p.estado == 'pronto').length;
  bool get tudoPronto => partes.isNotEmpty && prontas == partes.length;

  /// Marca (ou limpa) a data de uma celebração, mantendo o campo
  /// antigo [data] em sincronia com a primeira marcada.
  void marcarData(int indiceCelebracao, DateTime? dataHora) {
    if (indiceCelebracao < 0 || indiceCelebracao >= celebracoes.length) {
      return;
    }
    celebracoes[indiceCelebracao].dataHora = dataHora;
    final marcadas = [
      for (final c in celebracoes)
        if (c.dataHora != null) c.dataHora!,
    ]..sort();
    data = marcadas.isEmpty ? '' : marcadas.first.toIso8601String();
  }

  String get rotuloTipo => switch (tipo) {
    'temao' => 'Temão · 4 celebrações',
    'teminha' => 'Teminha · 1 celebração',
    'eucaristia' => 'Eucaristia · sábado à noite',
    _ => 'Preparação livre',
  };

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'id': id,
    'nome': nome,
    'tipo': tipo,
    'tema': tema,
    // ISO da primeira celebração marcada (ou o texto antigo, se nenhuma).
    'data': () {
      final marcadas = [
        for (final c in celebracoes)
          if (c.dataHora != null) c.dataHora!,
      ]..sort();
      return marcadas.isEmpty ? data : marcadas.first.toIso8601String();
    }(),
    'avisoLigado': avisoLigado,
    'encontroDataHora': encontroDataHora?.toIso8601String(),
    'avisoEncontroLigado': avisoEncontroLigado,
    'encontroTarefas': [for (final t in encontroTarefas) t.toJson()],
    'membros': membros,
    'responsavelComunidade': responsavelComunidade,
    'celebracoes': [for (final c in celebracoes) c.toJson(comMidia: comMidia)],
    'perguntas': perguntas,
    'gruposQuestionario': gruposQuestionario,
    'criadaEm': criadaEm.toIso8601String(),
  };

  static Preparacao fromJson(Map<String, dynamic> j) {
    final celebracoesJson = j['celebracoes'] as List?;
    // Preparações antigas tinham só `partes`: viram uma celebração.
    final celebracoes = celebracoesJson != null
        ? [
            for (final c in celebracoesJson)
              CelebracaoPreparacao.fromJson((c as Map).cast<String, dynamic>()),
          ]
        : [
            CelebracaoPreparacao(
              titulo: 'Celebração',
              partes: [
                for (final p in (j['partes'] as List? ?? []))
                  PartePreparacao.fromJson((p as Map).cast<String, dynamic>()),
              ],
            ),
          ];
    final dataAntiga = j['data'] as String? ?? '';
    // Migração: preparação antiga só tinha `data` em texto. Se der para
    // entender como data e nenhuma celebração tem data, ela vira a data
    // da primeira celebração (ISO ou dd/mm/aaaa [hora]).
    if (celebracoes.isNotEmpty &&
        celebracoes.every((c) => c.dataHora == null)) {
      celebracoes.first.dataHora = interpretarDataPreparacao(dataAntiga);
    }
    return Preparacao(
      id: j['id'] as String? ?? novoId(),
      nome: j['nome'] as String? ?? 'Preparação',
      tipo: j['tipo'] as String? ?? 'livre',
      tema: j['tema'] as String? ?? '',
      data: dataAntiga,
      avisoLigado: j['avisoLigado'] as bool? ?? true,
      encontroDataHora: DateTime.tryParse(
        j['encontroDataHora'] as String? ?? '',
      ),
      avisoEncontroLigado: j['avisoEncontroLigado'] as bool? ?? true,
      encontroTarefas: [
        for (final t in (j['encontroTarefas'] as List? ?? []))
          TarefaEncontro.fromJson((t as Map).cast<String, dynamic>()),
      ],
      membros: [for (final m in (j['membros'] as List? ?? [])) '$m'],
      responsavelComunidade: j['responsavelComunidade'] as String? ?? '',
      celebracoes: celebracoes,
      perguntas: [
        for (var i = 0; i < 3; i++)
          i < ((j['perguntas'] as List?)?.length ?? 0)
              ? '${(j['perguntas'] as List)[i]}'
              : '',
      ],
      gruposQuestionario: {
        for (final e in ((j['gruposQuestionario'] as Map?) ?? {}).entries)
          '${e.key}': '${e.value}',
      },
      criadaEm:
          DateTime.tryParse(j['criadaEm'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

/// Bots do solo simulado: nomes, estilos e personalidades de voto.
class Bot {
  const Bot(this.nome, this.estilo, this.jeito);
  final String nome;
  final EstiloAvatar estilo;
  final String jeito; // generoso | exigente | alegre | sereno
}

const botsSolo = <Bot>[
  Bot(
    'Marta',
    EstiloAvatar(
      personagem: 'irma',
      cor: 1,
      expressao: 'alegre',
      pele: 2,
      cabelo: 1,
      roupa: 3,
    ),
    'generoso',
  ),
  Bot(
    'Pedro',
    EstiloAvatar(
      personagem: 'irmao',
      cor: 2,
      expressao: 'confiante',
      pele: 3,
      cabelo: 0,
      roupa: 1,
    ),
    'exigente',
  ),
  Bot(
    'Ana',
    EstiloAvatar(
      personagem: 'salmista',
      cor: 0,
      acessorio: 'violao',
      expressao: 'cantando',
      pele: 1,
      cabelo: 2,
      roupa: 0,
    ),
    'alegre',
  ),
  Bot(
    'João',
    EstiloAvatar(
      personagem: 'pastor',
      cor: 3,
      expressao: 'sereno',
      pele: 4,
      cabelo: 5,
      roupa: 2,
    ),
    'sereno',
  ),
  Bot(
    'Lia',
    EstiloAvatar(
      personagem: 'crianca',
      cor: 5,
      acessorio: 'flor',
      expressao: 'feliz',
      pele: 0,
      cabelo: 3,
      roupa: 4,
    ),
    'alegre',
  ),
  Bot(
    'Tomé',
    EstiloAvatar(personagem: 'guardiao', cor: 4, expressao: 'surpreso'),
    'exigente',
  ),
  Bot(
    'Rute',
    EstiloAvatar(personagem: 'anjo', cor: 6, expressao: 'sereno'),
    'generoso',
  ),
  Bot(
    'Davi',
    EstiloAvatar(personagem: 'salmista', cor: 0, expressao: 'cantando'),
    'alegre',
  ),
];

String novoId() =>
    DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
    (DateTime.now().millisecond * 7919 % 9973).toRadixString(36);

String codificarJson(Object? valor) => jsonEncode(valor);

/// A preparação de exemplo que versões antigas criavam sozinhas,
/// ainda intocada. Quem cria as preparações é a pessoa.
bool ehPreparacaoSemeada(Preparacao p) =>
    p.nome == 'Teminha de sábado' &&
    p.tipo == 'teminha' &&
    p.tema.isEmpty &&
    p.data.isEmpty &&
    p.responsavelComunidade.isEmpty &&
    p.encontroDataHora == null &&
    p.encontroTarefas.isEmpty &&
    p.perguntas.every((q) => q.trim().isEmpty) &&
    p.celebracoes.every(
      (c) =>
          c.dataHora == null &&
          c.partes.every(
            (parte) =>
                parte.estado == 'a fazer' &&
                parte.responsavel.isEmpty &&
                parte.canto.isEmpty &&
                parte.referencia.isEmpty &&
                parte.texto.trim().isEmpty &&
                parte.nota.trim().isEmpty,
          ),
    );
