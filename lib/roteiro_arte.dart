/// Arte pronta do roteiro da celebração, na ordem certinha, para
/// baixar, partilhar no WhatsApp e mostrar por QR ao grupo — sem
/// precisar digitar nada. O QR carrega os dados do roteiro
/// (compactados); quem escaneia no Dabar recebe a arte pronta, sem
/// servidor.
///
/// Revisão do Cainã: a arte é só o essencial — título
/// "Celebração 01/01" com a data real, o tema e os cards menores,
/// cada um com a função escrita e o nome na frente ("Monição
/// ambiental: Maria"), na cor do canto quando é canto. Sem marca
/// do app, sem tempo litúrgico e sem ícones. O painel Montar arte
/// deixa escolher estilo, cores, colunas e cantos dos cards.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cantos_caminho.dart';
import 'liturgia.dart';
import 'models.dart';
import 'theme.dart';

/// Uma linha do roteiro: a função e quem faz / o que é.
///
/// Na arte vai a função escrita com o nome na frente, pelo
/// [rotulo]: "Monição ambiental: Maria".
class LinhaRoteiro {
  const LinhaRoteiro(
    this.titulo, [
    this.detalhe = '',
    this.categoria = '',
    this.corCanto = '',
    this.texto = '',
  ]);
  final String titulo;
  final String detalhe;
  final String categoria;
  final String corCanto;

  /// Texto dos versículos escolhidos, quando é leitura.
  final String texto;

  /// "Função: nome" — ou só a função, quando ainda não há nome.
  String get rotulo {
    if (detalhe.isEmpty || titulo.contains(detalhe)) return titulo;
    return '$titulo: $detalhe';
  }

  Map<String, dynamic> toJson() => {
    't': titulo,
    if (detalhe.isNotEmpty) 'd': detalhe,
    if (categoria.isNotEmpty) 'c': categoria,
    if (corCanto.isNotEmpty) 'cor': corCanto,
    if (texto.isNotEmpty) 'txt': texto,
  };
  static LinhaRoteiro fromJson(Map<String, dynamic> j) => LinhaRoteiro(
    j['t'] as String? ?? '',
    j['d'] as String? ?? '',
    j['c'] as String? ?? '',
    j['cor'] as String? ?? '',
    j['txt'] as String? ?? '',
  );
}

class RoteiroCelebracao {
  const RoteiroCelebracao({
    required this.titulo,
    required this.tema,
    required this.dataHora,
    required this.linhas,
  });

  final String titulo;
  final String tema;
  final DateTime? dataHora;
  final List<LinhaRoteiro> linhas;

  /// Título da arte: "Celebração 01/01", com a data real da
  /// celebração. Sem data marcada, só "Celebração".
  String get tituloArte {
    final d = dataHora;
    if (d == null) return 'Celebração';
    String dois(int n) => n.toString().padLeft(2, '0');
    return 'Celebração ${dois(d.day)}/${dois(d.month)}';
  }

  Map<String, dynamic> toJson() => {
    'titulo': titulo,
    'tema': tema,
    'data': dataHora?.toIso8601String(),
    'linhas': [for (final l in linhas) l.toJson()],
  };

  static RoteiroCelebracao fromJson(Map<String, dynamic> j) =>
      RoteiroCelebracao(
        titulo: j['titulo'] as String? ?? 'Celebração',
        tema: j['tema'] as String? ?? '',
        dataHora: DateTime.tryParse(j['data'] as String? ?? ''),
        linhas: [
          for (final l in (j['linhas'] as List? ?? []))
            LinhaRoteiro.fromJson((l as Map).cast<String, dynamic>()),
        ],
      );

  /// Texto puro do roteiro, para copiar ou QR de reserva: título
  /// com a data, tema e, por parte, a função com o nome na frente.
  String get texto {
    final b = StringBuffer()..writeln(tituloArte);
    if (tema.isNotEmpty) b.writeln('Tema: $tema');
    b.writeln();
    for (var i = 0; i < linhas.length; i++) {
      final l = linhas[i];
      b.writeln('${i + 1}. ${l.rotulo}');
    }
    return b.toString().trim();
  }
}

String _quem(PartePreparacao p) => p.responsavel.isEmpty ? '' : p.responsavel;

/// Monta o roteiro na ordem em que acontece, agrupando cada leitura:
/// monição e quem faz, quem lê e qual leitura, canto de resposta e,
/// no temão, a monição do canto de resposta.
RoteiroCelebracao roteiroDaCelebracao(
  Preparacao preparacao,
  CelebracaoPreparacao celebracao,
) {
  final linhas = <LinhaRoteiro>[];
  if (celebracao.tipo == 'questionario') {
    for (var i = 0; i < preparacao.perguntas.length; i++) {
      final pergunta = preparacao.perguntas[i].trim();
      linhas.add(
        LinhaRoteiro(
          '${i + 1}ª pergunta',
          pergunta.isEmpty ? 'a definir' : pergunta,
        ),
      );
    }
    for (final parte in celebracao.partes) {
      final grupo = preparacao.gruposQuestionario[parte.responsavel] ?? '';
      linhas.add(
        LinhaRoteiro(
          parte.nome,
          [
            if (_quem(parte).isNotEmpty) _quem(parte),
            if (grupo.isNotEmpty) grupo,
          ].join(' · '),
        ),
      );
    }
  } else if (celebracao.tipo == 'catequeses') {
    for (final parte in celebracao.partes) {
      linhas.add(LinhaRoteiro(parte.nome, _quem(parte), parte.categoria));
    }
  } else {
    for (final parte in celebracao.partes) {
      final detalhe = switch (parte.categoria) {
        'canto' || 'canto-resposta' => [
          if (parte.canto.isNotEmpty) parte.canto,
          if (_quem(parte).isNotEmpty) _quem(parte),
        ].join(' · '),
        'leitura' || 'salmo' || 'evangelho' => [
          if (parte.referencia.isNotEmpty) parte.referencia,
          if (_quem(parte).isNotEmpty)
            _quem(parte)
          else if (parte.categoria == 'evangelho' &&
              preparacao.responsavelComunidade.isNotEmpty)
            preparacao.responsavelComunidade,
        ].join(' · '),
        _ => _quem(parte),
      };
      linhas.add(
        LinhaRoteiro(
          parte.categoria == 'evangelho' ? 'Evangelho' : parte.nome,
          detalhe,
          parte.categoria,
          cantoDoCatalogo(parte.canto)?.cor ?? '',
          parte.textoLeitura,
        ),
      );
    }
  }
  return RoteiroCelebracao(
    titulo: celebracao.titulo,
    tema: preparacao.tema.isEmpty ? preparacao.nome : preparacao.tema,
    dataHora: celebracao.dataHora,
    linhas: linhas,
  );
}

/// Um estilo pronto da arte do roteiro, para escolher no painel
/// Montar arte: cores, colunas e cantos dos cards.
class EstiloArte {
  const EstiloArte({
    required this.nome,
    required this.acento,
    required this.fundo,
    required this.texto,
    this.colunas = 2,
    this.raio = 18,
    this.claro = false,
    this.cartao,
  });
  final String nome;
  final Color acento;
  final Color fundo;
  final Color texto;
  final int colunas;
  final double raio;
  final bool claro;

  /// Cor dos cards gerais (funções que não são canto). Nos estilos
  /// claros ela é tingida de propósito: branco puro é só do canto
  /// branco, para ele não ficar cinza/apagado ao lado dos outros
  /// (revisão do Cainã, 2026-12-22).
  final Color? cartao;

  Color get corCartao =>
      cartao ??
      (claro
          ? Color.lerp(fundo, acento, 0.22)!
          : Color.lerp(fundo, acento, 0.18)!);
}

/// Uma imagem de fundo pronta para a arte, escolhida no painel
/// Montar arte. Asset null é só a cor do estilo.
class FundoArte {
  const FundoArte(this.nome, this.asset);
  final String nome;
  final String? asset;
}

const fundosArte = <FundoArte>[
  FundoArte('Cor', null),
  FundoArte('Caverna', 'assets/fundo/caverna.webp'),
  FundoArte('Preparação', 'assets/capas/preparacao.webp'),
  FundoArte('Cantos', 'assets/capas/cantos.webp'),
  FundoArte('Natal', 'assets/capas/natal.webp'),
  FundoArte('Páscoa', 'assets/capas/pascoa.webp'),
  FundoArte('Advento', 'assets/capas/advento.webp'),
  FundoArte('Quaresma', 'assets/capas/quaresma.webp'),
  FundoArte('Pentecostes', 'assets/capas/pentecostes.webp'),
];

/// Textura desenhada em código sobre o fundo da arte (pedido do
/// Cainã, 2026-12-22): combina com qualquer estilo e com a imagem
/// de fundo, sem asset novo, e sai igual na imagem baixada.
enum TipoTexturaArte {
  nenhuma,
  papel,
  linho,
  pedra,
  madeira,
  marmore,
  vitral,
  cruzes,
  estrelas,
  ondas,
  ramos,
}

class TexturaArte {
  const TexturaArte(this.nome, this.tipo);
  final String nome;
  final TipoTexturaArte tipo;
}

const texturasArte = <TexturaArte>[
  TexturaArte('Nenhuma', TipoTexturaArte.nenhuma),
  TexturaArte('Papel', TipoTexturaArte.papel),
  TexturaArte('Linho', TipoTexturaArte.linho),
  TexturaArte('Pedra', TipoTexturaArte.pedra),
  TexturaArte('Madeira', TipoTexturaArte.madeira),
  TexturaArte('Mármore', TipoTexturaArte.marmore),
  TexturaArte('Vitral', TipoTexturaArte.vitral),
  TexturaArte('Cruzes', TipoTexturaArte.cruzes),
  TexturaArte('Estrelas', TipoTexturaArte.estrelas),
  TexturaArte('Ondas', TipoTexturaArte.ondas),
  TexturaArte('Ramos', TipoTexturaArte.ramos),
];

/// A textura em si, tingida pelo acento do estilo: discreta para
/// não brigar com os cards, mas visível de verdade.
class TexturaFundoArte extends StatelessWidget {
  const TexturaFundoArte({
    super.key,
    required this.textura,
    required this.estilo,
  });

  final TexturaArte textura;
  final EstiloArte estilo;

  @override
  Widget build(BuildContext context) {
    if (textura.tipo == TipoTexturaArte.nenhuma) {
      return const SizedBox.expand();
    }
    return CustomPaint(
      painter: _PintorTextura(textura.tipo, estilo),
      size: Size.infinite,
    );
  }
}

class _PintorTextura extends CustomPainter {
  const _PintorTextura(this.tipo, this.estilo);
  final TipoTexturaArte tipo;
  final EstiloArte estilo;

  Color get _base => estilo.claro
      ? estilo.acento
      : Color.lerp(estilo.acento, Colors.white, 0.35)!;

  Paint _tinta(double alpha, [double largura = 1]) => Paint()
    ..color = _base.withValues(alpha: alpha)
    ..strokeWidth = largura
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  Paint _cheio(double alpha) => Paint()
    ..color = _base.withValues(alpha: alpha)
    ..style = PaintingStyle.fill;

  /// Aleatório estável: a textura não muda a cada desenho.
  double _rand(int n) {
    final x = math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Miniatura do painel não pode virar rabisco: a quantidade de
    // elementos acompanha o tamanho da área pintada.
    final escala = (math.min(w, h) / 360).clamp(0.28, 1.0);
    switch (tipo) {
      case TipoTexturaArte.nenhuma:
        break;
      case TipoTexturaArte.papel:
        for (var i = 0; i < 420 * escala; i++) {
          final x = _rand(i * 3) * w;
          final y = _rand(i * 3 + 1) * h;
          final r = 0.6 + _rand(i * 3 + 2) * 1.5;
          canvas.drawCircle(Offset(x, y), r, _cheio(0.10 + _rand(i) * 0.14));
        }
        for (var i = 0; i < 90 * escala; i++) {
          final x = _rand(1000 + i * 3) * w;
          final y = _rand(1001 + i * 3) * h;
          final ang = _rand(1002 + i * 3) * math.pi;
          final comp = 7 + _rand(i + 7) * 14;
          canvas.drawLine(
            Offset(x, y),
            Offset(x + math.cos(ang) * comp, y + math.sin(ang) * comp),
            _tinta(0.16, 0.9),
          );
        }
      case TipoTexturaArte.linho:
        for (var x = 0.0; x < w; x += 5) {
          canvas.drawLine(
            Offset(x, 0),
            Offset(x, h),
            _tinta((x / 5).round().isEven ? 0.13 : 0.06, 1.4),
          );
        }
        for (var y = 0.0; y < h; y += 5) {
          canvas.drawLine(
            Offset(0, y),
            Offset(w, y),
            _tinta((y / 5).round().isEven ? 0.11 : 0.05, 1.4),
          );
        }
      case TipoTexturaArte.pedra:
        for (var i = 0; i < 20 * escala + 3; i++) {
          final cx = _rand(i * 5) * w;
          final cy = _rand(i * 5 + 1) * h;
          final r = 26 + _rand(i * 5 + 2) * 58;
          final caminho = Path();
          for (var p = 0; p < 7; p++) {
            final ang = p / 7 * math.pi * 2;
            final rr = r * (0.55 + _rand(i * 31 + p) * 0.6);
            final ponto = Offset(
              cx + math.cos(ang) * rr,
              cy + math.sin(ang) * rr * 0.72,
            );
            p == 0
                ? caminho.moveTo(ponto.dx, ponto.dy)
                : caminho.lineTo(ponto.dx, ponto.dy);
          }
          caminho.close();
          canvas.drawPath(caminho, _cheio(0.05));
          canvas.drawPath(caminho, _tinta(0.16, 1.1));
        }
        for (var i = 0; i < 11 * escala + 2; i++) {
          var ponto = Offset(_rand(500 + i * 4) * w, _rand(501 + i * 4) * h);
          final caminho = Path()..moveTo(ponto.dx, ponto.dy);
          for (var s = 0; s < 5; s++) {
            ponto += Offset(
              (_rand(600 + i * 9 + s) - 0.5) * 64,
              18 + _rand(700 + i * 9 + s) * 34,
            );
            caminho.lineTo(ponto.dx, ponto.dy);
          }
          canvas.drawPath(caminho, _tinta(0.22, 1.2));
        }
      case TipoTexturaArte.madeira:
        for (var i = 0; i < 34; i++) {
          final x0 = (i + _rand(i * 3)) / 34 * w;
          final caminho = Path()..moveTo(x0, -10);
          for (var y = 0.0; y <= h + 40; y += 40) {
            caminho.lineTo(
              x0 +
                  math.sin(y / 90 + i * 1.7) * 7 +
                  (_rand(i * 7 + y.round()) - 0.5) * 4,
              y,
            );
          }
          canvas.drawPath(
            caminho,
            _tinta(i % 5 == 0 ? 0.30 : 0.16, i % 5 == 0 ? 2.2 : 1.2),
          );
        }
        for (var i = 0; i < 7 * escala + 1; i++) {
          final centro = Offset(_rand(900 + i * 3) * w, _rand(901 + i * 3) * h);
          for (var r = 4.0; r < 20; r += 5) {
            canvas.drawOval(
              Rect.fromCenter(center: centro, width: r * 1.5, height: r * 2.4),
              _tinta(0.20, 1.1),
            );
          }
        }
      case TipoTexturaArte.marmore:
        for (var i = 0; i < 13; i++) {
          final caminho = Path();
          var ponto = Offset(_rand(i * 4) * w * 0.5, -20);
          caminho.moveTo(ponto.dx, ponto.dy);
          while (ponto.dy < h + 20) {
            final proximo =
                ponto +
                Offset(
                  24 + _rand(i * 13 + ponto.dy.round()) * 70,
                  60 + _rand(i * 17 + ponto.dy.round()) * 70,
                );
            caminho.quadraticBezierTo(
              ponto.dx + 34,
              ponto.dy + 30,
              proximo.dx,
              proximo.dy,
            );
            ponto = proximo;
          }
          canvas.drawPath(
            caminho,
            _tinta(i % 4 == 0 ? 0.32 : 0.17, i % 4 == 0 ? 2.0 : 1.1),
          );
        }
        for (var i = 0; i < 120; i++) {
          canvas.drawCircle(
            Offset(_rand(2000 + i * 2) * w, _rand(2001 + i * 2) * h),
            0.8 + _rand(i) * 1.6,
            _cheio(0.10),
          );
        }
      case TipoTexturaArte.vitral:
        const passo = 46.0;
        for (var x = -h; x < w + h; x += passo) {
          canvas.drawLine(Offset(x, 0), Offset(x + h, h), _tinta(0.20, 1.3));
          canvas.drawLine(Offset(x, 0), Offset(x - h, h), _tinta(0.20, 1.3));
        }
        for (var y = passo / 2; y < h; y += passo) {
          for (var x = passo / 2; x < w; x += passo) {
            canvas.drawCircle(Offset(x, y), 3.2, _cheio(0.28));
          }
        }
      case TipoTexturaArte.cruzes:
        const passoX = 58.0;
        const passoY = 66.0;
        var fileira = 0;
        for (var y = 30.0; y < h; y += passoY, fileira++) {
          for (
            var x = 30.0 + (fileira.isOdd ? passoX / 2 : 0);
            x < w;
            x += passoX
          ) {
            final tinta = _tinta(0.26, 2.4);
            canvas.drawLine(Offset(x, y - 11), Offset(x, y + 11), tinta);
            canvas.drawLine(Offset(x - 7, y - 4), Offset(x + 7, y - 4), tinta);
          }
        }
      case TipoTexturaArte.estrelas:
        for (var i = 0; i < 56 * escala + 6; i++) {
          final cx = _rand(i * 3) * w;
          final cy = _rand(i * 3 + 1) * h;
          final r = 4 + _rand(i * 3 + 2) * 9;
          final caminho = Path()
            ..moveTo(cx, cy - r)
            ..quadraticBezierTo(cx, cy, cx + r, cy)
            ..quadraticBezierTo(cx, cy, cx, cy + r)
            ..quadraticBezierTo(cx, cy, cx - r, cy)
            ..quadraticBezierTo(cx, cy, cx, cy - r)
            ..close();
          canvas.drawPath(caminho, _cheio(0.20 + _rand(i + 3) * 0.16));
        }
        for (var i = 0; i < 110 * escala; i++) {
          canvas.drawCircle(
            Offset(_rand(3000 + i * 2) * w, _rand(3001 + i * 2) * h),
            1 + _rand(i) * 1.4,
            _cheio(0.30),
          );
        }
      case TipoTexturaArte.ondas:
        for (var fileira = 0; fileira * 34.0 < h + 34; fileira++) {
          final y0 = fileira * 34.0 + 14;
          final caminho = Path()..moveTo(-10, y0);
          for (var x = 0.0; x <= w + 30; x += 30) {
            caminho.quadraticBezierTo(
              x + 15,
              y0 + ((x / 30).round().isEven ? -13 : 13),
              x + 30,
              y0,
            );
          }
          canvas.drawPath(caminho, _tinta(fileira.isEven ? 0.26 : 0.15, 2.0));
        }
      case TipoTexturaArte.ramos:
        for (var i = 0; i < 13 * escala + 3; i++) {
          final origem = Offset(_rand(i * 4) * w, _rand(i * 4 + 1) * h);
          final ang = -0.9 + _rand(i * 4 + 2) * 0.7;
          canvas.save();
          canvas.translate(origem.dx, origem.dy);
          canvas.rotate(ang);
          canvas.drawLine(Offset.zero, const Offset(0, -74), _tinta(0.30, 2.0));
          for (var folha = 0; folha < 6; folha++) {
            final y = -12.0 - folha * 11;
            for (final lado in [-1.0, 1.0]) {
              final caminho = Path()
                ..moveTo(0, y)
                ..quadraticBezierTo(lado * 17, y - 7, lado * 24, y - 19)
                ..quadraticBezierTo(lado * 8, y - 15, 0, y)
                ..close();
              canvas.drawPath(caminho, _cheio(0.18));
              canvas.drawPath(caminho, _tinta(0.24, 1.0));
            }
          }
          canvas.restore();
        }
    }
  }

  @override
  bool shouldRepaint(_PintorTextura old) =>
      old.tipo != tipo || old.estilo != estilo;
}

const estilosArte = <EstiloArte>[
  EstiloArte(
    nome: 'Dourado',
    acento: ShemaColors.dourado,
    fundo: ShemaColors.noite,
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Oliva',
    acento: ShemaColors.oliva,
    fundo: Color(0xFF101A0C),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Vinho',
    acento: ShemaColors.vinho,
    fundo: Color(0xFF1E0D16),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Azul',
    acento: ShemaColors.azul,
    fundo: Color(0xFF0A1624),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Roxo',
    acento: Color(0xFFB388FF),
    fundo: Color(0xFF170F26),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Vermelho',
    acento: Color(0xFFFF5A36),
    fundo: Color(0xFF200D0A),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Turquesa',
    acento: Color(0xFF2EE6C8),
    fundo: Color(0xFF06201C),
    texto: ShemaColors.marfim,
  ),
  EstiloArte(
    nome: 'Marfim',
    acento: ShemaColors.terracota,
    fundo: Color(0xFFFFF3DC),
    texto: ShemaColors.tinta,
    claro: true,
    cartao: Color(0xFFF6DFB4),
  ),
  EstiloArte(
    nome: 'Areia',
    acento: Color(0xFFB07A2A),
    fundo: Color(0xFFF3E7CE),
    texto: ShemaColors.tinta,
    claro: true,
    cartao: Color(0xFFEAD3A4),
  ),
  EstiloArte(
    nome: 'Céu',
    acento: Color(0xFF1E7FB8),
    fundo: Color(0xFFE3F1FA),
    texto: Color(0xFF10222E),
    claro: true,
    cartao: Color(0xFFC4E0F2),
  ),
  EstiloArte(
    nome: 'Rosa',
    acento: Color(0xFFC2437E),
    fundo: Color(0xFFFBE9F1),
    texto: Color(0xFF2A101C),
    claro: true,
    cartao: Color(0xFFF5CFE0),
  ),
  EstiloArte(
    nome: 'Menta',
    acento: Color(0xFF1E8A5A),
    fundo: Color(0xFFE4F4E9),
    texto: Color(0xFF0E2418),
    claro: true,
    cartao: Color(0xFFC6E7D2),
  ),
  EstiloArte(
    nome: 'Lista',
    acento: ShemaColors.dourado,
    fundo: ShemaColors.noite,
    texto: ShemaColors.marfim,
    colunas: 1,
    raio: 12,
  ),
];

/// Estilo temático da época do ano (pedido do Cainã, 2026-12-22,
/// corrigido no mesmo dia: temática é a FORMATAÇÃO — fontes, cores
/// e desenho dos cards/cabeçalho —, não a imagem de fundo). Um
/// toque aplica a paleta e a tipografia da época; fundo e textura
/// continuam escolhas separadas do painel, sem o tema mexer neles.
enum TipoTemaEpocaArte {
  advento,
  natal,
  quaresma,
  semanaSanta,
  pascoa,
  pentecostes,
  tempoComum,
  mariano,
  santos,
}

class TemaEpocaArte {
  const TemaEpocaArte({
    required this.nome,
    required this.tipo,
    required this.estiloArte,
    required this.secundaria,
    this.tituloSerifado = true,
    this.tituloMaiusculas = false,
    this.tituloEspacamento = 0.2,
    this.temaItalico = true,
    this.rotuloMaiusculas = false,
    this.rotuloEspacamento = 0.4,
    this.detalheSerifado = false,
    this.detalheItalico = false,
    this.raioCard = 18,
    this.bordaLargura = 1.2,
    this.medalhaoRaio = 999,
  });

  final String nome;
  final TipoTemaEpocaArte tipo;

  /// Paleta própria da época (fundo chapado, acento, texto, cards).
  final EstiloArte estiloArte;

  /// Segunda cor da época: divisor, borda dos cards e medalhão.
  final Color secundaria;

  // Tipografia e formatação da época.
  final bool tituloSerifado;
  final bool tituloMaiusculas;
  final double tituloEspacamento;
  final bool temaItalico;
  final bool rotuloMaiusculas;
  final double rotuloEspacamento;
  final bool detalheSerifado;
  final bool detalheItalico;
  final double raioCard;
  final double bordaLargura;

  /// Raio do medalhão do número: 999 círculo, pequeno quadrado.
  final double medalhaoRaio;

  String get fonteTitulo => tituloSerifado ? 'ShemaSerif' : 'Roboto';
  String get fonteDetalhe => detalheSerifado ? 'ShemaSerif' : 'Roboto';
}

/// Sinal da época desenhado em código (estrela do Advento, floco do
/// Natal, cruz da Semana Santa, chama de Pentecostes...): os
/// glifos ✦❋✿ não existem nas fontes do app e viravam quadradinho.
class SinalEpocaArte extends StatelessWidget {
  const SinalEpocaArte({super.key, required this.tema, this.tamanho = 17});

  final TemaEpocaArte tema;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: tamanho,
    height: tamanho,
    child: CustomPaint(painter: _PintorSinalEpoca(tema)),
  );
}

class _PintorSinalEpoca extends CustomPainter {
  const _PintorSinalEpoca(this.tema);
  final TemaEpocaArte tema;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final cheio = Paint()
      ..color = tema.secundaria
      ..style = PaintingStyle.fill;
    final linha = Paint()
      ..color = tema.secundaria
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.11
      ..strokeCap = StrokeCap.round;
    Path estrela(int pontas, double interno) {
      final caminho = Path();
      for (var i = 0; i < pontas * 2; i++) {
        final ang = -math.pi / 2 + i * math.pi / pontas;
        final raio = i.isEven ? r : r * interno;
        final ponto = c + Offset(math.cos(ang) * raio, math.sin(ang) * raio);
        i == 0
            ? caminho.moveTo(ponto.dx, ponto.dy)
            : caminho.lineTo(ponto.dx, ponto.dy);
      }
      return caminho..close();
    }

    switch (tema.tipo) {
      case TipoTemaEpocaArte.advento:
        canvas.drawPath(estrela(4, 0.32), cheio);
      case TipoTemaEpocaArte.natal:
        for (var i = 0; i < 6; i++) {
          final ang = i * math.pi / 3;
          final ponta = c + Offset(math.cos(ang) * r, math.sin(ang) * r);
          canvas.drawLine(c, ponta, linha);
          final meio =
              c + Offset(math.cos(ang) * r * 0.62, math.sin(ang) * r * 0.62);
          for (final lado in [-0.6, 0.6]) {
            canvas.drawLine(
              meio,
              meio +
                  Offset(
                    math.cos(ang + lado) * r * 0.34,
                    math.sin(ang + lado) * r * 0.34,
                  ),
              linha,
            );
          }
        }
      case TipoTemaEpocaArte.quaresma:
        canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), linha);
      case TipoTemaEpocaArte.semanaSanta:
        canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), linha);
        canvas.drawLine(
          Offset(c.dx - r * 0.62, c.dy - r * 0.34),
          Offset(c.dx + r * 0.62, c.dy - r * 0.34),
          linha,
        );
      case TipoTemaEpocaArte.pascoa:
        canvas.drawCircle(c, r * 0.42, cheio);
        for (var i = 0; i < 8; i++) {
          final ang = i * math.pi / 4;
          canvas.drawLine(
            c + Offset(math.cos(ang) * r * 0.58, math.sin(ang) * r * 0.58),
            c + Offset(math.cos(ang) * r, math.sin(ang) * r),
            linha,
          );
        }
      case TipoTemaEpocaArte.pentecostes:
        final chama = Path()
          ..moveTo(c.dx, c.dy + r)
          ..quadraticBezierTo(c.dx - r * 0.72, c.dy + r * 0.1, c.dx, c.dy - r)
          ..quadraticBezierTo(c.dx + r * 0.72, c.dy + r * 0.1, c.dx, c.dy + r)
          ..close();
        canvas.drawPath(chama, cheio);
      case TipoTemaEpocaArte.tempoComum:
        final folha = Path()
          ..moveTo(c.dx - r * 0.8, c.dy + r * 0.8)
          ..quadraticBezierTo(
            c.dx - r * 0.7,
            c.dy - r * 0.7,
            c.dx + r * 0.8,
            c.dy - r * 0.8,
          )
          ..quadraticBezierTo(
            c.dx + r * 0.7,
            c.dy + r * 0.7,
            c.dx - r * 0.8,
            c.dy + r * 0.8,
          )
          ..close();
        canvas.drawPath(folha, cheio);
      case TipoTemaEpocaArte.mariano:
        for (var i = 0; i < 5; i++) {
          final ang = -math.pi / 2 + i * math.pi * 2 / 5;
          canvas.drawCircle(
            c + Offset(math.cos(ang) * r * 0.52, math.sin(ang) * r * 0.52),
            r * 0.42,
            cheio,
          );
        }
        canvas.drawCircle(c, r * 0.3, Paint()..color = tema.estiloArte.fundo);
      case TipoTemaEpocaArte.santos:
        canvas.drawCircle(c, r * 0.78, linha);
        canvas.drawCircle(c, r * 0.34, cheio);
    }
  }

  @override
  bool shouldRepaint(_PintorSinalEpoca old) => old.tema != tema;
}

const temasEpocaArte = <TemaEpocaArte>[
  // Advento: roxo profundo e rosa do Gaudete, serifada espaçada em
  // caixa alta, cards quase retos — espera sóbria.
  TemaEpocaArte(
    nome: 'Advento',
    tipo: TipoTemaEpocaArte.advento,
    estiloArte: EstiloArte(
      nome: 'Advento',
      acento: Color(0xFFB388FF),
      fundo: Color(0xFF1B1030),
      texto: Color(0xFFF3EAFB),
      cartao: Color(0xFF2A1B47),
    ),
    secundaria: Color(0xFFE8A0BF),
    tituloMaiusculas: true,
    tituloEspacamento: 2.4,
    rotuloMaiusculas: true,
    rotuloEspacamento: 1.6,
    detalheSerifado: true,
    raioCard: 6,
    medalhaoRaio: 4,
  ),
  // Natal: verde pinheiro, dourado e vermelho, serifada festiva em
  // caixa normal, cards redondos com borda dourada.
  TemaEpocaArte(
    nome: 'Natal',
    tipo: TipoTemaEpocaArte.natal,
    estiloArte: EstiloArte(
      nome: 'Natal',
      acento: Color(0xFFE9C46A),
      fundo: Color(0xFF0E2A1A),
      texto: Color(0xFFFFF6E0),
      cartao: Color(0xFF173D27),
    ),
    secundaria: Color(0xFFC0392B),
    tituloEspacamento: 0.6,
    rotuloMaiusculas: true,
    rotuloEspacamento: 1.2,
    detalheSerifado: true,
    raioCard: 20,
    bordaLargura: 1.6,
  ),
  // Quaresma: cinza-violeta austero, sem serifada, caixa alta bem
  // espaçada, cards retos de borda fina — deserto e sobriedade.
  TemaEpocaArte(
    nome: 'Quaresma',
    tipo: TipoTemaEpocaArte.quaresma,
    estiloArte: EstiloArte(
      nome: 'Quaresma',
      acento: Color(0xFF9A8FB5),
      fundo: Color(0xFF17141C),
      texto: Color(0xFFE6E1EE),
      cartao: Color(0xFF241F2E),
    ),
    secundaria: Color(0xFF6E6390),
    tituloSerifado: false,
    tituloMaiusculas: true,
    tituloEspacamento: 3.2,
    temaItalico: false,
    rotuloMaiusculas: true,
    rotuloEspacamento: 2.0,
    raioCard: 2,
    bordaLargura: 0.8,
    medalhaoRaio: 2,
  ),
  // Semana Santa: preto e vermelho da Paixão, serifada em caixa
  // alta, cards retos com borda vermelha.
  TemaEpocaArte(
    nome: 'Semana Santa',
    tipo: TipoTemaEpocaArte.semanaSanta,
    estiloArte: EstiloArte(
      nome: 'Semana Santa',
      acento: Color(0xFFE05252),
      fundo: Color(0xFF160B0B),
      texto: Color(0xFFF7E8E0),
      cartao: Color(0xFF2A1414),
    ),
    secundaria: Color(0xFFB08D57),
    tituloMaiusculas: true,
    tituloEspacamento: 1.8,
    temaItalico: false,
    rotuloMaiusculas: true,
    rotuloEspacamento: 1.4,
    detalheSerifado: true,
    raioCard: 4,
    bordaLargura: 1.4,
    medalhaoRaio: 2,
  ),
  // Páscoa: marfim luminoso e dourado, serifada itálica, cards bem
  // redondos — manhã da Ressurreição, sem coelho.
  TemaEpocaArte(
    nome: 'Páscoa',
    tipo: TipoTemaEpocaArte.pascoa,
    estiloArte: EstiloArte(
      nome: 'Páscoa',
      acento: Color(0xFFB07A2A),
      fundo: Color(0xFFFFF8E7),
      texto: Color(0xFF33240E),
      claro: true,
      cartao: Color(0xFFF7E3B0),
    ),
    secundaria: Color(0xFFD9A441),
    tituloEspacamento: 0.4,
    rotuloMaiusculas: true,
    rotuloEspacamento: 1.2,
    detalheSerifado: true,
    raioCard: 24,
    bordaLargura: 1.4,
  ),
  // Pentecostes: vermelho-fogo e laranja, sem serifada, caixa alta
  // forte, borda grossa — línguas de fogo na formatação.
  TemaEpocaArte(
    nome: 'Pentecostes',
    tipo: TipoTemaEpocaArte.pentecostes,
    estiloArte: EstiloArte(
      nome: 'Pentecostes',
      acento: Color(0xFFFF7A33),
      fundo: Color(0xFF220D06),
      texto: Color(0xFFFFEFE2),
      cartao: Color(0xFF3A170B),
    ),
    secundaria: Color(0xFFFFC24D),
    tituloSerifado: false,
    tituloMaiusculas: true,
    tituloEspacamento: 1.6,
    temaItalico: false,
    rotuloMaiusculas: true,
    rotuloEspacamento: 1.4,
    raioCard: 12,
    bordaLargura: 2.0,
    medalhaoRaio: 8,
  ),
  // Tempo Comum: verde sereno, sem serifada limpa, cards macios.
  TemaEpocaArte(
    nome: 'Tempo Comum',
    tipo: TipoTemaEpocaArte.tempoComum,
    estiloArte: EstiloArte(
      nome: 'Tempo Comum',
      acento: Color(0xFF8FCB7A),
      fundo: Color(0xFF101A0C),
      texto: Color(0xFFF0F6E6),
      cartao: Color(0xFF1C2E15),
    ),
    secundaria: Color(0xFFD9C46A),
    tituloSerifado: false,
    tituloEspacamento: 0.4,
    temaItalico: false,
    rotuloEspacamento: 0.8,
    raioCard: 16,
  ),
  // Mariano: azul do manto e branco, serifada itálica, cards bem
  // redondos com borda azul-clara.
  TemaEpocaArte(
    nome: 'Mariano',
    tipo: TipoTemaEpocaArte.mariano,
    estiloArte: EstiloArte(
      nome: 'Mariano',
      acento: Color(0xFF9CC8F0),
      fundo: Color(0xFF0B1E3A),
      texto: Color(0xFFF2F7FF),
      cartao: Color(0xFF14305C),
    ),
    secundaria: Color(0xFFE8B4C8),
    tituloEspacamento: 0.8,
    rotuloMaiusculas: true,
    rotuloEspacamento: 1.2,
    detalheSerifado: true,
    detalheItalico: true,
    raioCard: 22,
    bordaLargura: 1.4,
  ),
  // Santos: bordô e dourado de auréola, serifada espaçada em caixa
  // alta, borda dourada grossa.
  TemaEpocaArte(
    nome: 'Santos',
    tipo: TipoTemaEpocaArte.santos,
    estiloArte: EstiloArte(
      nome: 'Santos',
      acento: Color(0xFFE9C46A),
      fundo: Color(0xFF241016),
      texto: Color(0xFFFFF3DC),
      cartao: Color(0xFF3A1A24),
    ),
    secundaria: Color(0xFFC9A227),
    tituloMaiusculas: true,
    tituloEspacamento: 2.0,
    rotuloMaiusculas: true,
    rotuloEspacamento: 1.6,
    detalheSerifado: true,
    raioCard: 10,
    bordaLargura: 2.0,
    medalhaoRaio: 6,
  ),
];

/// O tema da época de uma data, pelo tempo litúrgico do dia — é o
/// que ganha o selo "agora" no painel e o que a arte usa na
/// primeira vez, antes de qualquer escolha guardada.
TemaEpocaArte temaEpocaParaData(DateTime data) {
  final l = liturgiaDoDia(data);
  final t = l.titulo.toLowerCase();
  TemaEpocaArte porNome(String nome) =>
      temasEpocaArte.firstWhere((tema) => tema.nome == nome);
  if (t.contains('pentecostes')) return porNome('Pentecostes');
  if (t.contains('todos os santos')) return porNome('Santos');
  if (t.contains('ramos') ||
      t.contains('paixão') ||
      t.contains('sexta-feira santa') ||
      l.tempo == 'Tríduo Pascal') {
    return porNome('Semana Santa');
  }
  if (t.contains('aparecida') ||
      t.contains('guadalupe') ||
      t.contains('imaculada') ||
      t.contains('assunção') ||
      t.contains('anunciação') ||
      (t.contains('maria') && l.tempo == 'Tempo Comum')) {
    return porNome('Mariano');
  }
  return switch (l.tempo) {
    'Advento' => porNome('Advento'),
    'Tempo do Natal' => porNome('Natal'),
    'Quaresma' => porNome('Quaresma'),
    'Tempo Pascal' => porNome('Páscoa'),
    _ => porNome('Tempo Comum'),
  };
}

/// Divide as linhas em duas páginas o mais equilibrado possível,
/// preferindo cortar no começo de um bloquinho (monição, canto de
/// entrada) perto da metade, para não separar leitura do seu canto
/// de resposta.
List<List<LinhaRoteiro>> dividirLinhasRoteiro(List<LinhaRoteiro> linhas) {
  if (linhas.length < 2) return [linhas];
  final alvo = (linhas.length + 1) ~/ 2;
  var corte = alvo;
  var melhorDistancia = 1 << 30;
  for (var i = 2; i < linhas.length - 1; i++) {
    final titulo = linhas[i].titulo;
    final comecoDeBloco =
        titulo.startsWith('Monição') || titulo.startsWith('Canto de entrada');
    if (!comecoDeBloco) continue;
    final distancia = (i - alvo).abs();
    if (distancia < melhorDistancia) {
      melhorDistancia = distancia;
      corte = i;
    }
  }
  return [linhas.sublist(0, corte), linhas.sublist(corte)];
}

const _prefixoQr = 'SHEMA1:';

/// QR com os dados do roteiro, sem servidor. Null se ficar grande
/// demais para um QR legível — aí vale baixar/partilhar a arte.
String? codificarRoteiroQr(RoteiroCelebracao roteiro) {
  final bytes = gzip.encode(utf8.encode(jsonEncode(roteiro.toJson())));
  final dados = '$_prefixoQr${base64Url.encode(bytes)}';
  return dados.length <= 1800 ? dados : null;
}

RoteiroCelebracao? decodificarRoteiroQr(String texto) {
  if (!texto.startsWith(_prefixoQr)) return null;
  try {
    final bytes = gzip.decode(
      base64Url.decode(texto.substring(_prefixoQr.length)),
    );
    return RoteiroCelebracao.fromJson(
      (jsonDecode(utf8.decode(bytes)) as Map).cast<String, dynamic>(),
    );
  } catch (_) {
    return null;
  }
}

const _canalPartilha = MethodChannel('br.com.cainalo.shema/partilha');

Future<bool> partilharImagemArte(String caminho, String texto) async {
  try {
    return await _canalPartilha.invokeMethod<bool>('partilharImagem', {
          'caminho': caminho,
          'texto': texto,
        }) ??
        false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

Future<bool> salvarImagemArte(Uint8List png, String nome) async {
  try {
    return await _canalPartilha.invokeMethod<bool>('salvarImagem', {
          'bytes': png,
          'nome': nome,
        }) ??
        false;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

/// A arte em si: título "Celebração 01/01" com a data real, o tema
/// e os cards menores com a função e o nome na frente, cabendo
/// inteiros na tela e na imagem partilhada, sem corte. Estilo,
/// colunas e cantos vêm do painel Montar arte.
class ArteRoteiro extends StatelessWidget {
  const ArteRoteiro({
    super.key,
    required this.roteiro,
    this.agora,
    this.paginas = 1,
    this.pagina = 0,
    this.estilo = const EstiloArte(
      nome: 'Dourado',
      acento: ShemaColors.dourado,
      fundo: ShemaColors.noite,
      texto: ShemaColors.marfim,
    ),
    this.colunas,
    this.raio,
    this.fundoImagem,
    this.textura = const TexturaArte('Nenhuma', TipoTexturaArte.nenhuma),
    this.temaEpoca,
  });

  final RoteiroCelebracao roteiro;
  final DateTime? agora;

  /// 1 ou 2 páginas; [pagina] é qual delas esta arte mostra.
  final int paginas;
  final int pagina;
  final EstiloArte estilo;
  final int? colunas;
  final double? raio;

  /// Imagem de fundo escolhida no painel; null é só a cor do estilo.
  final String? fundoImagem;

  /// Textura sobre o fundo, escolhida no painel Montar arte.
  final TexturaArte textura;

  /// Tema da época do ano (Advento, Natal...): formatação da época
  /// — fontes, cores, divisor, borda e medalhão. Não mexe na imagem
  /// de fundo nem na textura. Null é arte sem tema de época.
  final TemaEpocaArte? temaEpoca;

  Widget _card(
    int indice,
    LinhaRoteiro linha, {
    required double larguraCard,
    required double alturaCard,
    required double fonte,
    required double medalhao,
  }) {
    final temCorCanto = linha.corCanto.isNotEmpty;
    final tema = temaEpoca;
    final raioCard = raio ?? tema?.raioCard ?? estilo.raio;
    final larguraTexto = (larguraCard - 18 - medalhao - 7).clamp(40.0, 900.0);
    return SizedBox(
      height: alturaCard,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 9,
          vertical: alturaCard < 38 ? 3 : 6,
        ),
        decoration: linha.corCanto == 'Branco'
            // Canto branco é branco de verdade, chapado: o degradê
            // de vidro acinzentava e os cards gerais brancos do
            // marfim apagavam ele (revisão do Cainã, 2026-12-22).
            ? BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(raioCard),
                border: Border.all(
                  color: (tema?.secundaria ?? estilo.acento).withValues(
                    alpha: .65,
                  ),
                  width: tema?.bordaLargura ?? 1.2,
                ),
                boxShadow: sombrasFlutuantes(Colors.white, elevacao: 0.7),
              )
            : decoracaoVidro(
                cor: temCorCanto
                    ? Color(corFundoCanto(linha.corCanto))
                    : estilo.corCartao,
                raio: BorderRadius.circular(raioCard),
                alphaTopo: temCorCanto ? 0.97 : 0.94,
                alphaBase: temCorCanto ? 0.92 : 0.88,
                elevacao: 0.7,
                bordaCor: tema?.secundaria.withValues(alpha: .55),
                bordaLargura: tema?.bordaLargura ?? 1.4,
              ),
        child: Row(
          children: [
            Container(
              width: medalhao,
              height: medalhao,
              decoration: decoracaoVidro(
                cor: tema?.secundaria ?? estilo.acento,
                raio: BorderRadius.circular(tema?.medalhaoRaio ?? 999),
                alphaTopo: 0.98,
                alphaBase: 0.90,
                elevacao: 0.5,
              ),
              child: Center(
                child: Text(
                  '${indice + 1}',
                  style: TextStyle(
                    fontFamily: tema?.fonteTitulo,
                    fontSize: medalhao * 0.48,
                    fontWeight: FontWeight.w900,
                    color: ShemaColors.tinta,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: larguraTexto,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        (tema?.rotuloMaiusculas ?? false)
                            ? linha.titulo.toUpperCase()
                            : linha.titulo,
                        maxLines: 2,
                        style: TextStyle(
                          fontFamily: tema?.fonteTitulo,
                          fontSize: (fonte * 0.62).clamp(7.5, 10.0),
                          fontWeight: FontWeight.w800,
                          letterSpacing: tema?.rotuloEspacamento ?? 0.4,
                          height: 1.1,
                          color: temCorCanto
                              ? ShemaColors.tinta.withValues(alpha: .72)
                              : estilo.claro
                              ? estilo.acento
                              : Color.lerp(estilo.acento, Colors.white, 0.3),
                        ),
                      ),
                      if (linha.detalhe.isNotEmpty &&
                          !linha.titulo.contains(linha.detalhe))
                        Text(
                          linha.detalhe,
                          maxLines: 5,
                          style: TextStyle(
                            fontFamily: tema?.fonteDetalhe,
                            fontStyle: (tema?.detalheItalico ?? false)
                                ? FontStyle.italic
                                : FontStyle.normal,
                            fontSize: fonte,
                            fontWeight: FontWeight.w800,
                            height: 1.12,
                            color: temCorCanto
                                ? ShemaColors.tinta
                                : estilo.texto,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final divididas = paginas == 2
        ? dividirLinhasRoteiro(roteiro.linhas)
        : [roteiro.linhas];
    final paginaAtual = pagina.clamp(0, divididas.length - 1);
    final linhas = divididas[paginaAtual];
    final deslocamento = divididas
        .take(paginaAtual)
        .fold(0, (soma, l) => soma + l.length);
    final nColunas = (colunas ?? estilo.colunas).clamp(1, 2);
    return LayoutBuilder(
      builder: (context, limites) {
        final largura = limites.hasBoundedWidth ? limites.maxWidth : 390.0;
        final altura = limites.hasBoundedHeight ? limites.maxHeight : 700.0;
        final n = linhas.length;
        final fileiras = n == 0 ? 0 : (n + nColunas - 1) ~/ nColunas;
        final temTema = roteiro.tema.isNotEmpty;
        final cabecalho = temTema
            ? (altura * 0.12).clamp(26.0, 78.0)
            : (altura * 0.07).clamp(24.0, 48.0);
        final respiro = altura < 560 ? 4.0 : 6.0;
        final respiroCabecalho = altura < 560 ? 4.0 : 8.0;
        // Cards menores: altura exata para caber tudo sem corte,
        // com teto baixo para não esticar quando há poucas partes.
        final alturaCard = fileiras == 0
            ? 0.0
            : ((altura -
                          24 -
                          cabecalho -
                          respiroCabecalho -
                          respiro * (fileiras - 1) -
                          1) /
                      fileiras)
                  .clamp(10.0, nColunas == 1 ? 54.0 : 84.0);
        final larguraCard =
            (largura - 24 - respiro * (nColunas - 1)) / nColunas;
        final fonte = (alturaCard * 0.22).clamp(9.5, 14.5);
        final medalhao = (alturaCard * 0.38).clamp(14.0, 27.0);
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // O fundo bonito de sempre (caverna suave) nos estilos
              // escuros; no claro, só o marfim.
              if (fundoImagem != null)
                Image.asset(
                  fundoImagem!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.expand(),
                )
              else if (!estilo.claro && temaEpoca == null)
                const FundoShema(child: SizedBox.expand()),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: fundoImagem != null
                        ? [
                            estilo.fundo.withValues(
                              alpha: estilo.claro ? 0.74 : 0.48,
                            ),
                            estilo.fundo.withValues(
                              alpha: estilo.claro ? 0.90 : 0.84,
                            ),
                          ]
                        : estilo.claro || temaEpoca != null
                        ? [estilo.fundo, estilo.fundo]
                        : [
                            estilo.fundo.withValues(alpha: 0.42),
                            estilo.fundo.withValues(alpha: 0.82),
                          ],
                  ),
                ),
              ),
              // Textura sobre o fundo (e sobre a imagem, se houver),
              // sempre atrás dos cards.
              TexturaFundoArte(textura: textura, estilo: estilo),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: cabecalho,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                (temaEpoca?.tituloMaiusculas ?? false)
                                    ? (paginas == 2
                                              ? '${roteiro.tituloArte} · ${paginaAtual + 1}/2'
                                              : roteiro.tituloArte)
                                          .toUpperCase()
                                    : paginas == 2
                                    ? '${roteiro.tituloArte} · ${paginaAtual + 1}/2'
                                    : roteiro.tituloArte,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style:
                                    estiloTitulo(
                                      (largura * 0.078).clamp(24.0, 34.0),
                                      cor: estilo.texto,
                                    ).copyWith(
                                      fontFamily: temaEpoca?.fonteTitulo,
                                      letterSpacing:
                                          temaEpoca?.tituloEspacamento ?? 0.2,
                                    ),
                              ),
                            ),
                            if (temTema) ...[
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  roteiro.tema,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontFamily: temaEpoca?.fonteDetalhe,
                                    fontStyle: (temaEpoca?.temaItalico ?? false)
                                        ? FontStyle.italic
                                        : FontStyle.normal,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: estilo.claro
                                        ? estilo.acento
                                        : Color.lerp(
                                            estilo.acento,
                                            Colors.white,
                                            0.35,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                            if (temaEpoca != null) ...[
                              const SizedBox(height: 6),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 54,
                                    height: temaEpoca!.bordaLargura,
                                    color: temaEpoca!.secundaria.withValues(
                                      alpha: .75,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: SinalEpocaArte(
                                      tema: temaEpoca!,
                                      tamanho: 17,
                                    ),
                                  ),
                                  Container(
                                    width: 54,
                                    height: temaEpoca!.bordaLargura,
                                    color: temaEpoca!.secundaria.withValues(
                                      alpha: .75,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: respiroCabecalho),
                    const Spacer(),
                    for (var f = 0; f < fileiras; f++) ...[
                      Row(
                        children: [
                          for (var c = 0; c < nColunas; c++) ...[
                            if (c > 0) SizedBox(width: respiro),
                            if (f * nColunas + c < n)
                              Expanded(
                                child: _card(
                                  deslocamento + f * nColunas + c,
                                  linhas[f * nColunas + c],
                                  // Card ímpar ocupa a largura toda,
                                  // mas o texto mede como os outros:
                                  // senão o FittedBox encolhe a fonte.
                                  larguraCard: larguraCard,
                                  alturaCard: alturaCard,
                                  fonte: fonte,
                                  medalhao: medalhao,
                                ),
                              )
                            else
                              const Expanded(child: SizedBox.shrink()),
                          ],
                        ],
                      ),
                      if (f < fileiras - 1) SizedBox(height: respiro),
                    ],
                    const Spacer(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Página da arte: Baixar arte, Partilhar e Mostrar QR, botões grandes.
class ArteRoteiroScreen extends StatefulWidget {
  const ArteRoteiroScreen({super.key, required this.roteiro, this.agora});

  final RoteiroCelebracao roteiro;
  final DateTime? agora;

  @override
  State<ArteRoteiroScreen> createState() => _ArteRoteiroScreenState();
}

class _ArteRoteiroScreenState extends State<ArteRoteiroScreen> {
  final _chavesArte = [GlobalKey(), GlobalKey()];
  final _controlePaginas = PageController();
  bool _ocupado = false;
  EstiloArte _estilo = estilosArte.first;
  int? _colunas;
  double? _raio;
  int _paginas = 1;
  int _pagina = 0;
  bool _painelAberto = false;
  FundoArte _fundo = fundosArte.first;
  TexturaArte _textura = texturasArte.first;
  TemaEpocaArte? _temaEpoca;

  @override
  void initState() {
    super.initState();
    // A arte já nasce na temática da época da celebração; se houver
    // escolha guardada, ela manda e substitui ao carregar.
    final tema = _temaDaCelebracao();
    _temaEpoca = tema;
    _estilo = tema.estiloArte;
    // Tema é formatação: fundo e textura nascem neutros e só mudam
    // se a pessoa escolher nas seções próprias.
    _fundo = fundosArte.first;
    _textura = texturasArte.first;
    _carregarEstilo();
  }

  Future<void> _carregarEstilo() async {
    final SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() {
      final nome = prefs.getString('shema_arte_estilo');
      _estilo = [
        ...estilosArte,
        for (final t in temasEpocaArte) t.estiloArte,
      ].firstWhere((e) => e.nome == nome, orElse: () => estilosArte.first);
      _colunas = prefs.getInt('shema_arte_colunas');
      _raio = prefs.getDouble('shema_arte_raio');
      _paginas = prefs.getInt('shema_arte_paginas') == 2 ? 2 : 1;
      final fundoNome = prefs.getString('shema_arte_fundo');
      _fundo = fundosArte.firstWhere(
        (f) => f.nome == fundoNome,
        orElse: () => fundosArte.first,
      );
      final texturaNome = prefs.getString('shema_arte_textura');
      _textura = texturasArte.firstWhere(
        (t) => t.nome == texturaNome,
        orElse: () => texturasArte.first,
      );
      final temaNome = prefs.getString('shema_arte_tema_epoca');
      if (temaNome != null) {
        _temaEpoca = temasEpocaArte.firstWhere(
          (t) => t.nome == temaNome,
          orElse: () => temasEpocaArte.first,
        );
        // Migração: antes o tema impunha imagem de fundo e textura;
        // agora é só formatação. Limpa o que o tema antigo gravou.
        if (!(prefs.getBool('shema_arte_tema_formato') ?? false)) {
          _estilo = _temaEpoca!.estiloArte;
          _fundo = fundosArte.first;
          _textura = texturasArte.first;
          _raio = null;
          prefs.setBool('shema_arte_tema_formato', true);
        }
      } else if (nome != null) {
        // Escolha guardada de antes dos temas: sem tema, até a
        // pessoa tocar num tema da época.
        _temaEpoca = null;
      }
    });
  }

  Future<void> _guardarEstilo() async {
    final SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    await prefs.setString('shema_arte_estilo', _estilo.nome);
    if (_colunas == null) {
      await prefs.remove('shema_arte_colunas');
    } else {
      await prefs.setInt('shema_arte_colunas', _colunas!);
    }
    if (_raio == null) {
      await prefs.remove('shema_arte_raio');
    } else {
      await prefs.setDouble('shema_arte_raio', _raio!);
    }
    await prefs.setBool('shema_arte_tema_formato', true);
    await prefs.setInt('shema_arte_paginas', _paginas);
    await prefs.setString('shema_arte_fundo', _fundo.nome);
    await prefs.setString('shema_arte_textura', _textura.nome);
    if (_temaEpoca == null) {
      await prefs.remove('shema_arte_tema_epoca');
    } else {
      await prefs.setString('shema_arte_tema_epoca', _temaEpoca!.nome);
    }
  }

  void _escolherEstilo(EstiloArte estilo) {
    setState(() {
      _estilo = estilo;
      _colunas = null;
      _raio = null;
    });
    _guardarEstilo();
  }

  /// O tema da época da data da celebração (ou de hoje).
  TemaEpocaArte _temaDaCelebracao() => temaEpocaParaData(
    widget.roteiro.dataHora ?? widget.agora ?? DateTime.now(),
  );

  /// Um toque no tema da época aplica a formatação dele (paleta,
  /// fontes, divisor, borda, medalhão). Fundo e textura não são
  /// tocados. [tema] null tira a formatação da época.
  void _aplicarTemaEpoca(TemaEpocaArte? tema, {bool guardar = true}) {
    setState(() {
      _temaEpoca = tema;
      if (tema != null) {
        _estilo = tema.estiloArte;
        _colunas = null;
        _raio = null;
      }
    });
    if (guardar) _guardarEstilo();
  }

  Widget _opcao(String texto, bool selecionada, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: decoracaoVidro(
            cor: selecionada ? ShemaColors.dourado : ShemaColors.superficieAlta,
            raio: BorderRadius.circular(999),
            alphaTopo: .95,
            alphaBase: .85,
            elevacao: .6,
          ),
          child: Text(
            texto,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: selecionada ? ShemaColors.tinta : ShemaColors.marfim,
            ),
          ),
        ),
      ),
    );
  }

  Widget _rotuloPainel(String texto) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 6),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.6,
        color: ShemaColors.areia,
      ),
    ),
  );

  /// Painel Montar arte: estilos (cores), imagem de fundo e formato
  /// (colunas, cantos dos cards e partes). Fica sobre a arte, sem
  /// espremer ela; tocar na arte abre ela inteira em tela cheia.
  Widget _painelMontarArte() {
    final temaAgora = _temaDaCelebracao();
    final colunas = _colunas ?? _estilo.colunas;
    final raio = _raio ?? _estilo.raio;
    return ShemaCard(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _rotuloPainel('ÉPOCA DO ANO'),
            SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: temasEpocaArte.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  // Primeiro item tira o tema; os outros aplicam a
                  // temática da época num toque só.
                  final tema = i == 0 ? null : temasEpocaArte[i - 1];
                  final selecionado = tema?.nome == _temaEpoca?.nome;
                  final agora = tema != null && tema.nome == temaAgora.nome;
                  return GestureDetector(
                    onTap: () => _aplicarTemaEpoca(tema),
                    child: SizedBox(
                      width: 82,
                      child: Column(
                        children: [
                          Container(
                            height: 52,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color:
                                  tema?.estiloArte.fundo ??
                                  ShemaColors.superficieAlta,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selecionado
                                    ? ShemaColors.dourado
                                    : Colors.white24,
                                width: selecionado ? 2.5 : 1,
                              ),
                            ),
                            // Miniatura fiel da formatação: fonte,
                            // cores, divisor e card da época — sem
                            // imagem de fundo.
                            child: tema == null
                                ? const Center(
                                    child: Icon(
                                      Icons.block,
                                      size: 20,
                                      color: ShemaColors.areia,
                                    ),
                                  )
                                : Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          7,
                                          4,
                                          7,
                                          5,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Text(
                                              tema.tituloMaiusculas
                                                  ? 'AA'
                                                  : 'Aa',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily: tema.fonteTitulo,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing:
                                                    tema.tituloEspacamento / 2,
                                                color: tema.estiloArte.texto,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Expanded(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 5,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      tema.estiloArte.corCartao,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        tema.raioCard / 2,
                                                      ),
                                                  border: Border.all(
                                                    color: tema.secundaria
                                                        .withValues(alpha: .7),
                                                    width: tema.bordaLargura,
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Container(
                                                      width: 11,
                                                      height: 11,
                                                      decoration: BoxDecoration(
                                                        color: tema.secundaria,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              tema.medalhaoRaio,
                                                            ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: Container(
                                                        height: 4,
                                                        color: tema
                                                            .estiloArte
                                                            .texto
                                                            .withValues(
                                                              alpha: .75,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (agora)
                                        Positioned(
                                          top: 3,
                                          right: 3,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color: ShemaColors.dourado,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: const Text(
                                              'agora',
                                              style: TextStyle(
                                                fontSize: 8,
                                                fontWeight: FontWeight.w900,
                                                color: ShemaColors.tinta,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tema?.nome ?? 'Sem tema',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: selecionado
                                  ? ShemaColors.douradoClaro
                                  : ShemaColors.marfim,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _rotuloPainel('ESTILO'),
            LayoutBuilder(
              builder: (context, limites) {
                final larguraMini = (limites.maxWidth - 24) / 4;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final estilo in estilosArte)
                      SizedBox(
                        height: 68,
                        width: larguraMini,
                        child: GestureDetector(
                          onTap: () => _escolherEstilo(estilo),
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: estilo.fundo,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: estilo.nome == _estilo.nome
                                    ? ShemaColors.dourado
                                    : Colors.white24,
                                width: estilo.nome == _estilo.nome ? 2.5 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var l = 0; l < 2; l++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        for (
                                          var c = 0;
                                          c < estilo.colunas;
                                          c++
                                        ) ...[
                                          if (c > 0) const SizedBox(width: 4),
                                          Expanded(
                                            child: Container(
                                              height: 9,
                                              decoration: BoxDecoration(
                                                // Miniatura fiel: card geral
                                                // tingido e um branco puro.
                                                color: c == 0 && l == 0
                                                    ? Colors.white
                                                    : estilo.corCartao,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      estilo.raio / 3,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                const Spacer(),
                                Text(
                                  estilo.nome,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: estilo.texto,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            _rotuloPainel('FUNDO'),
            SizedBox(
              height: 74,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: fundosArte.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final fundo = fundosArte[i];
                  final selecionado = fundo.nome == _fundo.nome;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _fundo = fundo);
                      _guardarEstilo();
                    },
                    child: SizedBox(
                      width: 76,
                      child: Column(
                        children: [
                          Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: _estilo.fundo,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selecionado
                                    ? ShemaColors.dourado
                                    : Colors.white24,
                                width: selecionado ? 2.5 : 1,
                              ),
                              image: fundo.asset == null
                                  ? null
                                  : DecorationImage(
                                      image: AssetImage(fundo.asset!),
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            fundo.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: selecionado
                                  ? ShemaColors.douradoClaro
                                  : ShemaColors.marfim,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _rotuloPainel('TEXTURA'),
            SizedBox(
              height: 74,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: texturasArte.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final textura = texturasArte[i];
                  final selecionada = textura.nome == _textura.nome;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _textura = textura);
                      _guardarEstilo();
                    },
                    child: SizedBox(
                      width: 76,
                      child: Column(
                        children: [
                          Container(
                            height: 48,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: _estilo.fundo,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selecionada
                                    ? ShemaColors.dourado
                                    : Colors.white24,
                                width: selecionada ? 2.5 : 1,
                              ),
                            ),
                            // Miniatura fiel: a textura de verdade,
                            // tingida pelo estilo escolhido,
                            // recortada no raio concêntrico (12
                            // menos a borda) para acompanhar o
                            // arredondamento do cardzinho.
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                12 - (selecionada ? 2.5 : 1),
                              ),
                              child: TexturaFundoArte(
                                textura: textura,
                                estilo: _estilo,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            textura.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: selecionada
                                  ? ShemaColors.douradoClaro
                                  : ShemaColors.marfim,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _rotuloPainel('FORMATO'),
            Row(
              children: [
                _opcao('1 coluna', colunas == 1, () {
                  setState(() => _colunas = 1);
                  _guardarEstilo();
                }),
                const SizedBox(width: 8),
                _opcao('2 colunas', colunas == 2, () {
                  setState(() => _colunas = 2);
                  _guardarEstilo();
                }),
                const SizedBox(width: 8),
                _opcao('1 parte', _paginas == 1, () {
                  setState(() {
                    _paginas = 1;
                    _pagina = 0;
                  });
                  _guardarEstilo();
                }),
                const SizedBox(width: 8),
                _opcao('2 partes', _paginas == 2, () {
                  setState(() => _paginas = 2);
                  _guardarEstilo();
                }),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _opcao('Quadrado', raio <= 6, () {
                  setState(() => _raio = 4);
                  _guardarEstilo();
                }),
                const SizedBox(width: 8),
                _opcao('Suave', raio > 6 && raio <= 14, () {
                  setState(() => _raio = 12);
                  _guardarEstilo();
                }),
                const SizedBox(width: 8),
                _opcao('Redondo', raio > 14 && raio <= 24, () {
                  setState(() => _raio = 20);
                  _guardarEstilo();
                }),
                const SizedBox(width: 8),
                _opcao('Pílula', raio > 24, () {
                  setState(() => _raio = 999);
                  _guardarEstilo();
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Tocar na arte abre ela inteira, em tela cheia, com zoom —
  /// sem o painel espremendo (revisão do Cainã, 2026-12-22).
  void _verArteInteira() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ArteInteiraScreen(
          roteiro: widget.roteiro,
          agora: widget.agora,
          paginas: _paginas,
          pagina: _pagina,
          estilo: _estilo,
          colunas: _colunas,
          raio: _raio,
          fundoImagem: _fundo.asset,
          textura: _textura,
          temaEpoca: _temaEpoca,
        ),
      ),
    );
  }

  Future<Uint8List?> _pngArte([int? pagina]) async {
    final fronteira =
        _chavesArte[pagina ?? _pagina].currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (fronteira == null) return null;
    final imagem = await fronteira.toImage(pixelRatio: 3);
    final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
    return dados?.buffer.asUint8List();
  }

  Future<String?> _arquivoArte() async {
    final png = await _pngArte();
    if (png == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final arquivo = File(
      '${dir.path}/roteiro_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await arquivo.writeAsBytes(png);
    return arquivo.path;
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _baixar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    var ok = true;
    for (var pagina = 0; pagina < _paginas; pagina++) {
      if (_paginas == 2 && pagina != _pagina) {
        // A outra página precisa estar desenhada para virar imagem.
        await _controlePaginas.animateToPage(
          pagina,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
        await Future<void>.delayed(const Duration(milliseconds: 80));
      }
      final png = await _pngArte(pagina);
      ok =
          png != null &&
          await salvarImagemArte(
            png,
            _paginas == 2 ? 'roteiro-${pagina + 1}.png' : 'roteiro.png',
          ) &&
          ok;
    }
    if (mounted) setState(() => _ocupado = false);
    _aviso(
      ok
          ? (_paginas == 2
                ? 'As duas páginas salvas na galeria.'
                : 'Arte salva na galeria.')
          : 'Não consegui salvar a arte.',
    );
  }

  Future<void> _partilhar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final caminho = await _arquivoArte();
    final ok =
        caminho != null &&
        await partilharImagemArte(caminho, widget.roteiro.texto);
    if (mounted) setState(() => _ocupado = false);
    if (!ok) _aviso('Não consegui abrir a partilha.');
  }

  void _mostrarQr() {
    final dados = codificarRoteiroQr(widget.roteiro);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _QrRoteiroScreen(roteiro: widget.roteiro, dados: dados),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    Widget arteDaPagina(int pagina) => RepaintBoundary(
      key: _chavesArte[pagina],
      child: ArteRoteiro(
        roteiro: widget.roteiro,
        agora: widget.agora,
        paginas: _paginas,
        pagina: pagina,
        estilo: _estilo,
        colunas: _colunas,
        raio: _raio,
        fundoImagem: _fundo.asset,
        textura: _textura,
        temaEpoca: _temaEpoca,
      ),
    );
    final arte = _paginas == 2
        ? PageView(
            controller: _controlePaginas,
            onPageChanged: (pagina) => setState(() => _pagina = pagina),
            children: [arteDaPagina(0), arteDaPagina(1)],
          )
        : arteDaPagina(0);
    // Navegação das partes flutuando no topo da arte: o painel
    // Montar arte cobre a parte de baixo sem espremer a arte, e as
    // setas continuam tocáveis.
    final navPaginacao = _paginas == 2
        ? Positioned(
            top: 6,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 28),
                  onPressed: _pagina == 0
                      ? null
                      : () => _controlePaginas.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: decoracaoVidro(
                    cor: ShemaColors.superficieAlta,
                    raio: BorderRadius.circular(999),
                    alphaTopo: .92,
                    alphaBase: .85,
                    elevacao: .5,
                  ),
                  child: Text(
                    'Página ${_pagina + 1} de 2',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 28),
                  onPressed: _pagina == 1
                      ? null
                      : () => _controlePaginas.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        ),
                ),
              ],
            ),
          )
        : const SizedBox.shrink();
    final montarArte = BotaoPrincipal(
      texto: 'Montar arte',
      icone: Icons.palette,
      altura: 50,
      cor: ShemaColors.vinho,
      onPressed: () => setState(() => _painelAberto = !_painelAberto),
    );
    final botoes = <Widget>[
      BotaoPrincipal(
        texto: 'Baixar',
        icone: Icons.download,
        altura: 56,
        cor: ShemaColors.dourado,
        onPressed: _ocupado ? null : _baixar,
      ),
      BotaoPrincipal(
        texto: 'Partilhar',
        icone: Icons.share,
        altura: 56,
        cor: ShemaColors.oliva,
        onPressed: _ocupado ? null : _partilhar,
      ),
      BotaoPrincipal(
        texto: 'QR',
        icone: Icons.qr_code_2,
        altura: 56,
        cor: ShemaColors.azul,
        onPressed: _mostrarQr,
      ),
    ];
    return TemaLiturgicoScope(
      paleta: PaletaLiturgica.dourada,
      child: Scaffold(
        body: FundoShema(
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 8, 18, baixa ? 12 : 18),
            child: Column(
              children: [
                const Cabecalho(titulo: 'Arte do roteiro'),
                SizedBox(height: baixa ? 5 : 8),
                Expanded(
                  child: baixa
                      ? Row(
                          children: [
                            Expanded(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  GestureDetector(
                                    onTap: _verArteInteira,
                                    child: arte,
                                  ),
                                  navPaginacao,
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 230,
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    montarArte,
                                    if (_painelAberto) ...[
                                      const SizedBox(height: 9),
                                      _painelMontarArte(),
                                    ],
                                    const SizedBox(height: 9),
                                    botoes[0],
                                    const SizedBox(height: 9),
                                    botoes[1],
                                    const SizedBox(height: 9),
                                    botoes[2],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            GestureDetector(
                              onTap: _verArteInteira,
                              child: arte,
                            ),
                            navPaginacao,
                            if (_painelAberto)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight:
                                        MediaQuery.sizeOf(context).height *
                                        0.66,
                                  ),
                                  child: _painelMontarArte(),
                                ),
                              ),
                          ],
                        ),
                ),
                if (!baixa) ...[
                  const SizedBox(height: 10),
                  montarArte,
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: botoes[0]),
                      const SizedBox(width: 8),
                      Expanded(child: botoes[1]),
                      const SizedBox(width: 8),
                      Expanded(child: botoes[2]),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Arte inteira em tela cheia, com pinça para zoom e arrastar
/// entre as partes quando são duas.
class _ArteInteiraScreen extends StatefulWidget {
  const _ArteInteiraScreen({
    required this.roteiro,
    required this.agora,
    required this.paginas,
    required this.pagina,
    required this.estilo,
    required this.colunas,
    required this.raio,
    required this.fundoImagem,
    required this.textura,
    required this.temaEpoca,
  });

  final RoteiroCelebracao roteiro;
  final DateTime? agora;
  final int paginas;
  final int pagina;
  final EstiloArte estilo;
  final int? colunas;
  final double? raio;
  final String? fundoImagem;
  final TexturaArte textura;
  final TemaEpocaArte? temaEpoca;

  @override
  State<_ArteInteiraScreen> createState() => _ArteInteiraScreenState();
}

class _ArteInteiraScreenState extends State<_ArteInteiraScreen> {
  late final _controle = PageController(initialPage: widget.pagina);
  late int _pagina = widget.pagina;

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget paginaArte(int pagina) => InteractiveViewer(
      maxScale: 4,
      child: ArteRoteiro(
        roteiro: widget.roteiro,
        agora: widget.agora,
        paginas: widget.paginas,
        pagina: pagina,
        estilo: widget.estilo,
        colunas: widget.colunas,
        raio: widget.raio,
        fundoImagem: widget.fundoImagem,
        textura: widget.textura,
        temaEpoca: widget.temaEpoca,
      ),
    );
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        fit: StackFit.expand,
        children: [
          widget.paginas == 2
              ? PageView(
                  controller: _controle,
                  onPageChanged: (p) => setState(() => _pagina = p),
                  children: [paginaArte(0), paginaArte(1)],
                )
              : paginaArte(0),
          Positioned(
            top: 14,
            right: 14,
            child: SafeArea(
              child: IconButton.filled(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close),
                tooltip: 'Fechar',
              ),
            ),
          ),
          if (widget.paginas == 2)
            Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: Text(
                'Página ${_pagina + 1} de 2',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: ShemaColors.marfim,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// QR para mostrar ao grupo: quem escaneia no Dabar recebe a arte.
class _QrRoteiroScreen extends StatelessWidget {
  const _QrRoteiroScreen({required this.roteiro, required this.dados});

  final RoteiroCelebracao roteiro;
  final String? dados;

  @override
  Widget build(BuildContext context) {
    final tela = MediaQuery.sizeOf(context);
    final ladoQr = (tela.height - 250).clamp(140.0, 280.0);
    return TemaLiturgicoScope(
      paleta: PaletaLiturgica.dourada,
      child: Scaffold(
        body: FundoShema(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              8,
              22,
              tela.height < 520 ? 12 : 22,
            ),
            child: Column(
              children: [
                const Cabecalho(titulo: 'QR do roteiro'),
                const Spacer(),
                Text(
                  roteiro.tituloArte,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(
                    tela.height < 520 ? 21 : 26,
                    cor: ShemaColors.douradoClaro,
                  ),
                ),
                if (roteiro.tema.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    roteiro.tema,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: ShemaColors.marfim,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                if (dados != null)
                  Container(
                    padding: EdgeInsets.all(tela.height < 520 ? 10 : 18),
                    // QR sobre branco opaco para escanear bem, sem
                    // borda: só a sombra dourada flutuando.
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: sombrasFlutuantes(
                        ShemaColors.dourado,
                        elevacao: 1.1,
                      ),
                    ),
                    child: QrImageView(
                      data: dados!,
                      size: ladoQr,
                      backgroundColor: Colors.white,
                    ),
                  )
                else
                  Text(
                    'Roteiro grande para QR.\nBaixe ou partilhe a arte.',
                    textAlign: TextAlign.center,
                    style: estiloTitulo(22),
                  ),
                const Spacer(),
                BotaoPrincipal(
                  texto: 'Voltar',
                  icone: Icons.arrow_back,
                  cor: ShemaColors.dourado,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
