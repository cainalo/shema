/// Ponte das fichas: celular → Muse → celular.
///
/// Decisão do Cainã (2026-12-22): em vez de depender dos créditos
/// da IA, a ficha escaneada pendente sobe para a caixa postal da
/// ponte no Netlify dele (shem-ia.netlify.app — sem Lovable), o
/// Muse baixa, reconstrói/transcreve e devolve Digital +
/// Transcrita; o app busca o retorno e salva na página do canto.
/// A fila da IA continua como reserva quando a ponte não responde
/// (sem internet ou sem sessão).
///
/// O acumulado do reconhecedor local em modo sombra também sobe
/// por aqui (2026-12-27): só números da medição, nenhum verso
/// nem foto, para o Muse acompanhar o critério de troca do
/// plano sem o Cainã precisar exportar nada do aparelho.
///
/// Ficha já reconstruída/transcrita no aparelho também sincroniza
/// (correção dele no mesmo dia): sobe cópia marcada como pronta
/// para o Muse ler a citação marcada nela, ligar canto ↔ leitura
/// e embalar no código. Não há retorno que sobrescreva o
/// aparelho: sincronizada é só leitura para o Muse.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'ficha_digital.dart';
import 'ficha_ia.dart';

/// A ponte não está alcançável agora: quem chama cai para a
/// reserva (fila da IA) sem perder a ficha nem travar o app.
class PonteIndisponivel implements Exception {
  const PonteIndisponivel(this.motivo);
  final String motivo;
  @override
  String toString() => 'Ponte indisponível: $motivo';
}

/// A ponte devolveu uma entrega pronta, mas ela não pôde ser
/// lida (Digital/Transcrita inválidas). Diferente de
/// [PonteIndisponivel]: a entrega continua guardada na ponte
/// para ser corrigida/reentregue, a ficha segue pendente e a
/// fila **não** cai para a IA nem bloqueia a foto — cair para
/// a IA gastaria crédito por um defeito de formato nosso.
class RetornoPonteInvalido implements Exception {
  const RetornoPonteInvalido(this.motivo);
  final String motivo;
  @override
  String toString() => 'Retorno da ponte inválido: $motivo';
}

/// Contrato da ponte, injetável nos testes da fila.
abstract interface class PonteFichas {
  /// Sobe a foto tratada pendente. Idempotente por
  /// (conta, slug, assinatura): reenviar a mesma foto não duplica.
  Future<void> enviarPendente({
    required String slug,
    required String nome,
    required String assinatura,
    required Uint8List imagemTratada,
  });

  /// Resultado já devolvido pelo Muse para esta foto exata, ou
  /// `null` enquanto ele ainda não reconstruiu.
  Future<ResultadoIaFicha?> buscarResultado({
    required String slug,
    required String assinatura,
  });

  /// Sobe cópia de ficha já pronta no aparelho (escaneada,
  /// Digital e Transcrita) para o Muse ler a citação marcada,
  /// ligar e embalar. Idempotente por assinatura do conjunto;
  /// nada volta para sobrescrever a ficha do aparelho.
  Future<void> enviarPronta({
    required String slug,
    required String nome,
    required String assinatura,
    Uint8List? imagemTratada,
    required FichaDigital digital,
    required String poema,
  });

  /// Sobe o acumulado da sombra local (registros só com números,
  /// ver `RegistroSombraLocal`). Idempotente pela assinatura do
  /// conjunto; nada volta para o aparelho.
  Future<void> enviarSombra({
    required String assinatura,
    required List<Map<String, Object?>> registros,
  });
}

/// Converte o retorno da ponte (`{digital, poema}` no formato do
/// próprio app) — sem perda de posição de nota, tom ou braçadeira.
ResultadoIaFicha? resultadoPonteDeJson(Map<String, Object?> json) {
  final digitalBruta = json['digital'];
  final poema = (json['poema'] as String? ?? '').trim();
  if (digitalBruta is! Map || poema.isEmpty) return null;
  final digital = FichaDigital.fromJsonString(jsonEncode(digitalBruta));
  if (digital == null || digital.vazia) return null;
  return ResultadoIaFicha(digital: digital, poema: poema);
}

class ClientePonteFichas implements PonteFichas {
  ClientePonteFichas({ClienteIaFicha? clienteIa, this.config = ConfigIa.atual})
    : _clienteIa = clienteIa ?? ClienteIaFicha(config: config);

  final ConfigIa config;
  final ClienteIaFicha _clienteIa;

  Future<String> _token() async {
    if (!config.pronta) {
      throw const PonteIndisponivel('backend não configurado');
    }
    final token = await _clienteIa.tokenValido();
    if (token == null || token.isEmpty) {
      throw const PonteIndisponivel('sem sessão do login único');
    }
    return token;
  }

  @override
  Future<void> enviarPendente({
    required String slug,
    required String nome,
    required String assinatura,
    required Uint8List imagemTratada,
  }) async {
    if (imagemTratada.length > 8 * 1024 * 1024) {
      throw const PonteIndisponivel('foto tratada passou de 8 MB');
    }
    final token = await _token();
    final fronteira = 'dabar-ponte-${DateTime.now().microsecondsSinceEpoch}';
    final campos = utf8.encode(
      '--$fronteira\r\nContent-Disposition: form-data; name="slug"\r\n\r\n$slug\r\n'
      '--$fronteira\r\nContent-Disposition: form-data; name="nome"\r\n\r\n$nome\r\n'
      '--$fronteira\r\nContent-Disposition: form-data; name="assinatura"\r\n\r\n$assinatura\r\n'
      '--$fronteira\r\nContent-Disposition: form-data; name="photo"; '
      'filename="ficha.jpg"\r\nContent-Type: image/jpeg\r\n\r\n',
    );
    final pe = utf8.encode('\r\n--$fronteira--\r\n');
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);
    try {
      final req = await cliente.postUrl(Uri.parse(config.endpointPonte));
      req.headers.set('Authorization', 'Bearer $token');
      req.headers.set(
        'Content-Type',
        'multipart/form-data; boundary=$fronteira',
      );
      req.contentLength = campos.length + imagemTratada.length + pe.length;
      req.add(campos);
      req.add(imagemTratada);
      req.add(pe);
      final resp = await req.close().timeout(const Duration(minutes: 2));
      await resp.drain<void>();
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw PonteIndisponivel('backend respondeu ${resp.statusCode}');
      }
    } on SocketException {
      throw const PonteIndisponivel('sem internet');
    } finally {
      cliente.close();
    }
  }

  @override
  Future<void> enviarPronta({
    required String slug,
    required String nome,
    required String assinatura,
    Uint8List? imagemTratada,
    required FichaDigital digital,
    required String poema,
  }) async {
    if (imagemTratada != null && imagemTratada.length > 8 * 1024 * 1024) {
      throw const PonteIndisponivel('foto tratada passou de 8 MB');
    }
    final token = await _token();
    final fronteira = 'dabar-ponte-${DateTime.now().microsecondsSinceEpoch}';
    String campo(String nomeCampo, String valor) =>
        '--$fronteira\r\nContent-Disposition: form-data; '
        'name="$nomeCampo"\r\n\r\n$valor\r\n';
    final campos = utf8.encode(
      campo('slug', slug) +
          campo('nome', nome) +
          campo('assinatura', assinatura) +
          campo('tipo', 'pronta') +
          campo('referencia', digital.referencia ?? '') +
          campo('digital', digital.toJsonString()) +
          campo('poema', poema) +
          (imagemTratada == null
              ? ''
              : '--$fronteira\r\nContent-Disposition: form-data; '
                    'name="photo"; filename="ficha.jpg"\r\n'
                    'Content-Type: image/jpeg\r\n\r\n'),
    );
    final pe = utf8.encode(
      imagemTratada == null ? '--$fronteira--\r\n' : '\r\n--$fronteira--\r\n',
    );
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);
    try {
      final req = await cliente.postUrl(Uri.parse(config.endpointPonte));
      req.headers.set('Authorization', 'Bearer $token');
      req.headers.set(
        'Content-Type',
        'multipart/form-data; boundary=$fronteira',
      );
      req.contentLength =
          campos.length + (imagemTratada?.length ?? 0) + pe.length;
      req.add(campos);
      if (imagemTratada != null) req.add(imagemTratada);
      req.add(pe);
      final resp = await req.close().timeout(const Duration(minutes: 2));
      await resp.drain<void>();
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw PonteIndisponivel('backend respondeu ${resp.statusCode}');
      }
    } on SocketException {
      throw const PonteIndisponivel('sem internet');
    } finally {
      cliente.close();
    }
  }

  @override
  Future<void> enviarSombra({
    required String assinatura,
    required List<Map<String, Object?>> registros,
  }) async {
    final token = await _token();
    final fronteira = 'dabar-ponte-${DateTime.now().microsecondsSinceEpoch}';
    String campo(String nomeCampo, String valor) =>
        '--$fronteira\r\nContent-Disposition: form-data; '
        'name="$nomeCampo"\r\n\r\n$valor\r\n';
    final corpo = utf8.encode(
      [
        campo('slug', 'sombra-local'),
        campo('nome', 'Reconhecedor local (sombra)'),
        campo('assinatura', assinatura),
        campo('tipo', 'sombra'),
        campo('sombra', jsonEncode(registros)),
        '--$fronteira--\r\n',
      ].join(),
    );
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);
    try {
      final req = await cliente.postUrl(Uri.parse(config.endpointPonte));
      req.headers.set('Authorization', 'Bearer $token');
      req.headers.set(
        'Content-Type',
        'multipart/form-data; boundary=$fronteira',
      );
      req.contentLength = corpo.length;
      req.add(corpo);
      final resp = await req.close().timeout(const Duration(minutes: 2));
      await resp.drain<void>();
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw PonteIndisponivel('backend respondeu ${resp.statusCode}');
      }
    } on SocketException {
      throw const PonteIndisponivel('sem internet');
    } finally {
      cliente.close();
    }
  }

  @override
  Future<ResultadoIaFicha?> buscarResultado({
    required String slug,
    required String assinatura,
  }) async {
    final token = await _token();
    final cliente = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);
    try {
      final uri = Uri.parse(config.endpointPonte)
          .replace(queryParameters: {'slug': slug, 'assinatura': assinatura});
      final req = await cliente.getUrl(uri);
      req.headers.set('Authorization', 'Bearer $token');
      final resp = await req.close().timeout(const Duration(seconds: 60));
      final texto = await resp.transform(utf8.decoder).join();
      if (resp.statusCode == 204 || resp.statusCode == 404) {
        // 404 também é a rota ainda não publicada: reserva da IA.
        // Distinguir: corpo JSON com "aguardando" é ponte viva.
        if (texto.contains('aguardando')) return null;
        throw const PonteIndisponivel('rota da ponte ainda não publicada');
      }
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw PonteIndisponivel('backend respondeu ${resp.statusCode}');
      }
      final json = jsonDecode(texto);
      if (json is! Map) return null;
      final mapa = json.cast<String, Object?>();
      if (mapa['estado'] == 'aguardando') return null;
      final resultado = resultadoPonteDeJson(mapa);
      if (resultado == null) {
        // Pronta mas ilegível não é "aguardando": tratar como
        // aguardando prendia o selo para sempre, sem sinal.
        throw const RetornoPonteInvalido(
          'entrega pronta sem Digital/Transcrita legível',
        );
      }
      return resultado;
    } on SocketException {
      throw const PonteIndisponivel('sem internet');
    } on FormatException {
      throw const PonteIndisponivel('resposta ilegível do backend');
    } finally {
      cliente.close();
    }
  }
}
