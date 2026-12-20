/// Arte pronta do roteiro da celebração, na ordem certinha, para
/// baixar, partilhar no WhatsApp e mostrar por QR ao grupo — sem
/// precisar digitar nada. O QR carrega os dados do roteiro
/// (compactados); quem escaneia no Shemá recebe a arte pronta, sem
/// servidor.
///
/// Revisão do Cainã: a arte é só o essencial — título
/// "Celebração 01/01" com a data real, o tema e os cards em duas
/// colunas. Sem marca do app, sem tempo litúrgico, sem ícones e sem
/// indicação da parte: cada card mostra só o número e o detalhe
/// (quem faz, nome do canto, referência da leitura), na cor do
/// canto quando é canto. Poucos elementos, sem letrinha miúda.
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
import 'theme.dart';

/// Uma linha do roteiro: título da parte e quem faz / o que é.
///
/// O [titulo] continua guardado (QR, dados), mas a arte não o
/// mostra: no card vai só o número e o [detalhe].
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

  /// Texto puro do roteiro, para copiar ou QR de reserva: o mesmo
  /// essencial da arte — título com a data, tema e, por parte, só o
  /// número e o detalhe.
  String get texto {
    final b = StringBuffer()..writeln(tituloArte);
    if (tema.isNotEmpty) b.writeln('Tema: $tema');
    b.writeln();
    for (var i = 0; i < linhas.length; i++) {
      final l = linhas[i];
      b.writeln('${i + 1}. ${l.detalhe.isEmpty ? l.titulo : l.detalhe}');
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

/// A arte em si: título "Celebração 01/01" com a data real, o tema
/// e os cards em duas colunas, cabendo inteiros na tela e na imagem
/// partilhada, sem corte — as 14 partes do teminha incluídas. Cada
/// card mostra só o número e o detalhe, na cor do canto quando é
/// canto. Sem marca, sem tempo litúrgico, sem ícones. A altura de
/// cada card e o tamanho da fonte são calculados pelo espaço real
/// e pela quantidade de partes. Fundo vetorizado dourado, sem
/// imagem.
///
/// [agora] fica por compatibilidade com quem já chama; a arte não
/// depende mais do dia (sem tempo litúrgico).
class ArteRoteiro extends StatelessWidget {
  const ArteRoteiro({super.key, required this.roteiro, this.agora});

  final RoteiroCelebracao roteiro;
  final DateTime? agora;

  Widget _card(
    int indice,
    LinhaRoteiro linha, {
    required double larguraCard,
    required double alturaCard,
    required double fonte,
    required double medalhao,
  }) {
    final temCorCanto = linha.corCanto.isNotEmpty;
    final conteudo = linha.detalhe.isEmpty ? linha.titulo : linha.detalhe;
    // Largura real do texto dentro do card: o texto quebra em até 4
    // linhas nessa largura e só encolhe se ainda assim não couber —
    // nunca corta.
    final larguraTexto = (larguraCard - 20 - medalhao - 8).clamp(40.0, 600.0);
    return SizedBox(
      height: alturaCard,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: alturaCard < 40 ? 3 : 8,
        ),
        // Card de vidro flutuante, também na imagem partilhada:
        // sem borda, transparência e sombra macia na própria cor.
        decoration: decoracaoVidro(
          cor: temCorCanto
              ? Color(corFundoCanto(linha.corCanto))
              : Color.lerp(ShemaColors.noite, ShemaColors.dourado, 0.16)!,
          raio: BorderRadius.circular(18),
          alphaTopo: temCorCanto ? 0.97 : 0.84,
          alphaBase: temCorCanto ? 0.92 : 0.70,
          elevacao: 0.75,
        ),
        child: Row(
          children: [
            Container(
              width: medalhao,
              height: medalhao,
              decoration: decoracaoVidro(
                cor: ShemaColors.dourado,
                raio: BorderRadius.circular(999),
                alphaTopo: 0.98,
                alphaBase: 0.90,
                elevacao: 0.5,
              ),
              child: Center(
                child: Text(
                  '${indice + 1}',
                  style: TextStyle(
                    fontSize: medalhao * 0.48,
                    fontWeight: FontWeight.w900,
                    color: ShemaColors.tinta,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: larguraTexto,
                  child: Text(
                    conteudo,
                    maxLines: 4,
                    style: TextStyle(
                      fontSize: fonte,
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                      color: temCorCanto
                          ? ShemaColors.tinta
                          : ShemaColors.marfim,
                    ),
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
    final linhas = roteiro.linhas;
    // Paleta fixa dourada: a arte não carrega o tempo litúrgico.
    return TemaLiturgicoScope(
      paleta: PaletaLiturgica.dourada,
      child: LayoutBuilder(
        builder: (context, limites) {
          final largura = limites.hasBoundedWidth ? limites.maxWidth : 390.0;
          final altura = limites.hasBoundedHeight ? limites.maxHeight : 700.0;
          final n = linhas.length;
          final fileiras = n == 0 ? 0 : (n + 1) ~/ 2;
          final temTema = roteiro.tema.isNotEmpty;
          final cabecalho = temTema
              ? (altura * 0.13).clamp(28.0, 86.0)
              : (altura * 0.08).clamp(26.0, 54.0);
          final respiro = altura < 560 ? 5.0 : 8.0;
          final respiroCabecalho = altura < 560 ? 5.0 : 10.0;
          // Altura exata para todas as fileiras caberem sem corte;
          // com poucas partes o card não estica sem fim e a grade
          // fica centrada no espaço que sobra.
          final alturaCard = fileiras == 0
              ? 0.0
              : ((altura -
                            28 -
                            cabecalho -
                            respiroCabecalho -
                            respiro * (fileiras - 1) -
                            1) /
                        fileiras)
                    .clamp(10.0, 118.0);
          final larguraCard = (largura - 28 - respiro) / 2;
          final fonte = (alturaCard * 0.23).clamp(10.0, 19.0);
          final medalhao = (alturaCard * 0.4).clamp(15.0, 34.0);
          return ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const FundoShema(child: SizedBox.expand()),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        ShemaColors.noite.withValues(alpha: 0.32),
                        ShemaColors.noite.withValues(alpha: 0.76),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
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
                                  roteiro.tituloArte,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: estiloTitulo(
                                    (largura * 0.078).clamp(24.0, 34.0),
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
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: ShemaColors.douradoClaro,
                                    ),
                                  ),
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
                            Expanded(
                              child: _card(
                                f * 2,
                                linhas[f * 2],
                                // Última fileira ímpar: o card ocupa a
                                // largura toda em vez de deixar buraco.
                                larguraCard: f * 2 + 1 < n
                                    ? larguraCard
                                    : largura - 28,
                                alturaCard: alturaCard,
                                fonte: fonte,
                                medalhao: medalhao,
                              ),
                            ),
                            if (f * 2 + 1 < n) ...[
                              SizedBox(width: respiro),
                              Expanded(
                                child: _card(
                                  f * 2 + 1,
                                  linhas[f * 2 + 1],
                                  larguraCard: larguraCard,
                                  alturaCard: alturaCard,
                                  fonte: fonte,
                                  medalhao: medalhao,
                                ),
                              ),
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
    final ok = png != null && await salvarImagemArte(png, 'roteiro.png');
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
    final baixa = MediaQuery.sizeOf(context).height < 520;
    final arte = RepaintBoundary(
      key: _chaveArte,
      child: ArteRoteiro(roteiro: widget.roteiro, agora: widget.agora),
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
                            Expanded(child: arte),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 170,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  botoes[0],
                                  const SizedBox(height: 9),
                                  botoes[1],
                                  const SizedBox(height: 9),
                                  botoes[2],
                                ],
                              ),
                            ),
                          ],
                        )
                      : arte,
                ),
                if (!baixa) ...[
                  const SizedBox(height: 10),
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

/// QR para mostrar ao grupo: quem escaneia no Shemá recebe a arte.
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
