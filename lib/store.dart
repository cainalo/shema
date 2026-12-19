/// Persistência local do Shema: perfil, mural, cantos, preparações e álbum
/// salvos no aparelho (SharedPreferences + arquivos de mídia copiados).
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ShemaStore extends ChangeNotifier {
  Perfil perfil = Perfil();
  List<Partilha> mural = [];
  List<Partilha> album = [];
  List<Canto> cantos = [];
  List<Preparacao> preparacoes = [];
  bool carregado = false;
  int moedasDoDia = 0;

  static const _kPerfil = 'shema_perfil_v1';
  static const _kMural = 'shema_mural_v1';
  static const _kAlbum = 'shema_album_v1';
  static const _kCantos = 'shema_cantos_v1';
  static const _kPreparacoes = 'shema_preparacoes_v1';

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final perfilJson = prefs.getString(_kPerfil);
    if (perfilJson != null) {
      perfil = Perfil.fromJson(
        (jsonDecode(perfilJson) as Map).cast<String, dynamic>(),
      );
    }
    mural = _lerLista(prefs.getString(_kMural), Partilha.fromJson);
    album = _lerLista(prefs.getString(_kAlbum), Partilha.fromJson);
    cantos = _lerLista(prefs.getString(_kCantos), Canto.fromJson);
    preparacoes = _lerLista(
      prefs.getString(_kPreparacoes),
      Preparacao.fromJson,
    );
    moedasDoDia = perfil.registrarDia(DateTime.now());
    carregado = true;
    await salvar();
    notifyListeners();
  }

  List<T> _lerLista<T>(String? texto, T Function(Map<String, dynamic>) de) {
    if (texto == null || texto.isEmpty) return [];
    try {
      return [
        for (final item in jsonDecode(texto) as List)
          de((item as Map).cast<String, dynamic>()),
      ];
    } catch (_) {
      return [];
    }
  }

  Future<void> salvar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPerfil, jsonEncode(perfil.toJson()));
    // Mídia em base64 não vai para o SharedPreferences: fica em arquivo.
    await prefs.setString(
      _kMural,
      jsonEncode([for (final p in mural) p.toJson(comMidia: false)]),
    );
    await prefs.setString(
      _kAlbum,
      jsonEncode([for (final p in album) p.toJson(comMidia: false)]),
    );
    await prefs.setString(
      _kCantos,
      jsonEncode([for (final c in cantos) c.toJson(comMidia: false)]),
    );
    await prefs.setString(
      _kPreparacoes,
      jsonEncode([for (final p in preparacoes) p.toJson(comMidia: false)]),
    );
  }

  void atualizar() {
    salvar();
    notifyListeners();
  }

  /// Copia um arquivo de mídia para a pasta do app e devolve o caminho salvo.
  Future<String?> guardarArquivo(String origem, String prefixo) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final pasta = Directory('${dir.path}/midia');
      await pasta.create(recursive: true);
      final ext = origem.contains('.') ? origem.split('.').last : 'bin';
      final destino = '${pasta.path}/${prefixo}_${novoId()}.$ext';
      await File(origem).copy(destino);
      return destino;
    } catch (_) {
      return null;
    }
  }

  /// Grava mídia recebida da sala (base64) em arquivo local.
  Future<String?> guardarBase64(
    String base64,
    String prefixo,
    String ext,
  ) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final pasta = Directory('${dir.path}/midia');
      await pasta.create(recursive: true);
      final destino = '${pasta.path}/${prefixo}_${novoId()}.$ext';
      await File(destino).writeAsBytes(base64Decode(base64));
      return destino;
    } catch (_) {
      return null;
    }
  }

  Future<String?> lerBase64(
    String? caminho, {
    int limiteBytes = 8 * 1024 * 1024,
  }) async {
    if (caminho == null) return null;
    try {
      final arquivo = File(caminho);
      final tamanho = await arquivo.length();
      if (tamanho > limiteBytes) return null;
      return base64Encode(await arquivo.readAsBytes());
    } catch (_) {
      return null;
    }
  }

  void partilharNoMural(Partilha partilha, {bool guardarNoAlbum = true}) {
    mural = [partilha, ...mural];
    if (guardarNoAlbum) album = [partilha, ...album];
    perfil.ganhar(pontosGanhos: 10, moedasGanhas: 5, area: 'mural');
    atualizar();
  }

  void apagarPartilha(String id) {
    mural.removeWhere((p) => p.id == id);
    album.removeWhere((p) => p.id == id);
    atualizar();
  }

  void guardarCanto(Canto canto) {
    cantos = [canto, ...cantos];
    perfil.ganhar(pontosGanhos: 15, moedasGanhas: 8, area: 'cantos');
    atualizar();
  }

  void apagarCanto(String id) {
    cantos.removeWhere((c) => c.id == id);
    atualizar();
  }

  bool comprar(ItemLoja item) {
    if (perfil.colecao.contains(item.id) || perfil.moedas < item.preco) {
      return false;
    }
    perfil.moedas -= item.preco;
    perfil.colecao.add(item.id);
    equipar(item);
    atualizar();
    return true;
  }

  void equipar(ItemLoja item) {
    if (item.acessorio != null) {
      perfil.estilo = perfil.estilo.copyWith(acessorio: item.acessorio);
    }
    if (item.moldura != null) {
      perfil.estilo = perfil.estilo.copyWith(moldura: item.moldura);
    }
    if (item.titulo != null) perfil.titulo = item.titulo!;
    atualizar();
  }

  /// Ranking geral: você + bots semeados marcados, por área opcional.
  List<({String nome, String estilo, int pontos, bool bot})> ranking({
    String area = '',
  }) {
    final meus = area.isEmpty
        ? perfil.pontos
        : (perfil.pontosPorArea[area] ?? 0);
    final lista = <({String nome, String estilo, int pontos, bool bot})>[
      (
        nome: perfil.nome.isEmpty ? 'Você' : perfil.nome,
        estilo: perfil.estilo.codificar(),
        pontos: meus,
        bot: false,
      ),
      for (var i = 0; i < botsSolo.length; i++)
        (
          nome: botsSolo[i].nome,
          estilo: botsSolo[i].estilo.codificar(),
          pontos: _pontosBot(i, area),
          bot: true,
        ),
    ];
    lista.sort((a, b) => b.pontos.compareTo(a.pontos));
    return lista;
  }

  int _pontosBot(int indice, String area) {
    const base = [1240, 980, 1510, 760, 540, 430, 890, 1120];
    final total = base[indice % base.length];
    if (area.isEmpty) return total;
    // Fatia determinística por área para o filtro fazer sentido.
    final fator =
        (area.codeUnits.fold<int>(0, (a, b) => a + b) + indice * 37) % 60;
    return (total * (20 + fator) / 100).round();
  }
}
