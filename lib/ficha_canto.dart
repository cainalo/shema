/// Ficha física do canto, escaneada pelo próprio Cainã.
///
/// Decisão de 2026-12-20: por enquanto o caminho principal é
/// simples e confiável — escanear a ficha inteira na câmera do
/// Dabar (ou escolher da galeria), ajustar os cantos, recortar,
/// endireitar e tratar luz/nitidez. O que fica guardado, só no
/// celular dele, é a própria foto da ficha bem tratada e legível,
/// com as notas. Sem etapas por coluna, sem reconstrução digital
/// e sem transcrição no caminho principal; o código antigo dessas
/// tentativas fica fora do fluxo até uma solução melhor existir.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'camera_ficha.dart';
import 'cantos_biblia.dart';
import 'cantos_caminho.dart';
import 'citacao_ficha.dart';
import 'ficha_digital.dart';
import 'ficha_fusao.dart';
import 'fichas_embutidas.dart';
import 'ficha_ia.dart';
import 'ficha_sombra_local.dart';
import 'ponte_fichas.dart';
import 'theme.dart';

export 'ficha_digital.dart';
export 'ficha_ia.dart' show ReconstrutorIa, ResultadoIaFicha;
export 'ficha_sombra_local.dart' show RegistroSombraLocal, resumoSombraLocal;

// ---------------------------------------------------------------------------
// Guardado só no aparelho
// ---------------------------------------------------------------------------

/// Nome de arquivo estável a partir do nome exato do canto.
String slugFicha(String nomeCanto) {
  const acentos = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };
  final limpo = nomeCanto
      .toLowerCase()
      .split('')
      .map((c) => acentos[c] ?? c)
      .join()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return limpo.isEmpty ? 'canto' : limpo;
}

class FichaGuardada {
  const FichaGuardada({
    this.imagem,
    this.imagemBytes,
    required this.texto,
    this.digital,
  });

  /// A própria foto da ficha, recortada e bem tratada. É ela
  /// que o escaneamento atual guarda e mostra.
  final File? imagem;

  /// Bytes da foto tratada já lidos: mostrar por eles evita o
  /// cache do Image.file segurar a ficha anterior quando um
  /// escaneamento novo grava no mesmo caminho.
  final Uint8List? imagemBytes;
  final String texto;
  final FichaDigital? digital;
}

/// Pasta das fichas no aparelho; [base] só para teste e print.
Future<Directory> pastaFichas([Directory? base]) async {
  final raiz = base ?? await getApplicationDocumentsDirectory();
  final pasta = Directory('${raiz.path}/fichas_canto');
  await pasta.create(recursive: true);
  return pasta;
}

/// Slugs de fichas embutidas que ele apagou neste aparelho:
/// apagar tem que valer também para a que veio no código,
/// senão ela ressuscita a cada abertura.
Future<Set<String>> _embutidasApagadas(Directory pasta) async {
  try {
    final arquivo = File('${pasta.path}/.embutidas-apagadas.json');
    if (!await arquivo.exists()) return const {};
    final json = jsonDecode(await arquivo.readAsString());
    return {for (final slug in (json as List? ?? const [])) '$slug'};
  } catch (_) {
    return const {};
  }
}

/// Slugs cuja ficha ele corrigiu/editou neste aparelho
/// (Corrigir frase): edição dele nunca é sobrescrita pela
/// embutida mais nova.
Future<Set<String>> _fichasEditadas(Directory pasta) async {
  try {
    final arquivo = File('${pasta.path}/.editadas.json');
    if (!await arquivo.exists()) return const {};
    final json = jsonDecode(await arquivo.readAsString());
    return {for (final slug in (json as List? ?? const [])) '$slug'};
  } catch (_) {
    return const {};
  }
}

String _versosNormalizados(FichaDigital ficha) =>
    transcricaoDaFichaDigital(ficha)
        // A Digital antiga trazia o BIS como linha de verso
        // (ex.: "BIS A." em A ti levanto meus olhos, print de
        // 2026-12-22 21:28): isso não é correção dele, é a
        // ficha velha — fora da comparação.
        .replaceAll(
          RegExp(
            r'^\s*bis(\s*[as])?\.?\s*$',
            multiLine: true,
            caseSensitive: false,
          ),
          '',
        )
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-zà-ÿ0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

/// A embutida é mais nova que a local antiga? Elementos a
/// mais (BIS, nota, diagrama, referência) ou qualquer
/// diferença de conteúdo — posição exata de acorde corrigida
/// na embutida também precisa chegar a quem já tinha a ficha
/// (regra da posição exata, 2026-12-22 21:31). Etapa/página e
/// tom/braçadeira dele não contam como diferença.
bool _embutidaMaisCompleta(FichaDigital local, FichaDigital embutida) {
  if (embutida.bis.length > local.bis.length ||
      embutida.notasRodape.length > local.notasRodape.length ||
      embutida.diagramas.length > local.diagramas.length ||
      (local.referencia == null && embutida.referencia != null)) {
    return true;
  }
  String assinatura(FichaDigital f) {
    final mapa = (jsonDecode(f.toJsonString()) as Map).cast<String, Object?>()
      ..remove('pagina')
      ..remove('etapa')
      ..remove('semitonsTransposicao')
      ..remove('bracadeira')
      ..remove('confianca');
    return jsonEncode(mapa);
  }

  return assinatura(local) != assinatura(embutida);
}

/// Junta a ficha do aparelho com a embutida no código. A foto
/// escaneada e a correção dele vencem; a embutida completa o
/// que falta e, sendo mais completa (BIS, nota, diagrama),
/// atualiza a Digital antiga não editada — quem baixa o app
/// já recebe escaneada, Digital e Transcrita prontas.
FichaGuardada? mesclarComEmbutida(
  FichaGuardada? local,
  FichaEmbutida? embutida, {
  bool editadaPeloUsuario = false,
}) {
  if (embutida == null) return local;
  if (local == null) {
    return FichaGuardada(
      imagemBytes: embutida.imagemBytes,
      texto: embutida.texto,
      digital: embutida.digital,
    );
  }
  if (local.digital != null && local.texto.trim().isNotEmpty) {
    final d = local.digital!;
    final e = embutida.digital;
    // Causa do BIS que não chegou (2026-12-22 21:26): a ficha
    // local antiga, completa, mandava sobre a embutida nova e
    // os elementos novos (BIS, nota, diagrama) nunca chegavam
    // a quem já tinha a ficha. Agora a embutida mais completa
    // atualiza a Digital/Transcrita local — salvo edição dele
    // (marcada em .editadas.json ou versos diferentes dos da
    // embutida, sinal de correção antiga sem marca), que nunca
    // é sobrescrita. Foto escaneada local e configuração de
    // tom/braçadeira dele ficam.
    if (e != null &&
        !editadaPeloUsuario &&
        _embutidaMaisCompleta(d, e) &&
        _versosNormalizados(d) == _versosNormalizados(e)) {
      return FichaGuardada(
        imagem: local.imagem,
        imagemBytes: local.imagemBytes ?? embutida.imagemBytes,
        texto: embutida.texto.trim().isEmpty ? local.texto : embutida.texto,
        digital: e.copyWith(
          semitonsTransposicao: d.semitonsTransposicao,
          bracadeira: d.bracadeira,
        ),
      );
    }
    if (e != null && d.referencia == null && e.referencia != null) {
      return FichaGuardada(
        imagem: local.imagem,
        imagemBytes: local.imagemBytes,
        texto: local.texto,
        digital: d.copyWith(referencia: e.referencia),
      );
    }
    return local;
  }
  return FichaGuardada(
    imagem: local.imagem,
    imagemBytes: local.imagemBytes ?? embutida.imagemBytes,
    texto: local.texto.trim().isEmpty ? embutida.texto : local.texto,
    digital: local.digital ?? embutida.digital,
  );
}

Future<FichaGuardada?> carregarFicha(
  String nomeCanto, [
  Directory? base,
  LeitorAssetFicha? leitorEmbutidas,
]) async {
  final pasta = await pastaFichas(base);
  final slug = slugFicha(nomeCanto);
  final imagem = File('${pasta.path}/$slug.jpg');
  final digitalArquivo = File('${pasta.path}/$slug.json');
  final temImagem = await imagem.exists();
  // Foto tratada, reconstrução e transcrição convivem: a IA
  // reconstrói em cima da imagem tratada salva, sem substituí-la.
  final digital = await digitalArquivo.exists()
      ? FichaDigital.fromJsonString(await digitalArquivo.readAsString())
      : null;
  FichaGuardada? local;
  if (temImagem || digital != null) {
    final textoArquivo = File('${pasta.path}/$slug.txt');
    local = FichaGuardada(
      imagem: temImagem ? imagem : null,
      imagemBytes: temImagem ? await imagem.readAsBytes() : null,
      texto: await textoArquivo.exists()
          ? await textoArquivo.readAsString()
          : '',
      digital: digital,
    );
  }
  if ((await _embutidasApagadas(pasta)).contains(slug)) return local;
  final embutida = await carregarFichaEmbutida(slug, leitor: leitorEmbutidas);
  final ficha = mesclarComEmbutida(
    local,
    embutida,
    editadaPeloUsuario: (await _fichasEditadas(pasta)).contains(slug),
  );
  // A referência da Digital carregada já liga nos dois sentidos,
  // mesmo se o registro da abertura ainda não rodou.
  final referencia = ficha?.digital?.referencia;
  if (referencia != null) {
    final nome = _nomeCantoDoSlug(slug);
    registrarPassagensDaFicha(
      nome,
      analisarCitacaoFicha(nome, referencia).passagens,
    );
  }
  return ficha;
}

/// Guarda a foto tratada da ficha. Um escaneamento novo substitui
/// também qualquer JSON digital antigo daquele canto.
Future<FichaGuardada> guardarFicha(
  String nomeCanto,
  Uint8List? imagemTratada,
  String texto, [
  Directory? base,
  FichaDigital? digital,
]) async {
  final pasta = await pastaFichas(base);
  final slug = slugFicha(nomeCanto);
  File? imagem;
  if (imagemTratada != null) {
    imagem = File('${pasta.path}/$slug.jpg');
    await imagem.writeAsBytes(imagemTratada, flush: true);
    if (digital != null) {
      await File('${pasta.path}/$slug.json')
          .writeAsString(digital.toJsonString(), flush: true);
    } else {
      // Escaneamento novo ainda sem IA: reconstrução antiga sai.
      final antigo = File('${pasta.path}/$slug.json');
      if (await antigo.exists()) await antigo.delete();
    }
  } else if (digital != null) {
    await File('${pasta.path}/$slug.json')
        .writeAsString(digital.toJsonString(), flush: true);
  }
  await File('${pasta.path}/$slug.txt').writeAsString(texto, flush: true);
  // Citação impressa na ficha vira ligação canto ↔ leitura na
  // hora (Cainã, 2026-12-22), venha ela da ponte, da IA ou de
  // correção manual. Escaneamento novo sem Digital limpa a
  // ligação antiga da ficha; a da lista fixa continua.
  if (digital != null) {
    await _registrarCitacaoDaFicha(
      pasta,
      slug,
      _nomeCantoDoSlug(slug),
      digital.referencia,
    );
  } else if (imagemTratada != null) {
    await _registrarCitacaoDaFicha(
      pasta,
      slug,
      _nomeCantoDoSlug(slug),
      null,
      limpar: true,
    );
  }
  return FichaGuardada(
    imagem: imagem,
    imagemBytes: imagemTratada,
    texto: texto,
    digital: digital,
  );
}

/// Salva uma correção manual da frase **só no aparelho**, sem
/// chamar a IA de novo: editar a Digital regenera os Versos e
/// editar os Versos reaplica o texto na Digital preservando
/// notas e S./A. A foto tratada fica como está.
Future<FichaGuardada> salvarCorrecaoFicha({
  required String nomeCanto,
  required FichaGuardada atual,
  FichaDigital? digitalEditada,
  String? versosEditados,
  Directory? base,
}) async {
  var digital = atual.digital;
  var texto = atual.texto;
  if (digitalEditada != null) {
    digital = digitalEditada;
    texto = transcricaoDaFichaDigital(digitalEditada);
  } else if (versosEditados != null) {
    texto = versosEditados.trim();
    if (digital != null) {
      digital = aplicarTranscricaoEditada(digital, texto);
    }
  }
  final bytes =
      atual.imagemBytes ??
      (atual.imagem == null ? null : await atual.imagem!.readAsBytes());
  final guardada = await guardarFicha(nomeCanto, bytes, texto, base, digital);
  // Marca a edição dele: a embutida mais nova nunca sobrescreve
  // uma ficha que ele corrigiu neste aparelho.
  final pasta = await pastaFichas(base);
  final editadas = {...await _fichasEditadas(pasta), slugFicha(nomeCanto)};
  await File('${pasta.path}/.editadas.json')
      .writeAsString(jsonEncode(editadas.toList()), flush: true);
  return guardada;
}

Future<void> apagarFicha(String nomeCanto, [Directory? base]) async {
  final pasta = await pastaFichas(base);
  final slug = slugFicha(nomeCanto);
  for (final extensao in ['jpg', 'txt', 'json']) {
    final arquivo = File('${pasta.path}/$slug.$extensao');
    if (await arquivo.exists()) await arquivo.delete();
  }
  // A embutida no código não dá para apagar do APK: fica
  // marcada como apagada neste aparelho e não volta.
  final apagadas = {...await _embutidasApagadas(pasta), slug};
  await File('${pasta.path}/.embutidas-apagadas.json')
      .writeAsString(jsonEncode(apagadas.toList()), flush: true);
  await _registrarCitacaoDaFicha(
    pasta,
    slug,
    _nomeCantoDoSlug(slug),
    null,
    limpar: true,
  );
}

// ---------------------------------------------------------------------------
// Citação da ficha → ligação canto ↔ leitura
// ---------------------------------------------------------------------------

/// Registro no aparelho das citações vindas das fichas
/// (`.citacoes-fichas.json`: slug → {nome, referencia, revisao}).
/// É ele que faz a nota azul aparecer no versículo e a
/// referência na página do canto sem edição manual: reconstruir
/// a ficha (ponte/IA) já liga, e citação ausente/ambígua fica
/// registrada como pendência de revisão, sem inventar ligação.
Future<Map<String, Map<String, Object?>>> _lerCitacoesFichas(
  Directory pasta,
) async {
  try {
    final arquivo = File('${pasta.path}/.citacoes-fichas.json');
    if (!await arquivo.exists()) return {};
    final json = jsonDecode(await arquivo.readAsString());
    if (json is! Map) return {};
    return {
      for (final entrada in json.entries)
        if (entrada.value is Map)
          '${entrada.key}': (entrada.value as Map).cast<String, Object?>(),
    };
  } catch (_) {
    return {};
  }
}

Future<void> _registrarCitacaoDaFicha(
  Directory pasta,
  String slug,
  String nomeCanto,
  String? referencia, {
  bool limpar = false,
}) async {
  final registro = await _lerCitacoesFichas(pasta);
  if (limpar) {
    registro.remove(slug);
    registrarPassagensDaFicha(nomeCanto, const []);
  } else {
    final resultado = analisarCitacaoFicha(nomeCanto, referencia);
    registro[slug] = {
      'nome': nomeCanto,
      'referencia': referencia,
      'revisao': resultado.revisao,
    };
    registrarPassagensDaFicha(nomeCanto, resultado.passagens);
  }
  await File('${pasta.path}/.citacoes-fichas.json')
      .writeAsString(jsonEncode(registro), flush: true);
}

/// Pendências de revisão de citação neste aparelho:
/// nome do canto → motivo (ausente/ilegível/ambígua).
Future<Map<String, String>> citacoesFichasEmRevisao([Directory? base]) async {
  final registro = await _lerCitacoesFichas(await pastaFichas(base));
  return {
    for (final entrada in registro.values)
      if (entrada['revisao'] is String)
        '${entrada['nome']}': entrada['revisao'] as String,
  };
}

/// Liga na abertura do app tudo que já está no aparelho e no
/// código: registro salvo, fichas locais reconstruídas antes
/// desta função (lê a referência da Digital guardada) e fichas
/// embutidas (referência do manifesto, menos as apagadas aqui).
/// A ficha do aparelho manda sobre a embutida, como no resto.
Future<void> carregarCitacoesDasFichas([
  Directory? base,
  LeitorAssetFicha? leitorEmbutidas,
]) async {
  final pasta = await pastaFichas(base);
  final registro = await _lerCitacoesFichas(pasta);
  final comRegistroLocal = <String>{};
  for (final entrada in registro.entries) {
    final nome = '${entrada.value['nome'] ?? _nomeCantoDoSlug(entrada.key)}';
    final resultado = analisarCitacaoFicha(
      nome,
      entrada.value['referencia'] as String?,
    );
    registrarPassagensDaFicha(nome, resultado.passagens);
    comRegistroLocal.add(entrada.key);
  }
  // Fichas reconstruídas antes do registro existir.
  await for (final item in pasta.list()) {
    if (item is! File || !item.path.endsWith('.json')) continue;
    final nomeArquivo = item.uri.pathSegments.last;
    if (nomeArquivo.startsWith('.')) continue;
    final slug = nomeArquivo.substring(0, nomeArquivo.length - 5);
    if (comRegistroLocal.contains(slug)) continue;
    try {
      final digital = FichaDigital.fromJsonString(await item.readAsString());
      if (digital == null) continue;
      await _registrarCitacaoDaFicha(
        pasta,
        slug,
        _nomeCantoDoSlug(slug),
        digital.referencia,
      );
      comRegistroLocal.add(slug);
    } catch (_) {
      // Digital ilegível não derruba a abertura nem inventa ligação.
    }
  }
  final apagadas = await _embutidasApagadas(pasta);
  for (final info in await listarFichasEmbutidas(leitor: leitorEmbutidas)) {
    if (apagadas.contains(info.slug) ||
        comRegistroLocal.contains(info.slug) ||
        info.referencia == null) {
      continue;
    }
    final resultado = analisarCitacaoFicha(info.nome, info.referencia);
    registrarPassagensDaFicha(info.nome, resultado.passagens);
  }
}

// ---------------------------------------------------------------------------
// Fila automática das fichas sem reconstrução/transcrição
// ---------------------------------------------------------------------------

/// A fila não é uma lista separada que possa dessincronizar: ela
/// é derivada dos arquivos guardados. Ficha escaneada salva, sem
/// Digital e sem Transcrita, está pendente — inclusive as que já
/// estavam no aparelho antes desta função existir (Cainã,
/// 2026-12-22: continuar escaneando sem créditos e, quando eles
/// voltarem, reconstruir tudo sozinho, sem pedir).
bool fichaPendenteIa(FichaGuardada? ficha) =>
    ficha != null &&
    (ficha.imagem != null || ficha.imagemBytes != null) &&
    ficha.digital == null &&
    ficha.texto.trim().isEmpty;

bool erroSemCreditosIa(Object erro) {
  final texto = '$erro'.toLowerCase();
  return texto.contains('payment_required') ||
      texto.contains('créditos de ia acabaram') ||
      texto.contains('creditos de ia acabaram') ||
      texto.contains('sem créditos') ||
      texto.contains('sem creditos') ||
      texto.contains('insufficient') ||
      texto.contains('quota') ||
      texto.contains('billing') ||
      texto.contains('402');
}

bool _erroParaFilaIa(Object erro) {
  final texto = '$erro'.toLowerCase();
  return erroSemCreditosIa(erro) ||
      texto.contains('sem internet') ||
      texto.contains('conta ainda não entrou') ||
      texto.contains('sessão da ia vencida') ||
      texto.contains('sessao da ia vencida') ||
      texto.contains('ia ainda não') ||
      texto.contains('ia ainda nao');
}

bool _erroDaFichaIa(Object erro) {
  final texto = '$erro'.toLowerCase();
  return texto.contains('não reconheceu') ||
      texto.contains('nao reconheceu') ||
      texto.contains('legível') ||
      texto.contains('legivel') ||
      texto.contains('passou de 8 mb');
}

class ResumoFilaFichasIa {
  const ResumoFilaFichasIa({
    this.tentadas = 0,
    this.concluidas = 0,
    this.restantes = 0,
    this.parouSemCreditos = false,
    this.nomesConcluidos = const [],
  });
  final int tentadas;
  final int concluidas;
  final int restantes;
  final bool parouSemCreditos;
  final List<String> nomesConcluidos;
}

class _EstadoFilaIa {
  DateTime? ultimaSemCreditos;
  final bloqueadas = <String, String>{};
}

Future<File> _arquivoEstadoFilaIa(Directory? base) async =>
    File('${(await pastaFichas(base)).path}/.fila-ia.json');

Future<_EstadoFilaIa> _lerEstadoFilaIa(Directory? base) async {
  final estado = _EstadoFilaIa();
  try {
    final arquivo = await _arquivoEstadoFilaIa(base);
    if (!await arquivo.exists()) return estado;
    final json = jsonDecode(await arquivo.readAsString());
    if (json is! Map) return estado;
    final ultima = (json['ultimaSemCreditos'] as num?)?.toInt();
    if (ultima != null) {
      estado.ultimaSemCreditos = DateTime.fromMillisecondsSinceEpoch(ultima);
    }
    final bloqueadas = json['bloqueadas'];
    if (bloqueadas is Map) {
      for (final entrada in bloqueadas.entries) {
        estado.bloqueadas['${entrada.key}'] = '${entrada.value}';
      }
    }
  } catch (_) {
    // Estado ilegível não pode travar a fila: recomeça limpo.
  }
  return estado;
}

Future<void> _gravarEstadoFilaIa(_EstadoFilaIa estado, Directory? base) async {
  final arquivo = await _arquivoEstadoFilaIa(base);
  await arquivo.writeAsString(
    jsonEncode({
      'ultimaSemCreditos': estado.ultimaSemCreditos?.millisecondsSinceEpoch,
      'bloqueadas': estado.bloqueadas,
    }),
    flush: true,
  );
}

String _assinaturaFichaIa(Uint8List bytes) {
  // FNV-1a: basta para saber se a foto trocou durante a IA.
  var hash = 0x811c9dc5;
  for (final byte in bytes) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return '${bytes.length}-$hash';
}

Future<bool> _pendenteNoDisco(Directory pasta, String slug) async {
  if (!await File('${pasta.path}/$slug.jpg').exists()) return false;
  if (await File('${pasta.path}/$slug.json').exists()) return false;
  final texto = File('${pasta.path}/$slug.txt');
  return !await texto.exists() || (await texto.readAsString()).trim().isEmpty;
}

/// Slugs pendentes, da ficha escaneada mais antiga para a mais
/// nova. Só entram as sem Digital **e** sem Transcrita: ficha
/// com uma das versões pode ter correção manual e a fila nunca
/// sobrescreve trabalho dele.
Future<List<String>> fichasPendentesIa([Directory? base]) async {
  final pasta = await pastaFichas(base);
  // Ficha já pronta no código não espera crédito de IA.
  final prontasNoCodigo = await slugsFichasEmbutidasCompletas();
  final apagadas = await _embutidasApagadas(pasta);
  final pendentes = <(DateTime, String)>[];
  await for (final entidade in pasta.list()) {
    if (entidade is! File || !entidade.path.endsWith('.jpg')) continue;
    final nome = entidade.uri.pathSegments.last;
    final slug = nome.substring(0, nome.length - 4);
    if (slug.isEmpty || slug.startsWith('.')) continue;
    if (prontasNoCodigo.contains(slug) && !apagadas.contains(slug)) {
      continue;
    }
    if (await _pendenteNoDisco(pasta, slug)) {
      pendentes.add(((await entidade.stat()).modified, slug));
    }
  }
  pendentes.sort((a, b) {
    final porData = a.$1.compareTo(b.$1);
    return porData != 0 ? porData : a.$2.compareTo(b.$2);
  });
  return [for (final pendente in pendentes) pendente.$2];
}

/// Slugs com ficha escaneada guardada (foto tratada no
/// aparelho): a lista de cantos marca esses com ícone.
Future<Set<String>> slugsFichasEscaneadas([Directory? base]) async {
  final pasta = await pastaFichas(base);
  // As embutidas no código também contam como já escaneadas:
  // a marca na lista vale para quem acabou de baixar o app.
  final apagadas = await _embutidasApagadas(pasta);
  final slugs = <String>{
    for (final slug in await slugsFichasEmbutidas())
      if (!apagadas.contains(slug)) slug,
  };
  await for (final entidade in pasta.list()) {
    if (entidade is! File || !entidade.path.endsWith('.jpg')) continue;
    final nome = entidade.uri.pathSegments.last;
    final slug = nome.substring(0, nome.length - 4);
    if (slug.isNotEmpty && !slug.startsWith('.')) slugs.add(slug);
  }
  return slugs;
}

String _nomeCantoDoSlug(String slug) {
  for (final canto in catalogoCantosCaminho) {
    if (slugFicha(canto.nome) == slug) return canto.nome;
  }
  return slug;
}

/// Fotos já subidas para a ponte (slug → assinatura), para não
/// reenviar a mesma foto a cada abertura do app. Foto nova troca
/// a assinatura e sobe de novo.
Future<Map<String, String>> _lerEnviadasPonte(Directory pasta) async {
  try {
    final arquivo = File('${pasta.path}/.ponte-fichas.json');
    if (!await arquivo.exists()) return {};
    final json = jsonDecode(await arquivo.readAsString());
    if (json is! Map) return {};
    return {for (final e in json.entries) '${e.key}': '${e.value}'};
  } catch (_) {
    return {};
  }
}

Future<void> _gravarEnviadasPonte(
  Directory pasta,
  Map<String, String> enviadas,
) async {
  await File('${pasta.path}/.ponte-fichas.json')
      .writeAsString(jsonEncode(enviadas), flush: true);
}

/// Fichas já prontas no aparelho (Digital + Transcrita locais)
/// sobem cópia para a ponte, para o Muse ler a citação marcada
/// nelas, ligar canto ↔ leitura e embalar no código (Cainã,
/// 2026-12-22: "A cabana dos pastores" já está reconstruída no
/// aparelho e nunca subiria como pendente). Só leitura para o
/// Muse: nenhum retorno sobrescreve a ficha daqui, e a mesma
/// ficha não reenvia a cada abertura — `.ponte-sincronizadas.json`
/// guarda slug → assinatura do conjunto (foto+Digital+Transcrita);
/// só sobe de novo se algo mudar. Devolve quantas subiram agora.
Future<int> sincronizarFichasProntasPonte({
  Directory? base,
  required PonteFichas ponte,
}) async {
  final pasta = await pastaFichas(base);
  final arquivoRegistro = File('${pasta.path}/.ponte-sincronizadas.json');
  var registro = <String, String>{};
  try {
    if (await arquivoRegistro.exists()) {
      final json = jsonDecode(await arquivoRegistro.readAsString());
      if (json is Map) {
        registro = {for (final e in json.entries) '${e.key}': '${e.value}'};
      }
    }
  } catch (_) {
    registro = {};
  }
  var subiram = 0;
  final slugs = <String>[];
  await for (final entidade in pasta.list()) {
    if (entidade is! File || !entidade.path.endsWith('.json')) continue;
    final nome = entidade.uri.pathSegments.last;
    if (nome.startsWith('.')) continue;
    slugs.add(nome.substring(0, nome.length - 5));
  }
  slugs.sort();
  for (final slug in slugs) {
    final digital = FichaDigital.fromJsonString(
      await File('${pasta.path}/$slug.json').readAsString(),
    );
    if (digital == null || digital.vazia) continue;
    final arquivoTexto = File('${pasta.path}/$slug.txt');
    final poema = await arquivoTexto.exists()
        ? (await arquivoTexto.readAsString()).trim()
        : '';
    if (poema.isEmpty) continue;
    final arquivoFoto = File('${pasta.path}/$slug.jpg');
    final foto = await arquivoFoto.exists()
        ? await arquivoFoto.readAsBytes()
        : null;
    final assinatura = _assinaturaFichaIa(
      Uint8List.fromList([
        ...?foto,
        ...utf8.encode(digital.toJsonString()),
        ...utf8.encode(poema),
      ]),
    );
    if (registro[slug] == assinatura) continue;
    try {
      await ponte.enviarPronta(
        slug: slug,
        nome: _nomeCantoDoSlug(slug),
        assinatura: assinatura,
        imagemTratada: foto,
        digital: digital,
        poema: poema,
      );
    } on PonteIndisponivel {
      break;
    }
    registro[slug] = assinatura;
    subiram++;
    await arquivoRegistro.writeAsString(jsonEncode(registro), flush: true);
  }
  return subiram;
}

/// Leitura local injetável da sombra (teste sem ML Kit).
typedef LeitorSombraFicha = Future<LeituraCapturaFicha> Function(
  Uint8List imagemTratada,
);

/// Registros da sombra guardados no aparelho
/// (`.sombra-local.json` na pasta das fichas): só números e
/// revisões curtas, nenhum verso. É o acumulado que um dia diz
/// se o critério de troca do plano foi atingido.
Future<List<RegistroSombraLocal>> lerRegistrosSombraLocal([
  Directory? base,
]) async => _lerRegistrosSombraPasta(await pastaFichas(base));

Future<List<RegistroSombraLocal>> _lerRegistrosSombraPasta(
  Directory pasta,
) async {
  try {
    final arquivo = File('${pasta.path}/.sombra-local.json');
    if (!await arquivo.exists()) return const [];
    final json = jsonDecode(await arquivo.readAsString());
    if (json is! List) return const [];
    return [
      for (final item in json)
        if (item is Map) item.cast<String, Object?>(),
    ];
  } catch (_) {
    return const [];
  }
}

/// Sobe o acumulado da sombra para a ponte (só números), uma
/// vez por conjunto: `.ponte-sombra.json` guarda a assinatura
/// do que já subiu, então reabrir o app não reenvia e medição
/// nova sobe na próxima abertura (ou logo depois da fila
/// concluir a ficha que a gerou). Devolve 1 se subiu agora.
/// Falha aqui nunca trava a fila nem desfaz ficha: quem chama
/// trata como sincronização em segundo plano.
Future<int> sincronizarSombraPonte({
  Directory? base,
  required PonteFichas ponte,
}) async {
  final pasta = await pastaFichas(base);
  final registros = await _lerRegistrosSombraPasta(pasta);
  if (registros.isEmpty) return 0;
  final assinatura = _assinaturaFichaIa(
    Uint8List.fromList(utf8.encode(jsonEncode(registros))),
  );
  final arquivo = File('${pasta.path}/.ponte-sombra.json');
  try {
    if (await arquivo.exists()) {
      final json = jsonDecode(await arquivo.readAsString());
      if (json is Map && json['assinatura'] == assinatura) return 0;
    }
  } catch (_) {
    // Registro ilegível: sobe de novo, a ponte é idempotente.
  }
  await ponte.enviarSombra(assinatura: assinatura, registros: registros);
  await arquivo.writeAsString(
    jsonEncode({'assinatura': assinatura}),
    flush: true,
  );
  return 1;
}

/// Modo sombra ligado ao salvar pela IA/ponte (plano do
/// reconhecedor local, 2026-12-26): roda a leitura local
/// (ML Kit + gramática) sobre a mesma foto tratada, mede contra
/// a Digital que a IA/ponte acabou de entregar e guarda só o
/// registro da medição. Não mostra, não substitui e nunca
/// desfaz a ficha salva — qualquer falha aqui some em
/// silêncio. A mesma foto não mede duas vezes; correção
/// manual e troca de tom não entram (o gabarito tem de ser a
/// entrega da IA/ponte, não edição dele).
Future<void> medirSombraAoSalvarFicha({
  required Directory pasta,
  required String slug,
  required Uint8List imagemTratada,
  required FichaDigital gabarito,
  required String origem,
  LeitorSombraFicha? leitor,
  DateTime? agora,
}) async {
  try {
    if (gabarito.vazia) return;
    final assinatura = _assinaturaFichaIa(imagemTratada);
    final registros = [...await _lerRegistrosSombraPasta(pasta)];
    if (registroSombraJaExiste(registros, slug, assinatura)) return;
    final relogio = Stopwatch()..start();
    final leitura = await (leitor ?? lerCapturaFicha)(imagemTratada);
    final resultado = medirSombraLocal(
      elementos: leitura.elementos,
      gabarito: gabarito,
      divisoria: leitura.divisoria,
      tituloFallback: _nomeCantoDoSlug(slug),
      // Sem divisória medida a ficha é tratada como coluna
      // única: nada de divisória inventada no vão das palavras
      // (defeito corrigido na medição de 2026-12-25).
      colunaUnica: leitura.divisoria == null,
    );
    relogio.stop();
    registros.add({
      'slug': slug,
      'assinatura': assinatura,
      'origem': origem,
      'quando': (agora ?? DateTime.now()).toIso8601String(),
      'tempoMs': relogio.elapsedMilliseconds,
      ...resultado.toJson(),
    });
    await File('${pasta.path}/.sombra-local.json')
        .writeAsString(jsonEncode(registros), flush: true);
  } catch (_) {
    // Sombra é medição, não caminho principal: falhar aqui
    // nunca pode travar a fila nem desfazer a ficha pronta.
  }
}

/// Processa a fila uma ficha por vez. Sem saldo não há como
/// consultar os créditos sem gastar: a própria tentativa na
/// ficha mais antiga é a verificação. Se voltar
/// `payment_required`/sem créditos, para na hora e só verifica
/// de novo depois de [intervalo] (ou na virada do mês, quando o
/// grant renova) — abrir e fechar o app não fica batendo na IA.
/// Erro da própria ficha (ilegível, foto grande demais) bloqueia
/// só aquela foto; escanear de novo troca a assinatura e ela
/// volta para a fila. Erro desconhecido também bloqueia aquela
/// foto e para a fila, para nunca reenviar sozinho algo que pode
/// já ter sido cobrado.
class FilaFichasIa {
  FilaFichasIa._();
  static final instancia = FilaFichasIa._();

  /// Sobe quando a fila conclui algo: a página do canto aberta
  /// recarrega e mostra Digital/Transcrita sem sair e voltar.
  final versao = ValueNotifier<int>(0);

  Future<ResumoFilaFichasIa>? _rodando;

  Future<void> registrarSemCreditos([Directory? base]) async {
    final estado = await _lerEstadoFilaIa(base);
    estado.ultimaSemCreditos = DateTime.now();
    await _gravarEstadoFilaIa(estado, base);
  }

  Future<ResumoFilaFichasIa> processar({
    Directory? base,
    ReconstrutorIa? reconstrutorIa,
    PonteFichas? ponteFichas,
    DateTime? agora,
    Duration intervalo = const Duration(hours: 1),
    bool forcar = false,

    /// Aviso de ficha pronta (notificação local), chamado uma
    /// vez quando o retorno da ponte é salvo no aparelho.
    /// Sincronização de ficha já pronta não avisa.
    Future<void> Function(String nomeCanto)? avisarFichaPronta,

    /// Leitura local da sombra injetável (teste sem ML Kit).
    LeitorSombraFicha? leitorSombra,
  }) {
    final rodando = _rodando;
    if (rodando != null) return rodando;
    late final Future<ResumoFilaFichasIa> futuro;
    futuro =
        _processar(
          base: base,
          reconstrutorIa: reconstrutorIa,
          // Ponte é o caminho principal (Muse reconstrói, sem
          // crédito de IA). Nos testes com reconstrutor injetado
          // e sem ponte, o comportamento antigo fica intacto.
          ponteFichas:
              ponteFichas ??
              (reconstrutorIa == null ? ClientePonteFichas() : null),
          agora: agora ?? DateTime.now(),
          intervalo: intervalo,
          forcar: forcar,
          avisarFichaPronta: avisarFichaPronta,
          leitorSombra: leitorSombra,
        ).whenComplete(() {
          if (identical(_rodando, futuro)) _rodando = null;
        });
    _rodando = futuro;
    return futuro;
  }

  Future<ResumoFilaFichasIa> _processar({
    required Directory? base,
    required ReconstrutorIa? reconstrutorIa,
    required PonteFichas? ponteFichas,
    required DateTime agora,
    required Duration intervalo,
    required bool forcar,
    required Future<void> Function(String nomeCanto)? avisarFichaPronta,
    required LeitorSombraFicha? leitorSombra,
  }) async {
    final pasta = await pastaFichas(base);
    final estado = await _lerEstadoFilaIa(base);
    // Ficha já pronta também sincroniza para o Muse ler a
    // citação marcada e embalar — mesmo sem nenhuma pendente.
    if (ponteFichas != null) {
      try {
        await sincronizarFichasProntasPonte(base: base, ponte: ponteFichas);
      } catch (_) {
        // Sincronização em segundo plano nunca trava a fila.
      }
      try {
        await sincronizarSombraPonte(base: base, ponte: ponteFichas);
      } catch (_) {
        // Idem: a medição espera a próxima abertura.
      }
    }
    var pendentes = await fichasPendentesIa(base);
    if (pendentes.isEmpty) return const ResumoFilaFichasIa();

    // A espera por créditos só segura a reserva da IA: a ponte
    // (Muse) não gasta crédito e continua andando.
    final ultima = estado.ultimaSemCreditos;
    final virouMes =
        ultima != null &&
        (ultima.year != agora.year || ultima.month != agora.month);
    final iaSegurada =
        !forcar &&
        ultima != null &&
        !virouMes &&
        agora.difference(ultima) < intervalo;
    if (iaSegurada && ponteFichas == null) {
      return ResumoFilaFichasIa(
        restantes: pendentes.length,
        parouSemCreditos: true,
      );
    }

    var tentadas = 0;
    var concluidas = 0;
    var parouSemCreditos = false;
    final nomes = <String>[];

    final enviadasPonte = await _lerEnviadasPonte(pasta);

    for (final slug in List.of(pendentes)) {
      if (!await _pendenteNoDisco(pasta, slug)) continue;
      final bytes = await File('${pasta.path}/$slug.jpg').readAsBytes();
      final assinatura = _assinaturaFichaIa(bytes);

      // Ponte primeiro: sobe a pendente para o Muse e busca o
      // retorno. Foto já enviada e ainda sem retorno espera o
      // Muse — não gasta crédito de IA por ela.
      if (ponteFichas != null) {
        try {
          if (enviadasPonte[slug] != assinatura) {
            await ponteFichas.enviarPendente(
              slug: slug,
              nome: _nomeCantoDoSlug(slug),
              assinatura: assinatura,
              imagemTratada: bytes,
            );
            enviadasPonte[slug] = assinatura;
            await _gravarEnviadasPonte(pasta, enviadasPonte);
          }
          final retorno = await ponteFichas.buscarResultado(
            slug: slug,
            assinatura: assinatura,
          );
          if (retorno == null) continue;
          if (!await _pendenteNoDisco(pasta, slug)) continue;
          final atuais = await File('${pasta.path}/$slug.jpg').readAsBytes();
          if (_assinaturaFichaIa(atuais) != assinatura) continue;
          await guardarFicha(slug, bytes, retorno.poema, base, retorno.digital);
          estado.bloqueadas.remove(slug);
          concluidas++;
          nomes.add(_nomeCantoDoSlug(slug));
          // Notificação de ficha pronta (Cainã, 2026-12-22): uma
          // vez só — depois de salva, a ficha sai da fila e a
          // mesma entrega não volta a avisar.
          try {
            await avisarFichaPronta?.call(_nomeCantoDoSlug(slug));
          } catch (_) {
            // Aviso nunca desfaz a ficha já salva.
          }
          // Sombra depois do aviso: medir a leitura local
          // contra a entrega da ponte sem atrasar a notícia
          // nem mostrar/substituir nada.
          await medirSombraAoSalvarFicha(
            pasta: pasta,
            slug: slug,
            imagemTratada: bytes,
            gabarito: retorno.digital,
            origem: 'ponte',
            leitor: leitorSombra,
          );
          continue;
        } on PonteIndisponivel {
          // Backend sem a rota, sem internet ou sem sessão:
          // cai para a reserva da IA logo abaixo.
        } on RetornoPonteInvalido {
          // Entrega pronta mas ilegível: fica guardada na
          // ponte para correção/reentrega. Não cai para a IA
          // (gastaria crédito por defeito de formato) nem
          // bloqueia a foto; a próxima abertura tenta de novo.
          continue;
        } on FileSystemException {
          // Falha ao salvar no aparelho: a entrega continua
          // pronta na ponte (buscar não apaga) e baixa de
          // novo na próxima abertura. Não cai para a IA.
          continue;
        }
      }

      if (iaSegurada) {
        parouSemCreditos = true;
        continue;
      }
      if (estado.bloqueadas[slug] == assinatura) continue;
      tentadas++;
      try {
        final resultado = await _reconstruirIaSemGuardar(
          imagemTratada: bytes,
          reconstrutorIa: reconstrutorIa,
        );
        // Se ele escaneou/editou/apagou no meio, o resultado é
        // da foto antiga: não sobrescreve a ficha atual.
        if (!await _pendenteNoDisco(pasta, slug)) continue;
        final atuais = await File('${pasta.path}/$slug.jpg').readAsBytes();
        if (_assinaturaFichaIa(atuais) != assinatura) continue;
        await guardarFicha(
          slug,
          bytes,
          resultado.poema,
          base,
          resultado.digital,
        );
        await medirSombraAoSalvarFicha(
          pasta: pasta,
          slug: slug,
          imagemTratada: bytes,
          gabarito: resultado.digital,
          origem: 'ia',
          leitor: leitorSombra,
        );
        estado.bloqueadas.remove(slug);
        concluidas++;
        nomes.add(_nomeCantoDoSlug(slug));
      } catch (erro) {
        if (erroSemCreditosIa(erro)) {
          estado.ultimaSemCreditos = agora;
          parouSemCreditos = true;
          break;
        }
        if (_erroParaFilaIa(erro)) break;
        // Ilegível/grande demais: só esta foto sai da fila.
        // Desconhecido/interrompido: bloqueia esta foto e para,
        // sem reenviar sozinho o que pode já ter sido cobrado.
        estado.bloqueadas[slug] = assinatura;
        if (!_erroDaFichaIa(erro)) break;
      }
    }

    if (concluidas > 0) {
      estado.ultimaSemCreditos = null;
      versao.value++;
      // Medição que acabou de nascer sobe já, sem esperar a
      // próxima abertura — mas falhar aqui não desfaz nada.
      if (ponteFichas != null) {
        try {
          await sincronizarSombraPonte(base: base, ponte: ponteFichas);
        } catch (_) {}
      }
    }
    await _gravarEstadoFilaIa(estado, base);
    pendentes = await fichasPendentesIa(base);
    return ResumoFilaFichasIa(
      tentadas: tentadas,
      concluidas: concluidas,
      restantes: pendentes.length,
      parouSemCreditos: parouSemCreditos,
      nomesConcluidos: nomes,
    );
  }
}

// ---------------------------------------------------------------------------
// Detecção, recorte em perspectiva e tratamento (funções puras)
// ---------------------------------------------------------------------------

/// Cantos normalizados 0..1, ordem: cima-esquerda, cima-direita,
/// baixo-direita, baixo-esquerda.
typedef CantosFicha = List<Offset>;

const cantosPadrao = <Offset>[
  Offset(0.08, 0.08),
  Offset(0.92, 0.08),
  Offset(0.92, 0.92),
  Offset(0.08, 0.92),
];

int _lum(img.Pixel p) =>
    (0.299 * p.r + 0.587 * p.g + 0.114 * p.b).round().clamp(0, 255);

/// Acha os cantos da ficha na foto capturada.
///
/// Discriminante principal é a SATURAÇÃO, não a luminância: na
/// foto real da ficha dele (papel branco sobre tecido claro) o
/// Otsu em luminância cola a ficha no tecido, mas o papel tem
/// saturação mediana ~0,05 contra ~0,19 do tecido. Máscara
/// validada nessa foto: `V = max(R,G,B) > 125` e
/// `S = (max-min)/max < 0,10`. Sem ficha com confiança nessa
/// máscara (papel na sombra funda, fundo branco dessaturado),
/// cai para o Otsu em luminância; sem confiança em nenhum,
/// devolve a margem padrão para o ajuste manual.
CantosFicha detectarCantosFicha(img.Image original) {
  const ladoAnalise = 720;
  final maiorLado = math.max(original.width, original.height);
  final escala = maiorLado > ladoAnalise ? ladoAnalise / maiorLado : 1.0;
  final pequena = escala < 1
      ? img.copyResize(
          original,
          width: math.max(1, (original.width * escala).round()),
          height: math.max(1, (original.height * escala).round()),
        )
      : original;
  final rgb = Uint8List(pequena.width * pequena.height * 3);
  final luminancia = Uint8List(pequena.width * pequena.height);
  var i = 0;
  var j = 0;
  for (final p in pequena) {
    rgb[j++] = p.r.toInt().clamp(0, 255);
    rgb[j++] = p.g.toInt().clamp(0, 255);
    rgb[j++] = p.b.toInt().clamp(0, 255);
    luminancia[i++] = _lum(p);
  }
  return detectarCantosSaturacao(rgb, pequena.width, pequena.height) ??
      detectarCantosLuminancia(luminancia, pequena.width, pequena.height);
}

/// Cantos pela máscara de papel dessaturado e claro
/// (`V > 125`, `S < 0,10`), em RGB entrelaçado já reduzido.
/// É o caminho da foto capturada e, quando o fluxo entrega os
/// planos de cor, também do reconhecimento ao vivo (ver
/// `camera_ficha.dart`). `null` sem ficha com confiança.
CantosFicha? detectarCantosSaturacao(Uint8List rgb, int largura, int altura) =>
    _detectarSaturacao(rgb, largura, altura)?.cantos;

_QuadDetectado? _detectarSaturacao(Uint8List rgb, int largura, int altura) {
  if (largura < 40 || altura < 40) return null;
  if (rgb.length < largura * altura * 3) return null;
  // Duas tentativas: papel dessaturado (S<0,10, tecido claro da
  // primeira foto) e papel sob luz quente (S até 0,30 — na foto
  // do aparelho real o papel tinha S mediano 0,174 e a máscara
  // estrita pegava só 2% dele; o fundo escuro continua fora
  // pelo V>125). A estrita manda quando funciona.
  for (final denominador in [10, 3]) {
    final mascara = Uint8List(largura * altura);
    for (var i = 0; i < largura * altura; i++) {
      final r = rgb[i * 3];
      final g = rgb[i * 3 + 1];
      final b = rgb[i * 3 + 2];
      final vmax = math.max(r, math.max(g, b));
      final vmin = math.min(r, math.min(g, b));
      // S = (vmax-vmin)/vmax < 1/denominador, sem divisão.
      if (vmax > 125 && (vmax - vmin) * denominador < vmax) mascara[i] = 1;
    }
    final quad = _quadDaMascara(mascara, largura, altura);
    if (quad != null) {
      return _QuadDetectado(
        cantos: quad.cantos,
        preenchimento: quad.preenchimento,
        fracao: quad.fracao,
        senoMinimo: quad.senoMinimo,
        razaoOpostaMinima: quad.razaoOpostaMinima,
        // Papel dessaturado estrito é o sinal mais forte; sob luz
        // quente (denominador 3) a confiança nasce um fio menor.
        confiancaBase: denominador == 10 ? .94 : .86,
      );
    }
  }
  return null;
}

/// Detecção só por luminância (Otsu): reserva da foto capturada
/// e caminho do fluxo ao vivo quando não há planos de cor.
/// Devolve [cantosPadrao] (a própria constante) quando não há
/// ficha com confiança. Sozinha, ela cola a ficha num fundo
/// claro de luminância parecida — por isso é reserva, não o
/// caminho principal.
CantosFicha detectarCantosLuminancia(
  Uint8List luminancia,
  int largura,
  int altura,
) => _detectarLuminancia(luminancia, largura, altura)?.cantos ?? cantosPadrao;

_QuadDetectado? _detectarLuminancia(
  Uint8List luminancia,
  int largura,
  int altura,
) {
  if (largura < 40 || altura < 40) return null;
  if (luminancia.length < largura * altura) return null;
  final histograma = List<int>.filled(256, 0);
  for (var i = 0; i < largura * altura; i++) {
    histograma[luminancia[i]]++;
  }
  final total = largura * altura;
  var soma = 0;
  for (var i = 0; i < 256; i++) {
    soma += i * histograma[i];
  }
  var somaFundo = 0;
  var pesoFundo = 0;
  var melhor = -1.0;
  var limiar = 127;
  for (var i = 0; i < 256; i++) {
    pesoFundo += histograma[i];
    if (pesoFundo == 0) continue;
    final pesoFrente = total - pesoFundo;
    if (pesoFrente == 0) break;
    somaFundo += i * histograma[i];
    final mediaFundo = somaFundo / pesoFundo;
    final mediaFrente = (soma - somaFundo) / pesoFrente;
    final entre =
        pesoFundo * pesoFrente * math.pow(mediaFundo - mediaFrente, 2);
    if (entre > melhor) {
      melhor = entre.toDouble();
      limiar = i;
    }
  }

  Uint8List mascara(bool claros) {
    final saida = Uint8List(total);
    for (var i = 0; i < total; i++) {
      if ((luminancia[i] > limiar) == claros) saida[i] = 1;
    }
    return saida;
  }

  final claros = mascara(true);
  var contaClaros = 0;
  for (final v in claros) {
    contaClaros += v;
  }
  final fracaoClara = contaClaros / total;
  // Ficha clara é o normal; quase tudo claro ou quase nada claro
  // sugere ficha escura sobre fundo claro — tenta o inverso
  // primeiro, mas o outro lado continua como reserva.
  final ordem = (fracaoClara > 0.85 || fracaoClara < 0.05)
      ? const [false, true]
      : const [true, false];
  for (final lado in ordem) {
    final quad = _quadDaMascara(
      lado ? claros : mascara(false),
      largura,
      altura,
    );
    if (quad != null) {
      return _QuadDetectado(
        cantos: quad.cantos,
        preenchimento: quad.preenchimento,
        fracao: quad.fracao,
        senoMinimo: quad.senoMinimo,
        razaoOpostaMinima: quad.razaoOpostaMinima,
        // Só luminância cola papel em fundo claro: confiança
        // menor, o ajuste manual continua por perto.
        confiancaBase: .74,
      );
    }
  }
  return null;
}

/// Quadrilátero detectado com as medidas que dizem se dá para
/// recortar sozinho, sem ajuste manual: preenchimento da máscara
/// dentro do quad, fração da foto, ângulo mais fechado e razão
/// entre lados opostos.
class _QuadDetectado {
  const _QuadDetectado({
    required this.cantos,
    required this.preenchimento,
    required this.fracao,
    required this.senoMinimo,
    required this.razaoOpostaMinima,
    this.confiancaBase = .8,
  });
  final CantosFicha cantos;
  final double preenchimento;
  final double fracao;
  final double senoMinimo;
  final double razaoOpostaMinima;
  final double confiancaBase;
}

/// Máscara binária -> quadrilátero da ficha, ou `null` sem
/// confiança. Pipeline validado na foto real: fechamento 3×3
/// duas vezes, maior componente, preencher buracos (texto e
/// acordes dentro do papel), fecho convexo, Douglas-Peucker
/// adaptativo até 4 vértices, validação de área/convexidade/
/// preenchimento e encolhimento de ~0,8% ao centroide (a borda
/// da máscara inclui o halo claro da foto; encolher pousa o
/// recorte dentro do papel, só a ficha, sem a volta).
_QuadDetectado? _quadDaMascara(Uint8List mascara, int largura, int altura) {
  // Teto de análise: máscara maior que ~720px no lado maior é
  // reduzida por pooling (qualquer pixel da ficha no bloco
  // marca o bloco). Os cantos normalizados não mudam além de
  // ~1 bloco, e o custo fica limitado no fluxo ao vivo.
  final maiorLado = math.max(largura, altura);
  if (maiorLado > 720) {
    final fator = (maiorLado / 720).ceil();
    final novaLargura = (largura + fator - 1) ~/ fator;
    final novaAltura = (altura + fator - 1) ~/ fator;
    final reduzida = Uint8List(novaLargura * novaAltura);
    for (var y = 0; y < altura; y++) {
      final linha = y * largura;
      final linhaNova = (y ~/ fator) * novaLargura;
      for (var x = 0; x < largura; x++) {
        if (mascara[linha + x] == 1) reduzida[linhaNova + x ~/ fator] = 1;
      }
    }
    return _quadDaMascara(reduzida, novaLargura, novaAltura);
  }
  final fechada = _fechamento(mascara, largura, altura, vezes: 2);
  final maior = _maiorComponente(fechada, largura, altura);
  if (maior == null) return null;
  final preenchida = _preencherBuracos(maior, largura, altura);
  var areaMascara = 0;
  for (final v in preenchida) {
    areaMascara += v;
  }
  final fracao = areaMascara / (largura * altura);
  if (fracao < 0.05 || fracao > 0.95) return null;

  // Só a fronteira entra no fecho convexo.
  final fronteira = <Offset>[];
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      if (preenchida[y * largura + x] == 0) continue;
      final borda =
          x == 0 ||
          y == 0 ||
          x == largura - 1 ||
          y == altura - 1 ||
          preenchida[y * largura + x - 1] == 0 ||
          preenchida[y * largura + x + 1] == 0 ||
          preenchida[(y - 1) * largura + x] == 0 ||
          preenchida[(y + 1) * largura + x] == 0;
      if (borda) fronteira.add(Offset(x.toDouble(), y.toDouble()));
    }
  }
  final fecho = _fechoConvexo(fronteira);
  if (fecho.length < 4) return null;
  final quad = _aproximarQuadrilatero(fecho);
  if (quad.length != 4) return null;
  final cantos = _ordenarCantos(quad);

  final areaQuad = _areaPoligono(cantos);
  final fracaoQuad = areaQuad / (largura * altura);
  if (fracaoQuad < 0.08 || fracaoQuad > 0.97) return null;
  // A máscara tem de preencher o quadrilátero como um cartão
  // retangular preenche; forma irregular colada no fundo não.
  final preenchimento = areaMascara / areaQuad;
  if (preenchimento < 0.72 || preenchimento > 1.06) return null;

  final arestas = [
    for (var i = 0; i < 4; i++) (cantos[(i + 1) % 4] - cantos[i]).distance,
  ];
  var senoMinimo = 1.0;
  var razaoOpostaMinima = 1.0;
  for (var i = 0; i < 4; i++) {
    if (arestas[i] < 0.08 * math.min(largura, altura)) return null;
    // Lados opostos parecidos e ângulos nem agudos demais nem
    // quase rasos: é um cartão em perspectiva, não uma mancha.
    // A razão largura/altura NÃO é forçada (a ficha é ~1,02,
    // não A4): só se rejeita o extremo.
    final oposta = arestas[(i + 2) % 4];
    if (arestas[i] / oposta < 0.35 || arestas[i] / oposta > 2.85) {
      return null;
    }
    final vizinha = arestas[(i + 1) % 4];
    if (arestas[i] / vizinha < 0.30 || arestas[i] / vizinha > 3.35) {
      return null;
    }
    final a = cantos[i] - cantos[(i + 3) % 4];
    final b = cantos[(i + 1) % 4] - cantos[i];
    final seno = (a.dx * b.dy - a.dy * b.dx).abs() / (a.distance * b.distance);
    if (seno < senoMinimo) senoMinimo = seno;
    final razao = math.min(arestas[i], oposta) / math.max(arestas[i], oposta);
    if (razao < razaoOpostaMinima) razaoOpostaMinima = razao;
    if (seno < 0.30) return null;
  }

  final centroide = Offset(
    cantos.fold(0.0, (s, c) => s + c.dx) / 4,
    cantos.fold(0.0, (s, c) => s + c.dy) / 4,
  );
  return _QuadDetectado(
    cantos: [
      for (final c in cantos)
        Offset(
          ((centroide.dx + (c.dx - centroide.dx) * 0.992) / (largura - 1))
              .clamp(0.0, 1.0),
          ((centroide.dy + (c.dy - centroide.dy) * 0.992) / (altura - 1)).clamp(
            0.0,
            1.0,
          ),
        ),
    ],
    preenchimento: preenchimento,
    fracao: fracaoQuad,
    senoMinimo: senoMinimo,
    razaoOpostaMinima: razaoOpostaMinima,
  );
}

/// Reconhecimento do recorte: a ficha reconhecida na foto e o
/// quanto dá para confiar no corte automático. [automatico]
/// verdadeiro = recorta sozinho, só a ficha, sem a volta, e o
/// ajuste manual em quatro cantos fica só como reserva.
class ReconhecimentoRecorteFicha {
  const ReconhecimentoRecorteFicha({
    required this.cantos,
    required this.confianca,
    required this.automatico,
  });
  final CantosFicha cantos;
  final double confianca;
  final bool automatico;
}

CantosFicha _encolherCantos(CantosFicha cantos, double fator) {
  final centroide = Offset(
    cantos.fold(0.0, (s, c) => s + c.dx) / cantos.length,
    cantos.fold(0.0, (s, c) => s + c.dy) / cantos.length,
  );
  return [
    for (final c in cantos)
      Offset(
        (centroide.dx + (c.dx - centroide.dx) * fator).clamp(0.0, 1.0),
        (centroide.dy + (c.dy - centroide.dy) * fator).clamp(0.0, 1.0),
      ),
  ];
}

ReconhecimentoRecorteFicha _avaliarQuad(_QuadDetectado quad) {
  var confianca = quad.confiancaBase;
  if (quad.preenchimento < .90) confianca -= (.90 - quad.preenchimento) * .8;
  if (quad.fracao < .22) confianca -= (.22 - quad.fracao) * .9;
  if (quad.fracao > .93) confianca -= (quad.fracao - .93) * 1.4;
  if (quad.senoMinimo < .65) confianca -= (.65 - quad.senoMinimo) * .45;
  if (quad.razaoOpostaMinima < .60) {
    confianca -= (.60 - quad.razaoOpostaMinima) * .35;
  }
  final margem = quad.cantos
      .map((c) => math.min(math.min(c.dx, 1 - c.dx), math.min(c.dy, 1 - c.dy)))
      .reduce(math.min);
  // Ficha encostada na borda pode estar cortada na foto: aí o
  // ajuste manual decide, não o automático.
  if (margem < .008) confianca -= .18;
  confianca = confianca.clamp(0.0, 1.0);
  final automatico =
      confianca >= .78 &&
      quad.preenchimento >= .84 &&
      quad.fracao >= .16 &&
      quad.fracao <= .96 &&
      quad.senoMinimo >= .48 &&
      margem >= .004;
  return ReconhecimentoRecorteFicha(
    cantos: quad.cantos,
    confianca: confianca,
    automatico: automatico,
  );
}

/// Reconhece a ficha na foto capturada e decide se o recorte
/// pode ser automático. [cantosAoVivo] são os cantos estáveis
/// da câmera do Dabar: quando vêm, mandam eles (já passaram
/// pela estabilidade/nitidez do fluxo ao vivo), só encolhidos
/// um fio para dentro do papel. Sem ficha reconhecida com
/// confiança, devolve a margem padrão e [automatico] falso —
/// o ajuste manual em quatro etapas assume.
ReconhecimentoRecorteFicha reconhecerRecorteFicha(
  img.Image original, {
  CantosFicha? cantosAoVivo,
}) {
  if (cantosAoVivo != null && cantosAoVivo.length == 4) {
    final cantos = _encolherCantos(cantosAoVivo, .992);
    final fracao = _areaPoligono(cantos);
    final margem = cantos
        .map(
          (c) => math.min(math.min(c.dx, 1 - c.dx), math.min(c.dy, 1 - c.dy)),
        )
        .reduce(math.min);
    final automatico = fracao >= .16 && fracao <= .96 && margem >= .004;
    return ReconhecimentoRecorteFicha(
      cantos: cantos,
      confianca: automatico ? .90 : .55,
      automatico: automatico,
    );
  }
  const ladoAnalise = 720;
  final maiorLado = math.max(original.width, original.height);
  final escala = maiorLado > ladoAnalise ? ladoAnalise / maiorLado : 1.0;
  final pequena = escala < 1
      ? img.copyResize(
          original,
          width: math.max(1, (original.width * escala).round()),
          height: math.max(1, (original.height * escala).round()),
        )
      : original;
  final rgb = Uint8List(pequena.width * pequena.height * 3);
  final luminancia = Uint8List(pequena.width * pequena.height);
  var i = 0;
  var j = 0;
  for (final p in pequena) {
    rgb[j++] = p.r.toInt().clamp(0, 255);
    rgb[j++] = p.g.toInt().clamp(0, 255);
    rgb[j++] = p.b.toInt().clamp(0, 255);
    luminancia[i++] = _lum(p);
  }
  final quad =
      _detectarSaturacao(rgb, pequena.width, pequena.height) ??
      _detectarLuminancia(luminancia, pequena.width, pequena.height);
  if (quad == null) {
    return const ReconhecimentoRecorteFicha(
      cantos: cantosPadrao,
      confianca: 0,
      automatico: false,
    );
  }
  return _avaliarQuad(quad);
}

ReconhecimentoRecorteFicha reconhecerRecorteFichaBytes(
  Uint8List bytesFoto, {
  CantosFicha? cantosAoVivo,
}) {
  final foto = img.decodeImage(bytesFoto);
  if (foto == null) {
    return const ReconhecimentoRecorteFicha(
      cantos: cantosPadrao,
      confianca: 0,
      automatico: false,
    );
  }
  return reconhecerRecorteFicha(
    img.bakeOrientation(foto),
    cantosAoVivo: cantosAoVivo,
  );
}

/// Mesmo reconhecimento fora da thread da tela.
Future<ReconhecimentoRecorteFicha> reconhecerRecorteFichaEmIsolate(
  Uint8List bytesFoto, {
  CantosFicha? cantosAoVivo,
}) async {
  final planos = cantosAoVivo == null
      ? null
      : <double>[
          for (final c in cantosAoVivo) ...[c.dx, c.dy],
        ];
  final (pontos, confianca, automatico) = await compute(
    _reconhecerRecorteIsolate,
    (bytesFoto, planos),
  );
  return ReconhecimentoRecorteFicha(
    cantos: [
      for (var i = 0; i < 4; i++) Offset(pontos[i * 2], pontos[i * 2 + 1]),
    ],
    confianca: confianca,
    automatico: automatico,
  );
}

(List<double>, double, bool) _reconhecerRecorteIsolate(
  (Uint8List, List<double>?) entrada,
) {
  final (bytes, planos) = entrada;
  final resultado = reconhecerRecorteFichaBytes(
    bytes,
    cantosAoVivo: planos == null
        ? null
        : [
            for (var i = 0; i < 4; i++)
              Offset(planos[i * 2], planos[i * 2 + 1]),
          ],
  );
  return (
    <double>[
      for (final c in resultado.cantos) ...[c.dx, c.dy],
    ],
    resultado.confianca,
    resultado.automatico,
  );
}

/// Fechamento morfológico 3×3 (dilatar e depois erodir),
/// separável em passadas horizontal/vertical — mesmo resultado
/// do 3×3 cheio, bem mais barato no fluxo ao vivo. Fora da
/// imagem conta como 0 ao dilatar e como 1 ao erodir, para a
/// ficha encostada na borda não encolher.
Uint8List _fechamento(
  Uint8List mascara,
  int largura,
  int altura, {
  required int vezes,
}) {
  var atual = mascara;
  for (var i = 0; i < vezes; i++) {
    atual = _morfologia(
      _morfologia(atual, largura, altura, dilatar: true),
      largura,
      altura,
      dilatar: false,
    );
  }
  return atual;
}

Uint8List _morfologia(
  Uint8List mascara,
  int largura,
  int altura, {
  required bool dilatar,
}) {
  // Sem função por pixel: isto roda no fluxo ao vivo.
  final fora = dilatar ? 0 : 1;
  final horizontal = Uint8List(mascara.length);
  for (var y = 0; y < altura; y++) {
    final linha = y * largura;
    for (var x = 0; x < largura; x++) {
      final a = x > 0 ? mascara[linha + x - 1] : fora;
      final b = mascara[linha + x];
      final c = x < largura - 1 ? mascara[linha + x + 1] : fora;
      horizontal[linha + x] = dilatar
          ? (a > b ? (a > c ? a : c) : (b > c ? b : c))
          : (a < b ? (a < c ? a : c) : (b < c ? b : c));
    }
  }
  final saida = Uint8List(mascara.length);
  for (var y = 0; y < altura; y++) {
    final linha = y * largura;
    for (var x = 0; x < largura; x++) {
      final a = y > 0 ? horizontal[linha - largura + x] : fora;
      final b = horizontal[linha + x];
      final c = y < altura - 1 ? horizontal[linha + largura + x] : fora;
      saida[linha + x] = dilatar
          ? (a > b ? (a > c ? a : c) : (b > c ? b : c))
          : (a < b ? (a < c ? a : c) : (b < c ? b : c));
    }
  }
  return saida;
}

/// Maior componente conexa (4-vizinhos) da máscara.
Uint8List? _maiorComponente(Uint8List mascara, int largura, int altura) {
  final visitado = Uint8List(mascara.length);
  var melhor = <int>[];
  final pilha = <int>[];
  for (var inicio = 0; inicio < mascara.length; inicio++) {
    if (mascara[inicio] == 0 || visitado[inicio] == 1) continue;
    final componente = <int>[];
    pilha
      ..clear()
      ..add(inicio);
    visitado[inicio] = 1;
    while (pilha.isNotEmpty) {
      final atual = pilha.removeLast();
      componente.add(atual);
      final x = atual % largura;
      final y = atual ~/ largura;
      if (x > 0 && mascara[atual - 1] == 1 && visitado[atual - 1] == 0) {
        visitado[atual - 1] = 1;
        pilha.add(atual - 1);
      }
      if (x < largura - 1 &&
          mascara[atual + 1] == 1 &&
          visitado[atual + 1] == 0) {
        visitado[atual + 1] = 1;
        pilha.add(atual + 1);
      }
      if (y > 0 &&
          mascara[atual - largura] == 1 &&
          visitado[atual - largura] == 0) {
        visitado[atual - largura] = 1;
        pilha.add(atual - largura);
      }
      if (y < altura - 1 &&
          mascara[atual + largura] == 1 &&
          visitado[atual + largura] == 0) {
        visitado[atual + largura] = 1;
        pilha.add(atual + largura);
      }
    }
    if (componente.length > melhor.length) melhor = componente;
  }
  if (melhor.length < 40) return null;
  final saida = Uint8List(mascara.length);
  for (final indice in melhor) {
    saida[indice] = 1;
  }
  return saida;
}

/// Preenche os buracos internos (texto, acordes, título) da
/// componente: fundo é só o que alcança a borda da imagem.
Uint8List _preencherBuracos(Uint8List mascara, int largura, int altura) {
  final fundo = Uint8List(mascara.length);
  final pilha = <int>[];
  void semear(int indice) {
    if (mascara[indice] == 0 && fundo[indice] == 0) {
      fundo[indice] = 1;
      pilha.add(indice);
    }
  }

  for (var x = 0; x < largura; x++) {
    semear(x);
    semear((altura - 1) * largura + x);
  }
  for (var y = 0; y < altura; y++) {
    semear(y * largura);
    semear(y * largura + largura - 1);
  }
  while (pilha.isNotEmpty) {
    final atual = pilha.removeLast();
    final x = atual % largura;
    final y = atual ~/ largura;
    if (x > 0) semear(atual - 1);
    if (x < largura - 1) semear(atual + 1);
    if (y > 0) semear(atual - largura);
    if (y < altura - 1) semear(atual + largura);
  }
  final saida = Uint8List(mascara.length);
  for (var i = 0; i < mascara.length; i++) {
    saida[i] = fundo[i] == 1 ? 0 : 1;
  }
  return saida;
}

/// Fecho convexo (monotone chain), sem pontos colineares.
List<Offset> _fechoConvexo(List<Offset> pontos) {
  final ordenados = [...pontos]
    ..sort((a, b) {
      final porX = a.dx.compareTo(b.dx);
      return porX != 0 ? porX : a.dy.compareTo(b.dy);
    });
  final unicos = <Offset>[];
  for (final p in ordenados) {
    if (unicos.isEmpty || unicos.last != p) unicos.add(p);
  }
  if (unicos.length < 4) return unicos;
  double cruz(Offset o, Offset a, Offset b) =>
      (a.dx - o.dx) * (b.dy - o.dy) - (a.dy - o.dy) * (b.dx - o.dx);
  List<Offset> metade(List<Offset> lista) {
    final pilha = <Offset>[];
    for (final p in lista) {
      while (pilha.length >= 2 &&
          cruz(pilha[pilha.length - 2], pilha.last, p) <= 0) {
        pilha.removeLast();
      }
      pilha.add(p);
    }
    return pilha;
  }

  final inferior = metade(unicos);
  final superior = metade(unicos.reversed.toList());
  return [
    ...inferior.take(inferior.length - 1),
    ...superior.take(superior.length - 1),
  ];
}

/// Douglas-Peucker sobre o fecho fechado, com tolerância
/// adaptativa: sobe até sobrarem 4 vértices; se um salto passar
/// de 4 (6 -> 3), volta um passo e poda os vértices de menor
/// área de triângulo até 4.
List<Offset> _aproximarQuadrilatero(List<Offset> fecho) {
  var perimetro = 0.0;
  for (var i = 0; i < fecho.length; i++) {
    perimetro += (fecho[(i + 1) % fecho.length] - fecho[i]).distance;
  }
  var epsilon = perimetro * 0.002;
  var poligono = _simplificarFechado(fecho, epsilon);
  var anterior = poligono;
  while (poligono.length > 4 && epsilon < perimetro * 0.08) {
    anterior = poligono;
    epsilon *= 1.35;
    poligono = _simplificarFechado(fecho, epsilon);
  }
  if (poligono.length < 4) poligono = anterior;
  while (poligono.length > 4) {
    var pior = 0;
    var menorArea = double.infinity;
    for (var i = 0; i < poligono.length; i++) {
      final a = poligono[(i + poligono.length - 1) % poligono.length];
      final b = poligono[i];
      final c = poligono[(i + 1) % poligono.length];
      final area =
          ((b.dx - a.dx) * (c.dy - a.dy) - (b.dy - a.dy) * (c.dx - a.dx))
              .abs() /
          2;
      if (area < menorArea) {
        menorArea = area;
        pior = i;
      }
    }
    poligono = [...poligono]..removeAt(pior);
  }
  return poligono;
}

List<Offset> _simplificarFechado(List<Offset> fecho, double epsilon) {
  if (fecho.length <= 4) return fecho;
  // Parte o anel em duas cadeias pelo par mais distante
  // (aproximado) e simplifica cada cadeia aberta.
  int maisDistante(int de) {
    var melhor = de;
    var maior = -1.0;
    for (var i = 0; i < fecho.length; i++) {
      final d = (fecho[i] - fecho[de]).distanceSquared;
      if (d > maior) {
        maior = d;
        melhor = i;
      }
    }
    return melhor;
  }

  final b = maisDistante(maisDistante(0));
  final c = maisDistante(b);
  List<Offset> cadeia(int de, int ate) {
    final lista = <Offset>[];
    var i = de;
    while (true) {
      lista.add(fecho[i]);
      if (i == ate) break;
      i = (i + 1) % fecho.length;
    }
    return lista;
  }

  final primeira = _douglasPeucker(cadeia(b, c), epsilon);
  final segunda = _douglasPeucker(cadeia(c, b), epsilon);
  return [...primeira, ...segunda.sublist(1, segunda.length - 1)];
}

List<Offset> _douglasPeucker(List<Offset> cadeia, double epsilon) {
  if (cadeia.length <= 2) return cadeia;
  final manter = List<bool>.filled(cadeia.length, false);
  manter[0] = true;
  manter[cadeia.length - 1] = true;
  final pilha = <(int, int)>[(0, cadeia.length - 1)];
  while (pilha.isNotEmpty) {
    final (inicio, fim) = pilha.removeLast();
    if (fim <= inicio + 1) continue;
    final a = cadeia[inicio];
    final b = cadeia[fim];
    final eixo = b - a;
    final comprimento = eixo.distance;
    var pior = -1;
    var maior = epsilon;
    for (var i = inicio + 1; i < fim; i++) {
      final p = cadeia[i];
      final distancia = comprimento == 0
          ? (p - a).distance
          : ((p.dx - a.dx) * eixo.dy - (p.dy - a.dy) * eixo.dx).abs() /
                comprimento;
      if (distancia > maior) {
        maior = distancia;
        pior = i;
      }
    }
    if (pior >= 0) {
      manter[pior] = true;
      pilha
        ..add((inicio, pior))
        ..add((pior, fim));
    }
  }
  return [
    for (var i = 0; i < cadeia.length; i++)
      if (manter[i]) cadeia[i],
  ];
}

/// Ordem cima-esquerda, cima-direita, baixo-direita,
/// baixo-esquerda, pelo ângulo ao centroide.
List<Offset> _ordenarCantos(List<Offset> quad) {
  final centroide = Offset(
    quad.fold(0.0, (s, c) => s + c.dx) / quad.length,
    quad.fold(0.0, (s, c) => s + c.dy) / quad.length,
  );
  final ordenados = [...quad]
    ..sort(
      (a, b) => math
          .atan2(a.dy - centroide.dy, a.dx - centroide.dx)
          .compareTo(math.atan2(b.dy - centroide.dy, b.dx - centroide.dx)),
    );
  var inicio = 0;
  for (var i = 1; i < ordenados.length; i++) {
    if (ordenados[i].dx + ordenados[i].dy <
        ordenados[inicio].dx + ordenados[inicio].dy) {
      inicio = i;
    }
  }
  return [
    for (var i = 0; i < ordenados.length; i++)
      ordenados[(inicio + i) % ordenados.length],
  ];
}

double _areaPoligono(List<Offset> pontos) {
  var soma = 0.0;
  for (var i = 0; i < pontos.length; i++) {
    final a = pontos[i];
    final b = pontos[(i + 1) % pontos.length];
    soma += a.dx * b.dy - b.dx * a.dy;
  }
  return soma.abs() / 2;
}

/// Endireita a ficha: perspectiva dos quatro cantos para um
/// retângulo, no formato exato da ficha. A razão largura/altura
/// sai das arestas medidas (a ficha dele é ~1,02, quase
/// quadrada — não é A4 e nada aqui força proporção de papel).
img.Image recortarPerspectiva(img.Image original, CantosFicha cantosNorm) {
  final cantos = [
    for (final c in cantosNorm)
      Offset(c.dx * (original.width - 1), c.dy * (original.height - 1)),
  ];
  double distancia(Offset a, Offset b) => (a - b).distance;
  var largura = math
      .max(distancia(cantos[0], cantos[1]), distancia(cantos[3], cantos[2]))
      .round();
  var altura = math
      .max(distancia(cantos[0], cantos[3]), distancia(cantos[1], cantos[2]))
      .round();
  // Teto de tamanho uniforme nos dois lados, para o limite não
  // deformar a razão das arestas.
  final maiorLado = math.max(largura, altura);
  if (maiorLado > 2400) {
    largura = (largura * 2400 / maiorLado).round();
    altura = (altura * 2400 / maiorLado).round();
  }
  largura = math.max(50, largura);
  altura = math.max(50, altura);

  // Homografia retângulo -> foto, resolvida por eliminação de Gauss.
  final destino = [
    const Offset(0, 0),
    Offset(largura - 1, 0),
    Offset(largura - 1, altura - 1),
    Offset(0, altura - 1),
  ];
  final h = _homografia(destino, cantos);
  final saida = img.Image(width: largura, height: altura);
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      final w = h[6] * x + h[7] * y + 1;
      final fx = (h[0] * x + h[1] * y + h[2]) / w;
      final fy = (h[3] * x + h[4] * y + h[5]) / w;
      final cor = _amostrar(original, fx, fy);
      saida.setPixelRgb(x, y, cor.$1, cor.$2, cor.$3);
    }
  }
  return saida;
}

(int, int, int) _amostrar(img.Image imagem, double x, double y) {
  final x0 = x.floor().clamp(0, imagem.width - 1);
  final y0 = y.floor().clamp(0, imagem.height - 1);
  final x1 = math.min(x0 + 1, imagem.width - 1);
  final y1 = math.min(y0 + 1, imagem.height - 1);
  final tx = (x - x0).clamp(0.0, 1.0);
  final ty = (y - y0).clamp(0.0, 1.0);
  int canal(num Function(img.Pixel) ler) {
    final topo =
        ler(imagem.getPixel(x0, y0)) * (1 - tx) +
        ler(imagem.getPixel(x1, y0)) * tx;
    final baixo =
        ler(imagem.getPixel(x0, y1)) * (1 - tx) +
        ler(imagem.getPixel(x1, y1)) * tx;
    return (topo * (1 - ty) + baixo * ty).round().clamp(0, 255);
  }

  return (canal((p) => p.r), canal((p) => p.g), canal((p) => p.b));
}

List<double> _homografia(List<Offset> de, List<Offset> para) {
  final a = <List<double>>[];
  for (var i = 0; i < 4; i++) {
    final x = de[i].dx;
    final y = de[i].dy;
    final u = para[i].dx;
    final v = para[i].dy;
    a.add([x, y, 1, 0, 0, 0, -u * x, -u * y, u]);
    a.add([0, 0, 0, x, y, 1, -v * x, -v * y, v]);
  }
  for (var coluna = 0; coluna < 8; coluna++) {
    var pivo = coluna;
    for (var linha = coluna + 1; linha < 8; linha++) {
      if (a[linha][coluna].abs() > a[pivo][coluna].abs()) pivo = linha;
    }
    final troca = a[coluna];
    a[coluna] = a[pivo];
    a[pivo] = troca;
    final divisor = a[coluna][coluna];
    if (divisor.abs() < 1e-12) continue;
    for (var j = coluna; j < 9; j++) {
      a[coluna][j] /= divisor;
    }
    for (var linha = 0; linha < 8; linha++) {
      if (linha == coluna) continue;
      final fator = a[linha][coluna];
      for (var j = coluna; j < 9; j++) {
        a[linha][j] -= fator * a[coluna][j];
      }
    }
  }
  return [for (var i = 0; i < 8; i++) a[i][8]];
}

/// Reconstrução digital da ficha recortada: papel branco, texto
/// preto forte e título/acordes com a cor viva, sem a sombra nem o
/// gradiente da foto.
///
/// Como: estima a iluminação do papel por blocos (o máximo de
/// luminância de cada bloco é papel, não texto), suaviza essa
/// grade e divide cada canal por ela — sombra e vinheta somem,
/// o papel vira branco em toda a página. Depois uma curva de
/// contraste empurra o papel para o branco e a tinta para o preto
/// sem achatar a cor. As notas/acordes vermelhos FICAM na ficha
/// digital (decisão dele: só a transcrição sai sem notas e sem S./A.); quem
/// apaga o vermelho é só a entrada interna do OCR
/// ([removerAcordesImagem]). Nenhum traço é redesenhado nem
/// inventado.
img.Image reconstruirFicha(img.Image recorte) => _reconstruirComRealce(recorte);

/// Apaga da imagem o que é vermelho — SÓ para a entrada interna
/// do OCR, para a transcrição sair só com os versos; a ficha mostrada
/// e guardada mantém os acordes. Vermelhidade
/// `R - max(G,B) > limiar`, dilatada, vira papel branco.
///
/// Validado na foto real da ficha dele: os acordes são vermelho
/// ESCURO, por isso o canal R sozinho não separa (o R do acorde
/// é baixo como o da tinta preta) — quem separa é a vermelhidade.
/// Para a entrada do OCR usa-se limiar 16 e dilatação 1,
/// gentil com a tinta (os acordes somem com perda de preto
/// abaixo de 1% na foto real dele). O título também é vermelho
/// e sumiria junto: a faixa do cabeçalho (`y < 10%` da altura)
/// é isenta, para o título entrar na transcrição.
/// Limiar de vermelhidade adaptativo: sob luz quente o papel
/// inteiro fica avermelhado (na foto real, vermelhidade mediana
/// do papel 29 e 86% do corpo acima do limiar fixo 16 — apagar
/// por ele apagaria os versos junto). O limiar sobe para acima
/// do papel medido e, se mesmo assim a máscara cobrir mais de
/// 8% do corpo, sobe até caber; sem caber, devolve null e quem
/// chama não apaga nada (filtro de token de acorde segura).
int? _limiarVermelhidadeAdaptativo(img.Image imagem, int base) {
  final vermelhidadesPapel = <int>[];
  var corpo = 0;
  final histograma = List<int>.filled(256, 0);
  for (var y = 0; y < imagem.height; y += 2) {
    for (var x = 0; x < imagem.width; x += 2) {
      final p = imagem.getPixel(x, y);
      final vermelhidade = (p.r - math.max(p.g, p.b)).round();
      if (y > imagem.height * 0.10) {
        corpo++;
        if (vermelhidade > 0) {
          histograma[vermelhidade.clamp(0, 255)]++;
        }
      }
      if (_lum(p) > 140) vermelhidadesPapel.add(vermelhidade);
    }
  }
  if (corpo == 0) return base;
  vermelhidadesPapel.sort();
  final medianaPapel = vermelhidadesPapel.isEmpty
      ? 0
      : vermelhidadesPapel[vermelhidadesPapel.length ~/ 2];
  var limiar = math.max(base, medianaPapel + 14);
  double fracaoAcima(int limiar) {
    var acima = 0;
    for (var v = limiar + 1; v < 256; v++) {
      acima += histograma[v];
    }
    return acima / corpo;
  }

  while (limiar < 90 && fracaoAcima(limiar) > 0.08) {
    limiar += 6;
  }
  if (fracaoAcima(limiar) > 0.08) return null;
  return limiar;
}

img.Image removerAcordesImagem(
  img.Image imagem, {
  int limiarVermelhidade = 12,
  int dilatacao = 2,
  double fracaoCabecalho = 0.10,
}) {
  final limiarEfetivo = _limiarVermelhidadeAdaptativo(
    imagem,
    limiarVermelhidade,
  );
  if (limiarEfetivo == null) return img.Image.from(imagem);
  final saida = img.Image.from(imagem);
  final limiteCabecalho = (imagem.height * fracaoCabecalho).round();
  for (var y = limiteCabecalho; y < imagem.height; y++) {
    for (var x = 0; x < imagem.width; x++) {
      final p = imagem.getPixel(x, y);
      final vermelhidade = p.r - math.max(p.g, p.b);
      if (vermelhidade <= limiarEfetivo) continue;
      for (var dy = -dilatacao; dy <= dilatacao; dy++) {
        final ny = y + dy;
        if (ny < limiteCabecalho || ny >= imagem.height) continue;
        for (var dx = -dilatacao; dx <= dilatacao; dx++) {
          final nx = x + dx;
          if (nx < 0 || nx >= imagem.width) continue;
          saida.setPixelRgb(nx, ny, 255, 255, 255);
        }
      }
    }
  }
  return saida;
}

/// A reconstrução em si: papel branco, tinta forte, cor viva
/// (notas incluídas) e realce leve. É a ficha de exibição e a
/// base da versão interna do OCR (vermelho apagado, limiar 16,
/// dilatação 1).
img.Image _reconstruirComRealce(img.Image recorte) {
  final largura = recorte.width;
  final altura = recorte.height;
  if (largura < 8 || altura < 8) return recorte;

  // Grade de iluminação POR CANAL: máximo de cada canal por
  // bloco. Dividir cada canal pelo seu papel neutraliza o tom
  // da luz — sob luz quente o papel saía avermelhado inteiro e
  // a remoção de vermelho apagava os versos junto (foto real:
  // vermelhidade mediana do papel 29, 86% do corpo acima do
  // limiar fixo). Papel vira branco neutro, tinta continua
  // preta e o vermelho das notas continua vermelho.
  final bloco = math.max(16, math.min(72, largura ~/ 16));
  final blocosX = (largura + bloco - 1) ~/ bloco;
  final blocosY = (altura + bloco - 1) ~/ bloco;
  var grades = List.generate(
    3,
    (_) => List<double>.filled(blocosX * blocosY, 0),
  );
  for (var y = 0; y < altura; y++) {
    final by = y ~/ bloco;
    for (var x = 0; x < largura; x++) {
      final p = recorte.getPixel(x, y);
      final indice = by * blocosX + (x ~/ bloco);
      if (p.r > grades[0][indice]) grades[0][indice] = p.r.toDouble();
      if (p.g > grades[1][indice]) grades[1][indice] = p.g.toDouble();
      if (p.b > grades[2][indice]) grades[2][indice] = p.b.toDouble();
    }
  }
  // Suaviza as grades (média 3×3, duas passadas): a sombra é
  // lenta, o texto não pode vazar para a estimativa do papel.
  for (var passada = 0; passada < 2; passada++) {
    grades = [
      for (final grade in grades)
        () {
          final suave = List<double>.filled(grade.length, 0);
          for (var by = 0; by < blocosY; by++) {
            for (var bx = 0; bx < blocosX; bx++) {
              var soma = 0.0;
              var conta = 0;
              for (var dy = -1; dy <= 1; dy++) {
                for (var dx = -1; dx <= 1; dx++) {
                  final nx = bx + dx;
                  final ny = by + dy;
                  if (nx < 0 || ny < 0 || nx >= blocosX || ny >= blocosY) {
                    continue;
                  }
                  soma += grade[ny * blocosX + nx];
                  conta++;
                }
              }
              suave[by * blocosX + bx] = soma / conta;
            }
          }
          return suave;
        }(),
    ];
  }

  double iluminacao(int canal, int x, int y) {
    final grade = grades[canal];
    // Bilinear entre os centros dos blocos.
    final fx = ((x + 0.5) / bloco - 0.5).clamp(0.0, blocosX - 1.0);
    final fy = ((y + 0.5) / bloco - 0.5).clamp(0.0, blocosY - 1.0);
    final x0 = fx.floor();
    final y0 = fy.floor();
    final x1 = math.min(x0 + 1, blocosX - 1);
    final y1 = math.min(y0 + 1, blocosY - 1);
    final tx = fx - x0;
    final ty = fy - y0;
    final topo =
        grade[y0 * blocosX + x0] * (1 - tx) + grade[y0 * blocosX + x1] * tx;
    final baixo =
        grade[y1 * blocosX + x0] * (1 - tx) + grade[y1 * blocosX + x1] * tx;
    return topo * (1 - ty) + baixo * ty;
  }

  final saida = img.Image(width: largura, height: altura);
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      final p = recorte.getPixel(x, y);
      // Divide pela iluminação do papel (com piso, para não
      // amplificar ruído onde a sombra é funda) e aplica a curva:
      // papel -> branco, tinta -> preto, cor saturada continua cor.
      int canal(int indice, num valor) {
        final fundo = iluminacao(indice, x, y).clamp(72.0, 255.0);
        final normalizado = valor * 255 / fundo;
        return (((normalizado - 30) * 255) / (234 - 30))
            .clamp(0.0, 255.0)
            .round();
      }

      saida.setPixelRgb(x, y, canal(0, p.r), canal(1, p.g), canal(2, p.b));
    }
  }
  // Realce leve dos traços, sem halo forte.
  return img.convolution(
    saida,
    filter: [0, -1, 0, -1, 6, -1, 0, -1, 0],
    div: 2,
  );
}

/// Nome antigo do tratamento, mantido para quem já chamava.
img.Image tratarImagemFicha(img.Image entrada) => reconstruirFicha(entrada);

/// As duas versões da ficha processada: a de exibição/guardar
/// (com as notas/acordes) e a interna de entrada do OCR (sem
/// vermelho, remoção gentil para preservar a tinta). As duas
/// saem da mesma reconstrução; a do OCR nunca é mostrada nem
/// guardada.
class FichaProcessada {
  const FichaProcessada({required this.imagem, required this.imagemOcr});
  final Uint8List imagem;
  final Uint8List imagemOcr;
}

/// Foto + cantos -> ficha recortada e reconstruída, nas duas
/// versões (exibição e OCR).
FichaProcessada processarFichaCompleta(
  Uint8List bytesFoto,
  CantosFicha cantos,
) {
  final foto = img.decodeImage(bytesFoto);
  if (foto == null) throw const FormatException('imagem ilegível');
  final orientada = img.bakeOrientation(foto);
  final recorte = recortarPerspectiva(orientada, cantos);
  final base = _reconstruirComRealce(recorte);
  return FichaProcessada(
    imagem: Uint8List.fromList(img.encodeJpg(base, quality: 94)),
    imagemOcr: Uint8List.fromList(
      img.encodeJpg(
        removerAcordesImagem(base, limiarVermelhidade: 16, dilatacao: 1),
        quality: 92,
      ),
    ),
  );
}

/// Foto + cantos -> JPEG da própria ficha, recortada,
/// endireitada e tratada (luz e nitidez), com as notas. É o
/// caminho atual: nenhuma versão de OCR é calculada aqui.
Uint8List processarFicha(Uint8List bytesFoto, CantosFicha cantos) {
  final foto = img.decodeImage(bytesFoto);
  if (foto == null) throw const FormatException('imagem ilegível');
  final orientada = img.bakeOrientation(foto);
  final recorte = recortarPerspectiva(orientada, cantos);
  return Uint8List.fromList(
    img.encodeJpg(_reconstruirComRealce(recorte), quality: 94),
  );
}

/// Mesmo processamento fora da thread da tela (a reconstrução é
/// pesada para rodar no toque do botão).
Future<FichaProcessada> processarFichaCompletaEmIsolate(
  Uint8List bytesFoto,
  CantosFicha cantos,
) async {
  final planos = <double>[
    for (final canto in cantos) ...[canto.dx, canto.dy],
  ];
  final (imagem, imagemOcr) = await compute(_processarFichaIsolate, (
    bytesFoto,
    planos,
  ));
  return FichaProcessada(imagem: imagem, imagemOcr: imagemOcr);
}

Future<Uint8List> processarFichaEmIsolate(
  Uint8List bytesFoto,
  CantosFicha cantos,
) async {
  final planos = <double>[
    for (final canto in cantos) ...[canto.dx, canto.dy],
  ];
  return compute(_tratarFichaIsolate, (bytesFoto, planos));
}

Uint8List _tratarFichaIsolate((Uint8List, List<double>) entrada) {
  final (bytes, planos) = entrada;
  return processarFicha(bytes, [
    for (var i = 0; i < 4; i++) Offset(planos[i * 2], planos[i * 2 + 1]),
  ]);
}

(Uint8List, Uint8List) _processarFichaIsolate(
  (Uint8List, List<double>) entrada,
) {
  final (bytes, planos) = entrada;
  final processada = processarFichaCompleta(bytes, [
    for (var i = 0; i < 4; i++) Offset(planos[i * 2], planos[i * 2 + 1]),
  ]);
  return (processada.imagem, processada.imagemOcr);
}

CantosFicha detectarCantosBytes(Uint8List bytesFoto) {
  final foto = img.decodeImage(bytesFoto);
  if (foto == null) return cantosPadrao;
  return detectarCantosFicha(img.bakeOrientation(foto));
}

// ---------------------------------------------------------------------------
// Colunas da ficha (funções puras)
// ---------------------------------------------------------------------------

bool _ehTintaPreta(img.Pixel p) =>
    math.max(p.r, math.max(p.g, p.b)) < 175 && p.r - math.max(p.g, p.b) <= 16;

/// Onde fica a divisória entre as duas colunas, como fração da
/// largura, ou `null` se não há duas colunas com confiança.
///
/// Na ficha real a divisória não é no meio: o vale da projeção
/// vertical vai de ~0,423 a ~0,494 (centro ~0,459). Assumir
/// 0,50 jogaria o começo da coluna direita para a esquerda.
/// Aqui o vale é procurado na projeção da tinta preta (acordes
/// vermelhos fora, cabeçalho fora) entre 0,35 e 0,65, e a
/// divisória é o CENTRO do vale, não a primeira coluna vazia.
double? detectarDivisoriaColunas(img.Image imagem) {
  final largura = imagem.width;
  final altura = imagem.height;
  if (largura < 200 || altura < 200) return null;
  final y0 = (altura * 0.12).round();
  final y1 = (altura * 0.97).round();
  final linhas = y1 - y0;
  if (linhas < 50) return null;
  final projecao = List<double>.filled(largura, 0);
  for (var y = y0; y < y1; y++) {
    for (var x = 0; x < largura; x++) {
      if (_ehTintaPreta(imagem.getPixel(x, y))) projecao[x] += 1 / linhas;
    }
  }
  // Suaviza (janela ~0,8% da largura): o vale é uma faixa, não
  // um pixel de sorte entre duas letras.
  final janela = math.max(3, (largura * 0.008).round());
  final prefixo = List<double>.filled(largura + 1, 0);
  for (var x = 0; x < largura; x++) {
    prefixo[x + 1] = prefixo[x] + projecao[x];
  }
  double suave(int x) {
    final a = math.max(0, x - janela);
    final b = math.min(largura, x + janela + 1);
    return (prefixo[b] - prefixo[a]) / (b - a);
  }

  final busca0 = (largura * 0.35).round();
  final busca1 = (largura * 0.65).round();
  var valeX = busca0;
  var vale = double.infinity;
  for (var x = busca0; x <= busca1; x++) {
    final v = suave(x);
    if (v < vale) {
      vale = v;
      valeX = x;
    }
  }
  double media(int de, int ate) {
    if (ate <= de) return 0;
    var soma = 0.0;
    for (var x = de; x < ate; x++) {
      soma += suave(x);
    }
    return soma / (ate - de);
  }

  final margem = (largura * 0.04).round();
  final esquerda = media((largura * 0.06).round(), valeX - margem);
  final direita = media(valeX + margem, (largura * 0.94).round());
  final ladoFraco = math.min(esquerda, direita);
  // Precisa de texto de verdade dos dois lados e de um vale
  // fundo em relação a eles; senão é coluna única (ou página
  // com margem larga) e não se inventa divisória.
  if (ladoFraco < 0.008) return null;
  if (vale > 0.30 * ladoFraco) return null;

  // Centro da faixa do vale: expande enquanto a projeção fica
  // abaixo de um quarto do lado mais fraco.
  final limiarVale = 0.25 * ladoFraco;
  var inicio = valeX;
  while (inicio > largura * 0.32 && suave(inicio - 1) <= limiarVale) {
    inicio--;
  }
  var fim = valeX;
  while (fim < largura * 0.68 && suave(fim + 1) <= limiarVale) {
    fim++;
  }
  if ((fim - inicio) / largura > 0.22) return null;
  final centro = (inicio + fim) / 2 / largura;
  if (centro < 0.35 || centro > 0.65) return null;
  return centro;
}

/// Onde o cabeçalho (título e referência centrados) termina e
/// as colunas começam, como fração da altura, ou `null` sem
/// confiança. É o corte que permite OCR por coluna sem partir o
/// título ao meio: procura uma faixa horizontal vazia no topo
/// com tinta acima e, abaixo, tinta dos dois lados (colunas) —
/// a faixa entre título e referência não serve, porque abaixo
/// dela só há a referência centrada.
double? detectarFimCabecalho(img.Image imagem) {
  final largura = imagem.width;
  final altura = imagem.height;
  if (largura < 200 || altura < 200) return null;
  final x0 = (largura * 0.04).round();
  final x1 = (largura * 0.96).round();
  bool ehTinta(img.Pixel p) => _lum(p) < 185;
  final porLinha = List<double>.filled(altura, 0);
  for (var y = 0; y < altura; y++) {
    var conta = 0;
    for (var x = x0; x < x1; x++) {
      if (ehTinta(imagem.getPixel(x, y))) conta++;
    }
    porLinha[y] = conta / (x1 - x0);
  }
  final busca0 = (altura * 0.06).round();
  final busca1 = (altura * 0.24).round();
  var y = busca0;
  while (y < busca1) {
    if (porLinha[y] >= 0.003) {
      y++;
      continue;
    }
    final inicioFaixa = y;
    while (y < busca1 && porLinha[y] < 0.003) {
      y++;
    }
    final fimFaixa = y;
    if (fimFaixa - inicioFaixa < altura * 0.008) continue;
    var tintaAcima = false;
    for (var i = 0; i < inicioFaixa; i++) {
      if (porLinha[i] > 0.02) tintaAcima = true;
    }
    if (!tintaAcima) continue;
    // Logo abaixo da faixa tem de começar texto encostando nos
    // dois lados (colunas com margem): a referência centrada
    // abaixo do título não encosta, e a faixa entre título e
    // referência é rejeitada por isso.
    final bandaFim = math.min(altura, fimFaixa + (altura * 0.035).round());
    var tintaEsquerda = 0;
    var tintaDireita = 0;
    for (var i = fimFaixa; i < bandaFim; i++) {
      for (var x = x0; x < x1; x++) {
        if (!ehTinta(imagem.getPixel(x, i))) continue;
        if (x < largura * 0.30) tintaEsquerda++;
        if (x > largura * 0.70) tintaDireita++;
      }
    }
    final minimo = largura * altura * 0.0002;
    if (tintaEsquerda > minimo && tintaDireita > minimo) {
      return (inicioFaixa + fimFaixa) / 2 / altura;
    }
  }
  return null;
}

/// Amplia para o OCR: até 2× (letra maior lê melhor), com teto
/// de 2400px no lado maior para não estourar a memória — um
/// recorte de coluna ~750×1400 vira ~1280×2400, a ficha inteira
/// já grande fica como está.
img.Image ampliarParaOcr(img.Image imagem) {
  final maiorLado = math.max(imagem.width, imagem.height);
  final escala = math.min(2.0, 2400 / maiorLado);
  if (escala <= 1.05) return imagem;
  return img.copyResize(
    imagem,
    width: (imagem.width * escala).round(),
    height: (imagem.height * escala).round(),
    interpolation: img.Interpolation.cubic,
  );
}

// ---------------------------------------------------------------------------
// Transcrição só com os versos (funções puras, testáveis sem ML Kit)
// ---------------------------------------------------------------------------

/// Uma linha lida pelo OCR, com a caixa normalizada 0..1 na ficha
/// reconstruída quando houver (é a caixa que permite ordenar as
/// duas colunas e juntar linhas quebradas).
class LinhaFichaOcr {
  const LinhaFichaOcr(this.texto, {this.caixa, this.confianca});
  final String texto;
  final Rect? caixa;

  /// Confiança do OCR (0..1) quando o aparelho informa: é ela
  /// que alimenta a clareza por região e a fusão de leituras.
  final double? confianca;
}

String _tokenLimpo(String token) => tokenAcordeLimpo(token);

/// O token é um acorde da ficha (Mi-, La-, Do, Si7, Ré, Sol, Fá#,
/// Dó/Sol…)? A regra mora em `ficha_digital.dart`, compartilhada
/// entre a ficha digital e a transcrição-poema.
bool ehTokenAcorde(String token, {bool exigirSufixo = false}) =>
    ehTokenAcordeDigital(token, exigirSufixo: exigirSufixo);

bool _ehSeparador(String token) =>
    RegExp(r'^[\|\-—–/·•]+$').hasMatch(token.trim());

bool _ehMarcador(String token) =>
    RegExp(r'^(S|A)\.?$', caseSensitive: false).hasMatch(_tokenLimpo(token)) &&
    token.contains('.');

/// Marcador de quem canta no começo do verso: "S.", "A:", "(A.)",
/// "S.Louvai" (colado pelo OCR)… A letra sozinha sem pontuação
/// não entra: "A luz…" é verso, não indicação.
final _regexMarcadorInicio = RegExp(
  r'^(?:\(\s*[SA]\s*[\.:;]?\s*\)|\[\s*[SA]\s*[\.:;]?\s*\]|[SA]\s*[\.:;])\s*',
  caseSensitive: false,
);

/// A linha bruta começa com indicação S./A. (depois de eventuais
/// acordes que o OCR misturou na mesma linha)? É o sinal de nova
/// estrofe, mesmo depois de a indicação sair do texto.
bool _comecaComMarcador(String linha) {
  final tokens = linha.trim().split(RegExp(r'\s+'))
    ..removeWhere((t) => t.isEmpty);
  for (final token in tokens) {
    if (_ehSeparador(token) || ehTokenAcorde(token, exigirSufixo: true)) {
      continue;
    }
    return _regexMarcadorInicio.hasMatch(token) || _ehMarcador(token);
  }
  return false;
}

/// Tira as indicações S./A. de uma linha já sem acordes: no
/// começo do verso, repetidas, coladas na palavra e depois de
/// pontuação de fim de frase (aí viram separação de estrofe).
/// "S. Paulo" no meio do verso e o artigo "A" ficam.
String _semIndicacoes(String texto) {
  var limpa = texto.trim();
  // Começo do verso, quantas vezes o OCR tiver repetido.
  while (_regexMarcadorInicio.hasMatch(limpa)) {
    limpa = limpa.replaceFirst(_regexMarcadorInicio, '').trimLeft();
  }
  // Indicação colada na palavra: "S.Louvai" já sai acima; aqui é
  // a que o OCR juntou no meio, depois de frase encerrada.
  limpa = limpa.replaceAllMapped(
    RegExp(
      r'([.!?…])\s+(?:\(\s*[SA]\s*[\.:;]?\s*\)|\[\s*[SA]\s*[\.:;]?\s*\]|[SA]\s*[\.:;])\s+(?=[A-ZÀ-Ú"“«])',
    ),
    (m) => '${m.group(1)}\n\n',
  );
  // Indicação solta no fim (o refrão vem na linha seguinte).
  limpa = limpa
      .replaceFirst(
        RegExp(
          r'\s+(?:\(\s*[SA]\s*[\.:;]?\s*\)|\[\s*[SA]\s*[\.:;]?\s*\]|[SA]\s*[\.:;])\s*$',
        ),
        '',
      )
      .trim();
  return limpa;
}

/// Limpa uma linha: `null` quando a linha é só acordes ou só a
/// indicação S./A. (some inteira); senão devolve só o verso, sem
/// os acordes que o OCR misturou e sem as indicações de quem
/// canta — a transcrição é o texto do canto, como um poema.
String? limparLinhaFicha(String linha) {
  final tokens = linha.trim().split(RegExp(r'\s+'))
    ..removeWhere((t) => t.isEmpty);
  if (tokens.isEmpty) return null;
  final uteis = tokens.where((t) => !_ehSeparador(t)).toList();
  if (uteis.isEmpty) return null;

  // Linha só de acordes (com ou sem sufixo): é a linha vermelha
  // sobre a letra — some. Vocalise repetido ("lá lá lá") fica.
  final todosAcordes = uteis.every((t) => ehTokenAcorde(t));
  if (todosAcordes) {
    final repetido =
        uteis.length >= 3 &&
        uteis.every(
          (t) =>
              _tokenLimpo(t).toLowerCase() ==
              _tokenLimpo(uteis.first).toLowerCase(),
        ) &&
        uteis.every((t) => !ehTokenAcorde(t, exigirSufixo: true));
    if (!repetido) return null;
    return linha.trim();
  }

  final temAcordeClaro = uteis.any((t) => ehTokenAcorde(t, exigirSufixo: true));
  final mantidos = <String>[];
  for (var i = 0; i < tokens.length; i++) {
    var token = tokens[i];
    if (_ehSeparador(token)) continue;
    // Acorde colado na palavra pelo OCR: "Mi-A" -> "A".
    final colado = RegExp(
      r'^(Dó|Do|Ré|Re|Mi|Fá|Fa|Sol|Lá|La|Si)(#|b)?(-|7|9|m|menor)*-(.+)$',
    ).firstMatch(token);
    if (colado != null && RegExp(r'^[A-ZÀ-Ú]').hasMatch(colado.group(4)!)) {
      token = colado.group(4)!;
    }
    if (ehTokenAcorde(token, exigirSufixo: true)) continue;
    // Solfejo nu no meio da linha só sai na forma de acorde
    // (capitalizado: Do, Sol, Mi…) e quando a linha já tem acorde
    // claro (contaminação) ou antes do marcador S./A. — "do",
    // "lá" e "sol" minúsculos são letra e ficam onde estão.
    final solfejoNuCapitalizado = RegExp(
      r'^(Dó|Do|Ré|Re|Mi|Fá|Fa|Sol|Lá|La|Si)$',
    ).hasMatch(_tokenLimpo(token));
    if (solfejoNuCapitalizado &&
        (temAcordeClaro ||
            (i + 1 < tokens.length && _ehMarcador(tokens[i + 1])))) {
      continue;
    }
    mantidos.add(token);
  }
  if (mantidos.isEmpty) return null;
  final limpa = _semIndicacoes(mantidos.join(' '));
  return limpa.isEmpty ? null : limpa;
}

/// Número da página solto num canto da ficha ("23"): não é letra.
bool _ehNumeroPagina(LinhaFichaOcr linha, {required bool nasPontas}) {
  final texto = linha.texto.trim();
  if (!RegExp(r'^\d{1,3}$').hasMatch(texto)) return false;
  final caixa = linha.caixa;
  if (caixa == null) return nasPontas;
  final noCanto =
      (caixa.top < 0.09 || caixa.bottom > 0.91) &&
      (caixa.left < 0.14 || caixa.right > 0.86);
  return noCanto || nasPontas;
}

/// Ordena as linhas na ordem de leitura: cabeçalho (título e
/// referência, centrados no topo), coluna da esquerda inteira,
/// depois a da direita — quando as duas colunas são detectáveis
/// pelas caixas. [divisoriaColunas] é a divisória medida na
/// imagem (vale da projeção, ~0,459 na ficha real); sem ela,
/// assume o meio. Sem caixas, mantém a ordem do OCR.
List<LinhaFichaOcr> ordenarLinhasFicha(
  List<LinhaFichaOcr> linhas, {
  double? divisoriaColunas,
}) {
  final divisoria = (divisoriaColunas ?? 0.5).clamp(0.35, 0.65);
  final comCaixa = linhas.where((l) => l.caixa != null).toList();
  if (comCaixa.length < 6 || comCaixa.length != linhas.length) {
    return linhas;
  }
  final ordenadas = [...linhas]
    ..sort((a, b) {
      final porTopo = a.caixa!.top.compareTo(b.caixa!.top);
      return porTopo != 0 ? porTopo : a.caixa!.left.compareTo(b.caixa!.left);
    });

  bool centrada(LinhaFichaOcr l) =>
      (l.caixa!.center.dx - 0.5).abs() < 0.09 && l.caixa!.width > 0.14;
  bool atravessa(LinhaFichaOcr l) =>
      l.caixa!.left < divisoria - 0.10 && l.caixa!.right > divisoria + 0.10;
  bool deColuna(LinhaFichaOcr l) =>
      l.caixa!.width < 0.55 &&
      (l.caixa!.center.dx < divisoria - 0.10 ||
          l.caixa!.center.dx > divisoria + 0.10);

  // Cabeçalho: linhas do topo centradas ou atravessando a página,
  // até a primeira linha claramente de coluna.
  final cabecalho = <LinhaFichaOcr>[];
  var resto = ordenadas;
  while (resto.isNotEmpty &&
      resto.first.caixa!.top < 0.24 &&
      (centrada(resto.first) || atravessa(resto.first)) &&
      !deColuna(resto.first)) {
    cabecalho.add(resto.first);
    resto = resto.sublist(1);
  }

  final esquerda = resto.where((l) => l.caixa!.center.dx < divisoria).toList();
  final direita = resto.where((l) => l.caixa!.center.dx >= divisoria).toList();
  double mediana(List<double> valores) {
    if (valores.isEmpty) return 0;
    final copia = [...valores]..sort();
    return copia[copia.length ~/ 2];
  }

  final duasColunas =
      esquerda.length >= 3 &&
      direita.length >= 3 &&
      mediana([for (final l in direita) l.caixa!.center.dx]) -
              mediana([for (final l in esquerda) l.caixa!.center.dx]) >
          0.28 &&
      mediana([for (final l in esquerda) l.caixa!.right]) <
          mediana([for (final l in direita) l.caixa!.left]) + 0.05;
  if (!duasColunas) {
    // Uma coluna só: topo para baixo (o cabeçalho já está no topo).
    return ordenadas;
  }
  int porTopo(LinhaFichaOcr a, LinhaFichaOcr b) =>
      a.caixa!.top.compareTo(b.caixa!.top);
  esquerda.sort(porTopo);
  direita.sort(porTopo);
  // Linha larga no meio/fim (atravessa as colunas) não pertence a
  // nenhuma: vai para o fim, na ordem dela.
  final largas = <LinhaFichaOcr>[];
  esquerda.removeWhere((l) {
    if (atravessa(l)) largas.add(l);
    return atravessa(l);
  });
  direita.removeWhere((l) {
    if (atravessa(l)) largas.add(l);
    return atravessa(l);
  });
  largas.sort(porTopo);
  return [...cabecalho, ...esquerda, ...direita, ...largas];
}

/// Título da ficha: linha curta quase toda em caixa alta.
bool _pareceTitulo(String texto) {
  final limpo = texto.trim();
  if (limpo.length > 80) return false;
  final letras = RegExp(r'[A-Za-zÀ-ú]').allMatches(limpo).length;
  if (letras < 3) return false;
  final maiusculas = RegExp(r'[A-ZÀ-Ú]').allMatches(limpo).length;
  return maiusculas / letras >= 0.8;
}

/// Referência sob o título: "(Ap 5, 6-14)", "Mateus 1, 18ss…".
bool _pareceReferencia(String texto) {
  final limpo = texto.trim();
  if (limpo.length > 70) return false;
  if (limpo.startsWith('(') && RegExp(r'\d').hasMatch(limpo)) return true;
  return RegExp(r'^(?:[123]\s*)?[A-ZÀ-Ú][a-zà-ú]{1,20}\s+\d+\s*[,.:;]')
      .hasMatch(limpo);
}

/// Quantas linhas iniciais são o cabeçalho do poema (título e,
/// quando houver, a referência logo abaixo dele). Zero quando a
/// ficha já começa no verso — aí não há cabeçalho para separar.
int _linhasCabecalho(List<LinhaFichaOcr> ordenadas) {
  final conteudo = <(LinhaFichaOcr, String)>[];
  for (final bruta in ordenadas) {
    final limpa = limparLinhaFicha(bruta.texto);
    if (limpa != null) conteudo.add((bruta, limpa));
    if (conteudo.length >= 6) break;
  }
  if (conteudo.length < 2 || _comecaComMarcador(conteudo.first.$1.texto)) {
    return 0;
  }
  // Referência nas primeiras linhas confirma o cabeçalho, mesmo
  // com o título em caixa normal.
  for (var i = 1; i < conteudo.length - 1 && i <= 3; i++) {
    if (_pareceReferencia(conteudo[i].$2) &&
        conteudo.take(i).every((l) => !_comecaComMarcador(l.$1.texto))) {
      return i + 1;
    }
  }
  var titulo = 0;
  while (titulo < conteudo.length - 1 &&
      titulo < 3 &&
      _pareceTitulo(conteudo[titulo].$2) &&
      !_comecaComMarcador(conteudo[titulo].$1.texto)) {
    titulo++;
  }
  return titulo;
}

/// Transcrição limpa a partir das linhas do OCR: só o texto do
/// canto, como um poema — título e referência como cabeçalho,
/// versos e estrofes separados, sem acordes, sem indicações
/// S./A. e sem número de página, na ordem das colunas e com as
/// quebras de linha da ficha preservadas como versos (só palavra
/// hifenizada no fim da linha é rejuntada). Nada é inventado:
/// só sai o que é acorde/indicação/página.
String limparTranscricaoFicha(
  List<LinhaFichaOcr> linhasOcr, {
  double? divisoriaColunas,
}) {
  final divisoria = (divisoriaColunas ?? 0.5).clamp(0.35, 0.65);
  final semPagina = <LinhaFichaOcr>[];
  for (var i = 0; i < linhasOcr.length; i++) {
    final linha = linhasOcr[i];
    if (_ehNumeroPagina(
      linha,
      nasPontas: i == 0 || i == linhasOcr.length - 1,
    )) {
      continue;
    }
    semPagina.add(linha);
  }
  final ordenadas = ordenarLinhasFicha(semPagina, divisoriaColunas: divisoria);

  final alturas = [
    for (final l in ordenadas)
      if (l.caixa != null) l.caixa!.height,
  ]..sort();
  final alturaLinha = alturas.isEmpty ? null : alturas[alturas.length ~/ 2];

  final cabecalho = _linhasCabecalho(ordenadas);

  // Espaçamento típico entre versos da mesma coluna: é contra ele
  // que um salto de estrofe se mede, porque o acorde acima de
  // cada verso já afasta as linhas na ficha.
  final conteudoComCaixa = <LinhaFichaOcr>[];
  for (final bruta in ordenadas) {
    if (bruta.caixa != null && limparLinhaFicha(bruta.texto) != null) {
      conteudoComCaixa.add(bruta);
    }
  }
  final espacamentos = <double>[];
  for (var i = cabecalho + 1; i < conteudoComCaixa.length; i++) {
    final anterior = conteudoComCaixa[i - 1].caixa!;
    final atual = conteudoComCaixa[i].caixa!;
    final mesmaColuna =
        (anterior.center.dx < divisoria) == (atual.center.dx < divisoria);
    final passo = atual.top - anterior.top;
    if (mesmaColuna && passo > 0 && passo < 0.2) espacamentos.add(passo);
  }
  espacamentos.sort();
  // Percentil alto, não a mediana: verso sem acorde acima fica
  // mais perto do anterior, e é o espaçamento com acorde que
  // representa o passo normal entre versos.
  final espacamentoTipico = espacamentos.isEmpty
      ? null
      : espacamentos[((espacamentos.length - 1) * 0.85).floor()];
  final saida = <String>[];
  LinhaFichaOcr? anteriorBruta;
  String? anteriorLimpa;
  var indiceConteudo = 0;
  var estrofePendente = false;
  for (final bruta in ordenadas) {
    final limpa = limparLinhaFicha(bruta.texto);
    if (limpa == null) {
      // Indicação sozinha numa linha: a estrofe nova vem a seguir.
      if (_comecaComMarcador(bruta.texto) && saida.isNotEmpty) {
        estrofePendente = true;
      }
      continue;
    }
    final novaEstrofe = estrofePendente || _comecaComMarcador(bruta.texto);
    estrofePendente = false;
    final primeiroVerso = cabecalho > 0 && indiceConteudo == cabecalho;
    if (anteriorLimpa == null) {
      saida.add(limpa);
    } else {
      final trocaColuna =
          anteriorBruta?.caixa != null &&
          bruta.caixa != null &&
          anteriorBruta!.caixa!.center.dx < divisoria &&
          bruta.caixa!.center.dx >= divisoria &&
          bruta.caixa!.top < anteriorBruta.caixa!.top;
      final salto =
          anteriorBruta?.caixa != null &&
          bruta.caixa != null &&
          !trocaColuna &&
          (espacamentoTipico != null
              ? bruta.caixa!.top - anteriorBruta!.caixa!.top >
                    espacamentoTipico * 1.45
              : alturaLinha != null &&
                    bruta.caixa!.top - anteriorBruta!.caixa!.bottom >
                        alturaLinha * 2.2);
      // A indicação saiu do texto, mas a estrofe nova continua
      // separada por linha em branco, como num poema.
      final novoMarcador =
          novaEstrofe && indiceConteudo > cabecalho && saida.isNotEmpty;
      // Verso é a linha da ficha: quebra preservada. Só a
      // palavra hifenizada no fim da linha se rejunta.
      final quebradaHifen = anteriorLimpa.endsWith('-');
      final podeRejuntar = !trocaColuna && !novaEstrofe && !primeiroVerso;
      if (quebradaHifen && podeRejuntar) {
        final ultimo = saida[saida.length - 1];
        saida[saida.length - 1] =
            '${ultimo.substring(0, ultimo.length - 1)}$limpa';
      } else {
        if (trocaColuna || salto || novoMarcador || primeiroVerso) {
          saida.add('');
        }
        saida.add(limpa);
      }
    }
    // Indicação solta no fim da linha anuncia a próxima estrofe.
    if (RegExp(r'\s[SA][\.:;]\s*$').hasMatch(bruta.texto.trim())) {
      estrofePendente = true;
    }
    indiceConteudo++;
    anteriorBruta = bruta;
    anteriorLimpa = saida.last.split('\n').last;
  }
  return saida.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

/// Isola o vermelho da ficha (título e notas) como tinta preta
/// sobre branco, para o OCR ler os acordes que a leitura dos
/// versos apaga. Vermelhidade `R - max(G,B) > 16`, dilatada 1px
/// para o traço fino do acorde não quebrar na ampliação.
img.Image isolarVermelhoImagem(img.Image imagem) {
  final saida = img.Image(width: imagem.width, height: imagem.height);
  img.fill(saida, color: img.ColorRgb8(255, 255, 255));
  final limiar = _limiarVermelhidadeAdaptativo(imagem, 16);
  if (limiar == null) return saida;
  for (var y = 0; y < imagem.height; y++) {
    for (var x = 0; x < imagem.width; x++) {
      final p = imagem.getPixel(x, y);
      if (p.r - math.max(p.g, p.b) <= limiar) continue;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final nx = x + dx;
          final ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= imagem.width || ny >= imagem.height) {
            continue;
          }
          saida.setPixelRgb(nx, ny, 10, 10, 10);
        }
      }
    }
  }
  return saida;
}

/// Prepara as regiões das duas leituras fora da thread da tela:
/// sem vermelho (título, referência e versos) e só vermelho
/// (notas), recortadas por cabeçalho + coluna esquerda + coluna
/// direita quando a divisória e o fim do cabeçalho são medidos
/// com confiança — OCR por coluna, sem partir o título e sem a
/// ordem de leitura depender do ML Kit. Cada região é ampliada
/// até 2× com teto de memória. Devolve (PNGs sem vermelho, PNGs
/// só vermelho, regiões achatadas [l,t,w,h,...] em frações,
/// tamanhos achatados [w,h,...] de cada PNG, divisória,
/// nitidez, brilho) — nitidez/brilho medidos na imagem tratada
/// para a clareza usar a condição real da captura.
(
  List<Uint8List>,
  List<Uint8List>,
  List<double>,
  List<int>,
  double?,
  double,
  double,
)
_prepararAnaliseFicha((Uint8List, bool) entrada) {
  final (bytes, regiaoUnica) = entrada;
  final imagem = img.decodeImage(bytes);
  if (imagem == null) {
    return (const [], const [], const [], const [], null, 0, 0);
  }
  final semVermelho = removerAcordesImagem(
    imagem,
    limiarVermelhidade: 16,
    dilatacao: 1,
  );
  final soVermelho = isolarVermelhoImagem(imagem);
  // Captura aproximada de uma região só: NÃO redividir o recorte
  // em cabeçalho+colunas como se fosse a ficha inteira — era isso
  // que misturava versos das duas colunas no título e uma coluna
  // na outra. O recorte é lido como região única, com caixas
  // locais 0..1 do próprio recorte.
  final divisoria = regiaoUnica ? null : detectarDivisoriaColunas(semVermelho);
  final fimCabecalho = divisoria == null
      ? null
      : detectarFimCabecalho(semVermelho);
  final regioes = <(double, double, double, double)>[
    if (!regiaoUnica && divisoria != null && fimCabecalho != null) ...[
      (0, 0, 1, fimCabecalho),
      (0, fimCabecalho, divisoria, 1 - fimCabecalho),
      (divisoria, fimCabecalho, 1 - divisoria, 1 - fimCabecalho),
    ] else
      (0, 0, 1, 1),
  ];
  List<Uint8List> recortar(img.Image fonte) {
    final pngs = <Uint8List>[];
    for (final (left, top, width, height) in regioes) {
      final x = (left * fonte.width).round();
      final y = (top * fonte.height).round();
      final recorte = img.copyCrop(
        fonte,
        x: x,
        y: y,
        width: math.min(
          fonte.width - x,
          math.max(1, (width * fonte.width).round()),
        ),
        height: math.min(
          fonte.height - y,
          math.max(1, (height * fonte.height).round()),
        ),
      );
      pngs.add(Uint8List.fromList(img.encodePng(ampliarParaOcr(recorte))));
    }
    return pngs;
  }

  final pngsSem = recortar(semVermelho);
  final pngsVermelho = recortar(soVermelho);
  final fracoes = <double>[];
  final tamanhos = <int>[];
  for (var r = 0; r < regioes.length; r++) {
    final (left, top, width, height) = regioes[r];
    fracoes.addAll([left, top, width, height]);
    // Tamanho do PNG ampliado sem decodificar o PNG de volta:
    // mesma conta de ampliarParaOcr sobre o recorte.
    final recorteLargura = math.min(
      imagem.width - (left * imagem.width).round(),
      math.max(1, (width * imagem.width).round()),
    );
    final recorteAltura = math.min(
      imagem.height - (top * imagem.height).round(),
      math.max(1, (height * imagem.height).round()),
    );
    final maiorLado = math.max(recorteLargura, recorteAltura);
    final escala = math.min(2.0, 2400 / maiorLado);
    if (escala <= 1.05) {
      tamanhos.addAll([recorteLargura, recorteAltura]);
    } else {
      tamanhos.addAll([
        (recorteLargura * escala).round(),
        (recorteAltura * escala).round(),
      ]);
    }
  }
  // Nitidez (RMS do gradiente) e brilho da imagem tratada,
  // amostrados de 2 em 2px: condição real da captura para a
  // clareza, sem custo perceptível no isolate.
  var somaLuz = 0.0;
  var somaGradiente2 = 0.0;
  var amostras = 0;
  for (var y = 2; y < imagem.height; y += 2) {
    for (var x = 2; x < imagem.width; x += 2) {
      final v = _lum(imagem.getPixel(x, y));
      somaLuz += v;
      final gx = v - _lum(imagem.getPixel(x - 2, y));
      final gy = v - _lum(imagem.getPixel(x, y - 2));
      somaGradiente2 += gx * gx + gy * gy;
      amostras++;
    }
  }
  final rms = amostras == 0 ? 0.0 : math.sqrt(somaGradiente2 / (2 * amostras));
  final nitidez = ((rms - 4) / 30).clamp(0.0, 1.0);
  final brilho = amostras == 0 ? 0.0 : somaLuz / amostras / 255;
  return (pngsSem, pngsVermelho, fracoes, tamanhos, divisoria, nitidez, brilho);
}

/// OCR de um conjunto de regiões: linhas (para a transcrição) e
/// elementos/palavras com caixa e confiança (para a ficha
/// digital e a posição das notas).
Future<(List<LinhaFichaOcr>, List<ElementoVisualFicha>)> _ocrRegioes(
  TextRecognizer reconhecedor,
  List<Uint8List> pngs,
  List<double> fracoes,
  List<int> tamanhos, {
  required bool vermelho,
  required String rotulo,
}) async {
  final linhas = <LinhaFichaOcr>[];
  final elementos = <ElementoVisualFicha>[];
  Rect caixaNaFicha(Rect b, int r) {
    final left = fracoes[r * 4];
    final top = fracoes[r * 4 + 1];
    final width = fracoes[r * 4 + 2];
    final height = fracoes[r * 4 + 3];
    final pngLargura = tamanhos[r * 2];
    final pngAltura = tamanhos[r * 2 + 1];
    return Rect.fromLTRB(
      (left + b.left / pngLargura * width).clamp(0.0, 1.0),
      (top + b.top / pngAltura * height).clamp(0.0, 1.0),
      (left + b.right / pngLargura * width).clamp(0.0, 1.0),
      (top + b.bottom / pngAltura * height).clamp(0.0, 1.0),
    );
  }

  for (var r = 0; r < pngs.length; r++) {
    final temporario = File(
      '${Directory.systemTemp.path}/shema_ocr_${rotulo}_$r.png',
    );
    try {
      await temporario.writeAsBytes(pngs[r], flush: true);
      final resultado = await reconhecedor.processImage(
        InputImage.fromFilePath(temporario.path),
      );
      for (final bloco in resultado.blocks) {
        for (final linha in bloco.lines) {
          if (linha.text.trim().isEmpty) continue;
          linhas.add(
            LinhaFichaOcr(
              linha.text.trim(),
              caixa: caixaNaFicha(linha.boundingBox, r),
              confianca: linha.confidence,
            ),
          );
          if (linha.elements.isEmpty) {
            elementos.add(
              ElementoVisualFicha(
                linha.text.trim(),
                caixa: caixaNaFicha(linha.boundingBox, r),
                vermelho: vermelho,
                confianca: linha.confidence,
              ),
            );
          } else {
            for (final elemento in linha.elements) {
              if (elemento.text.trim().isEmpty) continue;
              elementos.add(
                ElementoVisualFicha(
                  elemento.text.trim(),
                  caixa: caixaNaFicha(elemento.boundingBox, r),
                  vermelho: vermelho,
                  confianca: elemento.confidence ?? linha.confidence,
                ),
              );
            }
          }
        }
      }
    } finally {
      if (await temporario.exists()) await temporario.delete();
    }
  }
  return (linhas, elementos);
}

/// Resultado da análise visual: a ficha digital redesenhada e a
/// transcrição separada, só com os versos como um poema.
class ResultadoAnaliseFicha {
  const ResultadoAnaliseFicha({
    required this.digital,
    required this.transcricao,
  });
  final FichaDigital digital;
  final String transcricao;
}

/// Análise visual completa da ficha endireitada, no aparelho:
/// leitura sem vermelho (versos) + leitura só do vermelho
/// (notas nas posições) viram a ficha digital estruturada; a
/// transcrição-poema sai da leitura dos versos, sem notas e sem
/// S./A. Continua revisável na tela — OCR erra, quem confere é ele.
Future<ResultadoAnaliseFicha> analisarFichaDigitalBytes(
  Uint8List imagemTratada, {
  String tituloFallback = '',
}) async {
  final (pngsSem, pngsVermelho, fracoes, tamanhos, divisoria, _, _) =
      await compute(_prepararAnaliseFicha, (imagemTratada, false));
  final reconhecedor = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    if (pngsSem.isEmpty) {
      throw const FormatException('imagem ilegível');
    }
    final (linhas, elementosPretos) = await _ocrRegioes(
      reconhecedor,
      pngsSem,
      fracoes,
      tamanhos,
      vermelho: false,
      rotulo: 'versos',
    );
    final (_, elementosVermelhos) = await _ocrRegioes(
      reconhecedor,
      pngsVermelho,
      fracoes,
      tamanhos,
      vermelho: true,
      rotulo: 'notas',
    );
    final transcricao = limparTranscricaoFicha(
      linhas,
      divisoriaColunas: divisoria,
    );
    var digital = analisarElementosFichaDigital(
      [...elementosPretos, ...elementosVermelhos],
      divisoria: divisoria,
      tituloFallback: tituloFallback,
    );
    if (digital.vazia && transcricao.isNotEmpty) {
      digital = fichaDigitalDaTranscricao(
        transcricao,
        tituloFallback: tituloFallback,
      );
    }
    return ResultadoAnaliseFicha(digital: digital, transcricao: transcricao);
  } finally {
    await reconhecedor.close();
  }
}

/// Transcrição no aparelho, ML Kit latino, já limpa: só os
/// versos como um poema, sem notas e sem S./A.
Future<String> transcreverFicha(String caminhoImagem) async {
  final bytes = await File(caminhoImagem).readAsBytes();
  final resultado = await analisarFichaDigitalBytes(bytes);
  return resultado.transcricao;
}

// ---------------------------------------------------------------------------
// Escaneamento guiado: coleta por região, fusão e conferência
// ---------------------------------------------------------------------------

/// Leitura bruta de uma captura: linhas e elementos com caixa na
/// ficha e confiança, mais a geometria medida (divisória e fim
/// do cabeçalho) quando a captura é a ficha inteira.
class LeituraCapturaFicha {
  const LeituraCapturaFicha({
    required this.linhas,
    required this.elementos,
    this.divisoria,
    this.fimCabecalho,
    this.nitidez,
    this.brilho,
  });
  final List<LinhaFichaOcr> linhas;
  final List<ElementoVisualFicha> elementos;
  final double? divisoria;
  final double? fimCabecalho;

  /// Nitidez e brilho medidos na imagem tratada (0..1): é o que
  /// alimenta a clareza com a condição real da captura, em vez
  /// do neutro fixo que segurava a pontuação para baixo.
  final double? nitidez;
  final double? brilho;
}

/// Lê uma imagem já tratada nas duas versões: sem vermelho
/// (versos) e só vermelho (notas). Ficha inteira é lida por
/// região quando a geometria é medida, com caixas na ficha.
/// Captura aproximada ([regiaoUnica]) é lida como região única,
/// com caixas LOCAIS do recorte — quem chama valida se o recorte
/// contém só aquela região antes de mapear e registrar o voto.
Future<LeituraCapturaFicha> lerCapturaFicha(
  Uint8List imagemTratada, {
  bool regiaoUnica = false,
}) async {
  final (pngsSem, pngsVermelho, fracoes, tamanhos, divisoria, nitidez, brilho) =
      await compute(_prepararAnaliseFicha, (imagemTratada, regiaoUnica));
  if (pngsSem.isEmpty) throw const FormatException('imagem ilegível');
  final reconhecedor = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final (linhas, pretos) = await _ocrRegioes(
      reconhecedor,
      pngsSem,
      fracoes,
      tamanhos,
      vermelho: false,
      rotulo: 'versos',
    );
    final (_, vermelhos) = await _ocrRegioes(
      reconhecedor,
      pngsVermelho,
      fracoes,
      tamanhos,
      vermelho: true,
      rotulo: 'notas',
    );
    return LeituraCapturaFicha(
      linhas: linhas,
      elementos: [...pretos, ...vermelhos],
      divisoria: divisoria,
      fimCabecalho: fracoes.length >= 12 ? fracoes[3] : null,
      nitidez: nitidez,
      brilho: brilho,
    );
  } finally {
    await reconhecedor.close();
  }
}

/// Confiança quando o ML Kit não informa: neutra. Tratar
/// ausência como confiança baixa (0,55) fazia a clareza exigir
/// concordância quase perfeita entre a ficha inteira e a
/// aproximação — a região nunca clareava e o app pedia
/// repassar para sempre. Quem decide, sem confiança do OCR, é
/// a concordância entre capturas, a cobertura e os tetos de
/// contaminação.
const _confiancaNeutra = 0.70;

RegiaoFicha _regiaoDaEtapa(EtapaGuiada etapa) => switch (etapa) {
  EtapaGuiada.fichaInteira => RegiaoFicha.fichaInteira,
  EtapaGuiada.cabecalho => RegiaoFicha.cabecalho,
  EtapaGuiada.colunaEsquerda => RegiaoFicha.colunaEsquerda,
  EtapaGuiada.colunaDireita => RegiaoFicha.colunaDireita,
};

EtapaGuiada _etapaDaRegiao(RegiaoFicha regiao) => switch (regiao) {
  RegiaoFicha.fichaInteira => EtapaGuiada.fichaInteira,
  RegiaoFicha.cabecalho => EtapaGuiada.cabecalho,
  RegiaoFicha.colunaEsquerda => EtapaGuiada.colunaEsquerda,
  RegiaoFicha.colunaDireita => EtapaGuiada.colunaDireita,
};

/// Recorta a moldura da foto da aproximação, reconstrói e
/// devolve o JPEG tratado — fora da thread da tela. Rodar isto
/// na thread principal congelava a prévia por segundos a cada
/// etapa (decodificar, reconstruir pixel a pixel e codificar
/// uma imagem de ~1 MP em Dart puro).
Uint8List _tratarAproximacaoIsolate((Uint8List, List<double>?) entrada) {
  final (bytesFoto, recorte) = entrada;
  final foto = img.decodeImage(bytesFoto);
  if (foto == null) throw const FormatException('imagem ilegível');
  var orientada = img.bakeOrientation(foto);
  if (recorte != null) {
    const margem = 0.015;
    final esquerda = ((recorte[0] - margem) * orientada.width).round().clamp(
      0,
      orientada.width - 1,
    );
    final topo = ((recorte[1] - margem) * orientada.height).round().clamp(
      0,
      orientada.height - 1,
    );
    final largura = ((recorte[2] + margem * 2) * orientada.width).round().clamp(
      1,
      orientada.width - esquerda,
    );
    final altura = ((recorte[3] + margem * 2) * orientada.height).round().clamp(
      1,
      orientada.height - topo,
    );
    orientada = img.copyCrop(
      orientada,
      x: esquerda,
      y: topo,
      width: largura,
      height: altura,
    );
  }
  final tratada = reconstruirFicha(orientada);
  return Uint8List.fromList(img.encodeJpg(tratada, quality: 92));
}

/// Sessão do escaneamento guiado: ele aproxima a câmera e passa
/// coluna por coluna; a sessão coleta cada captura, funde as
/// leituras por votação, monta a ficha digital progressivamente,
/// confere a estrutura e indica onde falta clareza — pedindo
/// repassar só aquela região. O editor continua como reserva
/// na revisão, não como caminho principal. Tudo no aparelho.
class SessaoEscaneamentoFicha {
  SessaoEscaneamentoFicha({required this.tituloFallback, this.lerCaptura});

  final String tituloFallback;

  /// Só para teste: leitura de captura injetada (sem ML Kit).
  final Future<LeituraCapturaFicha> Function(
    EtapaGuiada etapa,
    Uint8List bytesFoto,
    CantosFicha? cantos,
  )?
  lerCaptura;

  final List<LeituraRegiao> _leituras = [];
  double _divisoria = 0.46;
  double _fimCabecalho = 0.12;
  Uint8List? imagemInteiraTratada;
  FichaDigital? _digitalBase;

  /// Referência da ficha inteira: linhas de cada região como a
  /// primeira captura as viu. É contra ela que uma aproximação
  /// é conferida — linha da outra coluna ou verso no título
  /// denuncia contaminação antes de o voto entrar na fusão.
  final Map<RegiaoFicha, List<String>> _referencia = {};

  /// Quantas linhas cada região tem na ficha inteira: cobertura
  /// e excesso da clareza se medem contra a ficha real, não
  /// contra um palpite fixo.
  final Map<RegiaoFicha, int> _esperadas = {};

  List<LeituraRegiao> get leituras => List.unmodifiable(_leituras);

  /// Registro interno de diagnóstico da sessão: etapa, linhas
  /// lidas, decisão e componentes da clareza — sem nenhum
  /// texto da ficha. É o que permite entender, no próximo
  /// relato do aparelho, se o problema foi captura, validação
  /// ou clareza, em vez de chutar limiares.
  final List<String> _diagnostico = [];
  List<String> get diagnostico => List.unmodifiable(_diagnostico);

  void _registrarDiagnostico(String linha) {
    _diagnostico.add(linha);
    if (kDebugMode) debugPrint('[escaneamento] $linha');
  }

  Map<RegiaoFicha, ClarezaRegiao> get clarezas =>
      avaliarClarezas(_leituras, linhasEsperadas: _esperadas);
  ConferenciaFicha get conferencia => conferirDeLeituras(_leituras);

  Rect _fracaoRegiao(RegiaoFicha regiao) => switch (regiao) {
    RegiaoFicha.cabecalho => Rect.fromLTWH(0, 0, 1, _fimCabecalho),
    RegiaoFicha.colunaEsquerda => Rect.fromLTWH(
      0,
      _fimCabecalho,
      _divisoria,
      1 - _fimCabecalho,
    ),
    RegiaoFicha.colunaDireita => Rect.fromLTWH(
      _divisoria,
      _fimCabecalho,
      1 - _divisoria,
      1 - _fimCabecalho,
    ),
    RegiaoFicha.fichaInteira => const Rect.fromLTWH(0, 0, 1, 1),
  };

  CaixaNormalizada? _caixa(Rect? caixa) => caixa == null
      ? null
      : CaixaNormalizada(
          esquerda: caixa.left,
          topo: caixa.top,
          direita: caixa.right,
          base: caixa.bottom,
        );

  /// Converte uma leitura bruta em votos por região. Na ficha
  /// inteira, as linhas são repartidas pela geometria medida —
  /// já é o primeiro voto de cada região e a referência contra
  /// a qual as aproximações são conferidas. Na aproximação, a
  /// leitura já foi validada como sendo só daquela região e as
  /// caixas já vêm mapeadas para o lugar dela na ficha.
  /// Geometria global só a ficha inteira atualiza: divisória
  /// detectada dentro de um close-up não desloca o resto.
  void _registrar(EtapaGuiada etapa, LeituraCapturaFicha leitura) {
    if (etapa == EtapaGuiada.fichaInteira) {
      if (leitura.divisoria != null) _divisoria = leitura.divisoria!;
      if (leitura.fimCabecalho != null && leitura.fimCabecalho! > 0) {
        _fimCabecalho = leitura.fimCabecalho!;
      }
    }
    RegiaoFicha regiaoDaCaixa(Rect? caixa) {
      if (etapa != EtapaGuiada.fichaInteira) return _regiaoDaEtapa(etapa);
      if (caixa == null) return RegiaoFicha.colunaEsquerda;
      if (caixa.center.dy < _fimCabecalho) return RegiaoFicha.cabecalho;
      return caixa.center.dx < _divisoria
          ? RegiaoFicha.colunaEsquerda
          : RegiaoFicha.colunaDireita;
    }

    final agora = DateTime.now();
    for (final regiao in [
      RegiaoFicha.cabecalho,
      RegiaoFicha.colunaEsquerda,
      RegiaoFicha.colunaDireita,
    ]) {
      if (etapa != EtapaGuiada.fichaInteira &&
          regiao != _regiaoDaEtapa(etapa)) {
        continue;
      }
      final linhas = <LinhaLeitura>[];
      final acordes = <AcordeLeitura>[];
      for (final linha in leitura.linhas) {
        if (regiaoDaCaixa(linha.caixa) != regiao) continue;
        linhas.add(
          LinhaLeitura(
            linha.texto,
            confianca: linha.confianca ?? _confiancaNeutra,
            caixa: _caixa(linha.caixa),
          ),
        );
      }
      // Título vermelho vem palavra a palavra do OCR: agrupar
      // por altura numa linha só antes de votar, senão cada
      // palavra vira uma "linha" do cabeçalho e fragmenta a
      // fusão (a linha preta cheia do título casa com a
      // agrupada e as duas viram um voto só).
      final palavrasTitulo = <ElementoVisualFicha>[];
      for (final elemento in leitura.elementos) {
        if (!elemento.vermelho) continue;
        if (regiaoDaCaixa(elemento.caixa) != regiao) continue;
        if (regiao == RegiaoFicha.cabecalho &&
            !ehTokenAcordeDigital(elemento.texto, exigirSufixo: true)) {
          palavrasTitulo.add(elemento);
        } else if (ehTokenAcordeDigital(elemento.texto)) {
          acordes.add(
            AcordeLeitura(
              normalizarAcorde(elemento.texto),
              confianca: elemento.confianca ?? _confiancaNeutra,
              caixa: _caixa(elemento.caixa),
            ),
          );
        }
      }
      if (palavrasTitulo.isNotEmpty) {
        palavrasTitulo.sort((a, b) {
          final porY = (a.caixa?.center.dy ?? 0).compareTo(
            b.caixa?.center.dy ?? 0,
          );
          return porY != 0
              ? porY
              : (a.caixa?.left ?? 0).compareTo(b.caixa?.left ?? 0);
        });
        var grupo = <ElementoVisualFicha>[palavrasTitulo.first];
        void fecharGrupo() {
          if (grupo.isEmpty) return;
          final ordenado = [
            ...grupo,
          ]..sort((a, b) => (a.caixa?.left ?? 0).compareTo(b.caixa?.left ?? 0));
          Rect? uniao;
          for (final e in ordenado) {
            if (e.caixa != null) {
              uniao = uniao == null ? e.caixa : uniao.expandToInclude(e.caixa!);
            }
          }
          linhas.add(
            LinhaLeitura(
              ordenado.map((e) => e.texto.trim()).join(' '),
              confianca: ordenado
                  .map((e) => e.confianca ?? _confiancaNeutra)
                  .reduce(math.max),
              caixa: _caixa(uniao),
              vermelho: true,
            ),
          );
          grupo = [];
        }

        for (final palavra in palavrasTitulo.skip(1)) {
          final yGrupo = grupo.first.caixa?.center.dy ?? 0;
          final yPalavra = palavra.caixa?.center.dy ?? 0;
          if ((yPalavra - yGrupo).abs() > 0.025) fecharGrupo();
          grupo.add(palavra);
        }
        fecharGrupo();
      }
      if (linhas.isEmpty && acordes.isEmpty) continue;
      if (etapa == EtapaGuiada.fichaInteira) {
        _referencia[regiao] = [for (final l in linhas) l.texto];
        final uteis = linhas
            .where((l) => limparLinhaFicha(l.texto) != null)
            .length;
        _esperadas[regiao] = regiao == RegiaoFicha.cabecalho
            ? 2
            : (uteis < 6 ? 6 : uteis);
      }
      _leituras.add(
        LeituraRegiao(
          regiao: regiao,
          linhas: linhas,
          acordes: acordes,
          aproximacao: etapa != EtapaGuiada.fichaInteira,
          nitidez: leitura.nitidez,
          brilho: leitura.brilho,
          timestamp: agora,
        ),
      );
    }
  }

  bool _pareceVerso(String texto) {
    final limpo = texto.trim();
    if (RegExp(r'^[a-zà-ú]').hasMatch(limpo)) return true;
    if (limpo.length <= 45) return false;
    final minusculas = RegExp(r'[a-zà-ú]').allMatches(limpo).length;
    final maiusculas = RegExp(r'[A-ZÀ-Ú]').allMatches(limpo).length;
    return minusculas > maiusculas * 2;
  }

  bool _semelhanteAAlguma(String texto, List<String> referencia) =>
      referencia.any((r) => semelhancaTextos(texto, r) >= 0.72);

  /// Portão de contaminação da aproximação, com as caixas ainda
  /// LOCAIS do recorte: devolve a instrução para repassar quando
  /// o recorte contém mais que a região pedida, ou `null` quando
  /// ele é só daquela região. Captura rejeitada NÃO vota — era o
  /// voto contaminado, acumulado a cada repasse, que montava o
  /// título com versos e misturava as colunas no aparelho real.
  String? _validarCapturaRegiao(
    EtapaGuiada etapa,
    LeituraCapturaFicha leitura,
  ) {
    final regiao = _regiaoDaEtapa(etapa);
    final conteudo = [
      for (final linha in leitura.linhas)
        if (limparLinhaFicha(linha.texto) != null) linha,
    ];
    if (conteudo.isEmpty) return 'Não li texto aqui. ${etapa.instrucao}';
    final fragmentos = conteudo
        .where((l) => RegExp(r'[A-Za-zÀ-ú]').allMatches(l.texto).length < 3)
        .length;
    if (fragmentos / conteudo.length > 0.3) {
      return 'Texto quebrado aqui. Passe de novo devagar';
    }

    if (regiao == RegiaoFicha.cabecalho) {
      const recado = 'Aproxime só do título, sem os versos';
      // Título (às vezes em 2 linhas) + referência + número da
      // página é cabeçalho legítimo; página não é verso.
      final semPagina = conteudo
          .where((l) => !RegExp(r'^\d{1,3}$').hasMatch(l.texto.trim()))
          .length;
      if (semPagina > 4) return recado;
      if (leitura.linhas.any((l) => _comecaComMarcador(l.texto))) {
        return recado;
      }
      final versos = conteudo.where((l) => _pareceVerso(l.texto)).length;
      if (versos >= 2) return recado;
      final versosConhecidos = [
        ...?_referencia[RegiaoFicha.colunaEsquerda],
        ...?_referencia[RegiaoFicha.colunaDireita],
      ];
      final contaminadas = conteudo.where(
        (l) =>
            !_pareceTitulo(l.texto) &&
            !_pareceReferencia(l.texto) &&
            _semelhanteAAlguma(l.texto, versosConhecidos),
      );
      if (contaminadas.isNotEmpty) return recado;
      final temTitulo =
          conteudo.any(
            (l) => _pareceTitulo(l.texto) || _pareceReferencia(l.texto),
          ) ||
          leitura.elementos.any(
            (e) =>
                e.vermelho &&
                !ehTokenAcordeDigital(e.texto, exigirSufixo: true),
          );
      if (!temTitulo) return 'Aproxime só do título';
      return null;
    }

    final recado = 'Aproxime mais: só a ${regiao.rotulo}';
    // Duas colunas dentro do recorte: centros de linha dos dois
    // lados. Numa coluna só aproximada, as linhas enchem a
    // largura e os centros ficam no meio.
    final centros = [
      for (final l in conteudo)
        if (l.caixa != null) l.caixa!.center.dx,
    ];
    final aEsquerda = centros.where((c) => c < 0.42).length;
    final aDireita = centros.where((c) => c > 0.58).length;
    if (aEsquerda >= 3 && aDireita >= 3) return recado;
    // Título + referência dentro da coluna: é a ficha inteira
    // (ou o topo dela) no quadro, não a coluna aproximada.
    final temTituloCentrado = conteudo.any(
      (l) =>
          _pareceTitulo(l.texto) &&
          l.caixa != null &&
          (l.caixa!.center.dx - 0.5).abs() < 0.18,
    );
    final temReferencia = conteudo.any((l) => _pareceReferencia(l.texto));
    if (temTituloCentrado && temReferencia) return recado;
    // Linhas que a ficha inteira viu na OUTRA coluna (e não
    // nesta — refrão repetido nas duas não conta).
    final outra = regiao == RegiaoFicha.colunaEsquerda
        ? RegiaoFicha.colunaDireita
        : RegiaoFicha.colunaEsquerda;
    final referenciaOutra = _referencia[outra] ?? const <String>[];
    final referenciaPropria = _referencia[regiao] ?? const <String>[];
    if (referenciaOutra.isNotEmpty) {
      final contaminadas = conteudo
          .where(
            (l) =>
                _semelhanteAAlguma(l.texto, referenciaOutra) &&
                !_semelhanteAAlguma(l.texto, referenciaPropria),
          )
          .length;
      if (contaminadas >= 2 && contaminadas / conteudo.length > 0.2) {
        return recado;
      }
    }
    final esperadas = _esperadas[regiao];
    if (esperadas != null && conteudo.length > esperadas * 1.5 + 2) {
      return 'Apareceu texto demais. $recado';
    }
    // Coluna cortada: linhas só num pedaço do recorte.
    final tops = [
      for (final l in conteudo)
        if (l.caixa != null) l.caixa!.top,
    ];
    final bases = [
      for (final l in conteudo)
        if (l.caixa != null) l.caixa!.bottom,
    ];
    if (tops.length >= 4) {
      final alcance = bases.reduce(math.max) - tops.reduce(math.min);
      if (alcance < 0.28) {
        return 'Enquadra a ${regiao.rotulo} inteira, de cima a baixo';
      }
    }
    return null;
  }

  /// Ficha inteira precisa mostrar as duas colunas para virar
  /// referência; sem isso, repassa a ficha inteira em vez de
  /// avançar com geometria inventada.
  String? _validarFichaInteira(LeituraCapturaFicha leitura) {
    final divisoria = leitura.divisoria ?? _divisoria;
    final fimCabecalho = leitura.fimCabecalho ?? _fimCabecalho;
    var esquerda = 0;
    var direita = 0;
    for (final linha in leitura.linhas) {
      if (limparLinhaFicha(linha.texto) == null) continue;
      final caixa = linha.caixa;
      if (caixa == null || caixa.center.dy < fimCabecalho) continue;
      if (caixa.center.dx < divisoria) {
        esquerda++;
      } else {
        direita++;
      }
    }
    if (esquerda < 3 || direita < 3) {
      return 'Enquadra a ficha inteira, com as duas colunas';
    }
    return null;
  }

  /// Caixas locais do recorte validado -> lugar da região na
  /// ficha, para a fusão ordenar e ancorar notas.
  LeituraCapturaFicha _mapearParaFicha(
    EtapaGuiada etapa,
    LeituraCapturaFicha leitura,
  ) {
    final fracao = _fracaoRegiao(_regiaoDaEtapa(etapa));
    Rect? mapear(Rect? caixa) => caixa == null
        ? null
        : Rect.fromLTRB(
            fracao.left + caixa.left * fracao.width,
            fracao.top + caixa.top * fracao.height,
            fracao.left + caixa.right * fracao.width,
            fracao.top + caixa.bottom * fracao.height,
          );
    return LeituraCapturaFicha(
      nitidez: leitura.nitidez,
      brilho: leitura.brilho,
      linhas: [
        for (final l in leitura.linhas)
          LinhaFichaOcr(
            l.texto,
            caixa: mapear(l.caixa),
            confianca: l.confianca,
          ),
      ],
      elementos: [
        for (final e in leitura.elementos)
          ElementoVisualFicha(
            e.texto,
            caixa: mapear(e.caixa),
            vermelho: e.vermelho,
            confianca: e.confianca,
          ),
      ],
    );
  }

  /// Ficha digital montada do que já foi coletado, fundindo as
  /// leituras: é a montagem progressiva mostrada na câmera e o
  /// resultado final da sessão.
  ///
  /// A ORIGEM de cada linha manda: cabeçalho fundido só fornece
  /// título/referência/página, coluna esquerda só entra na
  /// esquerda, direita só na direita. Antes, tudo era jogado
  /// num bolo e redividido pela posição presumida das caixas —
  /// foi assim que verso virou título e coluna contaminou
  /// coluna no aparelho real. Aqui as caixas são sintéticas,
  /// dentro da região de origem, só para o montador de blocos
  /// ordenar versos, indicações e notas.
  FichaDigital montarDigital() {
    final fusoes = fundirLeituras(_leituras);
    final elementos = <ElementoVisualFicha>[];

    // Cabeçalho: um título, uma referência, uma página. Linha
    // de cabeçalho que não é nenhum dos três não vira verso.
    final cabecalho = fusoes[RegiaoFicha.cabecalho];
    String? titulo;
    String? referencia;
    String? pagina;
    if (cabecalho != null) {
      final candidatos = [
        for (final linha in cabecalho.linhas)
          if (_pareceTitulo(linha.texto) ||
              linha.vermelho ||
              semelhancaTextos(linha.texto, tituloFallback) >= 0.6)
            linha,
      ]..sort((a, b) => b.confiancaFundida.compareTo(a.confiancaFundida));
      if (candidatos.isNotEmpty) {
        final lido = candidatos.first.texto.trim();
        // O nome do canto é conhecido do catálogo: título lido
        // PARECIDO com ele é o mesmo título com garatuja do OCR
        // (no aparelho saiu colado, sem espaço) e a grafia
        // certa do catálogo entra no lugar. Título bem
        // diferente fica como lido — ficha de outro canto ele
        // percebe na revisão, em vez de o app disfarçar.
        titulo = semelhancaTextos(lido, tituloFallback) >= 0.70
            ? tituloFallback.toUpperCase()
            : lido;
      }
      for (final linha in cabecalho.linhas) {
        if (referencia == null && _pareceReferencia(linha.texto)) {
          referencia = linha.texto.trim();
        }
        if (pagina == null &&
            RegExp(r'^\d{1,3}$').hasMatch(linha.texto.trim())) {
          pagina = linha.texto.trim();
        }
      }
    }
    elementos.add(
      ElementoVisualFicha(
        titulo ?? tituloFallback.toUpperCase(),
        caixa: const Rect.fromLTWH(0.25, 0.03, 0.5, 0.035),
        vermelho: true,
      ),
    );
    if (referencia != null) {
      elementos.add(
        ElementoVisualFicha(
          referencia,
          caixa: const Rect.fromLTWH(0.35, 0.075, 0.3, 0.025),
        ),
      );
    }
    if (pagina != null) {
      elementos.add(
        ElementoVisualFicha(
          pagina,
          caixa: const Rect.fromLTWH(0.92, 0.03, 0.05, 0.03),
        ),
      );
    }

    // Colunas: versos na ordem fundida, com respiro antes de
    // indicação nova; notas ancoradas na linha mais próxima.
    final colunas = [
      (RegiaoFicha.colunaEsquerda, 0.04, _divisoria - 0.03),
      (RegiaoFicha.colunaDireita, _divisoria + 0.03, 0.96),
    ];
    var maiorColuna = 0;
    for (final (regiao, _, _) in colunas) {
      maiorColuna = math.max(maiorColuna, fusoes[regiao]?.linhas.length ?? 0);
    }
    final passo = maiorColuna == 0 ? 0.04 : math.min(0.042, 0.78 / maiorColuna);
    for (final (regiao, x0, x1) in colunas) {
      final fusao = fusoes[regiao];
      if (fusao == null) continue;
      final largura = x1 - x0;
      final topos = <double>[];
      var y = 0.16;
      for (final linha in fusao.linhas) {
        if (_comecaComMarcador(linha.texto) && topos.isNotEmpty) {
          y += passo * 0.7;
        }
        topos.add(y);
        elementos.add(
          ElementoVisualFicha(
            linha.texto,
            caixa: Rect.fromLTWH(x0, y, largura * 0.94, passo * 0.62),
            vermelho: linha.vermelho,
            confianca: linha.confiancaFundida,
          ),
        );
        y += passo;
      }
      for (final acorde in fusao.acordes) {
        if (topos.isEmpty) continue;
        var indice = 0;
        final centroAcorde = acorde.caixa?.centroY;
        if (centroAcorde != null) {
          var melhorDistancia = double.infinity;
          for (var i = 0; i < fusao.linhas.length; i++) {
            final centroLinha = fusao.linhas[i].caixa?.centroY;
            if (centroLinha == null) continue;
            final distancia = (centroAcorde - centroLinha).abs();
            if (distancia < melhorDistancia) {
              melhorDistancia = distancia;
              indice = i;
            }
          }
        }
        final fracao = _fracaoRegiao(regiao);
        final posicao =
            acorde.posicao ??
            (acorde.caixa == null
                ? 0.0
                : ((acorde.caixa!.esquerda - fracao.left) / fracao.width).clamp(
                    0.0,
                    0.9,
                  ));
        elementos.add(
          ElementoVisualFicha(
            acorde.texto,
            caixa: Rect.fromLTWH(
              x0 + posicao * largura * 0.94,
              topos[indice] - passo * 0.34,
              largura * 0.12,
              passo * 0.3,
            ),
            vermelho: true,
            confianca: acorde.confiancaFundida,
          ),
        );
      }
    }

    final digital = analisarElementosFichaDigital(
      elementos,
      divisoria: _divisoria,
      tituloFallback: tituloFallback,
    );
    if (!digital.vazia) return digital;
    return _digitalBase ??
        FichaDigital(titulo: tituloFallback.toUpperCase(), colunas: const [[]]);
  }

  /// Transcrição-poema derivada da ficha digital montada por
  /// origem: título e referência como cabeçalho, versos da
  /// esquerda e depois da direita, sem notas e sem S./A.
  String montarTranscricao() => transcricaoDaFichaDigital(montarDigital());

  ResultadoAnaliseFicha resultadoFinal() => ResultadoAnaliseFicha(
    digital: montarDigital(),
    transcricao: montarTranscricao(),
  );

  Map<EtapaGuiada, double> get clarezasPorEtapa => {
    for (final entrada in clarezas.entries)
      _etapaDaRegiao(entrada.key): entrada.value.pontuacao,
  };

  /// Conferência de uma captura da câmera guiada: lê, valida,
  /// registra os votos, funde, monta e decide — só região
  /// CLARA avança; qualquer outra coisa repassa só aquela
  /// região, dizendo o motivo. Captura contaminada ou ilegível
  /// não vota, para o repasse não acumular lixo na fusão.
  /// [recorte] é a fração da foto dentro da moldura da etapa,
  /// calculada pela câmera: fora da moldura não entra no OCR.
  Future<DecisaoEtapa> conferir(
    EtapaGuiada etapa,
    Uint8List bytesFoto,
    CantosFicha? cantos, {
    Rect? recorte,
  }) async {
    final cronometro = Stopwatch()..start();
    DecisaoEtapa rejeitar(String mensagem) {
      _registrarDiagnostico(
        '${etapa.name}: rejeitada em ${cronometro.elapsedMilliseconds}ms '
        '— $mensagem',
      );
      return DecisaoEtapa(
        repetir: true,
        mensagem: mensagem,
        clarezas: clarezasPorEtapa,
        parcial: _leituras.isEmpty ? null : montarDigital(),
      );
    }

    try {
      final LeituraCapturaFicha leitura;
      if (lerCaptura != null) {
        leitura = await lerCaptura!(etapa, bytesFoto, cantos);
      } else if (etapa == EtapaGuiada.fichaInteira) {
        final CantosFicha cantosEfetivos =
            cantos ?? await compute(detectarCantosBytes, bytesFoto);
        final processada = await processarFichaCompletaEmIsolate(
          bytesFoto,
          cantosEfetivos,
        );
        imagemInteiraTratada = processada.imagem;
        leitura = await lerCapturaFicha(processada.imagem);
        _digitalBase = analisarElementosFichaDigital(
          leitura.elementos,
          divisoria: leitura.divisoria,
          tituloFallback: tituloFallback,
        );
      } else {
        // Aproximação: recorta a moldura da foto, reconstrói o
        // recorte (em isolate, para a prévia não congelar) e lê
        // como região única, caixas locais.
        final tratada = await compute(_tratarAproximacaoIsolate, (
          bytesFoto,
          recorte == null
              ? null
              : [recorte.left, recorte.top, recorte.width, recorte.height],
        ));
        leitura = await lerCapturaFicha(tratada, regiaoUnica: true);
      }

      _registrarDiagnostico(
        '${etapa.name}: ${leitura.linhas.length} linhas, '
        '${leitura.elementos.length} elementos, '
        'nitidez ${leitura.nitidez?.toStringAsFixed(2)}, '
        'brilho ${leitura.brilho?.toStringAsFixed(2)}',
      );
      if (etapa == EtapaGuiada.fichaInteira) {
        final problema = _validarFichaInteira(leitura);
        if (problema != null) return rejeitar(problema);
        _registrar(etapa, leitura);
        return DecisaoEtapa(
          repetir: false,
          mensagem: 'Guardei a ficha. Agora aproxime do título',
          clarezas: clarezasPorEtapa,
          parcial: montarDigital(),
        );
      }

      final problema = _validarCapturaRegiao(etapa, leitura);
      if (problema != null) return rejeitar(problema);
      _registrar(etapa, _mapearParaFicha(etapa, leitura));
    } catch (_) {
      return rejeitar('Não li essa parte. ${etapa.instrucao}');
    }
    final clareza = clarezas[_regiaoDaEtapa(etapa)]!;
    _registrarDiagnostico(
      '${etapa.name}: clareza ${clareza.pontuacao.toStringAsFixed(2)} '
      '(${clareza.estado.name}) conf '
      '${clareza.confiancaOcr.toStringAsFixed(2)} conc '
      '${clareza.concordancia.toStringAsFixed(2)} cobertura '
      '${clareza.cobertura.toStringAsFixed(2)} uteis '
      '${clareza.linhasUteis} leituras ${clareza.totalLeituras} '
      'em ${cronometro.elapsedMilliseconds}ms — ${clareza.motivo}',
    );
    final repetir = clareza.estado != EstadoClareza.clara;
    return DecisaoEtapa(
      repetir: repetir,
      mensagem: repetir
          ? clareza.motivo
          : 'Guardei ${etapa.rotulo.toLowerCase()}',
      clarezas: clarezasPorEtapa,
      parcial: montarDigital(),
    );
  }
}

// ---------------------------------------------------------------------------
// Telas: poucos elementos, uma decisão por página
// ---------------------------------------------------------------------------

typedef SeletorFotoFicha = Future<Uint8List?> Function(bool camera);
typedef TranscritorFicha = Future<String> Function(String caminho);

/// Só para teste e print: análise visual injetada.
typedef AnalisadorFicha = Future<ResultadoAnaliseFicha> Function(
  Uint8List imagemTratada,
);

/// Galeria, opção secundária. Fotografar é na câmera do próprio
/// Dabar — nunca no app de câmera do celular.
Future<Uint8List?> _escolherFoto(bool camera) async {
  final escolhida = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 2400,
    imageQuality: 92,
  );
  return escolhida?.readAsBytes();
}

/// Papel da ficha digital na cor do cartão da etapa, clareado
/// para o vermelho das notas manter contraste.
Color _corPapelFicha(CantoCaminho canto) =>
    Color.lerp(Color(corFundoCanto(canto.cor)), Colors.white, 0.55)!;

/// Reconstrói em cima da imagem JÁ tratada/salva e guarda foto +
/// digital + versos juntos. Devolve null se ele disser "agora não".
/// Reconstrói sem guardar: quem chama decide quando salvar.
/// Na revisão antes de salvar, a ficha reconstruída fica só em
/// memória — editar, escanear de novo ou apagar ali não toca a
/// ficha que já está na página do canto.
Future<ResultadoIaFicha> _reconstruirIaSemGuardar({
  required Uint8List imagemTratada,
  ReconstrutorIa? reconstrutorIa,
  void Function(String status)? aoStatus,
}) async {
  final cliente = ClienteIaFicha();
  // Login único na entrada do app: a ficha nunca pede conta.
  // Sem sessão salva, avisa para fechar e abrir o Dabar uma vez.
  if (reconstrutorIa == null && !await cliente.temSessao()) {
    throw const FormatException(
      'A tua conta ainda não entrou. Fecha e abre o Dabar para entrar uma vez.',
    );
  }
  final reconstruir = reconstrutorIa ?? cliente.reconstruir;
  return reconstruir(imagemTratada, aoStatus: aoStatus);
}

Future<FichaGuardada?> _reconstruirComIa({
  required BuildContext context,
  required String nomeCanto,
  required Uint8List imagemTratada,
  Directory? base,
  ReconstrutorIa? reconstrutorIa,
  void Function(String status)? aoStatus,
}) async {
  final resultado = await _reconstruirIaSemGuardar(
    imagemTratada: imagemTratada,
    reconstrutorIa: reconstrutorIa,
    aoStatus: aoStatus,
  );
  final guardada = await guardarFicha(
    nomeCanto,
    imagemTratada,
    resultado.poema,
    base,
    resultado.digital,
  );
  // Sombra em segundo plano: a pessoa já tem a ficha pronta
  // na tela; a medição local não segura ninguém.
  unawaited(
    pastaFichas(base).then(
      (pasta) => medirSombraAoSalvarFicha(
        pasta: pasta,
        slug: slugFicha(nomeCanto),
        imagemTratada: imagemTratada,
        gabarito: resultado.digital,
        origem: 'ia',
      ),
    ),
  );
  return guardada;
}

/// Barra de ferramentas da ficha, só ícones de vidro: corrigir
/// frase, escanear, reconstruir com IA, tom e braçadeira e
/// apagar. Mora na revisão antes de salvar (Cainã, 2026-12-22);
/// na página do canto essas ações vivem nas configurações.
class _BarraFerramentasFicha extends StatelessWidget {
  const _BarraFerramentasFicha({
    required this.aoCorrigir,
    required this.aoEscanear,
    required this.aoReconstruir,
    required this.aoTom,
    required this.aoApagar,
    this.rotuloEscanear = 'Escanear de novo',
  });
  final VoidCallback? aoCorrigir;
  final VoidCallback? aoEscanear;
  final VoidCallback? aoReconstruir;
  final VoidCallback? aoTom;
  final VoidCallback? aoApagar;
  final String rotuloEscanear;

  @override
  Widget build(BuildContext context) {
    Widget ferramenta(
      String rotulo,
      IconData icone,
      Color cor,
      VoidCallback? onTap,
    ) => Expanded(
      child: Center(
        child: Semantics(
          button: true,
          enabled: onTap != null,
          label: rotulo,
          child: Tooltip(
            message: rotulo,
            child: Opacity(
              opacity: onTap == null ? .38 : 1,
              child: Vidro(
                cor: cor,
                raio: BorderRadius.circular(999),
                alphaTopo: .62,
                alphaBase: .52,
                desfoque: 10,
                elevacao: 1.1,
                bordaCor: cor,
                bordaLargura: 1.4,
                padding: EdgeInsets.zero,
                onTap: onTap,
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(icone, size: 27, color: corTextoSobreVidro(cor)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Row(
      children: [
        ferramenta(
          'Corrigir frase',
          Icons.edit_outlined,
          ShemaColors.vinho,
          aoCorrigir,
        ),
        ferramenta(
          rotuloEscanear,
          Icons.document_scanner,
          ShemaColors.oliva,
          aoEscanear,
        ),
        ferramenta(
          'Reconstruir com IA',
          Icons.auto_awesome,
          ShemaColors.dourado,
          aoReconstruir,
        ),
        ferramenta(
          'Tom e braçadeira',
          Icons.music_note,
          ShemaColors.azul,
          aoTom,
        ),
        ferramenta(
          'Apagar ficha',
          Icons.delete_outline,
          ShemaColors.tijolo,
          aoApagar,
        ),
      ],
    );
  }
}

/// Captura uma foto da ficha: câmera do Dabar (com cantos ao
/// vivo) ou seletor injetado em teste/print.
Future<({Uint8List? bytes, CantosFicha? cantos})> _capturarFotoFicha(
  BuildContext context,
  SeletorFotoFicha? seletorFoto,
) async {
  if (seletorFoto == null) {
    final resultado = await Navigator.of(context).push<ResultadoCameraFicha>(
      MaterialPageRoute<ResultadoCameraFicha>(
        builder: (_) => const CameraFichaScreen(),
      ),
    );
    if (resultado?.usarGaleria ?? false) {
      return (bytes: await _escolherFoto(false), cantos: null);
    }
    return (bytes: resultado?.bytesFoto, cantos: resultado?.cantos);
  }
  return (bytes: await seletorFoto(true), cantos: null);
}

/// Modal do tom e da braçadeira, compartilhado pela página do
/// canto (configurações) e pela revisão antes de salvar.
Future<FichaDigital?> _modalTomBracadeira(
  BuildContext context,
  FichaDigital digital,
) async {
  var semitons = digital.semitonsTransposicao;
  var bracadeira = digital.bracadeira;
  // Primeira nota da ficha, para a pessoa ver a troca
  // (ex.: Lá- → Mi-) enquanto ajusta o tom.
  String? primeiraNota;
  for (final coluna in digital.colunas) {
    for (final bloco in coluna) {
      for (final linha in bloco.linhas) {
        if (linha.acordes.isNotEmpty) {
          primeiraNota = linha.acordes.first.texto;
          break;
        }
      }
      if (primeiraNota != null) break;
    }
    if (primeiraNota != null) break;
  }
  return showDialog<FichaDigital>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setModal) {
        Widget passo(IconData icone, String rotulo, int delta) => Semantics(
          button: true,
          label: rotulo,
          child: Vidro(
            cor: ShemaColors.dourado,
            raio: BorderRadius.circular(999),
            alphaTopo: .62,
            alphaBase: .52,
            desfoque: 10,
            bordaCor: ShemaColors.dourado,
            bordaLargura: 1.4,
            elevacao: 1.1,
            padding: EdgeInsets.zero,
            onTap: () =>
                setModal(() => semitons = (semitons + delta).clamp(-11, 11)),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(
                icone,
                size: 28,
                color: corTextoSobre(ShemaColors.dourado),
              ),
            ),
          ),
        );
        final previa = primeiraNota == null
            ? null
            : transporAcorde(primeiraNota, semitons);
        return ModalDabar(
          titulo: 'Tom e braçadeira',
          icone: Icons.music_note,
          corIcone: ShemaColors.dourado,
          conteudo: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tom do canto',
                textAlign: TextAlign.center,
                style: estiloTitulo(19),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  passo(Icons.remove, 'Baixar o tom', -1),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          rotuloTransposicao(semitons),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (previa != null)
                          Text(
                            '$primeiraNota para $previa',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ShemaColors.douradoClaro,
                            ),
                          ),
                      ],
                    ),
                  ),
                  passo(Icons.add, 'Subir o tom', 1),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Braçadeira',
                textAlign: TextAlign.center,
                style: estiloTitulo(19),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var casa = 0; casa <= 5; casa++) ...[
                    if (casa > 0) const SizedBox(width: 7),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: casa == 0 ? 'Sem' : '$casaª',
                        altura: 48,
                        compacto: true,
                        cor: ShemaColors.azul,
                        selecionado: bracadeira == casa,
                        onPressed: () => setModal(() => bracadeira = casa),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          acoes: [
            BotaoPrincipal(
              texto: 'Salvar',
              icone: Icons.check,
              altura: 54,
              cor: ShemaColors.dourado,
              onPressed: () => Navigator.of(
                context,
              ).pop(digital.transpostaPara(semitons).comBracadeira(bracadeira)),
            ),
            const SizedBox(height: 6),
            Center(
              child: BotaoModalTexto(
                texto: 'Voltar',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class FichaCantoScreen extends StatelessWidget {
  const FichaCantoScreen({
    super.key,
    required this.canto,
    this.base,
    this.seletorFoto,
    this.transcritor,
    this.analisador,
    this.reconstrutorIa,
  });
  final CantoCaminho canto;
  final ReconstrutorIa? reconstrutorIa;
  final Directory? base;
  final SeletorFotoFicha? seletorFoto;
  final TranscritorFicha? transcritor;
  final AnalisadorFicha? analisador;

  @override
  Widget build(BuildContext context) => FichaCantoPainel(
    canto: canto,
    base: base,
    seletorFoto: seletorFoto,
    transcritor: transcritor,
    analisador: analisador,
    reconstrutorIa: reconstrutorIa,
  );
}

/// Painel da ficha na página do canto: só as três versões —
/// Escaneada, Digital e Transcrita — trocando ao arrastar para o
/// lado, como as páginas iniciais, com três botões de vidro
/// embaixo, acima do Gravar (Cainã, 2026-12-22). Nada de barra
/// de ferramentas aqui: editar, escanear, reconstruir e apagar
/// vivem na revisão antes de salvar e, depois de salva, nas
/// configurações do canto (engrenagem), pelos métodos públicos
/// do estado.
class FichaCantoPainel extends StatefulWidget {
  const FichaCantoPainel({
    super.key,
    required this.canto,
    this.base,
    this.seletorFoto,
    this.transcritor,
    this.analisador,
    this.reconstrutorIa,
    this.embutido = false,
    this.mostrarFilaIa = false,
    this.fichaInicial,
    this.aoMudar,
    this.topo,
    this.rodape,
  });
  final CantoCaminho canto;
  final ReconstrutorIa? reconstrutorIa;
  final Directory? base;
  final SeletorFotoFicha? seletorFoto;
  final TranscritorFicha? transcritor;
  final AnalisadorFicha? analisador;
  final bool embutido;

  /// Página do canto (ficha guardada): mostra o selo da fila e
  /// recarrega quando ela conclui. Revisão de rascunho, não.
  final bool mostrarFilaIa;
  final FichaGuardada? fichaInicial;
  final ValueChanged<FichaGuardada?>? aoMudar;

  /// Cabeçalho e rodapé da página do canto: flutuam sobre a
  /// ficha, que atravessa a tela inteira e rola por baixo
  /// deles, como na lista de cantos, nos livros da Bíblia e
  /// na Liturgia Diária.
  final Widget? topo;
  final Widget? rodape;

  @override
  State<FichaCantoPainel> createState() => FichaCantoPainelState();
}

class FichaCantoPainelState extends State<FichaCantoPainel> {
  FichaGuardada? _ficha;
  bool _carregando = true;
  bool _ocupado = false;
  int _aba = 0; // 0 escaneada, 1 digital, 2 transcrita
  FichaGuardada? get fichaAtual => _ficha;
  int get abaAtual => _aba;
  String _statusIa = '';
  final _paginas = PageController();
  final _zoomFoto = TransformationController();
  bool _fotoAmpliada = false;

  @override
  void dispose() {
    FilaFichasIa.instancia.versao.removeListener(_filaConcluiu);
    _paginas.dispose();
    _zoomFoto.dispose();
    super.dispose();
  }

  /// A fila automática concluiu alguma ficha: se esta página
  /// mostra a ficha guardada (não um rascunho de revisão),
  /// recarrega para Digital/Transcrita aparecerem sozinhas.
  void _filaConcluiu() {
    if (mounted && widget.mostrarFilaIa) _recarregar();
  }

  void _irParaAba(int aba) {
    if (_aba != aba) setState(() => _aba = aba);
    if (_paginas.hasClients) {
      _paginas.animateToPage(
        aba,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    FilaFichasIa.instancia.versao.addListener(_filaConcluiu);
    if (widget.fichaInicial != null) {
      _ficha = widget.fichaInicial;
      _carregando = false;
    } else {
      _recarregar();
    }
  }

  @override
  void didUpdateWidget(FichaCantoPainel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Revisão antes de salvar: o rascunho muda por fora
    // (reconstruir, corrigir, apagar) e o painel acompanha.
    if (widget.fichaInicial != oldWidget.fichaInicial &&
        widget.fichaInicial != _ficha) {
      _ficha = widget.fichaInicial;
      _carregando = false;
    }
  }

  void _definirFicha(FichaGuardada? ficha) {
    if (!mounted) return;
    setState(() {
      _ficha = ficha;
      _carregando = false;
    });
    widget.aoMudar?.call(ficha);
  }

  Future<void> _recarregar() async {
    final ficha = await carregarFicha(widget.canto.nome, widget.base);
    _definirFicha(ficha);
  }

  Future<void> _escanear(bool camera) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      // Câmera do Dabar sem foto automática: enquadramento
      // verde indica a ficha reconhecida e ele toca no botão
      // manual; logo depois ajusta os quatro cantos e só
      // então a ficha é tratada e a IA reconstrói.
      final captura = await _capturarFotoFicha(context, widget.seletorFoto);
      if (captura.bytes == null || !mounted) return;
      final resultado = await Navigator.of(context)
          .push<_ResultadoRevisaoFicha>(
            MaterialPageRoute<_ResultadoRevisaoFicha>(
              builder: (_) => _RecorteFichaScreen(
                canto: widget.canto,
                bytesFoto: captura.bytes!,
                cantosIniciais: captura.cantos,
                base: widget.base,
                reconstrutorIa: widget.reconstrutorIa,
                seletorFoto: widget.seletorFoto,
              ),
            ),
          );
      if (resultado != null) {
        _definirFicha(resultado.ficha);
        _irParaAba(0);
      }
    } catch (_) {
      if (mounted) _aviso('Não consegui abrir a foto. Tenta de novo.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _reconstruir() async {
    final bytes = _ficha?.imagemBytes;
    if (_ocupado || bytes == null) return;
    setState(() {
      _ocupado = true;
      _statusIa = 'Preparando a IA…';
    });
    try {
      final guardada = await _reconstruirComIa(
        context: context,
        nomeCanto: widget.canto.nome,
        imagemTratada: bytes,
        base: widget.base,
        reconstrutorIa: widget.reconstrutorIa,
        aoStatus: (t) {
          if (mounted) setState(() => _statusIa = t);
        },
      );
      if (!mounted) return;
      if (guardada != null) {
        _definirFicha(guardada);
        _irParaAba(1);
      } else {
        _aviso('Reconstrução cancelada. A ficha continua como estava.');
      }
    } on FormatException catch (e) {
      if (erroSemCreditosIa(e)) {
        unawaited(FilaFichasIa.instancia.registrarSemCreditos(widget.base));
      }
      if (mounted) _aviso(e.message);
    } catch (_) {
      if (mounted) {
        _aviso('A IA não concluiu. A ficha continua como estava.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _statusIa = '';
        });
      }
    }
  }

  /// Corrige a frase errada na mão, sem reenviar para a IA:
  /// na Digital edita título/notas/versos; nos Versos edita o
  /// poema. Salva só no aparelho e sincroniza a outra aba.
  Future<void> _corrigirFrase() async {
    final ficha = _ficha;
    if (_ocupado || ficha == null) return;
    FichaGuardada? corrigida;
    if (_aba == 1 && ficha.digital != null) {
      final editada = await Navigator.of(context).push<FichaDigital>(
        MaterialPageRoute<FichaDigital>(
          builder: (_) => _EditorFichaDigitalScreen(
            // Edita as notas como estão na tela (já transpostas);
            // ao salvar, elas viram a nova base, sem transpor duas vezes.
            ficha: ficha.digital!.exibida.copyWith(semitonsTransposicao: 0),
          ),
        ),
      );
      if (editada == null || !mounted) return;
      corrigida = await salvarCorrecaoFicha(
        nomeCanto: widget.canto.nome,
        atual: ficha,
        digitalEditada: editada,
        base: widget.base,
      );
    } else if (_aba == 2 && ficha.texto.trim().isNotEmpty) {
      final editados = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (_) => _EditorVersosScreen(texto: ficha.texto),
        ),
      );
      if (editados == null || editados.trim().isEmpty || !mounted) return;
      corrigida = await salvarCorrecaoFicha(
        nomeCanto: widget.canto.nome,
        atual: ficha,
        versosEditados: editados,
        base: widget.base,
      );
    }
    if (corrigida != null && mounted) {
      _definirFicha(corrigida);
      _aviso('Correção salva neste celular.');
    }
  }

  // Ações das configurações da página do canto.
  Future<void> escanearDeNovo() => _escanear(true);
  Future<void> reconstruirComIa() => _reconstruir();
  Future<void> corrigirFrase() async {
    if (_aba == 0) {
      _irParaAba(_ficha?.digital != null ? 1 : 2);
    }
    await _corrigirFrase();
  }

  Future<void> apagar() async {
    await apagarFicha(widget.canto.nome, widget.base);
    _definirFicha(null);
  }

  Future<void> confirmarApagar() async {
    if (_ocupado || _ficha == null) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => ModalDabar(
        titulo: 'Apagar a ficha?',
        icone: Icons.delete_outline,
        corIcone: ShemaColors.tijolo,
        conteudo: const Text(
          'A escaneada, a digital e a transcrita deste canto '
          'serão apagadas deste celular.',
          textAlign: TextAlign.justify,
          style: TextStyle(fontSize: 15.5, height: 1.45),
        ),
        acoes: [
          BotaoPrincipal(
            texto: 'Apagar',
            icone: Icons.delete_outline,
            altura: 54,
            cor: ShemaColors.tijolo,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 6),
          Center(
            child: BotaoModalTexto(
              texto: 'Voltar',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
    if (confirmar == true) await apagar();
  }

  /// Tom configurável da ficha digital: transpõe todas as notas
  /// sem recriar a ficha nem chamar a IA, e marca a braçadeira
  /// (1ª, 2ª, 3ª casa…) quando a pessoa prefere subir o tom
  /// com ela em vez de trocar as notas. Salva só no aparelho.
  Future<void> configurarTom() async {
    final ficha = _ficha;
    final digital = ficha?.digital;
    if (_ocupado || ficha == null || digital == null) return;
    final configurada = await _modalTomBracadeira(context, digital);
    if (configurada == null || !mounted) return;
    // Aplica na tela na hora; a gravação no aparelho vem em
    // seguida, sem segurar a pessoa no modal.
    _definirFicha(
      FichaGuardada(
        imagem: ficha.imagem,
        imagemBytes: ficha.imagemBytes,
        texto: ficha.texto,
        digital: configurada,
      ),
    );
    _irParaAba(1);
    final bytes =
        ficha.imagemBytes ??
        (ficha.imagem == null ? null : await ficha.imagem!.readAsBytes());
    await guardarFicha(
      widget.canto.nome,
      bytes,
      ficha.texto,
      widget.base,
      configurada,
    );
    if (mounted) _aviso('Tom salvo neste celular.');
  }

  /// Tocar na escaneada ou na digital abre só ela, em tela
  /// cheia, para aproximar com pinça ou toque duplo.
  void _expandirEscaneada() {
    final ficha = _ficha;
    if (ficha == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _FichaExpandidaScreen(
          titulo: 'Ficha escaneada',
          builder: (_) => SizedBox.expand(
            child: ficha.imagemBytes != null
                ? Image.memory(ficha.imagemBytes!, fit: BoxFit.contain)
                : ficha.imagem != null
                ? Image.file(ficha.imagem!, fit: BoxFit.contain)
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  void _expandirDigital() {
    final digital = _ficha?.digital;
    if (digital == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _FichaExpandidaScreen(
          titulo: 'Ficha digital',
          builder: (context) {
            final tamanho = MediaQuery.sizeOf(context);
            const proporcao = proporcaoFolhaFichaDigital;
            final largura = math.min(
              tamanho.width - 16,
              (tamanho.height - 16) * proporcao,
            );
            return Center(
              child: SizedBox(
                width: largura,
                height: largura / proporcao,
                child: FichaDigitalView(
                  ficha: digital,
                  corPapel: _corPapelFicha(widget.canto),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Editar o escaneado: volta aos cantos sobre a foto tratada e
  /// salva a edição sem reenviar para a IA, mantendo Digital e
  /// Transcrita como estão.
  Future<void> editarEscaneado() async {
    final ficha = _ficha;
    final bytes = ficha?.imagemBytes;
    if (_ocupado || ficha == null || bytes == null) return;
    final resultado = await Navigator.of(context).push<_ResultadoRevisaoFicha>(
      MaterialPageRoute<_ResultadoRevisaoFicha>(
        builder: (_) => _RecorteFichaScreen(
          canto: widget.canto,
          bytesFoto: bytes,
          base: widget.base,
          fichaExistente: ficha,
          seletorFoto: widget.seletorFoto,
        ),
      ),
    );
    if (resultado != null) {
      _definirFicha(resultado.ficha);
      _irParaAba(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ficha = _ficha;
    final temVersoes =
        ficha != null &&
        (ficha.digital != null || ficha.texto.trim().isNotEmpty);
    Widget paginaEscaneada(double folgaTopo, double folgaBase) {
      final respiro = EdgeInsets.fromLTRB(20, folgaTopo, 20, folgaBase);
      if (ficha!.imagem != null || ficha.imagemBytes != null) {
        return Padding(
          padding: respiro,
          child: Semantics(
            button: true,
            label: 'Expandir ficha escaneada',
            child: GestureDetector(
              onTap: _expandirEscaneada,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: sombrasFlutuantes(ShemaColors.dourado),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: InteractiveViewer(
                    transformationController: _zoomFoto,
                    minScale: 1,
                    maxScale: 5,
                    // Sem ampliar, arrastar troca a versão; ampliada,
                    // arrastar move a foto.
                    panEnabled: _fotoAmpliada,
                    onInteractionUpdate: (_) {
                      final ampliada =
                          _zoomFoto.value.getMaxScaleOnAxis() > 1.01;
                      if (ampliada != _fotoAmpliada) {
                        setState(() => _fotoAmpliada = ampliada);
                      }
                    },
                    child: ficha.imagemBytes != null
                        ? Image.memory(
                            ficha.imagemBytes!,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                          )
                        : Image.file(
                            ficha.imagem!,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
      if (ficha.digital != null) {
        // Ficha guardada pela versão anterior, ainda sem foto.
        return Padding(
          padding: respiro,
          child: Center(
            child: Semantics(
              button: true,
              label: 'Expandir ficha digital',
              child: GestureDetector(
                onTap: _expandirDigital,
                child: FichaDigitalView(
                  ficha: ficha.digital!,
                  zoom: true,
                  corPapel: _corPapelFicha(widget.canto),
                ),
              ),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    Widget semVersao(
      IconData icone,
      String texto,
      double folgaTopo,
      double folgaBase,
    ) => Padding(
      padding: EdgeInsets.fromLTRB(20, folgaTopo, 20, folgaBase),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, size: 72, color: ShemaColors.areia),
            const SizedBox(height: 14),
            Text(texto, textAlign: TextAlign.center, style: estiloTitulo(24)),
          ],
        ),
      ),
    );

    // A área atravessa a tela inteira: as folgas só posicionam
    // o começo e o fim do conteúdo; ao rolar, a transcrita
    // passa por baixo do cabeçalho e dos botões flutuantes.
    Widget areaFicha(double folgaTopo, double folgaBase) => _carregando
        ? const SizedBox.shrink()
        : ficha == null
        ? Padding(
            padding: EdgeInsets.fromLTRB(20, folgaTopo, 20, folgaBase),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.document_scanner,
                    size: 84,
                    color: ShemaColors.douradoClaro,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Escaneia a tua ficha',
                    textAlign: TextAlign.center,
                    style: estiloTitulo(28),
                  ),
                ],
              ),
            ),
          )
        : !temVersoes
        ? paginaEscaneada(folgaTopo, folgaBase)
        : PageView(
            controller: _paginas,
            allowImplicitScrolling: true,
            onPageChanged: (pagina) {
              if (_aba != pagina) setState(() => _aba = pagina);
            },
            children: [
              paginaEscaneada(folgaTopo, folgaBase),
              ficha.digital != null
                  ? Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        folgaTopo,
                        20,
                        folgaBase,
                      ),
                      child: Center(
                        child: Semantics(
                          button: true,
                          label: 'Expandir ficha digital',
                          child: GestureDetector(
                            onTap: _expandirDigital,
                            child: FichaDigitalView(
                              ficha: ficha.digital!,
                              zoom: true,
                              corPapel: _corPapelFicha(widget.canto),
                            ),
                          ),
                        ),
                      ),
                    )
                  : semVersao(
                      Icons.auto_awesome,
                      'Sem digital',
                      folgaTopo,
                      folgaBase,
                    ),
              ficha.texto.trim().isNotEmpty
                  ? VersosEstilizados(
                      ficha: ficha,
                      padding: EdgeInsets.fromLTRB(
                        20,
                        folgaTopo,
                        20,
                        folgaBase,
                      ),
                    )
                  : semVersao(
                      Icons.text_snippet,
                      'Sem transcrita',
                      folgaTopo,
                      folgaBase,
                    ),
            ],
          );

    // Ficha salva ainda sem Digital/Transcrita está na fila
    // automática: quando os créditos voltarem, ela reconstrói
    // sozinha. Rascunho de revisão não mostra o selo.
    final seloFila = fichaPendenteIa(ficha) && widget.mostrarFilaIa
        ? Center(
            child: Vidro(
              cor: ShemaColors.dourado,
              raio: BorderRadius.circular(999),
              alphaTopo: .62,
              alphaBase: .52,
              desfoque: 10,
              bordaCor: ShemaColors.dourado,
              bordaLargura: 1.4,
              elevacao: 1.1,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 20,
                    color: corTextoSobreVidro(ShemaColors.dourado),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Aguardando reconstrução',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: corTextoSobreVidro(ShemaColors.dourado),
                    ),
                  ),
                ],
              ),
            ),
          )
        : const SizedBox.shrink();
    // Três botões de vidro translúcido embaixo, acima do Gravar
    // da página do canto: escaneada, digital e transcrita, cada
    // um tingido na própria cor. Tocar também troca, e o
    // arrastar para o lado acompanha marcando o botão certo.
    final iconesVersoes = !temVersoes
        ? const SizedBox.shrink()
        : Row(
            children: [
              for (final (i, icone, rotulo, cor) in [
                (0, Icons.document_scanner, 'Escaneada', ShemaColors.azul),
                (1, Icons.auto_awesome, 'Digital', ShemaColors.dourado),
                (2, Icons.text_snippet, 'Transcrita', ShemaColors.oliva),
              ]) ...[
                if (i > 0) const SizedBox(width: 9),
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: _aba == i,
                    label: rotulo,
                    child: BotaoPrincipal(
                      texto: rotulo,
                      icone: icone,
                      altura: 52,
                      cor: cor,
                      selecionado: _aba == i,
                      compacto: true,
                      onPressed: () => _irParaAba(i),
                    ),
                  ),
                ),
              ],
            ],
          );
    // Mesma regra da lista de cantos, dos livros da Bíblia e
    // da Liturgia Diária: a ficha atravessa a tela inteira e
    // rola por baixo do cabeçalho e dos botões flutuantes —
    // versões e Gravar incluídos — que recolhem ao rolar para
    // cima e voltam ao rolar para baixo.
    Widget flutuante({required Widget? topo, required Widget base}) =>
        RolagemFlutuante(
          margem: 20,
          deslocTopo: 8,
          deslocBase: 20,
          folgaTopoInicial: 170,
          folgaBaseInicial: 170,
          topo: topo,
          base: base,
          builder: (context, folgaTopo, folgaBase) =>
              areaFicha(folgaTopo, folgaBase),
        );
    if (widget.embutido) {
      return flutuante(
        topo: widget.topo,
        base: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_statusIa.isNotEmpty) ...[
              Text(
                _statusIa,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: ShemaColors.douradoClaro,
                ),
              ),
              const SizedBox(height: 9),
            ],
            seloFila,
            if (fichaPendenteIa(ficha) && widget.mostrarFilaIa)
              const SizedBox(height: 9),
            if (temVersoes) ...[iconesVersoes, const SizedBox(height: 9)],
            if (widget.rodape != null) ...[
              const SizedBox(height: 9),
              widget.rodape!,
            ],
          ],
        ),
      );
    }
    return Scaffold(
      body: FundoShema(
        seguroTopo: false,
        child: flutuante(
          topo: Cabecalho(titulo: widget.canto.nome),
          base: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              seloFila,
              if (fichaPendenteIa(ficha) && widget.mostrarFilaIa)
                const SizedBox(height: 9),
              if (temVersoes) iconesVersoes,
            ],
          ),
        ),
      ),
    );
  }
}

/// Só a ficha, em tela cheia: pinça para aproximar, toque
/// duplo amplia e volta, arrastar move quando ampliada.
class _FichaExpandidaScreen extends StatefulWidget {
  const _FichaExpandidaScreen({required this.titulo, required this.builder});
  final String titulo;
  final WidgetBuilder builder;

  @override
  State<_FichaExpandidaScreen> createState() => _FichaExpandidaScreenState();
}

class _FichaExpandidaScreenState extends State<_FichaExpandidaScreen> {
  final _controle = TransformationController();
  Offset _toqueDuplo = Offset.zero;

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  void _alternarZoom() {
    if (_controle.value.getMaxScaleOnAxis() > 1.01) {
      _controle.value = Matrix4.identity();
    } else {
      const escala = 2.5;
      _controle.value = Matrix4.identity()
        ..translateByDouble(
          -_toqueDuplo.dx * (escala - 1),
          -_toqueDuplo.dy * (escala - 1),
          0,
          1,
        )
        ..scaleByDouble(escala, escala, escala, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tamanho = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onDoubleTapDown: (detalhes) =>
                  _toqueDuplo = detalhes.localPosition,
              onDoubleTap: _alternarZoom,
              child: InteractiveViewer(
                transformationController: _controle,
                minScale: 1,
                maxScale: 6,
                boundaryMargin: const EdgeInsets.all(120),
                child: SizedBox(
                  width: tamanho.width,
                  height: tamanho.height,
                  child: Builder(builder: widget.builder),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Semantics(
                  button: true,
                  label: 'Fechar ficha expandida',
                  child: IconButton(
                    tooltip: 'Fechar',
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.close, size: 28),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Versos estilizados e justificados, simétricos de ponta a
/// ponta. Só duas cores: azul para o Salmista (S.) — inclusive
/// estrofes sem indicação — e amarelo para a Assembleia (A.),
/// com o refrão em negrito e maiúsculas. Sem rosa nem outra cor.
/// Estrofes seguidas da mesma cor ficam juntas no mesmo card,
/// alternando azul/amarelo; fundo transparente com bordinha
/// colorida, igual aos outros cards do app.
class VersosEstilizados extends StatelessWidget {
  const VersosEstilizados({
    super.key,
    required this.ficha,
    this.padding = const EdgeInsets.only(bottom: 4),
  });
  final FichaGuardada ficha;

  /// Folgas da rolagem flutuante: a viewport atravessa a tela
  /// e os cards passam por baixo dos botões ao rolar.
  final EdgeInsets padding;

  bool _ehRefrao(BlocoDigital bloco) => bloco.linhas.any((linha) {
    if (linha.destaque) return true;
    final letras = linha.texto.replaceAll(RegExp(r'[^A-Za-zÀ-ÖØ-öø-ÿ]'), '');
    if (letras.length < 4) return false;
    final maiusculas = letras.replaceAll(RegExp(r'[^A-ZÀ-Ö]'), '').length;
    return maiusculas / letras.length > 0.72;
  });

  @override
  Widget build(BuildContext context) {
    final digital = ficha.digital ?? fichaDigitalDaTranscricao(ficha.texto);
    final blocos = [
      for (final coluna in digital.colunas)
        for (final bloco in coluna)
          if (bloco.linhas.isNotEmpty) bloco,
    ];
    final grupos = _grupos(blocos);
    return SingleChildScrollView(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (digital.titulo.isNotEmpty) ...[
                Text(
                  digital.titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'ShemaSerif',
                    fontSize: 25,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .5,
                    color: ShemaColors.douradoClaro,
                  ),
                ),
                if (digital.referencia != null &&
                    digital.referencia!.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    digital.referencia!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'ShemaSerif',
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                      color: ShemaColors.areia,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
              for (var i = 0; i < grupos.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _cardGrupo(grupos[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool _ehAssembleia(BlocoDigital bloco) =>
      _ehRefrao(bloco) || bloco.indicacao == 'A.';

  /// Estrofes seguidas da mesma cor no mesmo grupo: o card só
  /// troca quando a cor troca (azul, amarelo, azul…).
  List<List<BlocoDigital>> _grupos(List<BlocoDigital> blocos) {
    final grupos = <List<BlocoDigital>>[];
    for (final bloco in blocos) {
      if (grupos.isEmpty ||
          _ehAssembleia(grupos.last.first) != _ehAssembleia(bloco)) {
        grupos.add([bloco]);
      } else {
        grupos.last.add(bloco);
      }
    }
    return grupos;
  }

  Widget _cardGrupo(List<BlocoDigital> grupo) {
    final assembleia = _ehAssembleia(grupo.first);
    final refrao = grupo.any(_ehRefrao);
    const amarelo = Color(0xFFFFD21F);
    final cor = assembleia ? amarelo : ShemaColors.azul;
    final selo = assembleia ? (refrao ? 'A. · Refrão' : 'A.') : 'S.';
    return ShemaCard(
      // Fundo transparente igual aos outros cards: a cor vive só
      // na bordinha (e no selo), nunca como fundo colorido.
      cor: ShemaColors.superficieLimpa,
      alpha: .26,
      bordaCor: cor,
      bordaLargura: 1.4,
      elevacao: .7,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: decoracaoVidro(
              cor: cor,
              raio: BorderRadius.circular(999),
              alphaTopo: .62,
              alphaBase: .52,
              bordaCor: cor,
              bordaLargura: 1.2,
              elevacao: .5,
            ),
            child: Text(
              selo,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
                color: corTextoSobreVidro(cor),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < grupo.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            SelectableText(
              assembleia
                  ? grupo[i].linhas
                        .map((linha) => linha.texto.trim())
                        .join(' ')
                        .toUpperCase()
                  : grupo[i].linhas
                        .map((linha) => linha.texto.trim())
                        .join(' '),
              textAlign: TextAlign.justify,
              style: assembleia
                  ? const TextStyle(
                      fontFamily: 'ShemaSerif',
                      fontSize: 19,
                      height: 1.42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .3,
                      color: Color(0xFFFFE873),
                    )
                  : const TextStyle(
                      fontSize: 18,
                      height: 1.48,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFDCEEFF),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Foto tratada + cantos ajustados: guardar os cantos permite
/// reajustar depois do ajuste, antes de reconstruir.
class _ResultadoRecorte {
  const _ResultadoRecorte(this.tratada, this.cantos);
  final Uint8List tratada;
  final CantosFicha cantos;
}

/// Resultado da revisão antes de salvar: a ficha pronta e o
/// canto de destino (conhecido ou reconhecido pela IA).
class _ResultadoRevisaoFicha {
  const _ResultadoRevisaoFicha(this.ficha, this.canto);
  final FichaGuardada ficha;
  final CantoCaminho canto;
}

/// Recorte da ficha sem recorte automático (Cainã,
/// 2026-12-22): logo depois de fotografar, ele ajusta os
/// quatro cantos um por um, com zoom, e só depois de confirmar
/// o quarto canto a ficha é tratada e a IA reconstrói. Os
/// cantos podem começar numa posição sugerida, mas nada é
/// recortado sem ele passar pelas quatro etapas.
class _RecorteFichaScreen extends StatefulWidget {
  const _RecorteFichaScreen({
    required this.canto,
    required this.bytesFoto,
    this.cantosIniciais,
    this.base,
    this.reconstrutorIa,
    this.fichaExistente,
    this.soTratar = false,
    this.reconhecerCanto = false,
    this.catalogo = catalogoCantosCaminho,
    this.seletorFoto,
  });
  final CantoCaminho canto;
  final ReconstrutorIa? reconstrutorIa;
  final Uint8List bytesFoto;

  /// Devolve só a imagem tratada + cantos (reajuste na revisão).
  final bool soTratar;

  /// Escanear ficha qualquer: a revisão reconhece o canto.
  final bool reconhecerCanto;
  final List<CantoCaminho> catalogo;
  final SeletorFotoFicha? seletorFoto;

  /// Editando o escaneado que já existe: salva sem IA.
  final FichaGuardada? fichaExistente;

  /// Cantos vistos ao vivo na câmera do Dabar, quando houver.
  final CantosFicha? cantosIniciais;
  final Directory? base;

  @override
  State<_RecorteFichaScreen> createState() => _RecorteFichaScreenState();
}

class _RecorteFichaScreenState extends State<_RecorteFichaScreen> {
  late CantosFicha _cantos;
  bool _processando = false;

  /// Quatro etapas, uma por canto, com zoom no canto da vez:
  /// ajustar um de cada vez, bem de perto, e só depois tratar.
  int _etapaCanto = 0;

  /// Zoom do ajuste: bem maior que antes (2,4×), regulável
  /// de 2,5× a 8× para pousar a linha exatamente na borda.
  double _zoomCanto = 4.5;
  static const _nomesCantos = [
    'Canto superior esquerdo',
    'Canto superior direito',
    'Canto inferior direito',
    'Canto inferior esquerdo',
  ];
  Size _fotoTamanho = const Size(3, 4);

  @override
  void initState() {
    super.initState();
    _cantos = widget.cantosIniciais ?? cantosPadrao;
    final foto = img.decodeImage(widget.bytesFoto);
    if (foto != null) {
      final orientada = img.bakeOrientation(foto);
      _fotoTamanho = Size(
        orientada.width.toDouble(),
        orientada.height.toDouble(),
      );
    }
    if (widget.cantosIniciais == null) {
      // Só ponto de partida para ele ajustar: não recorta.
      _cantos = detectarCantosBytes(widget.bytesFoto);
    }
  }

  /// Onde a foto realmente aparece dentro da caixa (contain): os
  /// cantos vivem nesse retângulo, não na caixa inteira.
  Rect _retanguloFoto(Size caixa) {
    final escala = math.min(
      caixa.width / _fotoTamanho.width,
      caixa.height / _fotoTamanho.height,
    );
    final largura = _fotoTamanho.width * escala;
    final altura = _fotoTamanho.height * escala;
    return Rect.fromLTWH(
      (caixa.width - largura) / 2,
      (caixa.height - altura) / 2,
      largura,
      altura,
    );
  }

  Future<void> _recortar() async {
    if (_processando) return;
    setState(() => _processando = true);
    try {
      final tratada = await processarFichaEmIsolate(widget.bytesFoto, _cantos);
      if (!mounted) return;
      if (widget.soTratar) {
        Navigator.of(
          context,
        ).pop<_ResultadoRecorte>(_ResultadoRecorte(tratada, List.of(_cantos)));
        return;
      }
      final resultado = await Navigator.of(context)
          .push<_ResultadoRevisaoFicha>(
            MaterialPageRoute<_ResultadoRevisaoFicha>(
              builder: (_) => _RevisaoFichaScreen(
                canto: widget.canto,
                imagemTratada: tratada,
                fotoOriginal: widget.bytesFoto,
                cantos: List.of(_cantos),
                base: widget.base,
                reconstrutorIa: widget.reconstrutorIa,
                fichaExistente: widget.fichaExistente,
                reconhecerCanto: widget.reconhecerCanto,
                catalogo: widget.catalogo,
                seletorFoto: widget.seletorFoto,
              ),
            ),
          );
      if (resultado != null && mounted) Navigator.of(context).pop(resultado);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não consegui tratar. Tenta escanear de novo.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _processando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_processando) {
      return Scaffold(
        body: FundoShema(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.document_scanner,
                  size: 84,
                  color: ShemaColors.douradoClaro,
                ),
                const SizedBox(height: 18),
                Text(
                  'Recortando e tratando…',
                  textAlign: TextAlign.center,
                  style: estiloTitulo(26),
                ),
                const SizedBox(height: 18),
                const CircularProgressIndicator(color: ShemaColors.dourado),
              ],
            ),
          ),
        ),
      );
    }
    final ultimo = _etapaCanto == 3;
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Cabecalho(titulo: 'Ajusta os cantos · ${_etapaCanto + 1}/4'),
              const SizedBox(height: 6),
              Text(
                _nomesCantos[_etapaCanto],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: ShemaColors.douradoClaro,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limites) {
                    final caixa = Size(limites.maxWidth, limites.maxHeight);
                    final foto = _retanguloFoto(caixa);
                    // Zoom grande no canto da etapa: ele fica no
                    // centro da tela, bem detalhado, para pousar
                    // a linha exata na borda da ficha.
                    final zoom = _zoomCanto;
                    final foco = Offset(
                      foto.left + _cantos[_etapaCanto].dx * foto.width,
                      foto.top + _cantos[_etapaCanto].dy * foto.height,
                    );
                    return ClipRect(
                      child: Transform(
                        transform: Matrix4.identity()
                          ..translateByDouble(
                            caixa.width / 2 - zoom * foco.dx,
                            caixa.height / 2 - zoom * foco.dy,
                            0,
                            1,
                          )
                          ..scaleByDouble(zoom, zoom, zoom, 1),
                        child: SizedBox(
                          width: caixa.width,
                          height: caixa.height,
                          child: Stack(
                            children: [
                              Positioned.fromRect(
                                rect: foto,
                                child: Image.memory(
                                  widget.bytesFoto,
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _QuadPainter(
                                    cantos: _cantos,
                                    retangulo: foto,
                                    larguraLinha: 2.5 / zoom,
                                  ),
                                ),
                              ),
                              for (var i = 0; i < 4; i++)
                                if (i != _etapaCanto)
                                  Positioned(
                                    left:
                                        foto.left +
                                        _cantos[i].dx * foto.width -
                                        4 / zoom,
                                    top:
                                        foto.top +
                                        _cantos[i].dy * foto.height -
                                        4 / zoom,
                                    child: Container(
                                      width: 8 / zoom,
                                      height: 8 / zoom,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: ShemaColors.dourado,
                                      ),
                                    ),
                                  ),
                              // Anel do canto: tamanho na tela fica
                              // ~56px em qualquer zoom e o centro é
                              // vazado, com cruz fina marcando o
                              // ponto exato do corte.
                              Positioned(
                                left: foco.dx - 28 / zoom,
                                top: foco.dy - 28 / zoom,
                                child: Semantics(
                                  label: _nomesCantos[_etapaCanto],
                                  child: GestureDetector(
                                    onPanUpdate: (detalhes) {
                                      setState(() {
                                        final atual = _cantos[_etapaCanto];
                                        _cantos[_etapaCanto] = Offset(
                                          (atual.dx +
                                                  detalhes.delta.dx /
                                                      foto.width)
                                              .clamp(0.0, 1.0),
                                          (atual.dy +
                                                  detalhes.delta.dy /
                                                      foto.height)
                                              .clamp(0.0, 1.0),
                                        );
                                      });
                                    },
                                    child: Container(
                                      width: 56 / zoom,
                                      height: 56 / zoom,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: ShemaColors.dourado.withValues(
                                          alpha: 0.18,
                                        ),
                                        border: Border.all(
                                          color: ShemaColors.dourado,
                                          width: 2.2 / zoom,
                                        ),
                                      ),
                                      child: CustomPaint(
                                        painter: _CruzCantoPainter(zoom),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Semantics(
                    button: true,
                    label: 'Diminuir zoom do canto',
                    child: Vidro(
                      cor: ShemaColors.azul,
                      raio: BorderRadius.circular(999),
                      alphaTopo: 0.62,
                      alphaBase: 0.52,
                      bordaCor: ShemaColors.azul,
                      onTap: _zoomCanto <= 2.5
                          ? null
                          : () => setState(
                              () => _zoomCanto = (_zoomCanto - 0.5).clamp(
                                2.5,
                                8.0,
                              ),
                            ),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.zoom_out, size: 26),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_zoomCanto.toStringAsFixed(1).replaceAll('.', ',')}×',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: ShemaColors.douradoClaro,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    label: 'Aumentar zoom do canto',
                    child: Vidro(
                      cor: ShemaColors.azul,
                      raio: BorderRadius.circular(999),
                      alphaTopo: 0.62,
                      alphaBase: 0.52,
                      bordaCor: ShemaColors.azul,
                      onTap: _zoomCanto >= 8
                          ? null
                          : () => setState(
                              () => _zoomCanto = (_zoomCanto + 0.5).clamp(
                                2.5,
                                8.0,
                              ),
                            ),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.zoom_in, size: 26),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (_etapaCanto > 0) ...[
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Canto anterior',
                        icone: Icons.arrow_back,
                        altura: 50,
                        cor: ShemaColors.azul,
                        onPressed: _processando
                            ? null
                            : () => setState(() => _etapaCanto--),
                      ),
                    ),
                    const SizedBox(width: 9),
                  ],
                  Expanded(
                    child: BotaoPrincipal(
                      texto: _processando
                          ? 'Tratando…'
                          : ultimo
                          ? 'Tratar a ficha'
                          : 'Próximo canto',
                      icone: ultimo ? Icons.crop : Icons.arrow_forward,
                      altura: 50,
                      cor: ShemaColors.dourado,
                      onPressed: _processando
                          ? null
                          : ultimo
                          ? _recortar
                          : () => setState(() => _etapaCanto++),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cruz fina no centro do anel do canto: o ponto exato onde
/// a linha do corte pousa, visível mesmo com o zoom no máximo.
class _CruzCantoPainter extends CustomPainter {
  const _CruzCantoPainter(this.zoom);
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()
      ..color = ShemaColors.dourado
      ..strokeWidth = 1.6 / zoom;
    final centro = Offset(size.width / 2, size.height / 2);
    final braco = size.width * 0.30;
    canvas.drawLine(
      Offset(centro.dx - braco, centro.dy),
      Offset(centro.dx + braco, centro.dy),
      tinta,
    );
    canvas.drawLine(
      Offset(centro.dx, centro.dy - braco),
      Offset(centro.dx, centro.dy + braco),
      tinta,
    );
    canvas.drawCircle(centro, 2.4 / zoom, Paint()..color = ShemaColors.dourado);
  }

  @override
  bool shouldRepaint(_CruzCantoPainter antigo) => antigo.zoom != zoom;
}

class _QuadPainter extends CustomPainter {
  const _QuadPainter({
    required this.cantos,
    required this.retangulo,
    this.larguraLinha = 2.5,
  });
  final CantosFicha cantos;
  final Rect retangulo;
  final double larguraLinha;

  Offset _ponto(Offset canto) => Offset(
    retangulo.left + canto.dx * retangulo.width,
    retangulo.top + canto.dy * retangulo.height,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final inicio = _ponto(cantos[0]);
    final caminho = Path()..moveTo(inicio.dx, inicio.dy);
    for (final canto in cantos.skip(1)) {
      final ponto = _ponto(canto);
      caminho.lineTo(ponto.dx, ponto.dy);
    }
    caminho.close();
    // Só a linha exata do corte: sem véu, sem fumaça e sem
    // sombra amarela em volta.
    canvas.drawPath(
      caminho,
      Paint()
        ..color = ShemaColors.dourado
        ..style = PaintingStyle.stroke
        ..strokeWidth = larguraLinha
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_QuadPainter antigo) =>
      antigo.cantos != cantos ||
      antigo.retangulo != retangulo ||
      antigo.larguraLinha != larguraLinha;
}

/// Revisão antes de salvar (Cainã, 2026-12-22): depois de
/// fotografar e ajustar os quatro cantos, a ficha vem tratada,
/// reconstruída e transcrita aqui — escaneada, digital e
/// transcrita para conferir, com a barra de ferramentas
/// (corrigir frase, escanear de novo, reconstruir, tom e
/// braçadeira, apagar) e reajuste dos cantos. Nada é gravado na
/// página do canto até tocar em salvar; apagar aqui apaga só o
/// rascunho, nunca a ficha que já estava salva.
class _RevisaoFichaScreen extends StatefulWidget {
  const _RevisaoFichaScreen({
    required this.canto,
    required this.imagemTratada,
    required this.fotoOriginal,
    required this.cantos,
    this.base,
    this.reconstrutorIa,
    this.fichaExistente,
    this.reconhecerCanto = false,
    this.catalogo = catalogoCantosCaminho,
    this.seletorFoto,
  });
  final CantoCaminho canto;
  final ReconstrutorIa? reconstrutorIa;
  final Uint8List imagemTratada;
  final Uint8List fotoOriginal;
  final CantosFicha cantos;
  final FichaGuardada? fichaExistente;
  final Directory? base;
  final bool reconhecerCanto;
  final List<CantoCaminho> catalogo;
  final SeletorFotoFicha? seletorFoto;

  @override
  State<_RevisaoFichaScreen> createState() => _RevisaoFichaScreenState();
}

class _RevisaoFichaScreenState extends State<_RevisaoFichaScreen> {
  FichaGuardada? _rascunho;
  CantoCaminho? _destino;
  bool _ocupado = false;
  bool _salvando = false;
  String _status = '';
  late Uint8List _fotoOriginal;
  late CantosFicha _cantos;

  @override
  void initState() {
    super.initState();
    _fotoOriginal = widget.fotoOriginal;
    _cantos = List.of(widget.cantos);
    final existente = widget.fichaExistente;
    if (existente != null) {
      // Editando o escaneado: mantém digital/transcrita, sem IA.
      _rascunho = FichaGuardada(
        imagemBytes: widget.imagemTratada,
        texto: existente.texto,
        digital: existente.digital,
      );
      _destino = widget.canto;
    } else {
      _rascunho = FichaGuardada(imagemBytes: widget.imagemTratada, texto: '');
      _destino = widget.reconhecerCanto ? null : widget.canto;
      // Direto: reconstruir e transcrever já na chegada.
      WidgetsBinding.instance.addPostFrameCallback((_) => _reconstruir());
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _reconstruir() async {
    final rascunho = _rascunho;
    if (_ocupado || rascunho?.imagemBytes == null) return;
    setState(() {
      _ocupado = true;
      _status = 'Reconstruindo e transcrevendo…';
    });
    try {
      final resultado = await _reconstruirIaSemGuardar(
        imagemTratada: rascunho!.imagemBytes!,
        reconstrutorIa: widget.reconstrutorIa,
        aoStatus: (t) {
          if (mounted) setState(() => _status = t);
        },
      );
      if (!mounted) return;
      setState(() {
        _rascunho = FichaGuardada(
          imagemBytes: rascunho.imagemBytes,
          texto: resultado.poema,
          digital: resultado.digital,
        );
        if (widget.reconhecerCanto) {
          _destino = reconhecerCantoDaFicha(
            resultado.digital.titulo,
            widget.catalogo,
          )?.canto;
        }
        _status = '';
      });
    } on FormatException catch (e) {
      if (erroSemCreditosIa(e)) {
        unawaited(FilaFichasIa.instancia.registrarSemCreditos(widget.base));
      }
      if (mounted) _aviso(e.message);
    } catch (_) {
      if (mounted) {
        _aviso('A IA não concluiu. A ficha tratada continua aqui.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _status = '';
        });
      }
    }
  }

  Future<void> _corrigir() async {
    final rascunho = _rascunho;
    if (_ocupado || rascunho == null) return;
    if (rascunho.digital != null) {
      final editada = await Navigator.of(context).push<FichaDigital>(
        MaterialPageRoute<FichaDigital>(
          builder: (_) => _EditorFichaDigitalScreen(
            ficha: rascunho.digital!.exibida.copyWith(semitonsTransposicao: 0),
          ),
        ),
      );
      if (editada == null || !mounted) return;
      setState(() {
        _rascunho = FichaGuardada(
          imagemBytes: rascunho.imagemBytes,
          texto: transcricaoDaFichaDigital(editada),
          digital: editada,
        );
        if (widget.reconhecerCanto) {
          _destino = reconhecerCantoDaFicha(
            editada.titulo,
            widget.catalogo,
          )?.canto;
        }
      });
    } else if (rascunho.texto.trim().isNotEmpty) {
      final editados = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (_) => _EditorVersosScreen(texto: rascunho.texto),
        ),
      );
      if (editados == null || editados.trim().isEmpty || !mounted) return;
      setState(() {
        _rascunho = FichaGuardada(
          imagemBytes: rascunho.imagemBytes,
          texto: editados.trim(),
          digital: rascunho.digital,
        );
      });
    }
  }

  Future<void> _escanearDeNovo() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      final captura = await _capturarFotoFicha(context, widget.seletorFoto);
      if (!mounted || captura.bytes == null) return;
      // Sem recorte automático: ajusta os quatro cantos logo
      // depois de escanear; só então a IA reconstrói.
      final recorte = await Navigator.of(context).push<_ResultadoRecorte>(
        MaterialPageRoute<_ResultadoRecorte>(
          builder: (_) => _RecorteFichaScreen(
            canto: widget.canto,
            bytesFoto: captura.bytes!,
            cantosIniciais: captura.cantos,
            base: widget.base,
            soTratar: true,
          ),
        ),
      );
      if (recorte == null || !mounted) return;
      setState(() {
        _fotoOriginal = captura.bytes!;
        _cantos = List.of(recorte.cantos);
        _rascunho = FichaGuardada(imagemBytes: recorte.tratada, texto: '');
        if (widget.reconhecerCanto) _destino = null;
        _ocupado = false;
      });
      await _reconstruir();
    } catch (_) {
      if (mounted) _aviso('Não consegui abrir a foto. Tenta de novo.');
    } finally {
      if (mounted && _ocupado) setState(() => _ocupado = false);
    }
  }

  Future<void> _ajustarCantos() async {
    if (_ocupado) return;
    final recorte = await Navigator.of(context).push<_ResultadoRecorte>(
      MaterialPageRoute<_ResultadoRecorte>(
        builder: (_) => _RecorteFichaScreen(
          canto: widget.canto,
          bytesFoto: _fotoOriginal,
          cantosIniciais: _cantos,
          base: widget.base,
          soTratar: true,
        ),
      ),
    );
    if (recorte == null || !mounted) return;
    setState(() {
      _cantos = List.of(recorte.cantos);
      final atual = _rascunho;
      _rascunho = FichaGuardada(
        imagemBytes: recorte.tratada,
        texto: atual?.texto ?? '',
        digital: atual?.digital,
      );
    });
  }

  Future<void> _tom() async {
    final rascunho = _rascunho;
    if (_ocupado || rascunho?.digital == null) return;
    final configurada = await _modalTomBracadeira(context, rascunho!.digital!);
    if (configurada == null || !mounted) return;
    setState(() {
      _rascunho = FichaGuardada(
        imagemBytes: rascunho.imagemBytes,
        texto: rascunho.texto,
        digital: configurada,
      );
    });
  }

  Future<void> _apagar() async {
    if (_ocupado || _rascunho == null) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => ModalDabar(
        titulo: 'Apagar esta ficha?',
        icone: Icons.delete_outline,
        corIcone: ShemaColors.tijolo,
        conteudo: const Text(
          'Apaga só esta ficha ainda não salva. A que já está '
          'na página do canto continua como está.',
          textAlign: TextAlign.justify,
          style: TextStyle(fontSize: 15.5, height: 1.45),
        ),
        acoes: [
          BotaoPrincipal(
            texto: 'Apagar',
            icone: Icons.delete_outline,
            altura: 54,
            cor: ShemaColors.tijolo,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 6),
          Center(
            child: BotaoModalTexto(
              texto: 'Voltar',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
    if (confirmar == true && mounted) {
      setState(() {
        _rascunho = null;
        if (widget.reconhecerCanto) _destino = null;
      });
    }
  }

  Future<void> _escolherCanto() async {
    final escolhido = await Navigator.of(context).push<CantoCaminho>(
      MaterialPageRoute<CantoCaminho>(
        builder: (_) => _EscolherCantoFichaScreen(catalogo: widget.catalogo),
      ),
    );
    if (escolhido != null && mounted) {
      setState(() => _destino = escolhido);
    }
  }

  Future<void> _salvar() async {
    final rascunho = _rascunho;
    final destino = _destino;
    if (_ocupado || _salvando || rascunho == null || destino == null) return;
    setState(() => _salvando = true);
    try {
      final guardada = await guardarFicha(
        destino.nome,
        rascunho.imagemBytes,
        rascunho.texto,
        widget.base,
        rascunho.digital,
      );
      // Salvou sem Digital/Transcrita (sem créditos, por
      // exemplo): entra na fila automática na hora.
      if (fichaPendenteIa(guardada)) {
        unawaited(FilaFichasIa.instancia.processar(base: widget.base));
      }
      if (mounted) {
        Navigator.of(context).pop(_ResultadoRevisaoFicha(guardada, destino));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _salvando = false);
        _aviso('Não consegui guardar. Tenta de novo.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rascunho = _rascunho;
    final destino = _destino;
    final podeCorrigir =
        rascunho != null &&
        (rascunho.digital != null || rascunho.texto.trim().isNotEmpty);
    final rodape = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.reconhecerCanto && destino != null) ...[
          Vidro(
            cor: ShemaColors.dourado,
            raio: BorderRadius.circular(22),
            alphaTopo: .30,
            alphaBase: .20,
            desfoque: 10,
            bordaCor: ShemaColors.dourado,
            bordaLargura: 1.4,
            elevacao: .7,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              children: [
                const Text(
                  'Canto reconhecido',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    color: ShemaColors.douradoClaro,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  destino.nome,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(22),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
        ],
        if (_status.isNotEmpty) ...[
          Text(
            _status,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: ShemaColors.douradoClaro,
            ),
          ),
          const SizedBox(height: 9),
        ],
        _BarraFerramentasFicha(
          rotuloEscanear: rascunho == null
              ? 'Escanear ficha'
              : 'Escanear de novo',
          aoCorrigir: _ocupado || !podeCorrigir ? null : _corrigir,
          aoEscanear: _ocupado ? null : _escanearDeNovo,
          aoReconstruir: _ocupado || rascunho?.imagemBytes == null
              ? null
              : _reconstruir,
          aoTom: _ocupado || rascunho?.digital == null ? null : _tom,
          aoApagar: _ocupado || rascunho == null ? null : _apagar,
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: BotaoPrincipal(
                texto: 'Ajustar cantos',
                icone: Icons.crop,
                altura: 54,
                cor: ShemaColors.azul,
                onPressed: _ocupado || rascunho == null ? null : _ajustarCantos,
              ),
            ),
            if (widget.reconhecerCanto) ...[
              const SizedBox(width: 9),
              Expanded(
                child: BotaoPrincipal(
                  texto: destino == null ? 'Escolher o canto' : 'É outro canto',
                  icone: Icons.library_music,
                  altura: 54,
                  cor: ShemaColors.vinho,
                  onPressed: _ocupado ? null : _escolherCanto,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 9),
        BotaoPrincipal(
          texto: _salvando
              ? 'Salvando…'
              : widget.fichaExistente != null
              ? 'Salvar edição'
              : 'Salvar na página do canto',
          icone: Icons.check,
          altura: 58,
          cor: ShemaColors.oliva,
          onPressed: _ocupado || rascunho == null || destino == null
              ? null
              : _salvar,
        ),
      ],
    );
    return Scaffold(
      body: FundoShema(
        seguroTopo: false,
        child: FichaCantoPainel(
          canto: destino ?? widget.canto,
          base: widget.base,
          embutido: true,
          fichaInicial: rascunho,
          topo: const Cabecalho(titulo: 'Confere a ficha'),
          rodape: rodape,
        ),
      ),
    );
  }
}

/// Editor estruturado da ficha digital: título, referência e as
/// duas colunas, com notas entre colchetes e S./A. no começo do
/// bloco. É a revisão de verdade antes de guardar.
class _EditorFichaDigitalScreen extends StatefulWidget {
  const _EditorFichaDigitalScreen({required this.ficha});
  final FichaDigital ficha;

  @override
  State<_EditorFichaDigitalScreen> createState() =>
      _EditorFichaDigitalScreenState();
}

class _EditorFichaDigitalScreenState extends State<_EditorFichaDigitalScreen> {
  late final _titulo = TextEditingController(text: widget.ficha.titulo);
  late final _referencia = TextEditingController(
    text: widget.ficha.referencia ?? '',
  );
  late final _coluna1 = TextEditingController(
    text: widget.ficha.colunas.isNotEmpty
        ? colunaParaRevisao(widget.ficha.colunas[0])
        : '',
  );
  late final _coluna2 = TextEditingController(
    text: widget.ficha.colunas.length > 1
        ? colunaParaRevisao(widget.ficha.colunas[1])
        : '',
  );

  @override
  void dispose() {
    _titulo.dispose();
    _referencia.dispose();
    _coluna1.dispose();
    _coluna2.dispose();
    super.dispose();
  }

  Widget _campo(
    TextEditingController controlador,
    String rotulo, {
    bool expandir = false,
  }) {
    // Papel flutuante: sem borda, só a sombra dourada macia.
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: sombrasFlutuantes(ShemaColors.dourado, elevacao: 0.65),
      ),
      child: TextField(
        controller: controlador,
        expands: expandir,
        maxLines: expandir ? null : 1,
        textAlignVertical: TextAlignVertical.top,
        style: const TextStyle(
          fontSize: 16,
          height: 1.4,
          color: ShemaColors.tinta,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: ShemaColors.marfim.withValues(alpha: 0.97),
          labelText: rotulo,
          labelStyle: const TextStyle(
            color: ShemaColors.tinta,
            fontWeight: FontWeight.w700,
          ),
          floatingLabelStyle: const TextStyle(
            color: ShemaColors.tinta,
            fontWeight: FontWeight.w800,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Corrigir frase'),
              const SizedBox(height: 10),
              _campo(_titulo, 'Título'),
              const SizedBox(height: 9),
              _campo(_referencia, 'Referência'),
              const SizedBox(height: 9),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _campo(
                        _coluna1,
                        'Coluna 1 · [nota] verso',
                        expandir: true,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _campo(
                        _coluna2,
                        'Coluna 2 · [nota] verso',
                        expandir: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              BotaoPrincipal(
                texto: 'Salvar correção',
                icone: Icons.check,
                altura: 58,
                cor: ShemaColors.dourado,
                onPressed: () {
                  final colunas = [
                    colunaDaRevisao(_coluna1.text),
                    colunaDaRevisao(_coluna2.text),
                  ].where((coluna) => coluna.isNotEmpty).toList();
                  Navigator.of(context).pop(
                    widget.ficha.copyWith(
                      titulo: _titulo.text.trim(),
                      referencia: _referencia.text.trim().isEmpty
                          ? null
                          : _referencia.text.trim(),
                      colunas: colunas.isEmpty ? const [[]] : colunas,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Editor dos Versos: poema inteiro editável, sem notas nem S./A.
/// Salvar reaplica na Digital preservando notas e indicações.
class _EditorVersosScreen extends StatefulWidget {
  const _EditorVersosScreen({required this.texto});
  final String texto;

  @override
  State<_EditorVersosScreen> createState() => _EditorVersosScreenState();
}

class _EditorVersosScreenState extends State<_EditorVersosScreen> {
  late final _controlador = TextEditingController(text: widget.texto);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Cabecalho(titulo: 'Corrigir frase'),
              const SizedBox(height: 14),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: sombrasFlutuantes(
                      ShemaColors.dourado,
                      elevacao: 0.65,
                    ),
                  ),
                  child: TextField(
                    controller: _controlador,
                    expands: true,
                    maxLines: null,
                    autofocus: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.55,
                      color: ShemaColors.tinta,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: ShemaColors.marfim.withValues(alpha: 0.97),
                      hintText: 'Versos do canto',
                      contentPadding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              BotaoPrincipal(
                texto: 'Salvar correção',
                icone: Icons.check,
                altura: 58,
                cor: ShemaColors.dourado,
                onPressed: () =>
                    Navigator.of(context).pop(_controlador.text.trim()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escanear ficha qualquer: reconhece o canto e salva na página certa
// ---------------------------------------------------------------------------

class CantoReconhecido {
  const CantoReconhecido({required this.canto, required this.confianca});
  final CantoCaminho canto;
  final double confianca;
}

String _normalizarTitulo(String texto) {
  var normalizado = texto.toLowerCase();
  const acentos = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };
  acentos.forEach((de, para) => normalizado = normalizado.replaceAll(de, para));
  return normalizado
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');
}

double _similaridade(String a, String b) {
  if (a.isEmpty || b.isEmpty) return 0;
  if (a == b) return 1;
  if (a.contains(b) || b.contains(a)) return 0.92;
  final tokensA = a.split(' ').toSet();
  final tokensB = b.split(' ').toSet();
  final intersecao = tokensA.intersection(tokensB).length;
  final uniao = tokensA.union(tokensB).length;
  final jaccard = uniao == 0 ? 0.0 : intersecao / uniao;
  // Distância de edição normalizada, para título lido com erro.
  final linhas = List.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    var anterior = linhas[0];
    linhas[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final custo = a[i - 1] == b[j - 1] ? 0 : 1;
      final atual = math.min(
        math.min(linhas[j] + 1, linhas[j - 1] + 1),
        anterior + custo,
      );
      anterior = linhas[j];
      linhas[j] = atual;
    }
  }
  final edicao = 1 - linhas[b.length] / math.max(a.length, b.length);
  return math.max(jaccard, edicao);
}

/// Reconhece a que canto do catálogo a ficha pertence pelo título
/// lido pela IA, tolerando acento, caixa e erro pequeno de leitura.
CantoReconhecido? reconhecerCantoDaFicha(
  String titulo, [
  List<CantoCaminho> catalogo = catalogoCantosCaminho,
]) {
  final alvo = _normalizarTitulo(titulo);
  if (alvo.isEmpty) return null;
  CantoReconhecido? melhor;
  for (final canto in catalogo) {
    final confianca = _similaridade(alvo, _normalizarTitulo(canto.nome));
    if (melhor == null || confianca > melhor.confianca) {
      melhor = CantoReconhecido(canto: canto, confianca: confianca);
    }
  }
  return melhor;
}

/// Escanear uma ficha qualquer a partir da lista de cantos: trata,
/// a IA reconstrói, o app reconhece o canto pelo título e salva
/// escaneada + digital + transcrita na página certa dele.
class EscanearFichaQualquerScreen extends StatefulWidget {
  const EscanearFichaQualquerScreen({
    super.key,
    this.base,
    this.seletorFoto,
    this.reconstrutorIa,
    this.catalogo = catalogoCantosCaminho,
  });
  final Directory? base;
  final SeletorFotoFicha? seletorFoto;
  final ReconstrutorIa? reconstrutorIa;
  final List<CantoCaminho> catalogo;

  @override
  State<EscanearFichaQualquerScreen> createState() =>
      _EscanearFichaQualquerScreenState();
}

class _EscanearFichaQualquerScreenState
    extends State<EscanearFichaQualquerScreen> {
  bool _ocupado = false;

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Sem escolher canto antes e sem foto automática: ele
  /// enquadra (verde = reconhecida), toca no botão manual,
  /// ajusta os quatro cantos e só depois a IA reconstrói e
  /// transcreve na revisão, com o canto reconhecido. Salvar é
  /// o toque final; trocar de canto, só se reconhecer errado.
  Future<void> _escanear() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      final captura = await _capturarFotoFicha(context, widget.seletorFoto);
      if (captura.bytes == null || !mounted) return;
      final resultado = await Navigator.of(context)
          .push<_ResultadoRevisaoFicha>(
            MaterialPageRoute<_ResultadoRevisaoFicha>(
              builder: (_) => _RecorteFichaScreen(
                canto: const CantoCaminho(
                  nome: 'Ficha',
                  etapa: '',
                  cor: 'Branco',
                ),
                bytesFoto: captura.bytes!,
                cantosIniciais: captura.cantos,
                base: widget.base,
                reconstrutorIa: widget.reconstrutorIa,
                reconhecerCanto: true,
                catalogo: widget.catalogo,
                seletorFoto: widget.seletorFoto,
              ),
            ),
          );
      if (resultado != null && mounted) {
        Navigator.of(context).pop(resultado.canto);
      }
    } catch (_) {
      if (mounted) _aviso('Não consegui abrir a foto. Tenta de novo.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Cabecalho(titulo: 'Escanear ficha'),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.document_scanner,
                      size: 88,
                      color: ShemaColors.douradoClaro,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Escaneia qualquer ficha',
                      textAlign: TextAlign.center,
                      style: estiloTitulo(28),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Enquadra até ficar verde e toca para '
                      'fotografar. O Dabar recorta, reconstrói, '
                      'transcreve e reconhece o canto.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.45,
                        color: ShemaColors.areia,
                      ),
                    ),
                  ],
                ),
              ),
              BotaoPrincipal(
                texto: 'Escanear',
                icone: Icons.photo_camera,
                altura: 58,
                cor: ShemaColors.dourado,
                onPressed: _ocupado ? null : _escanear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EscolherCantoFichaScreen extends StatefulWidget {
  const _EscolherCantoFichaScreen({required this.catalogo});
  final List<CantoCaminho> catalogo;

  @override
  State<_EscolherCantoFichaScreen> createState() =>
      _EscolherCantoFichaScreenState();
}

class _EscolherCantoFichaScreenState extends State<_EscolherCantoFichaScreen> {
  final _busca = TextEditingController();
  String _termo = '';

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final termo = _normalizarTitulo(_termo);
    final cantos = [
      for (final canto in widget.catalogo)
        if (termo.isEmpty || _normalizarTitulo(canto.nome).contains(termo))
          canto,
    ];
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Cabecalho(titulo: 'Qual é o canto?'),
              const SizedBox(height: 14),
              CampoDabar(
                rotulo: 'Buscar',
                controller: _busca,
                dica: 'nome do canto',
                icone: Icons.search,
                aoMudar: (texto) => setState(() => _termo = texto),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: cantos.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final canto = cantos[i];
                    return Vidro(
                      cor: ShemaColors.superficieLimpa,
                      raio: BorderRadius.circular(20),
                      alphaTopo: .9,
                      alphaBase: .8,
                      elevacao: .5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      onTap: () => Navigator.of(context).pop(canto),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Color(corFundoCanto(canto.cor)),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Icon(
                              Icons.music_note,
                              size: 20,
                              color: ShemaColors.tinta,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  canto.nome,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: ShemaColors.marfim,
                                  ),
                                ),
                                Text(
                                  '${canto.cor} · ${canto.etapa}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: ShemaColors.areia,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
