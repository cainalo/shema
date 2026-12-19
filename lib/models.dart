/// Modelos do Shemá: perfil, mural, cantos, preparação, ranking, loja, bots.
library;

import 'dart:convert';

import 'avatar.dart';

class Perfil {
  Perfil({
    this.nome = '',
    this.estilo = const EstiloAvatar(),
    this.moedas = 60,
    this.pontos = 0,
    this.titulo = 'Chegando agora',
    this.sequenciaDias = 0,
    this.ultimoDia = '',
    Set<String>? colecao,
    Set<String>? favoritos,
    Map<String, int>? pontosPorArea,
    this.somLigado = true,
    this.versaoVista = '',
    this.areasVisitadas = const {},
  }) : colecao = colecao ?? {},
       favoritos = favoritos ?? {},
       pontosPorArea = pontosPorArea ?? {};

  String nome;
  EstiloAvatar estilo;
  int moedas;
  int pontos;
  String titulo;
  int sequenciaDias;
  String ultimoDia;
  final Set<String> colecao;
  final Set<String> favoritos;
  final Map<String, int> pontosPorArea;
  bool somLigado;
  String versaoVista;
  Set<String> areasVisitadas;

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'estilo': estilo.codificar(),
    'moedas': moedas,
    'pontos': pontos,
    'titulo': titulo,
    'sequenciaDias': sequenciaDias,
    'ultimoDia': ultimoDia,
    'colecao': colecao.toList(),
    'favoritos': favoritos.toList(),
    'pontosPorArea': pontosPorArea,
    'somLigado': somLigado,
    'versaoVista': versaoVista,
    'areasVisitadas': areasVisitadas.toList(),
  };

  static Perfil fromJson(Map<String, dynamic> j) => Perfil(
    nome: j['nome'] as String? ?? '',
    estilo: EstiloAvatar.decodificar(j['estilo'] as String?),
    moedas: (j['moedas'] as num?)?.toInt() ?? 60,
    pontos: (j['pontos'] as num?)?.toInt() ?? 0,
    titulo: j['titulo'] as String? ?? 'Chegando agora',
    sequenciaDias: (j['sequenciaDias'] as num?)?.toInt() ?? 0,
    ultimoDia: j['ultimoDia'] as String? ?? '',
    colecao: {...?(j['colecao'] as List?)?.map((e) => '$e')},
    favoritos: {...?(j['favoritos'] as List?)?.map((e) => '$e')},
    pontosPorArea: {
      for (final e in ((j['pontosPorArea'] as Map?) ?? {}).entries)
        '${e.key}': (e.value as num).toInt(),
    },
    somLigado: j['somLigado'] as bool? ?? true,
    versaoVista: j['versaoVista'] as String? ?? '',
    areasVisitadas: {...?(j['areasVisitadas'] as List?)?.map((e) => '$e')},
  );

  /// Registra o dia de uso e devolve moedas de boas-vindas do dia (0 se já veio).
  int registrarDia(DateTime agora) {
    final hoje =
        '${agora.year}-${agora.month.toString().padLeft(2, '0')}-${agora.day.toString().padLeft(2, '0')}';
    if (ultimoDia == hoje) return 0;
    final ontem = agora.subtract(const Duration(days: 1));
    final ontemStr =
        '${ontem.year}-${ontem.month.toString().padLeft(2, '0')}-${ontem.day.toString().padLeft(2, '0')}';
    sequenciaDias = ultimoDia == ontemStr ? sequenciaDias + 1 : 1;
    ultimoDia = hoje;
    moedas += 15;
    return 15;
  }

  void ganhar({int pontosGanhos = 0, int moedasGanhas = 0, String area = ''}) {
    pontos += pontosGanhos;
    moedas += moedasGanhas;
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
  // Título equipado da loja não é sobrescrito pela escada automática.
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

class PartePreparacao {
  PartePreparacao({
    required this.nome,
    this.responsavel = '',
    this.estiloResponsavel = '',
    this.estado = 'a fazer', // a fazer | ensaiando | pronto
    this.nota = '',
    this.audioCaminho,
    this.audioBase64,
  });

  final String nome;
  String responsavel;
  String estiloResponsavel;
  String estado;
  String nota;
  String? audioCaminho;
  String? audioBase64;

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'nome': nome,
    'responsavel': responsavel,
    'estiloResponsavel': estiloResponsavel,
    'estado': estado,
    'nota': nota,
    'audioCaminho': audioCaminho,
    if (comMidia) 'audioBase64': audioBase64,
  };

  static PartePreparacao fromJson(Map<String, dynamic> j) => PartePreparacao(
    nome: j['nome'] as String? ?? '',
    responsavel: j['responsavel'] as String? ?? '',
    estiloResponsavel: j['estiloResponsavel'] as String? ?? '',
    estado: j['estado'] as String? ?? 'a fazer',
    nota: j['nota'] as String? ?? '',
    audioCaminho: j['audioCaminho'] as String?,
    audioBase64: j['audioBase64'] as String?,
  );
}

class Preparacao {
  Preparacao({
    required this.id,
    required this.nome,
    this.tipo = 'Eucaristia',
    this.data = '',
    List<PartePreparacao>? partes,
    DateTime? criadaEm,
  }) : partes = partes ?? partesPadrao(),
       criadaEm = criadaEm ?? DateTime.now();

  final String id;
  String nome;
  String tipo;
  String data;
  final List<PartePreparacao> partes;
  final DateTime criadaEm;

  static List<PartePreparacao> partesPadrao() => [
    for (final nome in const [
      'Acolhida',
      'Leituras',
      'Salmo',
      'Preces',
      'Cantos',
      'Altar e ambiente',
      'Avisos',
    ])
      PartePreparacao(nome: nome),
  ];

  int get prontas => partes.where((p) => p.estado == 'pronto').length;
  bool get tudoPronto => prontas == partes.length;

  Map<String, dynamic> toJson({bool comMidia = true}) => {
    'id': id,
    'nome': nome,
    'tipo': tipo,
    'data': data,
    'partes': [for (final p in partes) p.toJson(comMidia: comMidia)],
    'criadaEm': criadaEm.toIso8601String(),
  };

  static Preparacao fromJson(Map<String, dynamic> j) => Preparacao(
    id: j['id'] as String,
    nome: j['nome'] as String? ?? 'Preparação',
    tipo: j['tipo'] as String? ?? 'Eucaristia',
    data: j['data'] as String? ?? '',
    partes: [
      for (final p in (j['partes'] as List? ?? []))
        PartePreparacao.fromJson((p as Map).cast<String, dynamic>()),
    ],
    criadaEm:
        DateTime.tryParse(j['criadaEm'] as String? ?? '') ?? DateTime.now(),
  );
}

class ItemLoja {
  const ItemLoja({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.preco,
    required this.raridade,
    this.acessorio,
    this.moldura,
    this.titulo,
  });

  final String id;
  final String nome;
  final String categoria; // Acessório | Moldura | Título | Medalha
  final int preco;
  final String raridade; // comum | raro | especial
  final String? acessorio;
  final String? moldura;
  final String? titulo;
}

const catalogoLoja = <ItemLoja>[
  ItemLoja(
    id: 'acc-coroa',
    nome: 'Coroa dourada',
    categoria: 'Acessório',
    preco: 120,
    raridade: 'raro',
    acessorio: 'coroa',
  ),
  ItemLoja(
    id: 'acc-aureola',
    nome: 'Auréo­la',
    categoria: 'Acessório',
    preco: 180,
    raridade: 'especial',
    acessorio: 'aureola',
  ),
  ItemLoja(
    id: 'acc-violao',
    nome: 'Violão do salmista',
    categoria: 'Acessório',
    preco: 90,
    raridade: 'comum',
    acessorio: 'violao',
  ),
  ItemLoja(
    id: 'acc-flor',
    nome: 'Flor da manhã',
    categoria: 'Acessório',
    preco: 50,
    raridade: 'comum',
    acessorio: 'flor',
  ),
  ItemLoja(
    id: 'acc-cachecol',
    nome: 'Cachecol tijolo',
    categoria: 'Acessório',
    preco: 60,
    raridade: 'comum',
    acessorio: 'cachecol',
  ),
  ItemLoja(
    id: 'acc-chapeu',
    nome: 'Chapéu de peregrino',
    categoria: 'Acessório',
    preco: 80,
    raridade: 'raro',
    acessorio: 'chapeu',
  ),
  ItemLoja(
    id: 'mol-ouro',
    nome: 'Anel de ouro',
    categoria: 'Moldura',
    preco: 150,
    raridade: 'raro',
    moldura: 'ouro',
  ),
  ItemLoja(
    id: 'mol-raios',
    nome: 'Raios do amanhecer',
    categoria: 'Moldura',
    preco: 200,
    raridade: 'especial',
    moldura: 'raios',
  ),
  ItemLoja(
    id: 'mol-folhas',
    nome: 'Folhas de oliveira',
    categoria: 'Moldura',
    preco: 100,
    raridade: 'comum',
    moldura: 'folhas',
  ),
  ItemLoja(
    id: 'mol-estrelas',
    nome: 'Estrelas da manhã',
    categoria: 'Moldura',
    preco: 130,
    raridade: 'raro',
    moldura: 'estrelas',
  ),
  ItemLoja(
    id: 'tit-voz',
    nome: 'Voz que acorda a casa',
    categoria: 'Título',
    preco: 70,
    raridade: 'comum',
    titulo: 'Voz que acorda a casa',
  ),
  ItemLoja(
    id: 'tit-fotografo',
    nome: 'Olhar do detalhe bonito',
    categoria: 'Título',
    preco: 70,
    raridade: 'comum',
    titulo: 'Olhar do detalhe bonito',
  ),
  ItemLoja(
    id: 'tit-preparador',
    nome: 'Prepara e não aparece',
    categoria: 'Título',
    preco: 110,
    raridade: 'raro',
    titulo: 'Prepara e não aparece',
  ),
  ItemLoja(
    id: 'med-festival',
    nome: 'Medalha do Festival',
    categoria: 'Medalha',
    preco: 250,
    raridade: 'especial',
  ),
  ItemLoja(
    id: 'med-album',
    nome: 'Medalha do Álbum vivo',
    categoria: 'Medalha',
    preco: 160,
    raridade: 'raro',
  ),
];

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
