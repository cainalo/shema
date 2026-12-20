/// Arte pronta do roteiro da celebração, na ordem certinha, para
/// baixar, partilhar no WhatsApp e mostrar por QR ao grupo — sem
/// precisar digitar nada. O QR carrega os dados do roteiro
/// (compactados); quem escaneia no Shemá recebe a arte pronta, sem
/// servidor. Poucos elementos, sem letrinha miúda.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'cantos_caminho.dart';
import 'models.dart';
import 'preparacao_data.dart';
import 'tempo_liturgico.dart';
import 'theme.dart';

/// Uma linha do roteiro: título da parte e quem faz / o que é.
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

  /// Texto puro do roteiro, para copiar ou QR de reserva.
  String get texto {
    final b = StringBuffer()
      ..writeln(titulo)
      ..writeln(tema.isEmpty ? 'SHEMÁ' : 'Tema: $tema');
    if (dataHora != null) b.writeln(formatarDataHora(dataHora!));
    b.writeln();
    for (var i = 0; i < linhas.length; i++) {
      final l = linhas[i];
      b.writeln(
        '${i + 1}. ${l.titulo}${l.detalhe.isEmpty ? '' : ' — ${l.detalhe}'}',
      );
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
        'leitura' || 'evangelho' => [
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

/// A arte em si: tela inteira vertical, ilustração do tempo ao fundo,
/// título em tipografia própria e cada parte no seu card, sem corte
/// nem sobreposição. Feita para virar imagem e ler no WhatsApp.
class ArteRoteiro extends StatelessWidget {
  const ArteRoteiro({super.key, required this.roteiro, this.agora});

  final RoteiroCelebracao roteiro;
  final DateTime? agora;

  IconData _icone(String categoria) => switch (categoria) {
    'monicao' || 'monicao-canto' => Icons.campaign_rounded,
    'canto' || 'canto-resposta' => Icons.music_note_rounded,
    'leitura' => Icons.menu_book_rounded,
    'evangelho' => Icons.auto_stories_rounded,
    'catequese' => Icons.school_rounded,
    'questionario' => Icons.home_rounded,
    _ => Icons.brightness_7_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia(roteiro.dataHora ?? agora);
    final linhas = roteiro.linhas;
    final muitas = linhas.length > 14;
    final comTexto = linhas.where((l) => l.texto.isNotEmpty).length;
    final fonteTitulo = muitas ? 14.0 : 15.5;
    final fonteDetalhe = muitas ? 13.0 : 14.0;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 450,
          height: 300 + linhas.length * 82 + comTexto * 44,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                d.imagem,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.35),
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: ShemaColors.noite),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      ShemaColors.noite.withValues(alpha: 0.55),
                      ShemaColors.noite.withValues(alpha: 0.88),
                      ShemaColors.noite.withValues(alpha: 0.97),
                    ],
                    stops: const [0, 0.38, 1],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SimboloShema(tamanho: 34, corSol: d.paleta.acentoClaro),
                        const SizedBox(width: 8),
                        Text(
                          'SHEMÁ',
                          style: TextStyle(
                            fontFamily: 'ShemaSerif',
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                            color: d.paleta.acentoClaro,
                          ),
                        ),
                        const Spacer(),
                        Flexible(
                          child: Selo(
                            texto: '${d.nomeTempo} · ${d.nomeCor}',
                            cor: d.paleta.acento,
                            icone: Icons.palette_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      roteiro.titulo,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        fontFamily: 'ShemaSerif',
                        fontSize: muitas ? 25 : 28,
                        fontWeight: FontWeight.w900,
                        height: 1.08,
                        color: ShemaColors.marfim,
                        shadows: const [
                          Shadow(
                            color: Color(0xCC000000),
                            offset: Offset(2, 2),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    if (roteiro.tema.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        roteiro.tema,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          fontFamily: 'ShemaSerif',
                          fontStyle: FontStyle.italic,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: d.paleta.acentoClaro,
                        ),
                      ),
                    ],
                    if (roteiro.dataHora != null) ...[
                      const SizedBox(height: 8),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: d.paleta.acento.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            formatarDataHora(roteiro.dataHora!),
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: corTextoSobre(d.paleta.acento),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Expanded(
                      child: Column(
                        children: [
                          for (var i = 0; i < linhas.length; i++) ...[
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: linhas[i].corCanto.isEmpty
                                      ? ShemaColors.noite.withValues(
                                          alpha: 0.72,
                                        )
                                      : Color(corFundoCanto(linhas[i].corCanto))
                                            .withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: d.paleta.borda.withValues(
                                      alpha: 0.85,
                                    ),
                                    width: 1.8,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x66000000),
                                      offset: Offset(3, 3),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: d.paleta.acento,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(17),
                                              bottom: Radius.circular(9),
                                            ),
                                        border: Border.all(
                                          color: d.paleta.acentoClaro,
                                          width: 1.6,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${i + 1}',
                                          style: TextStyle(
                                            fontFamily: 'ShemaSerif',
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: corTextoSobre(
                                              d.paleta.acento,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            linhas[i].titulo,
                                            maxLines: 2,
                                            style: TextStyle(
                                              fontFamily: 'Roboto',
                                              fontSize: fonteTitulo,
                                              fontWeight: FontWeight.w800,
                                              height: 1.1,
                                              color: linhas[i].corCanto.isEmpty
                                                  ? ShemaColors.marfim
                                                  : ShemaColors.tinta,
                                            ),
                                          ),
                                          if (linhas[i].detalhe.isNotEmpty)
                                            Text(
                                              linhas[i].detalhe,
                                              maxLines: 2,
                                              style: TextStyle(
                                                fontFamily: 'ShemaSerif',
                                                fontStyle: FontStyle.italic,
                                                fontSize: fonteDetalhe,
                                                fontWeight: FontWeight.w700,
                                                height: 1.1,
                                                color:
                                                    linhas[i].corCanto.isEmpty
                                                    ? d.paleta.acentoClaro
                                                    : ShemaColors.tinta
                                                          .withValues(
                                                            alpha: 0.75,
                                                          ),
                                              ),
                                            ),
                                          if (linhas[i].texto.isNotEmpty)
                                            Text(
                                              linhas[i].texto.replaceAll(
                                                '\n',
                                                ' ',
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontFamily: 'ShemaSerif',
                                                fontStyle: FontStyle.italic,
                                                fontSize: 12,
                                                height: 1.25,
                                                color:
                                                    linhas[i].corCanto.isEmpty
                                                    ? ShemaColors.marfim
                                                          .withValues(
                                                            alpha: 0.85,
                                                          )
                                                    : ShemaColors.tinta
                                                          .withValues(
                                                            alpha: 0.8,
                                                          ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      _icone(linhas[i].categoria),
                                      size: 20,
                                      color: d.paleta.acentoClaro,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (i < linhas.length - 1)
                              SizedBox(height: muitas ? 5 : 7),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
  final _chaveArte = GlobalKey();
  bool _ocupado = false;

  Future<Uint8List?> _pngArte() async {
    final fronteira =
        _chaveArte.currentContext?.findRenderObject() as RenderRepaintBoundary?;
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
    final png = await _pngArte();
    final ok = png != null && await salvarImagemArte(png, 'roteiro-shema.png');
    if (mounted) setState(() => _ocupado = false);
    _aviso(ok ? 'Arte salva na galeria.' : 'Não consegui salvar a arte.');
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
    final d = decoracaoDoDia(widget.roteiro.dataHora ?? widget.agora);
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: FundoShema(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: Column(
              children: [
                const Cabecalho(titulo: 'Arte do roteiro'),
                const SizedBox(height: 8),
                Expanded(
                  child: RepaintBoundary(
                    key: _chaveArte,
                    child: ArteRoteiro(
                      roteiro: widget.roteiro,
                      agora: widget.agora,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Baixar',
                        icone: Icons.download_rounded,
                        altura: 56,
                        cor: d.paleta.acento,
                        onPressed: _ocupado ? null : _baixar,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Partilhar',
                        icone: Icons.share_rounded,
                        altura: 56,
                        cor: ShemaColors.oliva,
                        onPressed: _ocupado ? null : _partilhar,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'QR',
                        icone: Icons.qr_code_2_rounded,
                        altura: 56,
                        cor: ShemaColors.azul,
                        onPressed: _mostrarQr,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// QR para mostrar ao grupo: quem escaneia no Shemá recebe a arte.
class _QrRoteiroScreen extends StatelessWidget {
  const _QrRoteiroScreen({required this.roteiro, required this.dados});

  final RoteiroCelebracao roteiro;
  final String? dados;

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia(roteiro.dataHora);
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: FundoShema(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
            child: Column(
              children: [
                const Cabecalho(titulo: 'QR do roteiro'),
                const Spacer(),
                Text(
                  roteiro.titulo,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(26, cor: d.paleta.acentoClaro),
                ),
                const SizedBox(height: 18),
                if (dados != null)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: d.paleta.borda, width: 3),
                    ),
                    child: QrImageView(
                      data: dados!,
                      size: 280,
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
                  icone: Icons.arrow_back_rounded,
                  cor: d.paleta.acento,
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
