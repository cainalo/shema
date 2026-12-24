/// Câmera do próprio Dabar para escanear a ficha do canto.
///
/// Pedido do Cainã (2026-12-19, reforçado em 2026-12-20): ele não
/// quer tirar foto — o próprio app escaneia enquanto a câmera roda.
/// Reconhecimento visual contínuo da ficha no fluxo de imagens
/// (bordas pela saturação do papel nos planos de cor, área,
/// estabilidade, nitidez, brilho), estado claro na
/// tela e captura AUTOMÁTICA do melhor quadro quando a ficha está
/// estável e nítida, sem apertar botão. Daí recorte, análise
/// visual e ficha digital redesenhada em código, com as notas;
/// transcrição separada só com os versos, sem notas e sem S./A. (ver
/// `ficha_canto.dart`). O botão manual fica só como reserva
/// discreta, e a galeria como opção secundária na tela da ficha.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'ficha_canto.dart';
import 'tags_simetricas.dart';
import 'theme.dart';

// ---------------------------------------------------------------------------
// Detecção em tempo real (funções puras, testáveis sem câmera)
// ---------------------------------------------------------------------------

/// Endireita um quadro do sensor (deitado) para em pé, com
/// [canais] bytes por pixel (1 = luminância, 3 = RGB).
Uint8List endireitarQuadro(
  Uint8List quadro,
  int largura,
  int altura, {
  int canais = 1,
  bool girar90 = true,
}) {
  if (!girar90) return quadro;
  final saida = Uint8List(largura * altura * canais);
  // Girar 90° no sentido horário: o sensor deitado vira em pé.
  for (var y = 0; y < largura; y++) {
    for (var x = 0; x < altura; x++) {
      final de = ((altura - 1 - x) * largura + y) * canais;
      final para = (y * altura + x) * canais;
      for (var c = 0; c < canais; c++) {
        saida[para + c] = quadro[de + c];
      }
    }
  }
  return saida;
}

/// Endireita a luminância do sensor (deitado) para em pé.
Uint8List endireitarLuminancia(
  Uint8List luminancia,
  int largura,
  int altura, {
  bool girar90 = true,
}) => endireitarQuadro(luminancia, largura, altura, girar90: girar90);

/// Cantos da ficha a partir de um quadro do fluxo.
///
/// [luminancia] é o plano Y (Android) já reduzido e [rgb], quando
/// os planos de cor estão disponíveis, o RGB entrelaçado do
/// mesmo quadro reduzido; [largura]×[altura] no sensor
/// (deitado), endireitado para em pé antes da detecção. Com cor,
/// quem manda é a máscara de saturação (papel dessaturado contra
/// tecido claro saturado — só luminância cola os dois, como na
/// foto real); sem cor, ou sem ficha na máscara, cai para o
/// Otsu em luminância. Devolve `null` sem ficha com confiança.
CantosFicha? detectarCantosQuadro(
  Uint8List luminancia,
  int largura,
  int altura, {
  Uint8List? rgb,
  bool girar90 = true,
}) {
  if (largura < 40 || altura < 40) return null;
  if (luminancia.length < largura * altura) return null;
  final larguraPe = girar90 ? altura : largura;
  final alturaPe = girar90 ? largura : altura;
  if (rgb != null && rgb.length >= largura * altura * 3) {
    final rgbEmPe = endireitarQuadro(
      rgb,
      largura,
      altura,
      canais: 3,
      girar90: girar90,
    );
    final porSaturacao = detectarCantosSaturacao(rgbEmPe, larguraPe, alturaPe);
    if (porSaturacao != null) return porSaturacao;
  }
  final emPe = endireitarLuminancia(
    luminancia,
    largura,
    altura,
    girar90: girar90,
  );
  final cantos = detectarCantosLuminancia(emPe, larguraPe, alturaPe);
  if (identical(cantos, cantosPadrao)) return null;
  return cantos;
}

/// Estado do escaneamento ao vivo, mostrado na tela.
enum EstadoEscaneamento {
  /// Nenhuma ficha reconhecida ainda.
  procurando,

  /// Ficha vista, mas mexendo, longe, escura ou desfocada.
  seguraFirme,

  /// Estável e nítida: acumulando quadros bons.
  quase,

  /// Capturando o melhor quadro.
  escaneando,
}

/// Qualidade de um quadro do fluxo, medida dentro da ficha.
class QualidadeQuadro {
  const QualidadeQuadro({
    required this.estado,
    required this.mensagem,
    required this.progresso,
    this.cantos,
    this.area = 0,
    this.nitidez = 0,
    this.brilho = 0,
    this.movimento = 1,
    this.pronto = false,
  });

  final EstadoEscaneamento estado;

  /// Texto curto e claro para a tela ("Segura firme", "Quase…").
  final String mensagem;

  /// 0..1 até o verde de reconhecida/focada.
  final double progresso;

  /// Cantos suavizados da ficha, quando detectada.
  final CantosFicha? cantos;

  /// Fração do quadro ocupada pela ficha.
  final double area;

  /// 0..1, do gradiente dentro da ficha (foco).
  final double nitidez;

  /// Luminância média dentro da ficha, 0..255.
  final double brilho;

  /// Deslocamento médio dos cantos desde o quadro anterior.
  final double movimento;

  /// Estável e nítida por quadros suficientes: enquadramento
  /// verde e botão manual focado. Nunca fotografa sozinho.
  final bool pronto;
}

/// Reconhecimento contínuo da ficha no fluxo da câmera.
///
/// Cada quadro é medido (ficha detectada, área, estabilidade dos
/// cantos, nitidez/foco, brilho e contraste). Os cantos são
/// suavizados entre quadros e o verde só acende depois de
/// [quadrosNecessarios] quadros bons seguidos — um quadro
/// ruim derruba parte da sequência, perder a ficha zera. É função
/// de estado pura: testável com quadros sintéticos, sem câmera.
class AnalisadorEscaneamento {
  AnalisadorEscaneamento({this.quadrosNecessarios = 5});

  final int quadrosNecessarios;
  CantosFicha? _suavizados;
  int _sequencia = 0;

  CantosFicha? get cantosSuavizados => _suavizados;
  int get sequencia => _sequencia;

  void reiniciar() {
    _suavizados = null;
    _sequencia = 0;
  }

  QualidadeQuadro analisar(
    Uint8List luminancia,
    int largura,
    int altura, {
    Uint8List? rgb,
    bool girar90 = true,
  }) {
    if (largura < 40 || altura < 40 || luminancia.length < largura * altura) {
      return _perdida();
    }
    final emPe = endireitarLuminancia(
      luminancia,
      largura,
      altura,
      girar90: girar90,
    );
    final larguraPe = girar90 ? altura : largura;
    final alturaPe = girar90 ? largura : altura;
    // Com os planos de cor, a máscara de saturação manda (é ela
    // que separa papel de tecido claro); o Otsu em luminância é
    // só reserva para quadro sem cor ou papel na sombra.
    CantosFicha? detectados;
    if (rgb != null && rgb.length >= largura * altura * 3) {
      detectados = detectarCantosSaturacao(
        endireitarQuadro(rgb, largura, altura, canais: 3, girar90: girar90),
        larguraPe,
        alturaPe,
      );
    }
    detectados ??= detectarCantosLuminancia(emPe, larguraPe, alturaPe);
    if (identical(detectados, cantosPadrao)) return _perdida();

    // Estabilidade: quanto os cantos crus fugiram dos suavizados.
    final anteriores = _suavizados;
    var movimento = 0.0;
    if (anteriores != null) {
      for (var i = 0; i < 4; i++) {
        movimento += (detectados[i] - anteriores[i]).distance;
      }
      movimento /= 4;
    }
    _suavizados = anteriores == null
        ? detectados
        : [
            for (var i = 0; i < 4; i++)
              Offset.lerp(anteriores[i], detectados[i], 0.45)!,
          ];
    final cantos = _suavizados!;
    final area = _areaCantos(cantos);
    final medidas = _medir(emPe, larguraPe, alturaPe, cantos);
    final cortada = cantos.any(
      (c) => c.dx < 0.015 || c.dx > 0.985 || c.dy < 0.015 || c.dy > 0.985,
    );

    // O que impede a captura, em ordem de conserto pela pessoa.
    // Limiares calibrados na foto real da ficha dele (papel com
    // sombra forte de um lado, quadro reduzido a ~180px de
    // largura): a nitidez da ficha focada e enchendo a moldura
    // mede ~0,40 — o limiar antigo de 0,40 deixava a captura
    // automática oscilando no fio, sem nunca acumular sequência.
    String? problema;
    // A ficha enchendo a moldura da tela ocupa só ~0,26 do
    // quadro do sensor (a prévia cover corta as laterais):
    // limiar em 0,26 fazia a tela pedir "chega mais perto"
    // para sempre, mesmo com a ficha certinha na moldura.
    if (area < 0.16) {
      problema = 'Chega mais perto';
    } else if (cortada || area > 0.97) {
      problema = 'Enquadra a ficha inteira';
    } else if (medidas.brilho < 78 ||
        (medidas.contraste < 55 && medidas.brilho < 150)) {
      problema = 'Mais luz na ficha';
    } else if (medidas.brilho > 246) {
      problema = 'Luz demais na ficha';
    } else if (anteriores != null && movimento > 0.016) {
      problema = 'Segura firme';
    } else if (medidas.nitidez < 0.28) {
      problema = 'Segura firme para focar';
    }

    if (problema == null && anteriores != null) {
      _sequencia++;
    } else if (problema != null) {
      // Um quadro ruim custa um passo, não dois: com amostragem
      // de ~5 quadros/s e mão humana, -2 fazia a sequência
      // andar para trás mais rápido do que para a frente.
      _sequencia = math.max(0, _sequencia - 1);
    }
    final pronto = _sequencia >= quadrosNecessarios;
    final progresso = pronto
        ? 1.0
        : (0.12 + 0.88 * _sequencia / quadrosNecessarios).clamp(0.0, 1.0);
    return QualidadeQuadro(
      estado: pronto
          ? EstadoEscaneamento.escaneando
          : _sequencia >= 2
          ? EstadoEscaneamento.quase
          : EstadoEscaneamento.seguraFirme,
      mensagem: pronto
          ? 'Verde: toca para fotografar'
          : problema ?? (_sequencia >= 2 ? 'Quase…' : 'Segura firme'),
      progresso: progresso,
      cantos: cantos,
      area: area,
      nitidez: medidas.nitidez,
      brilho: medidas.brilho,
      movimento: movimento,
      pronto: pronto,
    );
  }

  QualidadeQuadro _perdida() {
    reiniciar();
    return const QualidadeQuadro(
      estado: EstadoEscaneamento.procurando,
      mensagem: 'Procurando a ficha',
      progresso: 0,
    );
  }

  double _areaCantos(CantosFicha cantos) {
    var soma = 0.0;
    for (var i = 0; i < 4; i++) {
      final a = cantos[i];
      final b = cantos[(i + 1) % 4];
      soma += a.dx * b.dy - b.dx * a.dy;
    }
    return soma.abs() / 2;
  }

  /// Brilho, contraste e nitidez dentro da ficha (caixa dos cantos
  /// com margem para dentro, para o fundo não contaminar).
  ({double brilho, double contraste, double nitidez}) _medir(
    Uint8List emPe,
    int largura,
    int altura,
    CantosFicha cantos,
  ) {
    var minX = 1.0, maxX = 0.0, minY = 1.0, maxY = 0.0;
    for (final c in cantos) {
      minX = math.min(minX, c.dx);
      maxX = math.max(maxX, c.dx);
      minY = math.min(minY, c.dy);
      maxY = math.max(maxY, c.dy);
    }
    final margemX = (maxX - minX) * 0.10;
    final margemY = (maxY - minY) * 0.08;
    final x0 = ((minX + margemX) * largura).floor().clamp(1, largura - 2);
    final x1 = ((maxX - margemX) * largura).ceil().clamp(x0 + 1, largura - 1);
    final y0 = ((minY + margemY) * altura).floor().clamp(1, altura - 2);
    final y1 = ((maxY - margemY) * altura).ceil().clamp(y0 + 1, altura - 1);

    final histograma = List<int>.filled(256, 0);
    var soma = 0.0;
    var somaGradiente2 = 0.0;
    var conta = 0;
    for (var y = y0; y < y1; y++) {
      final linha = y * largura;
      for (var x = x0; x < x1; x++) {
        final v = emPe[linha + x];
        histograma[v]++;
        soma += v;
        final gx = v - emPe[linha + x - 1];
        final gy = v - emPe[linha - largura + x];
        somaGradiente2 += gx * gx + gy * gy;
        conta++;
      }
    }
    if (conta == 0) return (brilho: 0, contraste: 0, nitidez: 0);
    int percentil(double fracao) {
      var acumulado = 0;
      for (var i = 0; i < 256; i++) {
        acumulado += histograma[i];
        if (acumulado >= conta * fracao) return i;
      }
      return 255;
    }

    // RMS do gradiente: traço focado tem borda forte e fina;
    // desfoque espalha a borda e o RMS despenca.
    final rms = math.sqrt(somaGradiente2 / (2 * conta));
    return (
      brilho: soma / conta,
      contraste: (percentil(0.92) - percentil(0.08)).toDouble(),
      nitidez: ((rms - 6) / 22).clamp(0.0, 1.0),
    );
  }
}

/// Retângulo onde a prévia realmente aparece cobrindo a tela
/// (cover): os cantos detectados vivem nesse retângulo.
Rect retanguloPrevia(Size tela, double proporcaoPrevia) {
  final escala = math.max(tela.width / proporcaoPrevia, tela.height);
  final largura = proporcaoPrevia * escala;
  final altura = escala;
  return Rect.fromLTWH(
    (tela.width - largura) / 2,
    (tela.height - altura) / 2,
    largura,
    altura,
  );
}

/// Recorte da moldura na foto: converte a moldura (coordenadas
/// de tela) para fração 0..1 da prévia — e portanto da foto já
/// orientada em pé, que cobre a tela do mesmo jeito (cover,
/// prévia transbordando). É esse recorte que a sessão corta da
/// captura antes do OCR: sem ele, a foto inteira era lida e
/// tudo (título, outra coluna) era atribuído à região pedida.
Rect recorteMolduraNaFoto(Rect moldura, Rect previa) {
  if (previa.width <= 0 || previa.height <= 0) return Rect.zero;
  double fracaoX(double x) =>
      ((x - previa.left) / previa.width).clamp(0.0, 1.0);
  double fracaoY(double y) =>
      ((y - previa.top) / previa.height).clamp(0.0, 1.0);
  final esquerda = fracaoX(moldura.left);
  final topo = fracaoY(moldura.top);
  return Rect.fromLTRB(
    esquerda,
    topo,
    math.max(esquerda, fracaoX(moldura.right)),
    math.max(topo, fracaoY(moldura.bottom)),
  );
}

/// Moldura guia da ficha: quase quadrada, como a ficha de
/// verdade (largura/altura ~1,02, não A4 em pé), centrada e com
/// respiro.
Rect molduraFicha(Size tela) {
  final largura = math.min(tela.width * 0.88, tela.height * 0.62 * 1.02);
  final altura = largura / 1.02;
  return Rect.fromCenter(
    center: Offset(tela.width / 2, tela.height * 0.47),
    width: largura,
    height: altura,
  );
}

/// Etapa do escaneamento guiado: ficha inteira primeiro, depois
/// ele aproxima a câmera e passa região por região (cabeçalho,
/// coluna esquerda, coluna direita) enquanto o app coleta,
/// monta e confere — pedido do Cainã em 2026-12-20, para não
/// precisar analisar e corrigir texto na mão.
enum EtapaGuiada {
  fichaInteira('Ficha inteira', 'Enquadra a ficha inteira'),
  cabecalho('Cabeçalho', 'Aproxime do título'),
  colunaEsquerda('Coluna esquerda', 'Aproxime da coluna esquerda'),
  colunaDireita('Coluna direita', 'Aproxime da coluna direita');

  const EtapaGuiada(this.rotulo, this.instrucao);
  final String rotulo;
  final String instrucao;

  String get rotuloCurto => switch (this) {
    EtapaGuiada.fichaInteira => 'Ficha',
    EtapaGuiada.cabecalho => 'Título',
    EtapaGuiada.colunaEsquerda => 'Esquerda',
    EtapaGuiada.colunaDireita => 'Direita',
  };

  /// Moldura guia da região na tela (fração 0..1): na aproximação
  /// a região tem de encher a moldura, não a ficha inteira.
  Rect get molduraFracao => switch (this) {
    EtapaGuiada.fichaInteira => const Rect.fromLTWH(0.06, 0.14, 0.88, 0.72),
    EtapaGuiada.cabecalho => const Rect.fromLTWH(0.05, 0.20, 0.90, 0.34),
    EtapaGuiada.colunaEsquerda ||
    EtapaGuiada.colunaDireita => const Rect.fromLTWH(0.12, 0.14, 0.76, 0.64),
  };
}

/// Decisão depois de conferir uma captura de etapa: aceita e
/// avança, ou pede para repassar só aquela região, dizendo onde
/// falta clareza. [clarezas] traz 0..1 por região já coletada e
/// [parcial] a ficha digital montando, para mostrar o progresso.
class DecisaoEtapa {
  const DecisaoEtapa({
    required this.repetir,
    required this.mensagem,
    this.clarezas = const {},
    this.parcial,
  });
  final bool repetir;
  final String mensagem;
  final Map<EtapaGuiada, double> clarezas;
  final FichaDigital? parcial;
}

/// [recorte] é a fração 0..1 da foto (já orientada em pé)
/// correspondente à moldura da etapa — a sessão corta só essa
/// parte antes de ler. `null` na ficha inteira (lê a foto toda,
/// guiada pelos cantos).
typedef ConferirEtapaGuiada = Future<DecisaoEtapa> Function(
  EtapaGuiada etapa,
  Uint8List bytesFoto,
  CantosFicha? cantos, {
  Rect? recorte,
});

/// Limiar de Otsu do histograma: separa papel de tinta na luz
/// que houver, sem limiar fixo de luminância.
int _limiarOtsu(List<int> histograma, int total) {
  if (total == 0) return 127;
  var somaTotal = 0.0;
  for (var i = 0; i < 256; i++) {
    somaTotal += i * histograma[i];
  }
  var somaFundo = 0.0;
  var pesoFundo = 0;
  var melhorVariancia = -1.0;
  var melhor = 127;
  for (var i = 0; i < 256; i++) {
    pesoFundo += histograma[i];
    if (pesoFundo == 0) continue;
    final pesoFrente = total - pesoFundo;
    if (pesoFrente == 0) break;
    somaFundo += i * histograma[i];
    final mediaFundo = somaFundo / pesoFundo;
    final mediaFrente = (somaTotal - somaFundo) / pesoFrente;
    final variancia =
        pesoFundo *
        pesoFrente *
        (mediaFundo - mediaFrente) *
        (mediaFundo - mediaFrente);
    if (variancia > melhorVariancia) {
      melhorVariancia = variancia;
      melhor = i;
    }
  }
  return melhor;
}

/// Qualidade ao vivo de uma região aproximada (cabeçalho ou
/// coluna enchendo a moldura). Aqui os cantos da ficha saem do
/// quadro de propósito, então quem manda é papel enchendo a
/// moldura, tinta presente, nitidez, brilho e estabilidade por
/// diferença entre quadros. Função de estado pura, testável.
class AnalisadorRegiao {
  AnalisadorRegiao({this.quadrosNecessarios = 4});

  final int quadrosNecessarios;
  Uint8List? _anterior;
  int _sequencia = 0;

  int get sequencia => _sequencia;
  void reiniciar() {
    _anterior = null;
    _sequencia = 0;
  }

  QualidadeQuadro analisar(
    Uint8List luminancia,
    int largura,
    int altura,
    EtapaGuiada etapa, {
    bool girar90 = true,
  }) {
    if (largura < 40 || altura < 40 || luminancia.length < largura * altura) {
      reiniciar();
      return QualidadeQuadro(
        estado: EstadoEscaneamento.procurando,
        mensagem: etapa.instrucao,
        progresso: 0,
      );
    }
    final emPe = endireitarLuminancia(
      luminancia,
      largura,
      altura,
      girar90: girar90,
    );
    final larguraPe = girar90 ? altura : largura;
    final alturaPe = girar90 ? largura : altura;
    final fracao = etapa.molduraFracao;
    final x0 = (fracao.left * larguraPe).floor().clamp(1, larguraPe - 2);
    final x1 = (fracao.right * larguraPe).ceil().clamp(x0 + 1, larguraPe - 1);
    final y0 = (fracao.top * alturaPe).floor().clamp(1, alturaPe - 2);
    final y1 = (fracao.bottom * alturaPe).ceil().clamp(y0 + 1, alturaPe - 1);

    var soma = 0.0;
    var somaGradiente2 = 0.0;
    var conta = 0;
    final histograma = List<int>.filled(256, 0);
    for (var y = y0; y < y1; y++) {
      final linha = y * larguraPe;
      for (var x = x0; x < x1; x++) {
        final v = emPe[linha + x];
        soma += v;
        histograma[v]++;
        final gx = v - emPe[linha + x - 1];
        final gy = v - emPe[linha - larguraPe + x];
        somaGradiente2 += gx * gx + gy * gy;
        conta++;
      }
    }
    // Papel e tinta RELATIVOS à luz da moldura (Otsu), não
    // limiar fixo: na foto real dele a metade da ficha na
    // sombra tem papel mediano ~129 — com "papel é > 150" a
    // coluna da sombra nunca enchia a moldura e a captura
    // automática nunca disparava ali, pedindo aproximar para
    // sempre. O Otsu separa papel de tinta em qualquer luz com
    // contraste; sem contraste, quem acusa é o contraste baixo.
    final limiar = _limiarOtsu(histograma, conta);
    int percentil(double fracao) {
      var acumulado = 0;
      for (var i = 0; i < 256; i++) {
        acumulado += histograma[i];
        if (acumulado >= conta * fracao) return i;
      }
      return 255;
    }

    // Percentis extremos: o título ocupa pouca tinta na
    // moldura e um p92-p08 mediria só papel contra papel.
    final contraste = conta == 0 ? 0 : percentil(0.99) - percentil(0.01);
    var papel = 0;
    var tinta = 0;
    // Projeções de tinta dentro da moldura: é nelas que a
    // identidade da região aparece (calha entre colunas,
    // faixas de verso embaixo do título).
    final tintaPorColuna = List<int>.filled(x1 - x0, 0);
    final tintaPorLinha = List<int>.filled(y1 - y0, 0);
    for (var y = y0; y < y1; y++) {
      final linha = y * larguraPe;
      for (var x = x0; x < x1; x++) {
        final v = emPe[linha + x];
        if (v > limiar) {
          papel++;
        } else {
          tinta++;
          tintaPorColuna[x - x0]++;
          tintaPorLinha[y - y0]++;
        }
      }
    }
    final brilho = conta == 0 ? 0.0 : soma / conta;
    final fracaoPapel = conta == 0 ? 0.0 : papel / conta;
    final fracaoTinta = conta == 0 ? 0.0 : tinta / conta;
    final rms = conta == 0 ? 0.0 : math.sqrt(somaGradiente2 / (2 * conta));
    final nitidez = ((rms - 5) / 20).clamp(0.0, 1.0);

    // Estabilidade: diferença média contra o quadro anterior.
    var movimento = 0.0;
    final anterior = _anterior;
    if (anterior != null && anterior.length == emPe.length) {
      var diferenca = 0.0;
      var amostras = 0;
      for (var i = 0; i < emPe.length; i += 7) {
        diferenca += (emPe[i] - anterior[i]).abs();
        amostras++;
      }
      movimento = amostras == 0 ? 0 : diferenca / amostras / 255;
    }
    _anterior = Uint8List.fromList(emPe);

    final identidade = _problemaIdentidade(
      etapa,
      tintaPorColuna,
      tintaPorLinha,
      tinta,
    );
    String? problema;
    if (contraste < 36) {
      // Sem contraste não há papel nem tinta separáveis: ou é
      // escuro demais, ou a moldura está fora da ficha.
      problema = brilho < 110 ? 'Mais luz aqui' : 'Enquadra o texto da região';
    } else if (fracaoPapel < 0.45 || fracaoTinta > 0.38) {
      // Fundo escuro (tecido, mesa) dominando a moldura: a
      // região não encheu o quadro ainda.
      problema = etapa.instrucao;
    } else if (fracaoTinta < 0.004) {
      problema = 'Enquadra o texto da região';
    } else if (brilho < 62) {
      problema = 'Mais luz aqui';
    } else if (brilho > 248) {
      problema = 'Luz demais aqui';
    } else if (identidade != null) {
      // Região errada no quadro (ficha inteira de longe passa
      // em papel/tinta/nitidez): orienta antes de capturar,
      // senão a outra coluna contamina a leitura.
      problema = identidade;
    } else if (anterior != null && movimento > 0.05) {
      problema = 'Passa devagar';
    } else if (nitidez < 0.25) {
      problema = 'Segura firme para focar';
    }

    if (problema == null && anterior != null) {
      _sequencia++;
    } else if (problema != null) {
      _sequencia = math.max(0, _sequencia - 1);
    }
    final pronto = _sequencia >= quadrosNecessarios;
    return QualidadeQuadro(
      estado: pronto
          ? EstadoEscaneamento.escaneando
          : _sequencia >= 2
          ? EstadoEscaneamento.quase
          : EstadoEscaneamento.seguraFirme,
      mensagem: pronto
          ? 'Verde: toca para fotografar'
          : problema ?? (_sequencia >= 2 ? 'Quase…' : 'Segura firme'),
      progresso: pronto
          ? 1
          : (0.12 + 0.88 * _sequencia / quadrosNecessarios).clamp(0.0, 1.0),
      area: fracaoPapel,
      nitidez: nitidez,
      brilho: brilho,
      movimento: movimento,
      pronto: pronto,
    );
  }

  /// A região pedida é mesmo a que está na moldura?
  ///
  /// Coluna: duas colunas no quadro deixam uma calha vertical
  /// vazia no meio, com tinta substancial dos dois lados — é
  /// a ficha inteira (ou a coluna vizinha) entrando. Uma
  /// coluna só, aproximada, não tem calha: as linhas cruzam a
  /// moldura e os vãos entre palavras nunca se alinham na
  /// altura toda. Calibração: calha de pelo menos ~2,8% da
  /// largura da moldura (as faixas de tinta dos testes
  /// antigos deixam vãos de 3px, ~1%), cada lado com >= 15%
  /// da tinta e densidade >= 1%.
  ///
  /// Cabeçalho: título + referência são 2–3 faixas de texto e
  /// a parte de baixo da moldura fica vazia. Versos entrando
  /// viram muitas faixas e tinta substancial embaixo.
  String? _problemaIdentidade(
    EtapaGuiada etapa,
    List<int> tintaPorColuna,
    List<int> tintaPorLinha,
    int tinta,
  ) {
    if (tinta == 0) return null;
    final largura = tintaPorColuna.length;
    final altura = tintaPorLinha.length;
    if (largura < 20 || altura < 20) return null;
    switch (etapa) {
      case EtapaGuiada.colunaEsquerda:
      case EtapaGuiada.colunaDireita:
        // Somas prefixadas para tinta de cada lado da calha.
        final prefixo = List<int>.filled(largura + 1, 0);
        for (var x = 0; x < largura; x++) {
          prefixo[x + 1] = prefixo[x] + tintaPorColuna[x];
        }
        final calhaMinima = math.max(5, (largura * 0.028).round());
        var x = 0;
        while (x < largura) {
          // Coluna "vazia": tinta em no máximo 1% das linhas
          // (um traço ou ruído isolado não fecha a calha).
          if (tintaPorColuna[x] > altura * 0.01) {
            x++;
            continue;
          }
          final inicio = x;
          while (x < largura && tintaPorColuna[x] <= altura * 0.01) {
            x++;
          }
          final fim = x;
          if (fim - inicio < calhaMinima) continue;
          final centro = (inicio + fim) / 2 / largura;
          if (centro < 0.28 || centro > 0.72) continue;
          final esquerda = prefixo[inicio];
          final direita = tinta - prefixo[fim];
          if (esquerda < tinta * 0.15 || direita < tinta * 0.15) continue;
          if (inicio == 0 || fim >= largura) continue;
          if (esquerda / (inicio * altura) < 0.01) continue;
          if (direita / ((largura - fim) * altura) < 0.01) continue;
          return etapa == EtapaGuiada.colunaEsquerda
              ? 'Aproxime mais: só a coluna esquerda'
              : 'Aproxime mais: só a coluna direita';
        }
        return null;
      case EtapaGuiada.cabecalho:
        // Faixas de texto: linhas com tinta em >= 1% da largura,
        // fundindo vãos curtos (acento separado da letra).
        final vaoMaximo = math.max(2, (altura * 0.015).round());
        var faixas = 0;
        var inicioFaixa = -1;
        var ultimaLinhaTexto = -1;
        var tintaFaixa = 0;
        void fecharFaixa() {
          if (inicioFaixa < 0) return;
          if (ultimaLinhaTexto - inicioFaixa + 1 >= 2 &&
              tintaFaixa >= largura * altura * 0.0005) {
            faixas++;
          }
          inicioFaixa = -1;
          tintaFaixa = 0;
        }

        for (var y = 0; y < altura; y++) {
          if (tintaPorLinha[y] < largura * 0.01) continue;
          if (inicioFaixa >= 0 && y - ultimaLinhaTexto - 1 > vaoMaximo) {
            fecharFaixa();
          }
          if (inicioFaixa < 0) inicioFaixa = y;
          // Tinta do vão curto entra na faixa também.
          for (
            var yy = math.max(inicioFaixa, ultimaLinhaTexto + 1);
            yy <= y;
            yy++
          ) {
            tintaFaixa += tintaPorLinha[yy];
          }
          ultimaLinhaTexto = y;
        }
        fecharFaixa();
        // Tinta na parte de baixo da moldura: verso entrando.
        final inicioBaixo = (altura * 0.72).floor();
        var tintaBaixo = 0;
        for (var y = inicioBaixo; y < altura; y++) {
          tintaBaixo += tintaPorLinha[y];
        }
        final fracaoBaixo = tintaBaixo / ((altura - inicioBaixo) * largura);
        if (faixas >= 6 || (faixas >= 4 && fracaoBaixo >= 0.015)) {
          return 'Aproxime só do título, sem os versos';
        }
        return null;
      case EtapaGuiada.fichaInteira:
        return null;
    }
  }
}

class ResultadoCameraFicha {
  const ResultadoCameraFicha({
    this.bytesFoto,
    this.cantos,
    this.usarGaleria = false,
    this.guiadoConcluido = false,
  });
  final Uint8List? bytesFoto;

  /// Cantos vistos ao vivo no momento da captura, quando houver.
  final CantosFicha? cantos;
  final bool usarGaleria;

  /// Escaneamento guiado terminou todas as etapas e a sessão já
  /// montou/conferiu a ficha: quem chamou vai direto à revisão.
  final bool guiadoConcluido;
}

// ---------------------------------------------------------------------------
// Tela da câmera do Dabar
// ---------------------------------------------------------------------------

class CameraFichaScreen extends StatefulWidget {
  const CameraFichaScreen({
    super.key,
    this.previaTeste,
    this.cantosTeste,
    this.capturarTeste,
    this.quadrosTeste,
    this.etapasGuiadas,
    this.conferirEtapa,
    this.etapaTeste,
    this.clarezasTeste,
    this.parcialTeste,
    this.recadoTeste,
  });

  /// Só para teste e print: etapa/clarezas/montagem já postas.
  final EtapaGuiada? etapaTeste;
  final Map<EtapaGuiada, double>? clarezasTeste;
  final FichaDigital? parcialTeste;
  final String? recadoTeste;

  /// Escaneamento guiado por regiões: etapas na ordem e a
  /// conferência de cada captura (coleta, monta, indica onde
  /// falta clareza e pede repassar só ali). Sem isto, o fluxo
  /// antigo de uma captura só continua valendo.
  final List<EtapaGuiada>? etapasGuiadas;
  final ConferirEtapaGuiada? conferirEtapa;

  /// Só para teste e print: prévia falsa no lugar da câmera real.
  final Widget? previaTeste;
  final CantosFicha? cantosTeste;
  final Future<Uint8List?> Function()? capturarTeste;

  /// Só para teste: quadros de luminância (bytes, largura, altura)
  /// alimentados no mesmo analisador do fluxo real, para provar o
  /// verde sem foto automática, sem câmera.
  final List<(Uint8List, int, int)>? quadrosTeste;

  @override
  State<CameraFichaScreen> createState() => _CameraFichaScreenState();
}

enum _EstadoCamera { abrindo, pronta, semPermissao, erro }

class _CameraFichaScreenState extends State<CameraFichaScreen>
    with WidgetsBindingObserver {
  CameraController? _controlador;
  _EstadoCamera _estado = _EstadoCamera.abrindo;
  final _analisador = AnalisadorEscaneamento();
  final _analisadorRegiao = AnalisadorRegiao();
  int _etapaAtual = 0;
  // Última tela/prévia do build: é delas que sai o recorte
  // da moldura na foto conferida.
  Size? _ultimaTela;
  Rect? _ultimaPrevia;
  bool _conferindo = false;
  String? _recadoEtapa;
  // O recado da conferência (por que repassar) fica visível
  // por alguns segundos num selo próprio: antes ele era a
  // mensagem de estado e o próximo quadro ao vivo o apagava
  // em ~200ms, antes de dar para ler.
  DateTime? _recadoAte;
  Timer? _timerRecado;
  int _tentativasEtapa = 0;
  DateTime _inicioEtapa = DateTime.now();
  bool _dicaManualMostrada = false;
  Map<EtapaGuiada, double> _clarezas = const {};
  FichaDigital? _parcial;

  List<EtapaGuiada> get _etapas =>
      widget.etapasGuiadas ?? const [EtapaGuiada.fichaInteira];
  EtapaGuiada get _etapa => _etapas[_etapaAtual.clamp(0, _etapas.length - 1)];
  bool get _guiado => widget.conferirEtapa != null && _etapas.length > 1;
  QualidadeQuadro _qualidade = const QualidadeQuadro(
    estado: EstadoEscaneamento.procurando,
    mensagem: 'Procurando a ficha',
    progresso: 0,
  );
  CantosFicha? _cantosAoVivo;
  bool _lanterna = false;
  bool _alternandoLanterna = false;
  bool _capturando = false;
  bool _analisando = false;
  DateTime _ultimaAnalise = DateTime.fromMillisecondsSinceEpoch(0);
  Offset? _foco;
  Timer? _timerFoco;
  Timer? _timerTeste;

  bool get _modoTeste => widget.previaTeste != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Retrato travado enquanto a câmera vive: o analisador
    // endireita o sensor girando 90° fixo, então deitar o
    // aparelho no meio do escaneamento viraria a leitura.
    unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    );
    if (_modoTeste) {
      _estado = _EstadoCamera.pronta;
      _cantosAoVivo = widget.cantosTeste;
      if (widget.etapaTeste != null) {
        final indice = _etapas.indexOf(widget.etapaTeste!);
        if (indice >= 0) _etapaAtual = indice;
      }
      _clarezas = widget.clarezasTeste ?? const {};
      _parcial = widget.parcialTeste;
      _recadoEtapa = widget.recadoTeste;
      if (_guiado || widget.etapaTeste != null) {
        _qualidade = QualidadeQuadro(
          estado: EstadoEscaneamento.seguraFirme,
          mensagem: _recadoEtapa ?? _etapa.instrucao,
          progresso: 0.35,
        );
      }
      final quadros = widget.quadrosTeste;
      if (quadros != null && quadros.isNotEmpty) {
        var indice = 0;
        _timerTeste = Timer.periodic(const Duration(milliseconds: 30), (_) {
          if (indice >= quadros.length || _capturando) {
            _timerTeste?.cancel();
            return;
          }
          final quadro = quadros[indice++];
          _aplicarQualidade(_analisarAoVivo(quadro.$1, quadro.$2, quadro.$3));
        });
      }
    } else {
      _abrirCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // O Dabar inteiro é sempre vertical: mantém em pé.
    unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    );
    _timerFoco?.cancel();
    _timerTeste?.cancel();
    _timerRecado?.cancel();
    _controlador?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    final controlador = _controlador;
    if (_modoTeste || controlador == null) return;
    if (estado == AppLifecycleState.inactive ||
        estado == AppLifecycleState.paused) {
      _controlador = null;
      _analisador.reiniciar();
      controlador.dispose();
      if (mounted) setState(() => _estado = _EstadoCamera.abrindo);
    } else if (estado == AppLifecycleState.resumed &&
        _estado == _EstadoCamera.abrindo) {
      _abrirCamera();
    }
  }

  Future<void> _abrirCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _estado = _EstadoCamera.erro);
        return;
      }
      final traseira = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controlador = CameraController(
        traseira,
        ResolutionPreset.veryHigh,
        enableAudio: false,
      );
      await controlador.initialize();
      if (!mounted) {
        await controlador.dispose();
        return;
      }
      _controlador = controlador;
      // Controlador novo nasce com a lanterna apagada: sem
      // zerar, o ícone dizia acesa e o primeiro toque só
      // "apagava" — precisava de dois toques para acender.
      _lanterna = false;
      _inicioEtapa = DateTime.now();
      setState(() => _estado = _EstadoCamera.pronta);
      await controlador.startImageStream(_analisarQuadro);
      // Depois do primeiro desenho a tela/prévia são conhecidas.
      WidgetsBinding.instance.addPostFrameCallback((_) => _focarMoldura());
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _estado = e.code.startsWith('CameraAccess')
            ? _EstadoCamera.semPermissao
            : _EstadoCamera.erro;
      });
    } catch (_) {
      if (mounted) setState(() => _estado = _EstadoCamera.erro);
    }
  }

  /// Reconhecimento contínuo no fluxo: mede cada quadro (bordas,
  /// área, estabilidade, nitidez, brilho) umas 5× por segundo sobre
  /// a luminância reduzida e acende o enquadramento verde quando a
  /// ficha fica estável e nítida. Nunca fotografa sozinho: a foto
  /// é manual, no botão.
  void _analisarQuadro(CameraImage quadro) {
    if (_analisando || _capturando || _conferindo) return;
    final agora = DateTime.now();
    if (agora.difference(_ultimaAnalise).inMilliseconds < 190) return;
    _ultimaAnalise = agora;
    _analisando = true;
    try {
      // RGB só na ficha inteira (máscara de saturação); nas
      // regiões o analisador usa só luminância e converter cor
      // a cada quadro era trabalho jogado fora na thread da tela.
      final reduzido = _quadroReduzido(
        quadro,
        comCor: _etapa == EtapaGuiada.fichaInteira,
      );
      if (reduzido == null) return;
      _aplicarQualidade(
        _analisarAoVivo(
          reduzido.$1,
          reduzido.$3,
          reduzido.$4,
          rgb: reduzido.$2,
        ),
      );
    } finally {
      _analisando = false;
    }
  }

  /// Ficha inteira usa a detecção de cantos; região aproximada
  /// usa papel/tinta/nitidez dentro da moldura da etapa.
  QualidadeQuadro _analisarAoVivo(
    Uint8List luminancia,
    int largura,
    int altura, {
    Uint8List? rgb,
  }) {
    if (_etapa == EtapaGuiada.fichaInteira) {
      return _analisador.analisar(luminancia, largura, altura, rgb: rgb);
    }
    return _analisadorRegiao.analisar(luminancia, largura, altura, _etapa);
  }

  void _aplicarQualidade(QualidadeQuadro qualidade) {
    if (!mounted || _capturando || _conferindo) return;
    // Reconstruir a tela inteira (vidro com desfoque sobre a
    // prévia) a cada quadro analisado pesava na prévia; só
    // reconstrói quando muda algo visível.
    final anterior = _qualidade;
    final cantosMudaram = () {
      final a = anterior.cantos;
      final b = qualidade.cantos;
      if (a == null || b == null) return a != b;
      for (var i = 0; i < 4; i++) {
        if ((a[i] - b[i]).distance > 0.004) return true;
      }
      return false;
    }();
    final dicaVenceu =
        !_dicaManualMostrada &&
        DateTime.now().difference(_inicioEtapa).inSeconds >= 8;
    if (dicaVenceu) _dicaManualMostrada = true;
    final visivelMudou =
        dicaVenceu ||
        qualidade.mensagem != anterior.mensagem ||
        qualidade.estado != anterior.estado ||
        qualidade.pronto != anterior.pronto ||
        (qualidade.progresso - anterior.progresso).abs() >= 0.04 ||
        cantosMudaram;
    if (!visivelMudou && !qualidade.pronto) {
      _qualidade = qualidade;
      return;
    }
    setState(() {
      _qualidade = qualidade;
      _cantosAoVivo = qualidade.cantos ?? _cantosAoVivo;
      if (qualidade.estado == EstadoEscaneamento.procurando) {
        _cantosAoVivo = widget.cantosTeste;
      }
    });
    // Sem foto automática (Cainã, 2026-12-22): pronto só
    // acende o enquadramento verde e o botão manual; quem
    // fotografa é ele, no toque.
  }

  /// Quadro reduzido a no máximo ~320px no lado maior:
  /// luminância e, quando os planos de cor existem, RGB
  /// entrelaçado do mesmo tamanho — é a cor que alimenta a
  /// máscara de saturação ao vivo. Android entrega YUV420
  /// (planos Y, U, V com croma subamostrado 2×2; em aparelhos
  /// semiplanares o croma vem intercalado e o `bytesPerPixel`
  /// do plano diz o passo); iOS, BGRA8888 num plano só. Sem
  /// planos de cor utilizáveis, devolve só a luminância e a
  /// detecção cai para o Otsu — a foto capturada sempre passa
  /// pela máscara completa, então o pior caso ao vivo é a
  /// moldura guiar pior, nunca o recorte final errar por isso.
  (Uint8List, Uint8List?, int, int)? _quadroReduzido(
    CameraImage quadro, {
    bool comCor = true,
  }) {
    if (quadro.planes.isEmpty) return null;
    final plano = quadro.planes.first;
    final passo = math.max(1, math.max(quadro.width, quadro.height) ~/ 320);
    final largura = quadro.width ~/ passo;
    final altura = quadro.height ~/ passo;
    final luminancia = Uint8List(largura * altura);
    Uint8List? rgb = comCor ? Uint8List(largura * altura * 3) : null;
    final bytes = plano.bytes;
    final bytesPorPixel = plano.bytesPerPixel ?? 1;
    final planoU = quadro.planes.length >= 3 ? quadro.planes[1] : null;
    final planoV = quadro.planes.length >= 3 ? quadro.planes[2] : null;
    for (var y = 0; y < altura; y++) {
      final linha = y * passo * plano.bytesPerRow;
      for (var x = 0; x < largura; x++) {
        final indice = linha + x * passo * bytesPorPixel;
        if (indice >= bytes.length) return null;
        final destino = y * largura + x;
        if (bytesPorPixel >= 4) {
          // BGRA: luminância e RGB dos três canais.
          if (indice + 2 >= bytes.length) return null;
          final b = bytes[indice];
          final g = bytes[indice + 1];
          final r = bytes[indice + 2];
          luminancia[destino] = (0.114 * b + 0.587 * g + 0.299 * r).round();
          if (rgb != null) {
            rgb[destino * 3] = r;
            rgb[destino * 3 + 1] = g;
            rgb[destino * 3 + 2] = b;
          }
        } else {
          final yValor = bytes[indice];
          luminancia[destino] = yValor;
          if (rgb != null && planoU != null && planoV != null) {
            // YUV420 (BT.601, faixa limitada) -> RGB. O croma é
            // subamostrado: um U/V para cada bloco 2×2 do sensor.
            final cx = (x * passo) ~/ 2;
            final cy = (y * passo) ~/ 2;
            final indiceU =
                cy * planoU.bytesPerRow + cx * (planoU.bytesPerPixel ?? 1);
            final indiceV =
                cy * planoV.bytesPerRow + cx * (planoV.bytesPerPixel ?? 1);
            if (indiceU >= planoU.bytes.length ||
                indiceV >= planoV.bytes.length) {
              rgb = null;
            } else {
              final yy = 1.164 * (yValor - 16);
              final u = planoU.bytes[indiceU] - 128;
              final v = planoV.bytes[indiceV] - 128;
              rgb[destino * 3] = (yy + 1.596 * v).round().clamp(0, 255);
              rgb[destino * 3 + 1] = (yy - 0.813 * v - 0.391 * u).round().clamp(
                0,
                255,
              );
              rgb[destino * 3 + 2] = (yy + 2.018 * u).round().clamp(0, 255);
            }
          } else if (comCor) {
            rgb = null;
          }
        }
      }
    }
    return (luminancia, rgb, largura, altura);
  }

  /// Captura manual, no toque dele: o enquadramento verde
  /// indica a ficha reconhecida/focada, mas nunca fotografa
  /// sozinho.
  Future<void> _capturar() async {
    if (_capturando) return;
    _timerTeste?.cancel();
    setState(() {
      _capturando = true;
      _qualidade = QualidadeQuadro(
        estado: EstadoEscaneamento.escaneando,
        mensagem: 'Fotografando…',
        progresso: 1,
        cantos: _cantosAoVivo,
      );
    });
    unawaited(HapticFeedback.mediumImpact());
    try {
      Uint8List? bytes;
      if (_modoTeste) {
        bytes = await widget.capturarTeste?.call();
      } else {
        final controlador = _controlador;
        if (controlador == null || !controlador.value.isInitialized) return;
        // Captura com o fluxo rodando: parar e reiniciar o
        // stream a cada etapa congelava a prévia, atrasava a
        // volta do reconhecimento e, em alguns aparelhos, a
        // retomada falhava e o escaneamento morria na etapa.
        // Os quadros durante captura/conferência são ignorados
        // no analisador. Se o aparelho recusar fotografar com
        // o fluxo ativo, cai para o caminho antigo uma vez.
        try {
          final foto = await controlador.takePicture();
          bytes = await foto.readAsBytes();
        } catch (_) {
          if (controlador.value.isStreamingImages) {
            await controlador.stopImageStream();
          }
          final foto = await controlador.takePicture();
          bytes = await foto.readAsBytes();
        }
      }
      if (!mounted || bytes == null) return;
      if (!_guiado) {
        Navigator.of(context)
            .pop(ResultadoCameraFicha(bytesFoto: bytes, cantos: _cantosAoVivo));
        return;
      }
      await _conferirCaptura(bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não consegui escanear. Segura firme de novo.'),
        ),
      );
      await _retomarFluxo();
    } finally {
      if (mounted) {
        setState(() {
          _capturando = false;
          _conferindo = false;
        });
      }
    }
  }

  /// Conferência automática da etapa: a sessão lê a captura
  /// (cortada na moldura da etapa), funde com as leituras
  /// anteriores, monta a ficha e diz se aquela região já está
  /// clara ou se é para repassar só ali. Sem teto de
  /// tentativas: repetir é repetir, sempre — quem sai é o
  /// 'Terminar aqui' ou o voltar. Aceitar sem clareza depois
  /// de N tentativas foi o que misturou título e colunas.
  Future<void> _conferirCaptura(Uint8List bytes) async {
    setState(() {
      _conferindo = true;
      _qualidade = QualidadeQuadro(
        estado: EstadoEscaneamento.escaneando,
        mensagem: 'Conferindo ${_etapa.rotulo.toLowerCase()}…',
        progresso: 1,
        cantos: _cantosAoVivo,
      );
    });
    final decisao = await widget.conferirEtapa!(
      _etapa,
      bytes,
      _cantosAoVivo,
      recorte: _recorteEtapa(),
    );
    if (!mounted) return;
    final repetir = decisao.repetir;
    setState(() {
      _clarezas = decisao.clarezas;
      _parcial = decisao.parcial ?? _parcial;
      _recadoEtapa = decisao.mensagem;
      _recadoAte = DateTime.now().add(const Duration(seconds: 7));
      if (repetir) {
        _tentativasEtapa++;
      } else {
        _tentativasEtapa = 0;
        _inicioEtapa = DateTime.now();
        _dicaManualMostrada = false;
      }
    });
    _timerRecado?.cancel();
    _timerRecado = Timer(const Duration(seconds: 7), () {
      if (mounted) setState(() => _recadoAte = null);
    });
    if (repetir) {
      await _retomarFluxo();
      return;
    }
    if (_etapaAtual >= _etapas.length - 1) {
      Navigator.of(context).pop(
        ResultadoCameraFicha(
          bytesFoto: bytes,
          cantos: _cantosAoVivo,
          guiadoConcluido: true,
        ),
      );
      return;
    }
    setState(() {
      _etapaAtual++;
    });
    unawaited(HapticFeedback.selectionClick());
    await _retomarFluxo();
  }

  /// Fração da foto correspondente à moldura da etapa atual,
  /// da última tela/prévia desenhada. `null` na ficha inteira.
  Rect? _recorteEtapa() {
    if (_etapa == EtapaGuiada.fichaInteira) return null;
    final tela = _ultimaTela;
    final previa = _ultimaPrevia;
    if (tela == null || previa == null) {
      // Sem build ainda (não deveria acontecer numa captura):
      // a fração da moldura na tela é melhor que foto inteira.
      return _etapa.molduraFracao;
    }
    final fracao = _etapa.molduraFracao;
    final moldura = Rect.fromLTWH(
      fracao.left * tela.width,
      fracao.top * tela.height,
      fracao.width * tela.width,
      fracao.height * tela.height,
    );
    return recorteMolduraNaFoto(moldura, previa);
  }

  /// Zera as sequências e volta o fluxo: o reconhecimento
  /// recomeça e só captura de novo depois de estabilizar.
  Future<void> _retomarFluxo() async {
    _analisador.reiniciar();
    _analisadorRegiao.reiniciar();
    if (mounted) {
      setState(() {
        _qualidade = QualidadeQuadro(
          estado: EstadoEscaneamento.procurando,
          mensagem: _recadoEtapa ?? _etapa.instrucao,
          progresso: 0,
        );
      });
    }
    final controlador = _controlador;
    if (controlador != null && controlador.value.isInitialized) {
      if (!controlador.value.isStreamingImages) {
        unawaited(controlador.startImageStream(_analisarQuadro));
      }
      _focarMoldura();
    }
  }

  /// Foco e exposição no centro da moldura da etapa: sem isso o
  /// autofoco podia pousar no fundo (tecido, mesa) e a região
  /// ficava desfocada pedindo "segura firme para focar".
  void _focarMoldura() {
    final controlador = _controlador;
    final tela = _ultimaTela;
    final previa = _ultimaPrevia;
    if (controlador == null || tela == null || previa == null) return;
    final fracao = _etapa == EtapaGuiada.fichaInteira
        ? const Rect.fromLTWH(0.06, 0.14, 0.88, 0.72)
        : _etapa.molduraFracao;
    final centroTela = Offset(
      (fracao.left + fracao.width / 2) * tela.width,
      (fracao.top + fracao.height / 2) * tela.height,
    );
    final ponto = Offset(
      ((centroTela.dx - previa.left) / previa.width).clamp(0.0, 1.0),
      ((centroTela.dy - previa.top) / previa.height).clamp(0.0, 1.0),
    );
    unawaited(() async {
      try {
        await controlador.setFocusPoint(ponto);
        await controlador.setExposurePoint(ponto);
      } catch (_) {
        // Foco fixo neste aparelho: segue sem.
      }
    }());
  }

  /// Um toque acende, um toque apaga. O estado muda na hora
  /// (ícone responde no toque) e, se o aparelho recusar o
  /// torch com o fluxo de imagens rodando, tenta uma vez
  /// pausando e retomando o fluxo. Falhando de verdade, o
  /// ícone volta e ele fica sabendo — nada de toque morto.
  Future<void> _alternarLanterna() async {
    final controlador = _controlador;
    if (controlador == null || _alternandoLanterna) return;
    final acender = !_lanterna;
    _alternandoLanterna = true;
    if (mounted) setState(() => _lanterna = acender);
    final modo = acender ? FlashMode.torch : FlashMode.off;
    try {
      try {
        await controlador.setFlashMode(modo);
      } catch (_) {
        if (controlador.value.isStreamingImages) {
          await controlador.stopImageStream();
          try {
            await controlador.setFlashMode(modo);
          } finally {
            if (mounted && !_capturando) {
              await controlador.startImageStream(_analisarQuadro);
            }
          }
        } else {
          rethrow;
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _lanterna = !acender);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              acender
                  ? 'Não consegui acender a lanterna neste aparelho.'
                  : 'Não consegui apagar a lanterna neste aparelho.',
            ),
          ),
        );
      }
    } finally {
      _alternandoLanterna = false;
    }
  }

  Future<void> _focar(Offset toque, Size tela) async {
    setState(() => _foco = toque);
    _timerFoco?.cancel();
    _timerFoco = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _foco = null);
    });
    final controlador = _controlador;
    if (controlador == null) return;
    // Ponto de foco é fração da PRÉVIA (que transborda a tela
    // no cover), não da tela: mapear pela tela deslocava o
    // foco do lugar tocado.
    final previa = _ultimaPrevia;
    final ponto = previa == null
        ? Offset(
            (toque.dx / tela.width).clamp(0.0, 1.0),
            (toque.dy / tela.height).clamp(0.0, 1.0),
          )
        : Offset(
            ((toque.dx - previa.left) / previa.width).clamp(0.0, 1.0),
            ((toque.dy - previa.top) / previa.height).clamp(0.0, 1.0),
          );
    try {
      await controlador.setFocusPoint(ponto);
      await controlador.setExposurePoint(ponto);
    } catch (_) {
      // Foco fixo neste aparelho: segue sem.
    }
  }

  double get _proporcaoPrevia {
    final controlador = _controlador;
    final orientacao = MediaQuery.orientationOf(context);
    if (_modoTeste || controlador == null) {
      return orientacao == Orientation.portrait ? 9 / 16 : 16 / 9;
    }
    final proporcao = controlador.value.aspectRatio;
    return orientacao == Orientation.portrait ? 1 / proporcao : proporcao;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: switch (_estado) {
        _EstadoCamera.abrindo => const Center(
          child: CircularProgressIndicator(color: ShemaColors.douradoClaro),
        ),
        _EstadoCamera.semPermissao => _telaAviso(
          icone: Icons.no_photography,
          titulo: 'Permite a câmera',
          botao: 'Permitir',
          onPressed: () {
            setState(() => _estado = _EstadoCamera.abrindo);
            _abrirCamera();
          },
        ),
        _EstadoCamera.erro => _telaAviso(
          icone: Icons.camera_alt,
          titulo: 'Câmera indisponível',
          botao: 'Tentar de novo',
          onPressed: () {
            setState(() => _estado = _EstadoCamera.abrindo);
            _abrirCamera();
          },
        ),
        _EstadoCamera.pronta => _telaCamera(),
      },
    );
  }

  Widget _telaAviso({
    required IconData icone,
    required String titulo,
    required String botao,
    required VoidCallback onPressed,
  }) {
    return FundoShema(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          children: [
            const Cabecalho(titulo: 'Escanear a ficha'),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icone, size: 84, color: ShemaColors.douradoClaro),
                  const SizedBox(height: 16),
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: estiloTitulo(28),
                  ),
                ],
              ),
            ),
            BotaoPrincipal(
              texto: botao,
              icone: Icons.photo_camera,
              altura: 58,
              cor: ShemaColors.dourado,
              onPressed: onPressed,
            ),
          ],
        ),
      ),
    );
  }

  Widget _telaCamera() {
    return LayoutBuilder(
      builder: (context, limites) {
        final tela = Size(limites.maxWidth, limites.maxHeight);
        final previa = retanguloPrevia(tela, _proporcaoPrevia);
        _ultimaTela = tela;
        _ultimaPrevia = previa;
        final moldura = _etapa == EtapaGuiada.fichaInteira
            ? molduraFicha(tela)
            : Rect.fromLTWH(
                _etapa.molduraFracao.left * tela.width,
                _etapa.molduraFracao.top * tela.height,
                _etapa.molduraFracao.width * tela.width,
                _etapa.molduraFracao.height * tela.height,
              );
        final qualidade = _qualidade;
        // Verde só quando a ficha está reconhecida/focada
        // (pronto) ou fotografando; antes disso, marfim
        // procurando e dourado quase/firme.
        final corEstado = _capturando || qualidade.pronto
            ? const Color(0xFF7ED491)
            : switch (qualidade.estado) {
                EstadoEscaneamento.procurando => ShemaColors.marfim,
                EstadoEscaneamento.seguraFirme ||
                EstadoEscaneamento.quase ||
                EstadoEscaneamento.escaneando => ShemaColors.douradoClaro,
              };
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fromRect(
              rect: previa,
              child: _modoTeste
                  ? widget.previaTeste!
                  : CameraPreview(_controlador!),
            ),
            // Escurece fora da moldura para a ficha saltar aos olhos.
            Positioned.fill(
              child: CustomPaint(
                painter: _MolduraPainter(
                  moldura: moldura,
                  cantos: _etapa == EtapaGuiada.fichaInteira
                      ? _cantosAoVivo
                      : null,
                  retanguloPrevia: previa,
                  cor: corEstado,
                ),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapDown: (d) => _focar(d.localPosition, tela),
              ),
            ),
            if (_foco != null)
              Positioned(
                left: _foco!.dx - 34,
                top: _foco!.dy - 34,
                child: Container(
                  width: 68,
                  height: 68,
                  // Sem anel: véu dourado translúcido com halo e
                  // miolo aceso marcam onde o foco pousou.
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ShemaColors.douradoClaro.withValues(alpha: 0.16),
                    boxShadow: [
                      BoxShadow(
                        color: ShemaColors.douradoClaro.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ShemaColors.douradoClaro,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      _botaoRedondo(
                        icone: Icons.arrow_back,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _guiado
                                ? '${_etapaAtual + 1}/${_etapas.length} · ${_etapa.rotulo}'
                                : 'Escaneando a ficha',
                            textAlign: TextAlign.center,
                            style: estiloTitulo(24),
                          ),
                        ),
                      ),
                      _botaoRedondo(
                        icone: _lanterna
                            ? Icons.flashlight_on
                            : Icons.flashlight_off,
                        rotulo: _lanterna
                            ? 'Apagar lanterna'
                            : 'Acender lanterna',
                        onPressed: _modoTeste ? null : _alternarLanterna,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Clareza por região: o que já coletou, onde falta
            // clareza e a ficha digital montando ao vivo.
            if (_guiado)
              Positioned(
                top:
                    MediaQuery.paddingOf(context).top +
                    (tela.height < 520 ? 58 : 66),
                left: 14 + MediaQuery.paddingOf(context).left,
                right: 14 + MediaQuery.paddingOf(context).right,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _chipsClareza()),
                    if (_parcial != null && !_parcial!.vazia) ...[
                      const SizedBox(width: 10),
                      SizedBox(
                        width: tela.height < 520 ? 72 : 104,
                        child: Vidro(
                          cor: ShemaColors.noite,
                          raio: BorderRadius.circular(14),
                          padding: const EdgeInsets.all(4),
                          alphaTopo: 0.62,
                          alphaBase: 0.50,
                          desfoque: 10,
                          // Raio concêntrico (14 menos o respiro
                          // de 4): a folha acompanha o canto do
                          // cardzinho, com folga uniforme.
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: FichaDigitalView(
                              ficha: _parcial!,
                              corPapel: ShemaColors.marfim,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            // Recado da última conferência, visível por alguns
            // segundos: é ele que diz onde falta clareza.
            if (_recadoEtapa != null &&
                _qualidade.mensagem != _recadoEtapa &&
                (_recadoAte == null || DateTime.now().isBefore(_recadoAte!)) &&
                !_conferindo)
              Positioned(
                left: 14 + MediaQuery.paddingOf(context).left,
                right: 14 + MediaQuery.paddingOf(context).right,
                bottom:
                    MediaQuery.paddingOf(context).bottom +
                    (tela.height < 520 ? 150 : 238),
                child: Center(
                  child: Vidro(
                    cor: Color.lerp(
                      ShemaColors.noite,
                      ShemaColors.douradoClaro,
                      0.34,
                    )!,
                    raio: BorderRadius.circular(999),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    alphaTopo: 0.88,
                    alphaBase: 0.76,
                    child: Text(
                      _recadoEtapa!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ShemaColors.marfim,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            if (_guiado && _etapaAtual > 0 && !_conferindo)
              Positioned(
                left: 14 + MediaQuery.paddingOf(context).left,
                bottom:
                    MediaQuery.paddingOf(context).bottom +
                    (tela.height < 520 ? 118 : 196),
                child: Semantics(
                  button: true,
                  child: Vidro(
                    cor: ShemaColors.noite,
                    raio: BorderRadius.circular(999),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    alphaTopo: 0.58,
                    alphaBase: 0.44,
                    onTap: () => Navigator.of(context)
                        .pop(const ResultadoCameraFicha(guiadoConcluido: true)),
                    child: Text(
                      _tentativasEtapa >= 2
                          ? 'Terminar com o que já li'
                          : 'Terminar aqui',
                      style: TextStyle(
                        color: ShemaColors.marfim,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            // Flash curto no instante da foto manual.
            if (_capturando)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ),
            Positioned(
              left: MediaQuery.paddingOf(context).left,
              right: MediaQuery.paddingOf(context).right,
              bottom: MediaQuery.paddingOf(context).bottom + 14,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Estado do reconhecimento, grande e claro: o
                  // progresso enche até o verde de focado.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: tela.width - 32),
                    // Sem borda: o estado tinge o vidro inteiro e o
                    // halo na cor dele — procurando apagado, firme
                    // dourado, claro verde.
                    child: Vidro(
                      cor: Color.lerp(ShemaColors.noite, corEstado, 0.30)!,
                      raio: BorderRadius.circular(28),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                      alphaTopo: 0.80,
                      alphaBase: 0.66,
                      elevacao: 1.3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                switch (qualidade.estado) {
                                  EstadoEscaneamento.procurando =>
                                    Icons.document_scanner,
                                  EstadoEscaneamento.seguraFirme =>
                                    Icons.pan_tool,
                                  EstadoEscaneamento.quase =>
                                    Icons.center_focus_strong,
                                  EstadoEscaneamento.escaneando =>
                                    Icons.photo_camera,
                                },
                                color: corEstado,
                                size: 26,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    qualidade.mensagem,
                                    style: estiloTitulo(23),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: 210,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: qualidade.progresso,
                                minHeight: 7,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.22,
                                ),
                                valueColor: AlwaysStoppedAnimation(corEstado),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Botão manual, sempre dele: com o
                  // enquadramento verde ele acende verde e cresce,
                  // indicando que está focado para fotografar.
                  Semantics(
                    button: true,
                    label: 'Fotografar ficha',
                    child: GestureDetector(
                      onTap: _capturando || _conferindo
                          ? null
                          : () => _capturar(),
                      child: AnimatedScale(
                        scale: qualidade.pronto && !_capturando ? 1.12 : 1,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: decoracaoVidro(
                            cor: qualidade.pronto
                                ? const Color(0xFF7ED491)
                                : ShemaColors.marfim,
                            raio: BorderRadius.circular(999),
                            alphaTopo: 0.52,
                            alphaBase: 0.38,
                            bordaCor: qualidade.pronto
                                ? const Color(0xFF7ED491)
                                : ShemaColors.marfim,
                            bordaLargura: qualidade.pronto ? 3 : 1.6,
                            elevacao: 1.3,
                          ),
                          child: Center(
                            child: _capturando
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: ShemaColors.tinta,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: ShemaColors.marfim.withValues(
                                        alpha: 0.95,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.35,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.photo_camera,
                                      size: 27,
                                      color: qualidade.pronto
                                          ? const Color(0xFF1E7A34)
                                          : ShemaColors.tinta,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Um selo por região: verde clara, dourada quase, vermelha
  /// falta clareza, apagada ainda não coletada. É onde ele vê,
  /// sem ler texto, o que o app já conferiu e o que falta.
  Widget _chipsClareza() {
    return TagsSimetricas(
      larguraMinima: 104,
      espaco: 7,
      espacoFileiras: 7,
      children: [
        for (final etapa in _etapas.skip(1))
          Builder(
            builder: (_) {
              final clareza = _clarezas[etapa];
              final atual = etapa == _etapa;
              final cor = clareza == null
                  ? ShemaColors.marfim.withValues(alpha: 0.55)
                  : clareza >= 0.80
                  ? const Color(0xFF7ED491)
                  : clareza >= 0.5
                  ? ShemaColors.douradoClaro
                  : const Color(0xFFFF8A7A);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                // Sem anel: a clareza tinge o vidro e o halo; a
                // região atual vem mais viva e mais alta.
                decoration: decoracaoVidro(
                  cor: Color.lerp(ShemaColors.noite, cor, atual ? 0.44 : 0.30)!,
                  raio: BorderRadius.circular(999),
                  alphaTopo: atual ? 0.94 : 0.82,
                  alphaBase: atual ? 0.84 : 0.70,
                  elevacao: atual ? 1.25 : 0.55,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        clareza == null
                            ? Icons.hourglass_empty
                            : clareza >= 0.80
                            ? Icons.check_circle
                            : Icons.visibility_off,
                        color: cor,
                        size: 17,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        etapa.rotuloCurto,
                        style: TextStyle(
                          color: ShemaColors.marfim,
                          fontSize: 14.5,
                          fontWeight: atual ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _botaoRedondo({
    required IconData icone,
    VoidCallback? onPressed,
    String? rotulo,
  }) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: rotulo,
      child: Vidro(
        cor: ShemaColors.noite,
        raio: BorderRadius.circular(999),
        alphaTopo: onPressed == null ? 0.34 : 0.58,
        alphaBase: onPressed == null ? 0.26 : 0.44,
        onTap: onPressed,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            icone,
            color: ShemaColors.marfim.withValues(
              alpha: onPressed == null ? 0.5 : 1,
            ),
            size: 28,
          ),
        ),
      ),
    );
  }
}

/// Moldura guia + bordas detectadas ao vivo sobre a prévia.
class _MolduraPainter extends CustomPainter {
  const _MolduraPainter({
    required this.moldura,
    required this.cantos,
    required this.retanguloPrevia,
    required this.cor,
  });
  final Rect moldura;
  final CantosFicha? cantos;
  final Rect retanguloPrevia;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    // Só a linha exata do corte: sem véu, sem fumaça e sem
    // sombra amarela em volta da moldura.
    final linha = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final detectados = cantos;
    if (detectados == null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(moldura, const Radius.circular(18)),
        linha,
      );
      return;
    }
    Offset ponto(Offset canto) => Offset(
      retanguloPrevia.left + canto.dx * retanguloPrevia.width,
      retanguloPrevia.top + canto.dy * retanguloPrevia.height,
    );
    final caminho = Path()
      ..moveTo(ponto(detectados[0]).dx, ponto(detectados[0]).dy);
    for (final canto in detectados.skip(1)) {
      final p = ponto(canto);
      caminho.lineTo(p.dx, p.dy);
    }
    caminho.close();
    canvas.drawPath(caminho, linha);
    for (final canto in detectados) {
      canvas.drawCircle(ponto(canto), 6, Paint()..color = cor);
    }
  }

  @override
  bool shouldRepaint(_MolduraPainter antigo) =>
      antigo.moldura != moldura ||
      antigo.cantos != cantos ||
      antigo.retanguloPrevia != retanguloPrevia ||
      antigo.cor != cor;
}
