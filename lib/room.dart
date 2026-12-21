/// Sala do encontro por QR: anfitrião é a autoridade, cada celular recebe a
/// sua visão (autor anônimo no festival/desafio até o resultado), reconexão
/// sem perder voto nem lugar. Protocolo JSON sobre WebSocket na Wi-Fi local.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'models.dart';

const portaSala = 8741;
const areasRoteiro = ['preparacao', 'cantos', 'liturgia'];
const nomesArea = {
  'festival': 'Festival de cantos',
  'desafio': 'Desafio de foto',
  'preparacao': 'Preparação',
  'mural': 'Mural da sala',
  'cantos': 'Cantos',
  'liturgia': 'Liturgia',
};

const temasDesafio = [
  'O detalhe mais bonito do altar preparado',
  'A cruz de um ângulo que ninguém repara',
  'A luz mais bonita do ambiente',
  'Um irmão sorrindo, com a permissão dele',
  'O canto do ambiente que mais te diz algo hoje',
  'Antes da festa: mãos preparando',
  'A flor, a vela ou o tecido mais bonito',
  'O céu de hoje, visto da porta',
];

const temasFestival = [
  'Canto de acolhida',
  'Salmo que você ama',
  'Canto de saída alegre',
  'Canto para a convivência',
  'Tema livre do coração',
];

class JogadorSala {
  JogadorSala({
    required this.id,
    required this.nome,
    required this.estilo,
    this.pronto = false,
    this.pontosEncontro = 0,
    this.conectado = true,
    this.bot = false,
  });

  final String id;
  String nome;
  String estilo;
  bool pronto;
  int pontosEncontro;
  bool conectado;
  bool bot;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'estilo': estilo,
    'pronto': pronto,
    'pontosEncontro': pontosEncontro,
    'conectado': conectado,
    'bot': bot,
  };

  static JogadorSala fromJson(Map<String, dynamic> j) => JogadorSala(
    id: j['id'] as String,
    nome: j['nome'] as String? ?? '',
    estilo: j['estilo'] as String? ?? '',
    pronto: j['pronto'] as bool? ?? false,
    pontosEncontro: (j['pontosEncontro'] as num?)?.toInt() ?? 0,
    conectado: j['conectado'] as bool? ?? true,
    bot: j['bot'] as bool? ?? false,
  );
}

class EntradaCompeticao {
  EntradaCompeticao({
    required this.id,
    required this.autorId,
    required this.autorNome,
    required this.estiloAutor,
    this.titulo = '',
    this.base64,
    this.duracaoSegundos = 0,
  });

  final String id;
  final String autorId;
  final String autorNome;
  final String estiloAutor;
  final String titulo;
  final String? base64;
  final int duracaoSegundos;

  Map<String, dynamic> toJson({required bool revelarAutor}) => {
    'id': id,
    if (revelarAutor) 'autorId': autorId,
    if (revelarAutor) 'autorNome': autorNome,
    if (revelarAutor) 'estiloAutor': estiloAutor,
    'titulo': titulo,
    'base64': base64,
    'duracaoSegundos': duracaoSegundos,
  };

  static EntradaCompeticao fromJson(Map<String, dynamic> j) =>
      EntradaCompeticao(
        id: j['id'] as String,
        autorId: j['autorId'] as String? ?? '',
        autorNome: j['autorNome'] as String? ?? '',
        estiloAutor: j['estiloAutor'] as String? ?? '',
        titulo: j['titulo'] as String? ?? '',
        base64: j['base64'] as String?,
        duracaoSegundos: (j['duracaoSegundos'] as num?)?.toInt() ?? 0,
      );
}

/// Motor puro da sala (testável sem rede).
class SalaEngine {
  SalaEngine({required this.nomeSala, required this.codigo});

  String nomeSala;
  final String codigo;
  bool recolhimento = false;
  String fase = 'lobby'; // lobby | roteiro | atividade | entre | podio
  final Map<String, JogadorSala> jogadores = {};
  final Map<String, List<String>> votosRoteiro = {};
  List<String> fila = [];
  String? atividadeAtual;

  List<Partilha> mural = [];
  List<Canto> cantos = [];
  Preparacao preparacao = Preparacao(
    id: 'sala',
    nome: 'Preparação do encontro',
  );

  // Festival / desafio compartilham a mecânica de competição.
  String competicao = ''; // festival | desafio
  String temaCompeticao = '';
  String faseCompeticao = ''; // enviar | votar | resultado
  final List<EntradaCompeticao> entradas = [];
  final Map<String, String> votosCompeticao = {}; // jogador -> entrada
  final Set<String> confirmaram = {};

  String? get anfitriaoId => jogadores.keys.firstOrNull;

  JogadorSala entrar(
    String id,
    String nome,
    String estilo, {
    bool bot = false,
  }) {
    final existente = jogadores[id];
    if (existente != null) {
      existente
        ..nome = nome.isEmpty ? existente.nome : nome
        ..estilo = estilo.isEmpty ? existente.estilo : estilo
        ..conectado = true;
      return existente;
    }
    final jogador = JogadorSala(id: id, nome: nome, estilo: estilo, bot: bot);
    jogadores[id] = jogador;
    return jogador;
  }

  void desconectar(String id) => jogadores[id]?.conectado = false;

  /// Aplica uma ação de um jogador. Devolve erro legível ou null.
  String? aplicar(String jogadorId, Map<String, dynamic> acao) {
    final jogador = jogadores[jogadorId];
    if (jogador == null) return 'Você ainda não entrou na sala.';
    final tipo = acao['tipo'] as String? ?? '';
    final ehAnfitriao = jogadorId == anfitriaoId;

    switch (tipo) {
      case 'pronto':
        jogador.pronto = acao['valor'] as bool? ?? true;
      case 'personagem':
        jogador.nome = acao['nome'] as String? ?? jogador.nome;
        jogador.estilo = acao['estilo'] as String? ?? jogador.estilo;
      case 'recolhimento':
        if (!ehAnfitriao) return 'Só o anfitrião muda o modo recolhimento.';
        recolhimento = acao['valor'] as bool? ?? false;
      case 'abrir_roteiro':
        if (!ehAnfitriao) return 'Só o anfitrião abre a votação do roteiro.';
        if (recolhimento) return 'A sala está em recolhimento.';
        fase = 'roteiro';
        votosRoteiro.clear();
        confirmaram.clear();
      case 'votar_roteiro':
        if (recolhimento) return 'A sala está em recolhimento.';
        final areas = [
          for (final a in (acao['areas'] as List? ?? []))
            if (areasRoteiro.contains(a)) '$a',
        ];
        votosRoteiro[jogadorId] = areas;
      case 'fechar_roteiro':
        if (!ehAnfitriao) return 'Só o anfitrião fecha a votação.';
        fila = filaPorVotos(votosRoteiro);
        fase = 'entre';
      case 'iniciar_atividade':
        if (!ehAnfitriao) return 'Só o anfitrião inicia a atividade.';
        if (recolhimento && acao['area'] != 'preparacao') {
          return 'Em recolhimento, só preparação e avisos.';
        }
        final area = acao['area'] as String? ?? '';
        if (!nomesArea.containsKey(area)) return 'Atividade desconhecida.';
        atividadeAtual = area;
        fila.remove(area);
        fase = 'atividade';
        if (area == 'festival' || area == 'desafio') {
          competicao = area;
          temaCompeticao =
              acao['tema'] as String? ??
              (area == 'festival' ? temasFestival.first : temasDesafio.first);
          faseCompeticao = 'enviar';
          entradas.clear();
          votosCompeticao.clear();
          confirmaram.clear();
        }
      case 'enviar_entrada':
        if (recolhimento) return 'A sala está em recolhimento.';
        if (faseCompeticao != 'enviar') return 'O envio já fechou.';
        if (entradas.any((e) => e.autorId == jogadorId)) {
          return 'Você já enviou. Enviar é enviar.';
        }
        final base64 = acao['base64'] as String?;
        if (base64 == null || base64.isEmpty) return 'Faltou a mídia.';
        if (base64.length > 11 * 1024 * 1024) {
          return 'Arquivo grande demais para a sala. Tente uma foto menor ou vídeo mais curto.';
        }
        entradas.add(
          EntradaCompeticao(
            id: novoId(),
            autorId: jogadorId,
            autorNome: jogador.nome,
            estiloAutor: jogador.estilo,
            titulo: acao['titulo'] as String? ?? '',
            base64: base64,
            duracaoSegundos: (acao['duracaoSegundos'] as num?)?.toInt() ?? 0,
          ),
        );
      case 'abrir_votacao':
        if (!ehAnfitriao) return 'Só o anfitrião abre a votação.';
        if (entradas.length < 2) return 'Precisa de pelo menos 2 envios.';
        faseCompeticao = 'votar';
        votosCompeticao.clear();
      case 'votar_competicao':
        if (faseCompeticao != 'votar') return 'A votação não está aberta.';
        final entradaId = acao['entradaId'] as String? ?? '';
        final entrada = entradas.where((e) => e.id == entradaId).firstOrNull;
        if (entrada == null) return 'Escolha inválida.';
        if (entrada.autorId == jogadorId) {
          return 'Ninguém vota no próprio envio.';
        }
        votosCompeticao[jogadorId] = entradaId;
      case 'fechar_votacao':
        if (!ehAnfitriao) return 'Só o anfitrião fecha a votação.';
        _pontuarCompeticao();
        faseCompeticao = 'resultado';
        confirmaram.clear();
      case 'confirmar':
        confirmaram.add(jogadorId);
      case 'voltar_ambiente':
        if (!ehAnfitriao) return 'Só o anfitrião volta ao ambiente.';
        atividadeAtual = null;
        competicao = '';
        faseCompeticao = '';
        fase = 'entre';
      case 'encerrar':
        if (!ehAnfitriao) return 'Só o anfitrião encerra o encontro.';
        fase = 'podio';
      case 'partilhar_mural':
        if (recolhimento) return 'A sala está em recolhimento.';
        final partilha = Partilha.fromJson(
          (acao['partilha'] as Map).cast<String, dynamic>(),
        );
        if ((partilha.base64?.length ?? 0) > 11 * 1024 * 1024) {
          return 'Arquivo grande demais para a sala.';
        }
        mural = [partilha, ...mural];
        jogador.pontosEncontro += 10;
      case 'reagir_mural':
        final id = acao['id'] as String? ?? '';
        for (final p in mural) {
          if (p.id == id) p.reacoes.add(jogadorId);
        }
      case 'remover_mural':
        final id = acao['id'] as String? ?? '';
        final alvo = mural.where((p) => p.id == id).firstOrNull;
        if (alvo == null) return null;
        if (!ehAnfitriao && alvo.autor != jogador.nome) {
          return 'Só quem partilhou ou o anfitrião remove.';
        }
        mural.removeWhere((p) => p.id == id);
      case 'partilhar_canto':
        if (recolhimento) return 'A sala está em recolhimento.';
        final canto = Canto.fromJson(
          (acao['canto'] as Map).cast<String, dynamic>(),
        );
        cantos = [canto, ...cantos];
        jogador.pontosEncontro += 15;
      case 'preparacao_substituir':
        if (acao['preparacao'] is Map) {
          preparacao = Preparacao.fromJson(
            (acao['preparacao'] as Map).cast<String, dynamic>(),
          );
        }
      case 'preparacao_assumir':
        final parte = _parte(acao['parte'] as String? ?? '');
        if (parte == null) return 'Parte desconhecida.';
        parte.responsavel = jogador.nome;
        parte.estiloResponsavel = jogador.estilo;
        if (parte.estado == 'a fazer') parte.estado = 'ensaiando';
      case 'preparacao_estado':
        final parte = _parte(acao['parte'] as String? ?? '');
        if (parte == null) return 'Parte desconhecida.';
        parte.estado = acao['estado'] as String? ?? parte.estado;
        if (parte.estado == 'pronto') jogador.pontosEncontro += 5;
      case 'preparacao_nota':
        final parte = _parte(acao['parte'] as String? ?? '');
        if (parte == null) return 'Parte desconhecida.';
        parte.nota = acao['nota'] as String? ?? '';
      case 'preparacao_audio':
        final parte = _parte(acao['parte'] as String? ?? '');
        if (parte == null) return 'Parte desconhecida.';
        parte.audioBase64 = acao['base64'] as String?;
        parte.responsavel = jogador.nome;
        parte.estiloResponsavel = jogador.estilo;
        if (parte.estado == 'a fazer') parte.estado = 'ensaiando';
      default:
        return 'Ação desconhecida.';
    }
    return null;
  }

  PartePreparacao? _parte(String nome) =>
      preparacao.partes.where((p) => p.nome == nome).firstOrNull;

  void _pontuarCompeticao() {
    final votosPorEntrada = <String, int>{};
    for (final entradaId in votosCompeticao.values) {
      votosPorEntrada[entradaId] = (votosPorEntrada[entradaId] ?? 0) + 1;
    }
    final maior = votosPorEntrada.values.fold<int>(0, (a, b) => a > b ? a : b);
    for (final entrada in entradas) {
      final votos = votosPorEntrada[entrada.id] ?? 0;
      var pontos = votos * 30 + 20; // participar vale; voto vale mais
      if (votos == maior && maior > 0) pontos += 50; // bônus de vitória
      final autor = jogadores[entrada.autorId];
      if (autor != null) autor.pontosEncontro += pontos;
    }
  }

  /// Fila do roteiro: mais votados primeiro, desempate pela ordem do catálogo.
  static List<String> filaPorVotos(Map<String, List<String>> votos) {
    final contagem = {for (final a in areasRoteiro) a: 0};
    for (final areas in votos.values) {
      for (final area in areas.toSet()) {
        contagem[area] = (contagem[area] ?? 0) + 1;
      }
    }
    final ordenadas = [...areasRoteiro]
      ..sort((a, b) {
        final dif = contagem[b]!.compareTo(contagem[a]!);
        if (dif != 0) return dif;
        return areasRoteiro.indexOf(a).compareTo(areasRoteiro.indexOf(b));
      });
    return [
      for (final a in ordenadas)
        if (contagem[a]! > 0) a,
    ];
  }

  /// Visão da sala para um jogador (autor anônimo até o resultado).
  Map<String, dynamic> visaoPara(String jogadorId) {
    final revelar = faseCompeticao == 'resultado';
    return {
      'nomeSala': nomeSala,
      'codigo': codigo,
      'recolhimento': recolhimento,
      'fase': fase,
      'anfitriaoId': anfitriaoId,
      'jogadores': [for (final j in jogadores.values) j.toJson()],
      'votosRoteiro': votosRoteiro,
      'fila': fila,
      'atividadeAtual': atividadeAtual,
      'mural': [for (final p in mural) p.toJson()],
      'cantos': [for (final c in cantos) c.toJson()],
      'preparacao': preparacao.toJson(),
      'competicao': competicao,
      'temaCompeticao': temaCompeticao,
      'faseCompeticao': faseCompeticao,
      'entradas': [for (final e in entradas) e.toJson(revelarAutor: revelar)],
      'jaEnviei': entradas.any((e) => e.autorId == jogadorId),
      'meuVoto': votosCompeticao[jogadorId],
      'votosCompeticao': revelar ? votosCompeticao : const {},
      'confirmaram': confirmaram.toList(),
    };
  }

  static SalaEngine deVisao(Map<String, dynamic> v) {
    final engine = SalaEngine(
      nomeSala: v['nomeSala'] as String? ?? 'Sala',
      codigo: v['codigo'] as String? ?? '',
    );
    engine.recolhimento = v['recolhimento'] as bool? ?? false;
    engine.fase = v['fase'] as String? ?? 'lobby';
    for (final j in (v['jogadores'] as List? ?? [])) {
      final jogador = JogadorSala.fromJson((j as Map).cast<String, dynamic>());
      engine.jogadores[jogador.id] = jogador;
    }
    // Mantém o anfitrião como primeiro jogador também na visão do convidado.
    final anfitriaoId = v['anfitriaoId'] as String?;
    if (anfitriaoId != null && engine.jogadores.containsKey(anfitriaoId)) {
      final anfitriao = engine.jogadores.remove(anfitriaoId)!;
      final resto = engine.jogadores.entries.toList();
      engine.jogadores
        ..clear()
        ..[anfitriaoId] = anfitriao
        ..addEntries(resto);
    }
    engine.votosRoteiro.addAll({
      for (final e in ((v['votosRoteiro'] as Map?) ?? {}).entries)
        '${e.key}': [for (final a in (e.value as List? ?? [])) '$a'],
    });
    engine.fila = [for (final a in (v['fila'] as List? ?? [])) '$a'];
    engine.atividadeAtual = v['atividadeAtual'] as String?;
    engine.mural = [
      for (final p in (v['mural'] as List? ?? []))
        Partilha.fromJson((p as Map).cast<String, dynamic>()),
    ];
    engine.cantos = [
      for (final c in (v['cantos'] as List? ?? []))
        Canto.fromJson((c as Map).cast<String, dynamic>()),
    ];
    if (v['preparacao'] is Map) {
      engine.preparacao = Preparacao.fromJson(
        (v['preparacao'] as Map).cast<String, dynamic>(),
      );
    }
    engine.competicao = v['competicao'] as String? ?? '';
    engine.temaCompeticao = v['temaCompeticao'] as String? ?? '';
    engine.faseCompeticao = v['faseCompeticao'] as String? ?? '';
    engine.entradas.addAll([
      for (final e in (v['entradas'] as List? ?? []))
        EntradaCompeticao.fromJson((e as Map).cast<String, dynamic>()),
    ]);
    engine.votosCompeticao.addAll({
      for (final e in ((v['votosCompeticao'] as Map?) ?? {}).entries)
        '${e.key}': '${e.value}',
    });
    engine.confirmaram.addAll([
      for (final c in (v['confirmaram'] as List? ?? [])) '$c',
    ]);
    return engine;
  }
}

/// Sessão da sala na interface: anfitrião (servidor local) ou convidado (WS),
/// ou solo simulado com bots agindo no mesmo motor.
class SalaSessao extends ChangeNotifier {
  SalaSessao._({
    required this.engine,
    required this.meuId,
    required this.souAnfitriao,
    this.solo = false,
  });

  SalaEngine engine;
  final String meuId;
  final bool souAnfitriao;
  final bool solo;
  String? ultimoErro;
  bool conectado = true;
  String? enderecoSala; // ip:porta para o QR de entrada

  HttpServer? _servidor;
  final Map<String, WebSocket> _sockets = {};
  WebSocketChannel? _canal;
  StreamSubscription<dynamic>? _assinatura;
  Uint8List? _instaladorApk;

  bool get recolhimento => engine.recolhimento;
  JogadorSala? get eu => engine.jogadores[meuId];

  static String gerarCodigo() {
    const letras = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final agora = DateTime.now().microsecondsSinceEpoch;
    return List.generate(
      6,
      (i) => letras[(agora >> (i * 5)) % letras.length],
    ).join();
  }

  static Future<String?> ipLocal() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final interface in interfaces) {
        for (final endereco in interface.addresses) {
          if (!endereco.isLoopback) return endereco.address;
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<SalaSessao> criar({
    required String nomeSala,
    required String meuId,
    required String meuNome,
    required String meuEstilo,
    Uint8List? instaladorApk,
    int porta = portaSala,
  }) async {
    final engine = SalaEngine(nomeSala: nomeSala, codigo: gerarCodigo());
    engine.entrar(meuId, meuNome, meuEstilo);
    final sessao = SalaSessao._(
      engine: engine,
      meuId: meuId,
      souAnfitriao: true,
    );
    sessao._instaladorApk = instaladorApk;
    final servidor = await HttpServer.bind(InternetAddress.anyIPv4, porta);
    sessao._servidor = servidor;
    final ip = await ipLocal() ?? '127.0.0.1';
    sessao.enderecoSala = '$ip:${servidor.port}';
    servidor.listen(sessao._tratarRequisicao);
    return sessao;
  }

  static SalaSessao soloSimulado({
    required String meuId,
    required String meuNome,
    required String meuEstilo,
  }) {
    final engine = SalaEngine(nomeSala: 'Encontro simulado', codigo: 'SOLO');
    engine.entrar(meuId, meuNome, meuEstilo);
    for (var i = 0; i < 5; i++) {
      final bot = botsSolo[i];
      final jogadorBot = engine.entrar(
        'bot$i',
        bot.nome,
        bot.estilo.codificar(),
        bot: true,
      );
      jogadorBot.pronto = true;
    }
    return SalaSessao._(
      engine: engine,
      meuId: meuId,
      souAnfitriao: true,
      solo: true,
    );
  }

  static Future<SalaSessao> entrar({
    required String endereco, // ip:porta
    required String codigo,
    required String meuId,
    required String meuNome,
    required String meuEstilo,
  }) async {
    final engine = SalaEngine(nomeSala: 'Sala', codigo: codigo);
    final sessao = SalaSessao._(
      engine: engine,
      meuId: meuId,
      souAnfitriao: false,
    );
    sessao.enderecoSala = endereco;
    await sessao._conectar(meuNome, meuEstilo);
    return sessao;
  }

  Future<void> _conectar(String meuNome, String meuEstilo) async {
    final uri = Uri.parse('ws://$enderecoSala/ws');
    final canal = WebSocketChannel.connect(uri);
    _canal = canal;
    await canal.ready;
    conectado = true;
    _assinatura = canal.stream.listen(
      (mensagem) {
        try {
          final dados = (jsonDecode(mensagem as String) as Map)
              .cast<String, dynamic>();
          if (dados['tipo'] == 'estado') {
            engine = SalaEngine.deVisao(
              (dados['estado'] as Map).cast<String, dynamic>(),
            );
            ultimoErro = null;
          } else if (dados['tipo'] == 'erro') {
            ultimoErro = dados['mensagem'] as String?;
          }
          notifyListeners();
        } catch (_) {}
      },
      onDone: () {
        conectado = false;
        notifyListeners();
      },
      onError: (_) {
        conectado = false;
        notifyListeners();
      },
    );
    canal.sink.add(
      jsonEncode({
        'tipo': 'entrar',
        'id': meuId,
        'nome': meuNome,
        'estilo': meuEstilo,
        'codigo': engine.codigo,
      }),
    );
  }

  Future<void> reconectar(String meuNome, String meuEstilo) async {
    await _assinatura?.cancel();
    await _canal?.sink.close();
    await _conectar(meuNome, meuEstilo);
    notifyListeners();
  }

  void agir(Map<String, dynamic> acao) {
    ultimoErro = null;
    if (souAnfitriao) {
      ultimoErro = engine.aplicar(meuId, acao);
      if (solo) _botsAgem(acao);
      _transmitir();
      notifyListeners();
    } else {
      _canal?.sink.add(jsonEncode({'tipo': 'acao', 'acao': acao}));
    }
  }

  /// Bots do solo votam e confirmam junto, com personalidade simples.
  void _botsAgem(Map<String, dynamic> acao) {
    final tipo = acao['tipo'];
    final bots = engine.jogadores.values.where((j) => j.bot).toList();
    if (tipo == 'abrir_roteiro') {
      for (var i = 0; i < bots.length; i++) {
        engine.aplicar(bots[i].id, {
          'tipo': 'votar_roteiro',
          'areas': [
            areasRoteiro[i % areasRoteiro.length],
            areasRoteiro[(i + 2) % areasRoteiro.length],
          ],
        });
      }
    }
    if (tipo == 'abrir_votacao' && engine.entradas.isNotEmpty) {
      for (var i = 0; i < bots.length; i++) {
        final candidatas = engine.entradas
            .where((e) => e.autorId != bots[i].id)
            .toList();
        if (candidatas.isEmpty) continue;
        engine.aplicar(bots[i].id, {
          'tipo': 'votar_competicao',
          'entradaId': candidatas[i % candidatas.length].id,
        });
      }
    }
    if (tipo == 'fechar_votacao' || tipo == 'confirmar') {
      for (final bot in bots) {
        engine.aplicar(bot.id, {'tipo': 'confirmar'});
      }
    }
  }

  /// No solo, bots enviam entradas simuladas (áudio/foto gerados na interface
  /// entram como base64 de verdade; aqui só registramos quando chamados).
  void botsEnviarEntradas(List<({String titulo, String base64})> entradasBot) {
    if (!solo) return;
    final bots = engine.jogadores.values.where((j) => j.bot).toList();
    for (var i = 0; i < bots.length && i < entradasBot.length; i++) {
      engine.aplicar(bots[i].id, {
        'tipo': 'enviar_entrada',
        'titulo': entradasBot[i].titulo,
        'base64': entradasBot[i].base64,
      });
    }
    notifyListeners();
  }

  Future<void> _tratarRequisicao(HttpRequest requisicao) async {
    final caminho = requisicao.uri.path;
    if (caminho == '/ws') {
      final socket = await WebSocketTransformer.upgrade(requisicao);
      String? jogadorId;
      socket.listen(
        (mensagem) {
          try {
            final dados = (jsonDecode(mensagem as String) as Map)
                .cast<String, dynamic>();
            if (dados['tipo'] == 'entrar') {
              if (dados['codigo'] != engine.codigo) {
                socket.add(
                  jsonEncode({
                    'tipo': 'erro',
                    'mensagem': 'Código da sala não confere.',
                  }),
                );
                return;
              }
              jogadorId = dados['id'] as String;
              engine.entrar(
                jogadorId!,
                dados['nome'] as String? ?? '',
                dados['estilo'] as String? ?? '',
              );
              _sockets[jogadorId!] = socket;
              _transmitir();
              notifyListeners();
            } else if (dados['tipo'] == 'acao' && jogadorId != null) {
              final erro = engine.aplicar(
                jogadorId!,
                (dados['acao'] as Map).cast<String, dynamic>(),
              );
              if (erro != null) {
                socket.add(jsonEncode({'tipo': 'erro', 'mensagem': erro}));
              }
              _transmitir();
              notifyListeners();
            }
          } catch (_) {}
        },
        onDone: () {
          if (jogadorId != null) {
            engine.desconectar(jogadorId!);
            _sockets.remove(jogadorId);
            _transmitir();
            notifyListeners();
          }
        },
      );
      return;
    }
    if (caminho == '/install' || caminho == '/') {
      requisicao.response
        ..headers.contentType = ContentType.html
        ..write(_paginaInstalar());
      await requisicao.response.close();
      return;
    }
    if (caminho == '/Shema.apk' && _instaladorApk != null) {
      requisicao.response
        ..headers.contentType = ContentType(
          'application',
          'vnd.android.package-archive',
        )
        ..headers.set('Content-Disposition', 'attachment; filename="Shema.apk"')
        ..add(_instaladorApk!);
      await requisicao.response.close();
      return;
    }
    requisicao.response.statusCode = HttpStatus.notFound;
    await requisicao.response.close();
  }

  String _paginaInstalar() =>
      '''
<!doctype html><html lang="pt-BR"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Dabar — instalar</title></head>
<body style="font-family:sans-serif;background:#FFF7E8;color:#2B2118;text-align:center;padding:32px">
<h1>Dabar</h1><p>A vida do Caminho, partilhada.</p>
<p><a href="/Shema.apk" style="display:inline-block;background:#B3402A;color:#fff;
padding:16px 28px;border-radius:16px;text-decoration:none;font-weight:bold">
Baixar o Dabar</a></p>
<p>Depois de instalar, abra o app e toque em <b>Entrar com QR</b>.</p>
<p>Código da sala: <b>${engine.codigo}</b></p>
</body></html>''';

  void _transmitir() {
    for (final entrada in _sockets.entries) {
      try {
        entrada.value.add(
          jsonEncode({
            'tipo': 'estado',
            'estado': engine.visaoPara(entrada.key),
          }),
        );
      } catch (_) {}
    }
  }

  String get qrEntrada =>
      'shema://entrar?endereco=$enderecoSala&codigo=${engine.codigo}';
  String get qrInstalar => 'http://$enderecoSala/install';

  static ({String endereco, String codigo})? lerQrEntrada(String texto) {
    final uri = Uri.tryParse(texto.trim());
    if (uri == null) return null;
    final endereco = uri.queryParameters['endereco'];
    final codigo = uri.queryParameters['codigo'];
    if (endereco == null || codigo == null) return null;
    return (endereco: endereco, codigo: codigo);
  }

  @override
  void dispose() {
    _assinatura?.cancel();
    _canal?.sink.close();
    for (final socket in _sockets.values) {
      socket.close();
    }
    _servidor?.close(force: true);
    super.dispose();
  }
}
