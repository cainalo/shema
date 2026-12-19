/// Modelos do Shemá: perfil, mural, cantos, preparação, ranking e bots.
library;

import 'dart:convert';

import 'avatar.dart';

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
    this.versaoVista = '',
    this.areasVisitadas = const {},
  }) : favoritos = favoritos ?? {},
       pontosPorArea = pontosPorArea ?? {};

  String nome;
  EstiloAvatar estilo;
  int pontos;
  String titulo;
  int sequenciaDias;
  String ultimoDia;
  final Set<String> favoritos;
  final Map<String, int> pontosPorArea;
  bool somLigado;
  String versaoVista;
  Set<String> areasVisitadas;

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
    'versaoVista': versaoVista,
    'areasVisitadas': areasVisitadas.toList(),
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
    versaoVista: j['versaoVista'] as String? ?? '',
    areasVisitadas: {...?(j['areasVisitadas'] as List?)?.map((e) => '$e')},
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
    this.canto = '',
    this.referencia = '',
    this.audioCaminho,
    this.audioBase64,
  });

  String nome;
  String categoria;
  String responsavel;
  String estiloResponsavel;
  String estado;
  String nota;
  String canto;
  String referencia;
  String? audioCaminho;
  String? audioBase64;

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'nome': nome,
    'categoria': categoria,
    'responsavel': responsavel,
    'estiloResponsavel': estiloResponsavel,
    'estado': estado,
    'nota': nota,
    'canto': canto,
    'referencia': referencia,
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
    canto: j['canto'] as String? ?? '',
    referencia: j['referencia'] as String? ?? '',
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
  }) : partes = partes ?? [];

  String titulo;
  String tipo; // celebracao | catequeses | questionario
  final List<PartePreparacao> partes;

  int get prontas => partes.where((p) => p.estado == 'pronto').length;

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'titulo': titulo,
    'tipo': tipo,
    'partes': [for (final p in partes) p.toJson(comMidia: comMidia)],
  };

  static CelebracaoPreparacao fromJson(Map<String, dynamic> j) =>
      CelebracaoPreparacao(
        titulo: j['titulo'] as String? ?? 'Celebração',
        tipo: j['tipo'] as String? ?? 'celebracao',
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

class Preparacao {
  Preparacao({
    required this.id,
    required this.nome,
    this.tipo = 'teminha', // teminha | temao | livre
    this.tema = '',
    this.data = '',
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
  String data;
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

  String get rotuloTipo => switch (tipo) {
    'temao' => 'Temão · 4 celebrações',
    'teminha' => 'Teminha · 1 celebração',
    _ => 'Preparação livre',
  };

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'id': id,
    'nome': nome,
    'tipo': tipo,
    'tema': tema,
    'data': data,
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
    return Preparacao(
      id: j['id'] as String? ?? novoId(),
      nome: j['nome'] as String? ?? 'Preparação',
      tipo: j['tipo'] as String? ?? 'livre',
      tema: j['tema'] as String? ?? '',
      data: j['data'] as String? ?? '',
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
    EstiloAvatar(personagem: 'cordeiro', cor: 4, expressao: 'surpreso'),
    'exigente',
  ),
  Bot(
    'Rute',
    EstiloAvatar(personagem: 'pomba', cor: 6, expressao: 'sereno'),
    'generoso',
  ),
  Bot(
    'Davi',
    EstiloAvatar(personagem: 'sol', cor: 0, expressao: 'cantando'),
    'alegre',
  ),
];

String novoId() =>
    DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
    (DateTime.now().millisecond * 7919 % 9973).toRadixString(36);

String codificarJson(Object? valor) => jsonEncode(valor);
