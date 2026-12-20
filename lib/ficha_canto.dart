/// Ficha física do canto, escaneada pelo próprio Cainã.
///
/// A ficha dele, escaneada na câmera do próprio Shemá
/// (`camera_ficha.dart`, reconhecimento contínuo com captura
/// automática) ou vinda da galeria, é recortada no formato exato
/// da ficha (detecção das bordas com ajuste manual dos cantos) e
/// passa por análise visual no aparelho (ML Kit, sem servidor):
/// uma leitura sem o vermelho traz título, referência e versos;
/// outra só com o vermelho traz as notas nas posições. Daí nasce
/// a ficha digital de verdade (`ficha_digital.dart`) — título,
/// referência, duas colunas, versos, indicações S./A. e notas
/// vermelhas redesenhados em código, nunca a foto tratada. A
/// transcrição separada traz só os versos, sem notas e sem as
/// indicações, como um poema. A detecção dos cantos usa a
/// saturação (papel branco é dessaturado; tecido claro, não),
/// porque só a luminância cola a ficha no fundo claro — validado
/// na foto real da ficha dele em 2026-12-20. Ficha digital e
/// transcrição ficam SÓ no celular, ligadas ao canto — nada disso
/// entra no repositório nem é partilhado pela sala. Tudo é
/// revisável antes de guardar: o app não promete perfeição, quem
/// confere é ele.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'camera_ficha.dart';
import 'cantos_caminho.dart';
import 'ficha_digital.dart';
import 'ficha_fusao.dart';
import 'theme.dart';

export 'ficha_digital.dart';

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
  const FichaGuardada({this.imagem, required this.texto, this.digital});

  /// Foto tratada de versões antigas, só como reserva de exibição.
  /// Ficha nova guarda a versão digital redesenhada, não a foto.
  final File? imagem;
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

Future<FichaGuardada?> carregarFicha(
  String nomeCanto, [
  Directory? base,
]) async {
  final pasta = await pastaFichas(base);
  final slug = slugFicha(nomeCanto);
  final imagem = File('${pasta.path}/$slug.jpg');
  final digitalArquivo = File('${pasta.path}/$slug.json');
  final temImagem = await imagem.exists();
  final digital = await digitalArquivo.exists()
      ? FichaDigital.fromJsonString(await digitalArquivo.readAsString())
      : null;
  if (!temImagem && digital == null) return null;
  final textoArquivo = File('${pasta.path}/$slug.txt');
  return FichaGuardada(
    imagem: temImagem ? imagem : null,
    texto: await textoArquivo.exists() ? await textoArquivo.readAsString() : '',
    digital: digital,
  );
}

/// Guarda a ficha digital redesenhada (JSON) e a transcrição-poema.
/// [imagemTratada] só é gravada quando não há versão digital —
/// caminho antigo/reserva; com digital, a foto não é guardada.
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
  if (digital != null) {
    await File('${pasta.path}/$slug.json')
        .writeAsString(digital.toJsonString(), flush: true);
    final fotoAntiga = File('${pasta.path}/$slug.jpg');
    if (await fotoAntiga.exists()) await fotoAntiga.delete();
  } else if (imagemTratada != null) {
    imagem = File('${pasta.path}/$slug.jpg');
    await imagem.writeAsBytes(imagemTratada, flush: true);
  }
  await File('${pasta.path}/$slug.txt').writeAsString(texto, flush: true);
  return FichaGuardada(imagem: imagem, texto: texto, digital: digital);
}

Future<void> apagarFicha(String nomeCanto, [Directory? base]) async {
  final pasta = await pastaFichas(base);
  final slug = slugFicha(nomeCanto);
  for (final extensao in ['jpg', 'txt', 'json']) {
    final arquivo = File('${pasta.path}/$slug.$extensao');
    if (await arquivo.exists()) await arquivo.delete();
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
  const ladoAnalise = 360;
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
CantosFicha? detectarCantosSaturacao(Uint8List rgb, int largura, int altura) {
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
    final cantos = _quadDaMascara(mascara, largura, altura);
    if (cantos != null) return cantos;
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
) {
  if (largura < 40 || altura < 40) return cantosPadrao;
  if (luminancia.length < largura * altura) return cantosPadrao;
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
    if (quad != null) return quad;
  }
  return cantosPadrao;
}

/// Máscara binária -> quadrilátero da ficha, ou `null` sem
/// confiança. Pipeline validado na foto real: fechamento 3×3
/// duas vezes, maior componente, preencher buracos (texto e
/// acordes dentro do papel), fecho convexo, Douglas-Peucker
/// adaptativo até 4 vértices, validação de área/convexidade/
/// preenchimento e encolhimento de ~0,5% ao centroide (a borda
/// da máscara inclui o halo claro da foto; encolher pousa o
/// recorte dentro do papel).
CantosFicha? _quadDaMascara(Uint8List mascara, int largura, int altura) {
  // Teto de análise: máscara maior que ~360px no lado maior é
  // reduzida por pooling (qualquer pixel da ficha no bloco
  // marca o bloco). Os cantos normalizados não mudam além de
  // ~1 bloco, e o custo fica limitado no fluxo ao vivo.
  final maiorLado = math.max(largura, altura);
  if (maiorLado > 360) {
    final fator = (maiorLado / 360).ceil();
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
    if (seno < 0.30) return null;
  }

  final centroide = Offset(
    cantos.fold(0.0, (s, c) => s + c.dx) / 4,
    cantos.fold(0.0, (s, c) => s + c.dy) / 4,
  );
  return [
    for (final c in cantos)
      Offset(
        ((centroide.dx + (c.dx - centroide.dx) * 0.995) / (largura - 1)).clamp(
          0.0,
          1.0,
        ),
        ((centroide.dy + (c.dy - centroide.dy) * 0.995) / (altura - 1)).clamp(
          0.0,
          1.0,
        ),
      ),
  ];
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
  if (maiorLado > 1800) {
    largura = (largura * 1800 / maiorLado).round();
    altura = (altura * 1800 / maiorLado).round();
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
    imagem: Uint8List.fromList(img.encodeJpg(base, quality: 90)),
    imagemOcr: Uint8List.fromList(
      img.encodeJpg(
        removerAcordesImagem(base, limiarVermelhidade: 16, dilatacao: 1),
        quality: 92,
      ),
    ),
  );
}

/// Foto + cantos -> JPEG da ficha recortada e reconstruída
/// (versão de exibição, com as notas).
Uint8List processarFicha(Uint8List bytesFoto, CantosFicha cantos) =>
    processarFichaCompleta(bytesFoto, cantos).imagem;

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
) async => (await processarFichaCompletaEmIsolate(bytesFoto, cantos)).imagem;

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
/// Shemá — nunca no app de câmera do celular.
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

class FichaCantoScreen extends StatefulWidget {
  const FichaCantoScreen({
    super.key,
    required this.canto,
    this.base,
    this.seletorFoto,
    this.transcritor,
    this.analisador,
  });
  final CantoCaminho canto;

  /// Só para teste e print.
  final Directory? base;
  final SeletorFotoFicha? seletorFoto;
  final TranscritorFicha? transcritor;
  final AnalisadorFicha? analisador;

  @override
  State<FichaCantoScreen> createState() => _FichaCantoScreenState();
}

class _FichaCantoScreenState extends State<FichaCantoScreen> {
  FichaGuardada? _ficha;
  bool _carregando = true;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _recarregar();
  }

  Future<void> _recarregar() async {
    final ficha = await carregarFicha(widget.canto.nome, widget.base);
    if (mounted) {
      setState(() {
        _ficha = ficha;
        _carregando = false;
      });
    }
  }

  Future<void> _escanear(bool camera) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      Uint8List? bytes;
      CantosFicha? cantosAoVivo;
      if (camera && widget.seletorFoto == null) {
        // Câmera do próprio Shemá, guiada por regiões: ficha
        // inteira, depois ele aproxima e passa cabeçalho e
        // coluna por coluna enquanto a sessão coleta, funde,
        // monta e confere, pedindo repassar só onde falta
        // clareza. Sem abrir o app de câmera do celular.
        final sessao = SessaoEscaneamentoFicha(
          tituloFallback: widget.canto.nome,
        );
        final resultado = await Navigator.of(context)
            .push<ResultadoCameraFicha>(
              MaterialPageRoute<ResultadoCameraFicha>(
                builder: (_) => CameraFichaScreen(
                  etapasGuiadas: EtapaGuiada.values,
                  conferirEtapa: sessao.conferir,
                ),
              ),
            );
        if (!mounted) return;
        if (resultado?.usarGaleria ?? false) {
          bytes = await _escolherFoto(false);
        } else if (resultado?.guiadoConcluido ?? false) {
          final guardada = await Navigator.of(context).push<FichaGuardada>(
            MaterialPageRoute<FichaGuardada>(
              builder: (_) => _RevisaoFichaScreen(
                canto: widget.canto,
                imagemTratada:
                    sessao.imagemInteiraTratada ??
                    resultado!.bytesFoto ??
                    Uint8List(0),
                base: widget.base,
                resultadoPronto: sessao.resultadoFinal(),
                clarezasGuiadas: sessao.clarezasPorEtapa,
                conferencia: sessao.conferencia,
              ),
            ),
          );
          if (guardada != null && mounted) {
            setState(() => _ficha = guardada);
          }
          return;
        } else {
          bytes = resultado?.bytesFoto;
          cantosAoVivo = resultado?.cantos;
        }
      } else {
        bytes = await (widget.seletorFoto ?? _escolherFoto)(camera);
      }
      if (bytes == null || !mounted) return;
      final guardada = await Navigator.of(context).push<FichaGuardada>(
        MaterialPageRoute<FichaGuardada>(
          builder: (_) => _RecorteFichaScreen(
            canto: widget.canto,
            bytesFoto: bytes!,
            cantosIniciais: cantosAoVivo,
            base: widget.base,
            transcritor: widget.transcritor,
            analisador: widget.analisador,
          ),
        ),
      );
      if (guardada != null && mounted) setState(() => _ficha = guardada);
    } catch (_) {
      if (mounted) _aviso('Não consegui abrir a foto. Tenta de novo.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    final ficha = _ficha;
    final deitado = MediaQuery.orientationOf(context) == Orientation.landscape;
    final areaFicha = _carregando
        ? const Center(child: CircularProgressIndicator())
        : ficha == null
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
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
          )
        : ficha.digital != null
        ? Center(
            child: FichaDigitalView(
              ficha: ficha.digital!,
              zoom: true,
              corPapel: _corPapelFicha(widget.canto),
            ),
          )
        : ficha.imagem != null
        ? Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: sombrasFlutuantes(ShemaColors.dourado),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                ficha.imagem!,
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
          )
        : const SizedBox.shrink();
    final botoes = <Widget>[
      if (ficha != null) ...[
        Row(
          children: [
            Expanded(
              child: BotaoPrincipal(
                texto: 'Ler o texto',
                icone: Icons.menu_book,
                altura: 56,
                cor: ShemaColors.dourado,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _TextoFichaScreen(
                      canto: widget.canto,
                      texto: ficha.texto,
                    ),
                  ),
                ),
              ),
            ),
            if (ficha.digital != null) ...[
              const SizedBox(width: 9),
              Expanded(
                child: BotaoPrincipal(
                  texto: 'Editar ficha',
                  icone: Icons.edit_note,
                  altura: 56,
                  cor: ShemaColors.oliva,
                  onPressed: () async {
                    final editada = await Navigator.of(context)
                        .push<FichaDigital>(
                          MaterialPageRoute<FichaDigital>(
                            builder: (_) => _EditorFichaDigitalScreen(
                              ficha: ficha.digital!,
                            ),
                          ),
                        );
                    if (editada == null || !mounted) return;
                    final guardada = await guardarFicha(
                      widget.canto.nome,
                      null,
                      transcricaoDaFichaDigital(editada),
                      widget.base,
                      editada,
                    );
                    if (mounted) setState(() => _ficha = guardada);
                  },
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 9),
      ],
      Row(
        children: [
          Expanded(
            child: BotaoPrincipal(
              texto: ficha == null ? 'Escanear' : 'Escanear de novo',
              icone: Icons.photo_camera,
              altura: 56,
              cor: ShemaColors.oliva,
              onPressed: _ocupado ? null : () => _escanear(true),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: BotaoPrincipal(
              texto: 'Galeria',
              icone: Icons.photo_library,
              altura: 56,
              cor: ShemaColors.azul,
              onPressed: _ocupado ? null : () => _escanear(false),
            ),
          ),
        ],
      ),
      if (ficha != null) ...[
        const SizedBox(height: 9),
        Semantics(
          button: true,
          child: Vidro(
            cor: ShemaColors.tijolo,
            raio: BorderRadius.circular(999),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            alphaTopo: 0.94,
            alphaBase: 0.86,
            elevacao: 0.7,
            onTap: () async {
              await apagarFicha(widget.canto.nome, widget.base);
              if (mounted) setState(() => _ficha = null);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.delete_outline,
                  size: 21,
                  color: corTextoSobre(ShemaColors.tijolo),
                ),
                const SizedBox(width: 8),
                Text(
                  'Apagar minha ficha',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: corTextoSobre(ShemaColors.tijolo),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ];
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: deitado
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: areaFicha),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 330,
                      child: Column(
                        children: [
                          Cabecalho(titulo: widget.canto.nome),
                          const Spacer(),
                          ...botoes,
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Cabecalho(titulo: widget.canto.nome),
                    const SizedBox(height: 10),
                    Expanded(child: areaFicha),
                    const SizedBox(height: 14),
                    ...botoes,
                  ],
                ),
        ),
      ),
    );
  }
}

/// Ajuste dos cantos sobre a foto: arrastar cada canto até a borda
/// exata da ficha.
class _RecorteFichaScreen extends StatefulWidget {
  const _RecorteFichaScreen({
    required this.canto,
    required this.bytesFoto,
    this.cantosIniciais,
    this.base,
    this.transcritor,
    this.analisador,
  });
  final CantoCaminho canto;
  final Uint8List bytesFoto;

  /// Cantos vistos ao vivo na câmera do Shemá, quando houver.
  final CantosFicha? cantosIniciais;
  final Directory? base;
  final TranscritorFicha? transcritor;
  final AnalisadorFicha? analisador;

  @override
  State<_RecorteFichaScreen> createState() => _RecorteFichaScreenState();
}

class _RecorteFichaScreenState extends State<_RecorteFichaScreen> {
  late CantosFicha _cantos;
  bool _processando = false;
  Size _fotoTamanho = const Size(3, 4);

  @override
  void initState() {
    super.initState();
    _cantos = widget.cantosIniciais ?? detectarCantosBytes(widget.bytesFoto);
    final foto = img.decodeImage(widget.bytesFoto);
    if (foto != null) {
      final orientada = img.bakeOrientation(foto);
      _fotoTamanho = Size(
        orientada.width.toDouble(),
        orientada.height.toDouble(),
      );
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
      final processada = await processarFichaCompletaEmIsolate(
        widget.bytesFoto,
        _cantos,
      );
      if (!mounted) return;
      final guardada = await Navigator.of(context).push<FichaGuardada>(
        MaterialPageRoute<FichaGuardada>(
          builder: (_) => _RevisaoFichaScreen(
            canto: widget.canto,
            imagemTratada: processada.imagem,
            base: widget.base,
            transcritor: widget.transcritor,
            analisador: widget.analisador,
          ),
        ),
      );
      if (guardada != null && mounted) Navigator.of(context).pop(guardada);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não consegui reconstruir. Tenta escanear de novo.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _processando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Ajusta os cantos'),
              const SizedBox(height: 10),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limites) {
                    final caixa = Size(limites.maxWidth, limites.maxHeight);
                    final foto = _retanguloFoto(caixa);
                    return Stack(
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
                            ),
                          ),
                        ),
                        for (var i = 0; i < 4; i++)
                          Positioned(
                            left: foto.left + _cantos[i].dx * foto.width - 26,
                            top: foto.top + _cantos[i].dy * foto.height - 26,
                            child: GestureDetector(
                              onPanUpdate: (detalhes) {
                                setState(() {
                                  final atual = _cantos[i];
                                  _cantos[i] = Offset(
                                    (atual.dx + detalhes.delta.dx / foto.width)
                                        .clamp(0.0, 1.0),
                                    (atual.dy + detalhes.delta.dy / foto.height)
                                        .clamp(0.0, 1.0),
                                  );
                                });
                              },
                              child: Container(
                                width: 52,
                                height: 52,
                                decoration: decoracaoVidro(
                                  cor: ShemaColors.dourado,
                                  raio: BorderRadius.circular(999),
                                  alphaTopo: 0.97,
                                  alphaBase: 0.90,
                                  elevacao: 0.9,
                                ),
                                child: const Icon(
                                  Icons.open_with,
                                  color: ShemaColors.tinta,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              BotaoPrincipal(
                texto: _processando ? 'Analisando…' : 'Analisar a ficha',
                icone: Icons.crop,
                altura: 58,
                cor: ShemaColors.dourado,
                onPressed: _processando ? null : _recortar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuadPainter extends CustomPainter {
  const _QuadPainter({required this.cantos, required this.retangulo});
  final CantosFicha cantos;
  final Rect retangulo;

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
    canvas.drawPath(
      caminho,
      Paint()
        ..color = ShemaColors.dourado.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill,
    );
    // Sem linha dura: o recorte se mostra pelo véu dourado e
    // pelo halo desfocado em volta dele.
    canvas.drawPath(
      caminho,
      Paint()
        ..color = ShemaColors.douradoClaro.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 9),
    );
  }

  @override
  bool shouldRepaint(_QuadPainter antigo) =>
      antigo.cantos != cantos || antigo.retangulo != retangulo;
}

/// Revisão antes de guardar: a ficha digital redesenhada em
/// cima (a foto só aparece para comparar), editor estruturado e
/// transcrição-poema editável embaixo.
class _RevisaoFichaScreen extends StatefulWidget {
  const _RevisaoFichaScreen({
    required this.canto,
    required this.imagemTratada,
    this.base,
    this.transcritor,
    this.analisador,
    this.resultadoPronto,
    this.clarezasGuiadas,
    this.conferencia,
  });
  final CantoCaminho canto;

  /// Ficha endireitada, fonte da análise visual. Não é guardada:
  /// o que fica é a versão digital redesenhada.
  final Uint8List imagemTratada;
  final Directory? base;
  final TranscritorFicha? transcritor;
  final AnalisadorFicha? analisador;

  /// Escaneamento guiado já coletou, fundiu e conferiu: a
  /// revisão abre com a ficha pronta e o mapa de clareza, sem
  /// ele precisar analisar texto. Editor é só reserva.
  final ResultadoAnaliseFicha? resultadoPronto;
  final Map<EtapaGuiada, double>? clarezasGuiadas;
  final ConferenciaFicha? conferencia;

  @override
  State<_RevisaoFichaScreen> createState() => _RevisaoFichaScreenState();
}

class _RevisaoFichaScreenState extends State<_RevisaoFichaScreen> {
  final _controlador = TextEditingController();
  FichaDigital? _digital;
  bool _analisando = true;
  bool _salvando = false;
  bool _mostrarFoto = false;

  @override
  void initState() {
    super.initState();
    _analisar();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _analisar() async {
    try {
      final ResultadoAnaliseFicha resultado;
      if (widget.resultadoPronto != null) {
        resultado = widget.resultadoPronto!;
        if (mounted) {
          setState(() {
            _digital = resultado.digital;
            _controlador.text = resultado.transcricao;
          });
        }
        return;
      }
      if (widget.analisador != null) {
        resultado = await widget.analisador!(widget.imagemTratada);
      } else if (widget.transcritor != null) {
        // Caminho injetado de teste: só poema, estrutura derivada.
        final temporario = File(
          '${Directory.systemTemp.path}/shema_transcricao.jpg',
        );
        temporario.writeAsBytesSync(widget.imagemTratada, flush: true);
        final texto = await widget.transcritor!(temporario.path);
        if (temporario.existsSync()) temporario.deleteSync();
        resultado = ResultadoAnaliseFicha(
          digital: fichaDigitalDaTranscricao(
            texto,
            tituloFallback: widget.canto.nome,
          ),
          transcricao: texto,
        );
      } else {
        resultado = await analisarFichaDigitalBytes(
          widget.imagemTratada,
          tituloFallback: widget.canto.nome,
        );
      }
      if (mounted) {
        setState(() {
          _digital = resultado.digital;
          _controlador.text = resultado.transcricao;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _digital = FichaDigital(
            titulo: widget.canto.nome.toUpperCase(),
            colunas: const [[]],
          );
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não deu para analisar. Edita a ficha aqui.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _analisando = false);
    }
  }

  Future<void> _editar() async {
    final digital = _digital;
    if (digital == null) return;
    // O poema editado entra na ficha antes de abrir o editor.
    final atual = aplicarTranscricaoEditada(digital, _controlador.text);
    final editada = await Navigator.of(context).push<FichaDigital>(
      MaterialPageRoute<FichaDigital>(
        builder: (_) => _EditorFichaDigitalScreen(ficha: atual),
      ),
    );
    if (editada != null && mounted) {
      setState(() {
        _digital = editada;
        _controlador.text = transcricaoDaFichaDigital(editada);
      });
    }
  }

  Future<void> _salvar() async {
    final digital = _digital;
    if (_salvando || digital == null) return;
    setState(() => _salvando = true);
    final poema = _controlador.text.trim();
    final digitalFinal = aplicarTranscricaoEditada(digital, poema);
    final guardada = await guardarFicha(
      widget.canto.nome,
      null,
      poema,
      widget.base,
      digitalFinal,
    );
    if (mounted) Navigator.of(context).pop(guardada);
  }

  @override
  Widget build(BuildContext context) {
    final digital = _digital;
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              const Cabecalho(titulo: 'Confere a ficha'),
              if (widget.clarezasGuiadas != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final etapa in EtapaGuiada.values.skip(1))
                      Builder(
                        builder: (_) {
                          final clareza = widget.clarezasGuiadas![etapa] ?? 0;
                          final cor = clareza >= 0.80
                              ? const Color(0xFF2E7D46)
                              : clareza >= 0.5
                              ? ShemaColors.dourado
                              : const Color(0xFFB3261E);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            // Sem anel: o papel tinge na cor da
                            // clareza e flutua sobre sombra macia.
                            decoration: decoracaoVidro(
                              cor: Color.lerp(ShemaColors.marfim, cor, 0.38)!,
                              raio: BorderRadius.circular(999),
                              alphaTopo: 0.97,
                              alphaBase: 0.92,
                              elevacao: 0.6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  clareza >= 0.80
                                      ? Icons.check_circle
                                      : Icons.visibility_off,
                                  color: cor,
                                  size: 17,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  etapa.rotuloCurto,
                                  style: const TextStyle(
                                    color: ShemaColors.tinta,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Expanded(
                flex: 6,
                child: _analisando || digital == null
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Analisando a ficha…'),
                          ],
                        ),
                      )
                    : _mostrarFoto
                    ? Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: sombrasFlutuantes(ShemaColors.dourado),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.memory(
                            widget.imagemTratada,
                            fit: BoxFit.contain,
                            width: double.infinity,
                          ),
                        ),
                      )
                    : Center(
                        child: FichaDigitalView(
                          ficha: digital,
                          zoom: true,
                          corPapel: _corPapelFicha(widget.canto),
                        ),
                      ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: BotaoPrincipal(
                      texto: _mostrarFoto ? 'Ficha digital' : 'Ver foto',
                      icone: _mostrarFoto
                          ? Icons.description
                          : Icons.photo_camera,
                      altura: 50,
                      cor: ShemaColors.azul,
                      onPressed: _analisando
                          ? null
                          : () => setState(() => _mostrarFoto = !_mostrarFoto),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: BotaoPrincipal(
                      texto: 'Editar ficha',
                      icone: Icons.edit_note,
                      altura: 50,
                      cor: ShemaColors.oliva,
                      onPressed: _analisando ? null : _editar,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                flex: 4,
                // Papel flutuante: sem borda, só a sombra dourada.
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: sombrasFlutuantes(
                      ShemaColors.dourado,
                      elevacao: 0.75,
                    ),
                  ),
                  child: TextField(
                    controller: _controlador,
                    expands: true,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.45,
                      color: ShemaColors.tinta,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: ShemaColors.marfim.withValues(alpha: 0.97),
                      hintText: 'Texto da ficha',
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
                ),
              ),
              const SizedBox(height: 12),
              BotaoPrincipal(
                texto: 'Salvar minha ficha',
                icone: Icons.check,
                altura: 58,
                cor: ShemaColors.dourado,
                onPressed: _analisando || _salvando ? null : _salvar,
              ),
            ],
          ),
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
              const Cabecalho(titulo: 'Editar ficha'),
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
                texto: 'Pronto',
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

class _TextoFichaScreen extends StatelessWidget {
  const _TextoFichaScreen({required this.canto, required this.texto});
  final CantoCaminho canto;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Cabecalho(titulo: canto.nome),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: decoracaoVidro(
                    cor: Color(corFundoCanto(canto.cor)),
                    raio: BorderRadius.circular(24),
                    alphaTopo: 0.97,
                    alphaBase: 0.92,
                    elevacao: 1,
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      texto.isEmpty ? 'Sem texto ainda.' : texto,
                      style: const TextStyle(
                        fontSize: 19,
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: ShemaColors.tinta,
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
  }
}
