/// Reconstrução da ficha pela IA do Lovable (projeto Shemá IA).
///
/// Fluxo dele, nesta ordem: escanear, tratar a imagem, recortar
/// exatamente no formato da ficha, salvar a imagem tratada e só
/// então reconstruir/transcrever em cima dessa imagem tratada.
/// A foto sai do aparelho para o backend (precisa de internet e
/// consome créditos de IA); a chave da IA nunca vem para o app.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import 'ficha_digital.dart';

/// Backend publicado no Lovable (a chave da IA fica só lá; o
/// Netlify https://shem-ia.netlify.app não tem LOVABLE_API_KEY,
/// por isso o app chama o Lovable direto).
/// A chave do Supabase abaixo é a *publishable* (pública, feita
/// para cliente, protegida por RLS) — não é segredo.
/// Dá para trocar na compilação com --dart-define=DABAR_IA_URL=…
/// DABAR_SUPABASE_URL=… DABAR_SUPABASE_KEY=sb_publishable_…
class ConfigIa {
  const ConfigIa({this.url = '', this.supabaseUrl = '', this.supabaseKey = ''});
  final String url;
  final String supabaseUrl;
  final String supabaseKey;
  bool get pronta =>
      url.isNotEmpty && supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
  String get endpoint =>
      '${url.replaceAll(RegExp(r'/+$'), '')}/api/public/reconstruir';

  /// Rota privada de atualização (transição para o repositório
  /// privado, Cainã 2026-12-22): o backend guarda o token do
  /// GitHub como segredo do servidor e devolve manifesto/APK só
  /// para quem tem sessão do Dabar. Nenhum token vai no APK —
  /// a única credencial que o app manda é a sessão da pessoa.
  String get _base => url.replaceAll(RegExp(r'/+$'), '');
  String get endpointAtualizacao => '$_base/api/public/atualizacao';
  String get endpointAtualizacaoApk => '$_base/api/public/atualizacao/apk';
  String endpointAtualizacaoPrint(String nome) =>
      '$_base/api/public/atualizacao/print?nome=${Uri.encodeQueryComponent(nome)}';

  /// Ponte das fichas (Cainã, 2026-12-22): a pendente sobe para
  /// o Muse reconstruir/transcrever e o retorno volta por aqui,
  /// sem depender de crédito de IA — e sem o Lovable: a caixa
  /// postal da ponte fica no Netlify dele. Só a reserva da IA
  /// (acima) ainda chama o Lovable. Ver `ponte_fichas.dart`.
  String get endpointPonte =>
      'https://shem-ia.netlify.app/api/public/ponte/fichas';
  static const atual = ConfigIa(
    url: String.fromEnvironment(
      'DABAR_IA_URL',
      defaultValue: 'https://shema-song-sheet-scribe.lovable.app',
    ),
    supabaseUrl: String.fromEnvironment(
      'DABAR_SUPABASE_URL',
      defaultValue:
          'https://c--f675bc64-6339-4dc5-a2eb-f90b8adda026-prod.lovable.cloud',
    ),
    supabaseKey: String.fromEnvironment(
      'DABAR_SUPABASE_KEY',
      defaultValue: 'sb_publishable_N_cHmDljLbHyVmb-iJkzyA_FUuw1IeE',
    ),
  );
}

class ResultadoIaFicha {
  const ResultadoIaFicha({
    required this.digital,
    required this.poema,
    this.avisos = const [],
  });
  final FichaDigital digital;
  final String poema;
  final List<String> avisos;
}

/// Converte o `sheet` do backend para a ficha digital redesenhada:
/// notas vermelhas ancoradas por offset, S./A. como indicação do
/// bloco, linhas vazias separando estrofes.
FichaDigital fichaDigitalDaIa(Map<String, Object?> sheet) {
  final colunas = <List<BlocoDigital>>[];
  for (final colunaBruta in (sheet['columns'] as List? ?? const [])) {
    final blocos = <BlocoDigital>[];
    var indicacaoAtual = '';
    var linhas = <LinhaDigital>[];
    void fechar() {
      if (linhas.isNotEmpty) {
        blocos.add(
          BlocoDigital(
            indicacao: indicacaoAtual.isEmpty ? null : indicacaoAtual,
            linhas: linhas,
          ),
        );
        linhas = <LinhaDigital>[];
      }
    }

    for (final linhaBruta in (colunaBruta as List? ?? const [])) {
      if (linhaBruta is! Map) continue;
      final linha = linhaBruta.cast<String, Object?>();
      final texto = linha['text'] as String? ?? '';
      final papel = linha['role'] as String? ?? '';
      if (texto.trim().isEmpty) {
        fechar();
        indicacaoAtual = '';
        continue;
      }
      if (papel.isNotEmpty && papel != indicacaoAtual) {
        fechar();
        indicacaoAtual = papel;
      }
      final acordes = <AcordeDigital>[];
      for (final acordeBruto in (linha['chords'] as List? ?? const [])) {
        if (acordeBruto is! Map) continue;
        final acorde = acordeBruto.cast<String, Object?>();
        final rotulo = acorde['label'] as String? ?? '';
        if (rotulo.isEmpty) continue;
        final offset = (acorde['offset'] as num?)?.toInt() ?? 0;
        acordes.add(
          AcordeDigital(
            texto: rotulo,
            posicao: texto.isEmpty
                ? 0
                : (offset / texto.length).clamp(0.0, 1.0),
          ),
        );
      }
      linhas.add(LinhaDigital(texto: texto, acordes: acordes));
    }
    fechar();
    colunas.add(blocos);
  }
  while (colunas.length > 1 && colunas.last.isEmpty) {
    colunas.removeLast();
  }
  return FichaDigital(
    titulo: sheet['title'] as String? ?? '',
    referencia: (sheet['reference'] as String?)?.trim().isEmpty ?? true
        ? null
        : sheet['reference'] as String,
    colunas: colunas.isEmpty ? const [[]] : colunas,
  );
}

/// Transcrição-poema: só versos, sem notas nem S./A.
String poemaDaIa(Map<String, Object?> sheet, String? poemaBackend) {
  if (poemaBackend != null && poemaBackend.trim().isNotEmpty) {
    return poemaBackend.trim();
  }
  final partes = <String>[];
  for (final coluna in (sheet['columns'] as List? ?? const [])) {
    final versos = <String>[];
    for (final linha in (coluna as List? ?? const [])) {
      if (linha is Map) versos.add(linha['text'] as String? ?? '');
    }
    final texto = versos.join('\n').trim();
    if (texto.isNotEmpty) partes.add(texto);
  }
  return partes.join('\n\n');
}

ResultadoIaFicha resultadoIaDeEvento(Map<String, Object?> evento) {
  final sheet = (evento['sheet'] as Map).cast<String, Object?>();
  return ResultadoIaFicha(
    digital: fichaDigitalDaIa(sheet),
    poema: poemaDaIa(sheet, evento['poem'] as String?),
    avisos: [for (final a in (sheet['warnings'] as List? ?? const [])) '$a'],
  );
}

typedef ReconstrutorIa = Future<ResultadoIaFicha> Function(
  Uint8List imagemTratada, {
  void Function(String status)? aoStatus,
});

class ClienteIaFicha {
  ClienteIaFicha({this.config = ConfigIa.atual});
  final ConfigIa config;

  static const _kToken = 'dabar_ia_token';
  static const _kRefresh = 'dabar_ia_refresh';
  static const _kExpira = 'dabar_ia_expira';
  static const _kEmail = 'dabar_ia_email';

  Future<void> _guardarSessao(
    Map<String, Object?> json, {
    String? email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = json['access_token'] as String?;
    if (token == null) return;
    await prefs.setString(_kToken, token);
    final refresh = json['refresh_token'] as String?;
    if (refresh != null) await prefs.setString(_kRefresh, refresh);
    final expiresIn = (json['expires_in'] as num?)?.toInt() ?? 3600;
    final emailSalvo =
        email?.trim() ?? ((json['user'] as Map?)?['email'] as String?);
    if (emailSalvo != null && emailSalvo.isNotEmpty) {
      await prefs.setString(_kEmail, emailSalvo);
    }
    await prefs.setInt(
      _kExpira,
      DateTime.now().add(Duration(seconds: expiresIn)).millisecondsSinceEpoch,
    );
  }

  Future<void> _limparSessao() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kRefresh);
    await prefs.remove(_kExpira);
    await prefs.remove(_kEmail);
  }

  Future<Map<String, Object?>> _auth(
    String caminho,
    Map<String, Object?> corpo,
  ) async {
    if (!config.pronta) {
      throw const FormatException('IA ainda não configurada no app.');
    }
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);
    try {
      final req = await cliente.postUrl(
        Uri.parse('${config.supabaseUrl}$caminho'),
      );
      req.headers.set('apikey', config.supabaseKey);
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(corpo));
      final resp = await req.close().timeout(const Duration(seconds: 60));
      final texto = await resp.transform(utf8.decoder).join();
      Object? decodificado;
      try {
        decodificado = jsonDecode(texto);
      } catch (_) {
        decodificado = null;
      }
      final json = decodificado is Map
          ? decodificado.cast<String, Object?>()
          : <String, Object?>{};
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        final msg =
            '${json['msg'] ?? json['message'] ?? json['error_description'] ?? ''}';
        if (msg.toLowerCase().contains('email not confirmed')) {
          throw const FormatException(
            'Confirma o cadastro no e-mail e depois entra.',
          );
        }
        throw FormatException(
          msg.isEmpty ? 'Não consegui entrar. Confere e-mail e senha.' : msg,
        );
      }
      return json;
    } on SocketException {
      throw const FormatException('Sem internet para falar com a IA.');
    } finally {
      cliente.close();
    }
  }

  Future<void> entrar(String email, String senha) async {
    final json = await _auth('/auth/v1/token?grant_type=password', {
      'email': email.trim(),
      'password': senha,
    });
    if (json['access_token'] == null) {
      throw const FormatException(
        'Não consegui entrar. Confere e-mail e senha.',
      );
    }
    await _guardarSessao(json, email: email);
  }

  /// Cria a conta da IA. Se o Supabase pedir confirmação por
  /// e-mail, avisa e não entra ainda.
  Future<void> criarConta(String email, String senha) async {
    final json = await _auth('/auth/v1/signup', {
      'email': email.trim(),
      'password': senha,
    });
    if (json['access_token'] == null) {
      throw const FormatException(
        'Conta criada. Confirma no e-mail e depois entra aqui.',
      );
    }
    await _guardarSessao(json, email: email);
  }

  /// Login único: sessão salva neste celular, renovada sozinha.
  /// Só some se o servidor recusar a renovação de verdade —
  /// falta de internet nunca apaga o login.
  Future<String?> emailSalvo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kEmail);
  }

  Future<bool> temSessao() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_kToken)?.isNotEmpty ?? false) ||
        (prefs.getString(_kRefresh)?.isNotEmpty ?? false);
  }

  /// Token da sessão salva, renovado se preciso. `null` sem
  /// sessão ou sem internet para renovar — quem chama decide a
  /// reserva (na atualização, a rota pública da transição).
  Future<String?> tokenValido() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken);
    final expira = prefs.getInt(_kExpira) ?? 0;
    final margem = DateTime.now()
        .add(const Duration(minutes: 2))
        .millisecondsSinceEpoch;
    if (token != null && token.isNotEmpty && expira > margem) return token;
    final refresh = prefs.getString(_kRefresh);
    if (refresh == null || refresh.isEmpty) return null;
    try {
      final json = await _auth('/auth/v1/token?grant_type=refresh_token', {
        'refresh_token': refresh,
      });
      await _guardarSessao(json);
      return json['access_token'] as String?;
    } on FormatException catch (e) {
      final msg = e.message.toLowerCase();
      final recusado =
          msg.contains('invalid') ||
          msg.contains('expired') ||
          msg.contains('revoked') ||
          msg.contains('not found');
      if (recusado) await _limparSessao();
      return null;
    }
  }

  /// Envia a imagem JÁ tratada/recortada e lê o fluxo NDJSON até o
  /// fim. Nunca reenvia sozinho: leitura interrompida pode já ter
  /// sido cobrada.
  Future<ResultadoIaFicha> reconstruir(
    Uint8List imagemTratada, {
    void Function(String status)? aoStatus,
  }) async {
    if (!config.pronta) {
      throw const FormatException(
        'A IA ainda não está ligada neste build. A ficha tratada ficou salva.',
      );
    }
    if (imagemTratada.length > 8 * 1024 * 1024) {
      throw const FormatException(
        'A foto tratada passou de 8 MB. A ficha ficou salva sem reconstrução.',
      );
    }
    final token = await tokenValido();
    if (token == null || token.isEmpty) {
      throw const FormatException(
        'A tua conta ainda não entrou. Fecha e abre o Dabar para entrar uma vez.',
      );
    }
    final fronteira = 'dabar-${DateTime.now().microsecondsSinceEpoch}';
    final cabeca = utf8.encode(
      '--$fronteira\r\nContent-Disposition: form-data; name="photo"; '
      'filename="ficha.jpg"\r\nContent-Type: image/jpeg\r\n\r\n',
    );
    final pe = utf8.encode('\r\n--$fronteira--\r\n');
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);
    try {
      aoStatus?.call('Enviando a ficha tratada para a IA…');
      final req = await cliente.postUrl(Uri.parse(config.endpoint));
      req.headers.set('Authorization', 'Bearer $token');
      req.headers.set(
        'Content-Type',
        'multipart/form-data; boundary=$fronteira',
      );
      req.contentLength = cabeca.length + imagemTratada.length + pe.length;
      req.add(cabeca);
      req.add(imagemTratada);
      req.add(pe);
      final resp = await req.close().timeout(const Duration(minutes: 5));
      if (resp.statusCode == 401) {
        await _limparSessao();
        throw const FormatException(
          'Sessão da IA vencida. Entra de novo e toca em reconstruir.',
        );
      }
      ResultadoIaFicha? resultado;
      await for (final linha
          in resp.transform(utf8.decoder).transform(const LineSplitter())) {
        if (linha.trim().isEmpty) continue;
        Object? decodificado;
        try {
          decodificado = jsonDecode(linha);
        } catch (_) {
          continue;
        }
        if (decodificado is! Map) continue;
        final evento = decodificado.cast<String, Object?>();
        // Erro fora do fluxo NDJSON vem como {"error": "..."}.
        if (evento['error'] != null && evento['type'] == null) {
          throw FormatException('${evento['error']}');
        }
        switch (evento['type']) {
          case 'status':
            aoStatus?.call(evento['message'] as String? ?? 'Lendo a ficha…');
          case 'error':
            throw FormatException(
              evento['message'] as String? ?? 'A IA não concluiu.',
            );
          case 'result':
            resultado = resultadoIaDeEvento(evento);
        }
      }
      if (resultado == null) {
        throw const FormatException(
          'A leitura foi interrompida. Não reenviamos a foto automaticamente.',
        );
      }
      if (resultado.digital.colunas.every((c) => c.isEmpty)) {
        final aviso = resultado.avisos.isEmpty
            ? 'A IA não reconheceu uma ficha legível nesta foto.'
            : resultado.avisos.first;
        throw FormatException(aviso);
      }
      return resultado;
    } on SocketException {
      throw const FormatException(
        'Sem internet. A ficha tratada ficou salva; reconstrói depois.',
      );
    } finally {
      cliente.close();
    }
  }
}
