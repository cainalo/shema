/// Marcações da Bíblia salvas no aparelho: cor, sublinhado, favorito e
/// nota por versículo, mais histórico de leitura para continuar de onde
/// parou. A chave é livro+capítulo+versículo, então a mesma marcação
/// aparece no capítulo, na Liturgia, na preparação e na busca.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'biblia.dart';

/// Cores de marcação. A cor visual de cada uma vive nas telas da Bíblia.
enum CorMarcacao {
  dourado('Dourado'),
  tijolo('Tijolo'),
  oliva('Oliva'),
  azul('Azul'),
  vinho('Vinho');

  const CorMarcacao(this.nome);
  final String nome;
}

/// Tudo o que o Cainã fez num versículo. Guarda também o texto e o nome
/// do livro para a página de marcações e a citação funcionarem sem
/// precisar de recarregar a Bíblia inteira.
class MarcacaoVersiculo {
  MarcacaoVersiculo({
    required this.livroCodigo,
    required this.livroNome,
    required this.livroAbrev,
    required this.capitulo,
    required this.numero,
    required this.texto,
    this.cor,
    this.sublinhado = false,
    this.favorito = false,
    this.nota = '',
    DateTime? atualizadoEm,
  }) : atualizadoEm = atualizadoEm ?? DateTime.now();

  factory MarcacaoVersiculo.deVersiculo(Versiculo versiculo) =>
      MarcacaoVersiculo(
        livroCodigo: versiculo.livroCodigo,
        livroNome: versiculo.livroNome,
        livroAbrev: versiculo.livroAbrev,
        capitulo: versiculo.capitulo,
        numero: versiculo.numero,
        texto: versiculo.texto.trim(),
      );

  factory MarcacaoVersiculo.fromJson(Map<String, dynamic> json) {
    final corIndice = (json['cor'] as num?)?.toInt();
    return MarcacaoVersiculo(
      livroCodigo: '${json['livro'] ?? ''}',
      livroNome: '${json['nome'] ?? ''}',
      livroAbrev: '${json['abrev'] ?? ''}',
      capitulo: (json['capitulo'] as num?)?.toInt() ?? 0,
      numero: (json['numero'] as num?)?.toInt() ?? 0,
      texto: '${json['texto'] ?? ''}',
      cor:
          corIndice != null &&
              corIndice >= 0 &&
              corIndice < CorMarcacao.values.length
          ? CorMarcacao.values[corIndice]
          : null,
      sublinhado: json['sublinhado'] == true,
      favorito: json['favorito'] == true,
      nota: '${json['nota'] ?? ''}',
      atualizadoEm:
          DateTime.tryParse('${json['atualizadoEm'] ?? ''}') ?? DateTime.now(),
    );
  }

  final String livroCodigo;
  final String livroNome;
  final String livroAbrev;
  final int capitulo;
  final int numero;
  final String texto;
  CorMarcacao? cor;
  bool sublinhado;
  bool favorito;
  String nota;
  DateTime atualizadoEm;

  String get chave => '$livroCodigo|$capitulo|$numero';

  String get referencia => '$livroNome $capitulo,$numero';

  String get citacao => '“${texto.trim()}” — $referencia';

  /// Sem cor, sem sublinhado, sem favorito e sem nota: não se guarda.
  bool get vazia =>
      cor == null && !sublinhado && !favorito && nota.trim().isEmpty;

  Versiculo get versiculo => Versiculo(
    capitulo,
    numero,
    texto,
    livroCodigo: livroCodigo,
    livroNome: livroNome,
    livroAbrev: livroAbrev,
  );

  Map<String, dynamic> toJson() => {
    'livro': livroCodigo,
    'nome': livroNome,
    'abrev': livroAbrev,
    'capitulo': capitulo,
    'numero': numero,
    'texto': texto,
    'cor': cor?.index,
    'sublinhado': sublinhado,
    'favorito': favorito,
    'nota': nota,
    'atualizadoEm': atualizadoEm.toIso8601String(),
  };
}

/// Um ponto de leitura: livro, capítulo e versículo onde parou.
class RegistroLeitura {
  RegistroLeitura({
    required this.livroCodigo,
    required this.livroNome,
    required this.capitulo,
    required this.versiculo,
    DateTime? quando,
  }) : quando = quando ?? DateTime.now();

  factory RegistroLeitura.fromJson(Map<String, dynamic> json) =>
      RegistroLeitura(
        livroCodigo: '${json['livro'] ?? ''}',
        livroNome: '${json['nome'] ?? ''}',
        capitulo: (json['capitulo'] as num?)?.toInt() ?? 0,
        versiculo: (json['versiculo'] as num?)?.toInt() ?? 1,
        quando: DateTime.tryParse('${json['quando'] ?? ''}') ?? DateTime.now(),
      );

  final String livroCodigo;
  final String livroNome;
  final int capitulo;
  final int versiculo;
  final DateTime quando;

  /// Um registro por capítulo: reler atualiza o ponto, não duplica.
  String get chave => '$livroCodigo|$capitulo';

  String get titulo => '$livroNome $capitulo';

  Map<String, dynamic> toJson() => {
    'livro': livroCodigo,
    'nome': livroNome,
    'capitulo': capitulo,
    'versiculo': versiculo,
    'quando': quando.toIso8601String(),
  };
}

/// Marcações e histórico, persistidos em SharedPreferences.
/// A instância partilhada é [instancia]; testes criam instâncias novas.
class BibliaMarcacoes extends ChangeNotifier {
  BibliaMarcacoes();

  static final BibliaMarcacoes instancia = BibliaMarcacoes();

  static const _kMarcacoes = 'shema_biblia_marcacoes_v1';
  static const _kHistorico = 'shema_biblia_historico_v1';
  static const _maxHistorico = 30;

  final Map<String, MarcacaoVersiculo> _marcacoes = {};
  List<RegistroLeitura> _historico = [];
  Future<void>? _carregando;
  bool carregado = false;

  Future<void> carregar() => _carregando ??= _ler();

  /// Relê do aparelho, descartando o que está em memória.
  Future<void> recarregar() {
    _carregando = null;
    carregado = false;
    return carregar();
  }

  Future<void> _ler() async {
    final prefs = await SharedPreferences.getInstance();
    _marcacoes.clear();
    for (final item in _lista(prefs.getString(_kMarcacoes))) {
      final marcacao = MarcacaoVersiculo.fromJson(item);
      if (marcacao.livroCodigo.isNotEmpty && !marcacao.vazia) {
        _marcacoes[marcacao.chave] = marcacao;
      }
    }
    _historico = [
      for (final item in _lista(prefs.getString(_kHistorico)))
        RegistroLeitura.fromJson(item),
    ].where((r) => r.livroCodigo.isNotEmpty && r.capitulo > 0).toList();
    carregado = true;
    notifyListeners();
  }

  List<Map<String, dynamic>> _lista(String? texto) {
    if (texto == null || texto.isEmpty) return const [];
    try {
      return [
        for (final item in jsonDecode(texto) as List)
          (item as Map).cast<String, dynamic>(),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _salvar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kMarcacoes,
      jsonEncode([for (final m in _marcacoes.values) m.toJson()]),
    );
    await prefs.setString(
      _kHistorico,
      jsonEncode([for (final r in _historico) r.toJson()]),
    );
  }

  // --- Marcações ---------------------------------------------------------

  MarcacaoVersiculo? de(Versiculo versiculo) => _marcacoes[versiculo.chave];

  MarcacaoVersiculo? porChave(String chave) => _marcacoes[chave];

  /// Todas, da mexida mais recente para a mais antiga.
  List<MarcacaoVersiculo> get todas {
    final lista = _marcacoes.values.toList()
      ..sort((a, b) => b.atualizadoEm.compareTo(a.atualizadoEm));
    return lista;
  }

  List<MarcacaoVersiculo> get favoritos =>
      todas.where((m) => m.favorito).toList();

  List<MarcacaoVersiculo> get comNota =>
      todas.where((m) => m.nota.trim().isNotEmpty).toList();

  List<MarcacaoVersiculo> get marcadas =>
      todas.where((m) => m.cor != null || m.sublinhado).toList();

  bool capituloTemMarcacao(String livroCodigo, int capitulo) => _marcacoes
      .values
      .any((m) => m.livroCodigo == livroCodigo && m.capitulo == capitulo);

  Future<void> _mexer(
    Versiculo versiculo,
    void Function(MarcacaoVersiculo marcacao) acao,
  ) async {
    if (!versiculo.temLivro) return;
    if (!carregado) await carregar();
    final marcacao =
        _marcacoes[versiculo.chave] ?? MarcacaoVersiculo.deVersiculo(versiculo);
    acao(marcacao);
    marcacao.atualizadoEm = DateTime.now();
    if (marcacao.vazia) {
      _marcacoes.remove(marcacao.chave);
    } else {
      _marcacoes[marcacao.chave] = marcacao;
    }
    notifyListeners();
    await _salvar();
  }

  /// Pinta o versículo; [cor] nula tira a cor.
  Future<void> definirCor(Versiculo versiculo, CorMarcacao? cor) =>
      _mexer(versiculo, (m) => m.cor = cor);

  Future<void> alternarSublinhado(Versiculo versiculo) =>
      _mexer(versiculo, (m) => m.sublinhado = !m.sublinhado);

  Future<void> alternarFavorito(Versiculo versiculo) =>
      _mexer(versiculo, (m) => m.favorito = !m.favorito);

  /// Escreve a nota; texto vazio apaga a nota.
  Future<void> definirNota(Versiculo versiculo, String nota) =>
      _mexer(versiculo, (m) => m.nota = nota.trim());

  Future<void> remover(MarcacaoVersiculo marcacao) async {
    if (!carregado) await carregar();
    _marcacoes.remove(marcacao.chave);
    notifyListeners();
    await _salvar();
  }

  // --- Histórico e continuar ---------------------------------------------

  List<RegistroLeitura> get historico => List.unmodifiable(_historico);

  RegistroLeitura? get ultimaLeitura =>
      _historico.isEmpty ? null : _historico.first;

  Future<void> registrarLeitura(Versiculo versiculo) async {
    if (!versiculo.temLivro) return;
    if (!carregado) await carregar();
    final registro = RegistroLeitura(
      livroCodigo: versiculo.livroCodigo,
      livroNome: versiculo.livroNome,
      capitulo: versiculo.capitulo,
      versiculo: versiculo.numero,
    );
    _historico = [
      registro,
      ..._historico.where((r) => r.chave != registro.chave),
    ].take(_maxHistorico).toList();
    notifyListeners();
    await _salvar();
  }

  Future<void> removerDoHistorico(RegistroLeitura registro) async {
    if (!carregado) await carregar();
    _historico = _historico.where((r) => r.chave != registro.chave).toList();
    notifyListeners();
    await _salvar();
  }

  Future<void> limparHistorico() async {
    if (!carregado) await carregar();
    _historico = [];
    notifyListeners();
    await _salvar();
  }
}

/// Copia a citação para a área de transferência do sistema.
Future<void> copiarCitacao(String citacao) =>
    Clipboard.setData(ClipboardData(text: citacao));

const _canalPartilha = MethodChannel('br.com.cainalo.shema/partilha');

/// Abre a folha de partilha do Android (ACTION_SEND) sem plugin novo.
/// Devolve false onde não há folha (teste, outra plataforma) para a
/// tela cair na cópia.
Future<bool> partilharCitacao(String citacao) async {
  try {
    final ok = await _canalPartilha.invokeMethod<bool>('partilhar', {
      'texto': citacao,
    });
    return ok ?? false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
