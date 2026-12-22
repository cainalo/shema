/// Fichas prontas embutidas no código do Dabar (Cainã,
/// 2026-12-22): escaneada, reconstruída (Digital) e transcrita
/// moram no repositório, dentro do APK. Quem baixa o app já
/// recebe a ficha pronta — sem escanear, sem internet e sem
/// gastar crédito de IA.
///
/// Formato em `assets/fichas_b64/` (mesmo padrão dos avatares e
/// dos prints de novidades: a integração do GitHub transporta
/// texto, então a foto vai em base64):
/// - `manifest.json` — índice das fichas embutidas;
/// - `<slug>.jpg.b64` — foto escaneada/tratada em base64;
/// - `<slug>.json` — Digital, no mesmo formato de
///   [FichaDigital.toJsonString];
/// - `<slug>.txt` — Transcrita (só os versos).
///
/// Para gravar uma ficha nova no código, o Muse usa
/// `tool/embalar_ficha.py`, que escreve os arquivos e atualiza
/// o manifesto. Ver FICHAS_EMBUTIDAS.md na raiz do repo.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import 'ficha_digital.dart';

const pastaFichasEmbutidas = 'assets/fichas_b64';

/// Leitor de asset de texto; injetável para teste.
typedef LeitorAssetFicha = Future<String> Function(String caminho);

Future<String> _lerDoBundle(String caminho) => rootBundle.loadString(caminho);

class InfoFichaEmbutida {
  const InfoFichaEmbutida({
    required this.slug,
    required this.nome,
    this.temEscaneada = false,
    this.temDigital = false,
    this.temTranscrita = false,
    this.referencia,
    this.citacaoRevisao = false,
  });

  final String slug;
  final String nome;
  final bool temEscaneada;
  final bool temDigital;
  final bool temTranscrita;

  /// Citação bíblica impressa na ficha, como veio no manifesto
  /// (gravada por `tool/embalar_ficha.py` a partir da Digital).
  /// Vira ligação canto ↔ leitura na abertura do app.
  final String? referencia;

  /// A ficha foi embalada sem citação confirmada (ausente ou
  /// ambígua): pendência de revisão, nenhuma ligação inventada.
  final bool citacaoRevisao;

  /// Pronta de verdade: reconstruída e transcrita. É o que
  /// tira a ficha da fila da IA.
  bool get completa => temDigital && temTranscrita;

  factory InfoFichaEmbutida.fromJson(Map<String, Object?> json) =>
      InfoFichaEmbutida(
        slug: json['slug'] as String? ?? '',
        nome: json['nome'] as String? ?? '',
        temEscaneada: json['temEscaneada'] as bool? ?? false,
        temDigital: json['temDigital'] as bool? ?? false,
        temTranscrita: json['temTranscrita'] as bool? ?? false,
        referencia: (json['referencia'] as String?)?.trim().isEmpty ?? true
            ? null
            : json['referencia'] as String,
        citacaoRevisao: json['citacaoRevisao'] as bool? ?? false,
      );
}

/// Uma ficha embutida já lida dos assets.
class FichaEmbutida {
  const FichaEmbutida({
    required this.info,
    this.imagemBytes,
    this.digital,
    this.texto = '',
  });

  final InfoFichaEmbutida info;
  final Uint8List? imagemBytes;
  final FichaDigital? digital;
  final String texto;
}

List<InfoFichaEmbutida>? _cacheManifesto;

/// Índice das fichas embutidas. Manifesto ausente/ilegível (ou
/// bundle ainda não pronto num teste) devolve lista vazia: a
/// ficha local continua sendo o caminho, nada quebra.
Future<List<InfoFichaEmbutida>> listarFichasEmbutidas({
  LeitorAssetFicha? leitor,
}) async {
  if (leitor == null && _cacheManifesto != null) return _cacheManifesto!;
  try {
    final bruto = await (leitor ?? _lerDoBundle)(
      '$pastaFichasEmbutidas/manifest.json',
    );
    final json = jsonDecode(bruto);
    final lista = json is Map ? json['fichas'] : null;
    final infos = <InfoFichaEmbutida>[
      for (final item in (lista as List? ?? const []))
        if (item is Map)
          InfoFichaEmbutida.fromJson(item.cast<String, Object?>()),
    ].where((info) => info.slug.isNotEmpty).toList();
    if (leitor == null) _cacheManifesto = infos;
    return infos;
  } catch (_) {
    return const [];
  }
}

Future<Set<String>> slugsFichasEmbutidas({LeitorAssetFicha? leitor}) async => {
  for (final info in await listarFichasEmbutidas(leitor: leitor)) info.slug,
};

/// Slugs embutidos já completos (Digital + Transcrita): esses
/// não entram na fila da IA nem pedem reconstrução.
Future<Set<String>> slugsFichasEmbutidasCompletas({
  LeitorAssetFicha? leitor,
}) async => {
  for (final info in await listarFichasEmbutidas(leitor: leitor))
    if (info.completa) info.slug,
};

/// Lê a ficha embutida de um slug. Parte que faltar no
/// manifesto (ou falhar ao ler) vem vazia, sem derrubar o resto.
Future<FichaEmbutida?> carregarFichaEmbutida(
  String slug, {
  LeitorAssetFicha? leitor,
}) async {
  final infos = await listarFichasEmbutidas(leitor: leitor);
  InfoFichaEmbutida? info;
  for (final candidata in infos) {
    if (candidata.slug == slug) info = candidata;
  }
  if (info == null) return null;
  final ler = leitor ?? _lerDoBundle;

  Uint8List? imagemBytes;
  if (info.temEscaneada) {
    try {
      final b64 = await ler('$pastaFichasEmbutidas/$slug.jpg.b64');
      imagemBytes = base64Decode(b64.replaceAll(RegExp(r'\s'), ''));
    } catch (_) {
      imagemBytes = null;
    }
  }
  FichaDigital? digital;
  if (info.temDigital) {
    try {
      digital = FichaDigital.fromJsonString(
        await ler('$pastaFichasEmbutidas/$slug.json'),
      );
    } catch (_) {
      digital = null;
    }
  }
  var texto = '';
  if (info.temTranscrita) {
    try {
      texto = await ler('$pastaFichasEmbutidas/$slug.txt');
    } catch (_) {
      texto = '';
    }
  }
  if (imagemBytes == null && digital == null && texto.trim().isEmpty) {
    return null;
  }
  return FichaEmbutida(
    info: info,
    imagemBytes: imagemBytes,
    digital: digital,
    texto: texto,
  );
}
