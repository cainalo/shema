/// Identidade visual do Dabar: noite profunda e dourado luminoso, na
/// linguagem frontal dos ícones — traço firme, cor chapada, figuras
/// simples de frente, arco e halo. Inspiração só de linguagem associada
/// às obras do Kiko Argüello; nenhuma obra, ícone ou texto é copiado,
/// tudo é vetor original desenhado em código.
///
/// Regra das ilustrações (decisão do Cainã, 2026-12-19): as imagens
/// serenas douradas vivem em **telas inteiras** — abertura, capa de cada
/// área, tempos e datas litúrgicas, recolhimento e celebração — nunca
/// como miniatura dentro de card. Card é gráfico: cor profunda, borda
/// dourada, medalhão com ícone e texto claro.
///
/// Direção do Cainã (2026-12-20): cores vibrantes, gesto lateral
/// entre as páginas principais e tudo vetorizado, sem imagens de
/// fundo. Na revisão da 2.7.0 ele pediu tirar as bordas de botões e
/// cards: sensação flutuante de verdade, com sombra macia e
/// transparência de vidro sobre a caverna — sem perder legibilidade.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_ui/material_ui.dart';

import 'marca.dart';

class ShemaColors {
  /// Fundo base: quase preto azul-noite.
  static const noite = Color(0xFF0D0F16);

  /// Fundo quente, para degradês e sombras de cor.
  static const noiteQuente = Color(0xFF1B1220);

  /// Superfície de card escuro.
  static const superficie = Color(0xFF1E1B29);

  /// Superfície um degrau acima (selecionado, diálogo, snackbar).
  static const superficieAlta = Color(0xFF2C2639);

  static const dourado = Color(0xFFFFB81F);
  static const douradoClaro = Color(0xFFF6D47C);
  static const tijolo = Color(0xFFFF5A36);
  static const azul = Color(0xFF2E9BFF);
  static const oliva = Color(0xFF57D977);
  static const vinho = Color(0xFFFF4D7E);
  static const terracota = Color(0xFFFF8A2A);
  static const ceu = Color(0xFF38B6FF);

  /// Texto principal sobre o escuro.
  static const marfim = Color(0xFFFFF3DC);

  /// Texto secundário dourado fosco (contraste conferido sobre a noite).
  static const areia = Color(0xFFD8C491);

  /// Tinta de contorno e sombra; também texto sobre dourado.
  static const tinta = Color(0xFF17110C);

  // Superfícies profundas por cor-mãe (antes "pastéis"; hoje são os
  // fundos escuros tingidos de cada área, sempre com texto marfim).
  static const pastelDourado = Color(0xFF3B2F17);
  static const pastelTijolo = Color(0xFF40231D);
  static const pastelAzul = Color(0xFF1E3049);
  static const pastelOliva = Color(0xFF2A3A22);
  static const pastelVinho = Color(0xFF3E2230);
  static const pastelTerracota = Color(0xFF3E2A1D);

  // Teste de estilo limpo (pedido do Cainã, 2026-12-21): fundo
  // chapado quase preto, superfície neutra um degrau acima e fio
  // de borda discreto, como as interfaces limpas que ele citou
  // (Muse, ChatGPT, Instagram). As cores vivas da casa continuam.
  static const fundoLimpo = Color(0xFF0A0A0B);
  static const superficieLimpa = Color(0xFF17171A);
  static const bordaLimpa = Color(0x14FFFFFF);
}

/// Estilo limpo e minimalista aprovado pelo Cainã (2026-12-21),
/// com os ajustes dele: a textura de caverna continua, mas bem
/// mais suave e escura, nessa tonalidade quase preta; superfícies
/// planas neutras com fio de borda, sem degradê nem brilho —
/// mantendo estrutura, elementos, cores vivas e personalidade.
///
/// Ligado por padrão: é o visual do app. A chave fica para o
/// harness de prints poder comparar com a caverna antiga.
bool estiloLimpoAtivo = true;

/// Folga que as páginas principais reservam embaixo para a barra
/// inferior flutuante: o conteúdo rola por baixo dela (translúcida)
/// e o último item para acima dela com esta folga dentro da lista.
const folgaBarraInferior = 118.0;

/// Base dos botões redondos flutuantes (filtro à esquerda,
/// escanear à direita): logo acima da barra inferior, bem
/// próximos dela (Cainã) — a barra termina a ~80 da base.
const baseBotoesFlutuantes = 88.0;

/// Sombra em degradê nas duas pontas de uma rolagem vertical: os
/// elementos passam por baixo dos elementos flutuantes do topo e
/// da barra inferior, sumindo aos poucos na sombra natural das
/// bordas, em cima e embaixo.
///
/// Degradê suave, com a sombra do topo um pouco mais presente
/// atrás dos filtros (ajuste do Cainã, 2026-12-21, depois de
/// aprovar os cards passando atrás dos flutuantes): sem essa
/// sombra os elementos flutuando ficavam estranhos sobre os
/// cards. Transição espalhada em várias paradas, para o
/// conteúdo continuar visível passando por baixo — o topo um
/// fio mais leve que a base, onde a barra inferior pede um
/// pouco mais de sombra para o conteúdo não brigar com ela.
class DegradeRolagem extends StatelessWidget {
  const DegradeRolagem({
    super.key,
    required this.child,
    this.alturaTopo = 56,
    this.alturaBase = 84,
  });
  final Widget child;
  final double alturaTopo;
  final double alturaBase;

  @override
  Widget build(BuildContext context) {
    Widget faixa(double altura, bool topo) => IgnorePointer(
      child: Container(
        height: altura,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: topo ? Alignment.topCenter : Alignment.bottomCenter,
            end: topo ? Alignment.bottomCenter : Alignment.topCenter,
            colors: [
              for (final alfa
                  in topo
                      ? const [.44, .32, .20, .09, 0.0]
                      : const [.58, .43, .27, .12, 0.0])
                ShemaColors.fundoLimpo.withValues(alpha: alfa),
            ],
            stops: const [0, .24, .48, .72, 1],
          ),
        ),
      ),
    );
    return Stack(
      children: [
        // Toda rolagem vertical com degradê alimenta a regra dos
        // flutuantes que somem e voltam (ver [cabecalhoPaginaVisivel]).
        NotificationListener<ScrollNotification>(
          onNotification: _ouvirRolagemCabecalho,
          child: child,
        ),
        Positioned(left: 0, right: 0, top: 0, child: faixa(alturaTopo, true)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: faixa(alturaBase, false),
        ),
      ],
    );
  }
}

/// Regra do Cainã para o app inteiro (2026-12-21, correção
/// que substitui a anterior): os elementos gerais do app —
/// logo Dabar, perfil, configurações e barra inferior — ficam
/// **sempre visíveis**. Quem recolhe é o cabeçalho da própria
/// página: título, filtros/categorias e botões da página
/// recolhem ao rolar para cima (conteúdo subindo) e voltam ao
/// rolar para baixo; os cards passam por trás da logo, do
/// perfil e das configurações. Todos os cabeçalhos de página
/// ouvem este sinal, alimentado pelas notificações de rolagem
/// vertical do [DegradeRolagem]. Gesto lateral (troca de
/// página) não mexe aqui.
final cabecalhoPaginaVisivel = ValueNotifier<bool>(true);

ScrollDirection _ultimaDirecaoRolagem = ScrollDirection.idle;

bool _ouvirRolagemCabecalho(ScrollNotification n) {
  if (n.metrics.axis != Axis.vertical) return false;
  if (n is UserScrollNotification) {
    _ultimaDirecaoRolagem = n.direction;
    if (n.direction == ScrollDirection.forward) {
      cabecalhoPaginaVisivel.value = true;
    } else if (n.direction == ScrollDirection.reverse && n.metrics.pixels > 8) {
      cabecalhoPaginaVisivel.value = false;
    }
  } else if (n is ScrollUpdateNotification) {
    if (n.metrics.pixels <= 0) {
      cabecalhoPaginaVisivel.value = true;
    } else if (_ultimaDirecaoRolagem == ScrollDirection.reverse &&
        n.metrics.pixels > 8) {
      cabecalhoPaginaVisivel.value = false;
    }
  } else if (n is ScrollEndNotification) {
    _ultimaDirecaoRolagem = ScrollDirection.idle;
    if (n.metrics.pixels <= 0) cabecalhoPaginaVisivel.value = true;
  }
  return false;
}

/// Cabeçalho/botão da página que recolhe ao rolar para cima
/// (conteúdo subindo) e volta ao rolar para baixo, no lugar
/// dele — desvanece e desliza um fio para fora, sem receber
/// toque enquanto recolhido. Continua na árvore, então a
/// folga da lista não muda e nada pula. A casca do app
/// (logo, perfil, configurações, barra inferior) não usa
/// isto: fica sempre visível.
class CabecalhoQueRecolhe extends StatelessWidget {
  const CabecalhoQueRecolhe({
    super.key,
    required this.child,
    this.paraBaixo = false,
  });

  final Widget child;

  /// Botão da base da página: recolhe deslizando para baixo
  /// em vez de para cima.
  final bool paraBaixo;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: cabecalhoPaginaVisivel,
      builder: (context, visivel, filho) => IgnorePointer(
        ignoring: !visivel,
        child: AnimatedSlide(
          offset: visivel ? Offset.zero : Offset(0, paraBaixo ? .45 : -.45),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: visivel ? 1 : 0,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            child: filho,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Rolagem de página com cabeçalho que recolhe (correção do
/// Cainã, 2026-12-21): título, filtros/categorias e botões da
/// página recolhem ao rolar para cima (conteúdo subindo) e
/// voltam ao rolar para baixo. A lista ocupa a tela inteira —
/// os cards passam por trás do cabeçalho da página e também
/// por trás da logo, do perfil e das configurações, que ficam
/// sempre visíveis. A altura do [topo] e da [base] é medida e
/// entregue como folga, para o primeiro e o último item
/// nascerem inteiros abaixo/acima deles.
class _RecorteTopo extends CustomClipper<Rect> {
  const _RecorteTopo(this.topo);
  final double topo;
  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, topo, size.width, size.height);
  @override
  bool shouldReclip(_RecorteTopo old) => old.topo != topo;
}

class RolagemFlutuante extends StatefulWidget {
  const RolagemFlutuante({
    super.key,
    required this.builder,
    this.topo,
    this.base,
    this.margem = 18,
    this.deslocTopo = 8,
    this.deslocBase = 18,
    this.respiroTopo = 8,
    this.respiroBase = 12,
    this.folgaTopoInicial = 120,
    this.folgaBaseInicial = folgaBarraInferior,
    this.recortarAbaixoCabecalho = false,
    this.alturaDegradeBase = 0,
  });

  /// Constrói a rolagem com as folgas: o conteúdo usa
  /// `folgaTopo`/`folgaBase` como padding da lista.
  final Widget Function(
    BuildContext context,
    double folgaTopo,
    double folgaBase,
  )
  builder;

  /// Título, filtros e categorias da página: recolhem ao
  /// rolar para cima e voltam ao rolar para baixo.
  final Widget? topo;

  /// Botões de ação da base da página: recolhem junto.
  final Widget? base;
  final double margem;
  final double deslocTopo;
  final double deslocBase;
  final double respiroTopo;
  final double respiroBase;
  final double folgaTopoInicial;
  final double folgaBaseInicial;

  /// Recorta a lista abaixo do cabeçalho da página (Bíblia):
  /// nada passa por trás dos botões, sem painel deslizando.
  final bool recortarAbaixoCabecalho;

  /// Altura do degradê de sombra na base. Ele fica acima da
  /// lista que rola, mas abaixo dos botões da base: a sombra
  /// escurece o conteúdo sem tampar setas, data ou ações.
  final double alturaDegradeBase;

  @override
  State<RolagemFlutuante> createState() => _RolagemFlutuanteState();
}

class _RolagemFlutuanteState extends State<RolagemFlutuante> {
  final _chaveTopo = GlobalKey();
  final _chaveBase = GlobalKey();
  double? _alturaTopo;
  double? _alturaBase;
  bool _paginaEmpurrada = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Página nova nasce com cabeçalho e botões visíveis; o
      // recolhimento é só da rolagem dela.
      cabecalhoPaginaVisivel.value = true;
      _medir();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _paginaEmpurrada = Navigator.of(context).canPop();
  }

  @override
  void dispose() {
    // Voltando de uma página aberta, o cabeçalho da página de
    // trás reaparece em vez de ficar recolhido.
    if (_paginaEmpurrada) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => cabecalhoPaginaVisivel.value = true,
      );
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(RolagemFlutuante old) {
    super.didUpdateWidget(old);
    WidgetsBinding.instance.addPostFrameCallback((_) => _medir());
  }

  void _medir() {
    if (!mounted) return;
    double? altura(GlobalKey chave) {
      final caixa = chave.currentContext?.findRenderObject() as RenderBox?;
      return (caixa != null && caixa.hasSize) ? caixa.size.height : null;
    }

    final topo = altura(_chaveTopo);
    final base = altura(_chaveBase);
    final mudouTopo =
        topo != null &&
        (_alturaTopo == null || (topo - _alturaTopo!).abs() > .5);
    final mudouBase =
        base != null &&
        (_alturaBase == null || (base - _alturaBase!).abs() > .5);
    if (mudouTopo || mudouBase) {
      setState(() {
        if (mudouTopo) _alturaTopo = topo;
        if (mudouBase) _alturaBase = base;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final respiro = MediaQuery.paddingOf(context);
    final folgaBase = widget.base == null || _alturaBase == null
        ? widget.folgaBaseInicial
        : widget.deslocBase + _alturaBase! + widget.respiroBase;
    final folgaTopo = widget.topo == null
        ? respiro.top + widget.respiroTopo
        : _alturaTopo == null
        ? widget.folgaTopoInicial
        : 2 * respiro.top +
              widget.deslocTopo +
              _alturaTopo! +
              widget.respiroTopo;
    // O topo pode crescer depois da primeira medição (ex.: na
    // Bíblia, o botão Continuar aparece quando o histórico
    // carrega): sem remediar, a folga fica velha e a lista
    // nasce por baixo dos botões (Buscar/Marcações/Histórico
    // sobre Antigo Testamento/Gênesis). Qualquer mudança de
    // tamanho do topo/base agenda nova medição.
    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _medir());
        return false;
      },
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          // A lista sobe até o topo da tela: os cards passam por
          // trás do cabeçalho da página e da casca do app (logo,
          // perfil, configurações), sempre visível.
          Positioned(
            left: 0,
            right: 0,
            top: -respiro.top,
            bottom: 0,
            child: DegradeRolagem(
              child: widget.recortarAbaixoCabecalho
                  ? ValueListenableBuilder<bool>(
                      valueListenable: cabecalhoPaginaVisivel,
                      builder: (context, visivel, filho) => ClipRect(
                        clipper: _RecorteTopo(
                          visivel
                              ? respiro.top +
                                    widget.deslocTopo +
                                    (_alturaTopo ?? 120) +
                                    10
                              : 0,
                        ),
                        child: filho,
                      ),
                      child: widget.builder(context, folgaTopo, folgaBase),
                    )
                  : widget.builder(context, folgaTopo, folgaBase),
            ),
          ),
          if (widget.alturaDegradeBase > 0)
            Positioned(
              key: const ValueKey('degrade-base-rolagem'),
              left: 0,
              right: 0,
              bottom: 0,
              height: widget.alturaDegradeBase,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00000000),
                        Color(0x8C000000),
                        Color(0xD9000000),
                        Color(0xF2000000),
                      ],
                      stops: [0, .28, .62, 1],
                    ),
                  ),
                ),
              ),
            ),
          if (widget.topo != null)
            Positioned(
              left: widget.margem,
              right: widget.margem,
              top: respiro.top + widget.deslocTopo,
              child: CabecalhoQueRecolhe(
                child: SizeChangedLayoutNotifier(
                  child: KeyedSubtree(key: _chaveTopo, child: widget.topo!),
                ),
              ),
            ),
          if (widget.base != null)
            Positioned(
              left: widget.margem,
              right: widget.margem,
              bottom: widget.deslocBase,
              child: CabecalhoQueRecolhe(
                paraBaixo: true,
                child: SizeChangedLayoutNotifier(
                  child: KeyedSubtree(key: _chaveBase, child: widget.base!),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Motivo gráfico vetorial que decora o fundo conforme o tempo.
/// Decoração cristã, nunca mascote de festa comercial.
enum MotivoLiturgico {
  velas,
  estrela,
  deserto,
  cruz,
  solNascente,
  chamas,
  oliveira,
  halos,
  mariano,
  nenhum,
}

/// Paleta do dia: a cor litúrgica tinge acentos, arco, céu e colinas
/// sobre a base escura/dourada, sem trocar a identidade do Dabar.
class PaletaLiturgica {
  const PaletaLiturgica({
    required this.nomeCor,
    required this.acento,
    required this.acentoClaro,
    required this.ceu,
    required this.colina,
    required this.motivo,
  });

  final String nomeCor;
  final Color acento;
  final Color acentoClaro;
  final Color ceu;
  final Color colina;
  final MotivoLiturgico motivo;

  /// Borda dos cards: dourado da casa misturado à cor do tempo.
  Color get borda => Color.lerp(ShemaColors.dourado, acento, 0.55)!;

  static const dourada = PaletaLiturgica(
    nomeCor: 'Dourado',
    acento: ShemaColors.dourado,
    acentoClaro: ShemaColors.douradoClaro,
    ceu: ShemaColors.pastelDourado,
    colina: Color(0xFF2A1626),
    motivo: MotivoLiturgico.nenhum,
  );

  static const roxa = PaletaLiturgica(
    nomeCor: 'Roxo',
    acento: Color(0xFFA06BFF),
    acentoClaro: Color(0xFFC4A6FF),
    ceu: Color(0xFF2E2148),
    colina: Color(0xFF241536),
    motivo: MotivoLiturgico.velas,
  );

  static const roxaDeserto = PaletaLiturgica(
    nomeCor: 'Roxo',
    acento: Color(0xFFA06BFF),
    acentoClaro: Color(0xFFC4A6FF),
    ceu: Color(0xFF33203F),
    colina: Color(0xFF3A2418),
    motivo: MotivoLiturgico.deserto,
  );

  static const rosa = PaletaLiturgica(
    nomeCor: 'Rosa',
    acento: Color(0xFFFF7BAC),
    acentoClaro: Color(0xFFFFB3CC),
    ceu: Color(0xFF40263A),
    colina: Color(0xFF331A2E),
    motivo: MotivoLiturgico.velas,
  );

  static const verde = PaletaLiturgica(
    nomeCor: 'Verde',
    acento: Color(0xFF3ECF6E),
    acentoClaro: Color(0xFF8FE8AC),
    ceu: Color(0xFF1E3826),
    colina: Color(0xFF14281C),
    motivo: MotivoLiturgico.oliveira,
  );

  static const branca = PaletaLiturgica(
    nomeCor: 'Branco',
    acento: Color(0xFFFFF3DC),
    acentoClaro: Color(0xFFFFFFFF),
    ceu: Color(0xFF3B3423),
    colina: Color(0xFF2A2118),
    motivo: MotivoLiturgico.solNascente,
  );

  static const brancaEstrela = PaletaLiturgica(
    nomeCor: 'Branco',
    acento: Color(0xFFFFF3DC),
    acentoClaro: Color(0xFFFFFFFF),
    ceu: Color(0xFF2C2A45),
    colina: Color(0xFF1D1B33),
    motivo: MotivoLiturgico.estrela,
  );

  static const vermelha = PaletaLiturgica(
    nomeCor: 'Vermelho',
    acento: Color(0xFFFF4D3D),
    acentoClaro: Color(0xFFFF9A8A),
    ceu: Color(0xFF46201E),
    colina: Color(0xFF331416),
    motivo: MotivoLiturgico.chamas,
  );

  static const vermelhaCruz = PaletaLiturgica(
    nomeCor: 'Vermelho',
    acento: Color(0xFFFF4D3D),
    acentoClaro: Color(0xFFFF9A8A),
    ceu: Color(0xFF3A1B22),
    colina: Color(0xFF26101A),
    motivo: MotivoLiturgico.cruz,
  );

  static const preta = PaletaLiturgica(
    nomeCor: 'Preto',
    acento: Color(0xFFB8B2C8),
    acentoClaro: Color(0xFFDDD8EA),
    ceu: Color(0xFF1B1B26),
    colina: Color(0xFF101018),
    motivo: MotivoLiturgico.velas,
  );

  static const mariana = PaletaLiturgica(
    nomeCor: 'Branco',
    acento: Color(0xFF4DA3FF),
    acentoClaro: Color(0xFF9CC8FF),
    ceu: Color(0xFF22354F),
    colina: Color(0xFF18263C),
    motivo: MotivoLiturgico.mariano,
  );

  static const santos = PaletaLiturgica(
    nomeCor: 'Branco',
    acento: Color(0xFFF6D47C),
    acentoClaro: Color(0xFFFFF3DC),
    ceu: Color(0xFF3B2F17),
    colina: Color(0xFF2A2118),
    motivo: MotivoLiturgico.halos,
  );
}

/// Paleta a partir da cor e do tempo/título do dia.
PaletaLiturgica paletaLiturgica({
  required String cor,
  String tempo = '',
  String titulo = '',
}) {
  final t = titulo.toLowerCase();
  if (t.contains('fiéis defuntos') || t.contains('fieis defuntos')) {
    return PaletaLiturgica.preta;
  }
  if (t.contains('todos os santos')) return PaletaLiturgica.santos;
  if (t.contains('pentecostes')) return PaletaLiturgica.vermelha;
  if (t.contains('paixão') ||
      t.contains('sexta-feira santa') ||
      t.contains('ramos') ||
      t.contains('santa cruz')) {
    return PaletaLiturgica.vermelhaCruz;
  }
  if (t.contains('maria') ||
      t.contains('aparecida') ||
      t.contains('guadalupe') ||
      t.contains('carmo') ||
      t.contains('rosário') ||
      t.contains('imaculada') ||
      t.contains('assunção') ||
      t.contains('visitação') ||
      t.contains('anunciação')) {
    return PaletaLiturgica.mariana;
  }
  if (cor.contains('rosa')) return PaletaLiturgica.rosa;
  if (cor.startsWith('Roxo')) {
    return tempo == 'Quaresma'
        ? PaletaLiturgica.roxaDeserto
        : PaletaLiturgica.roxa;
  }
  return switch (cor) {
    'Verde' => PaletaLiturgica.verde,
    'Vermelho' => PaletaLiturgica.vermelha,
    'Preto' => PaletaLiturgica.preta,
    'Branco' when tempo == 'Tempo do Natal' => PaletaLiturgica.brancaEstrela,
    'Branco' => PaletaLiturgica.branca,
    _ => PaletaLiturgica.dourada,
  };
}

/// Entrega a paleta do dia para fundo, cards, medalhões e botões.
class TemaLiturgicoScope extends InheritedWidget {
  const TemaLiturgicoScope({
    super.key,
    required this.paleta,
    required super.child,
  });

  final PaletaLiturgica paleta;

  static PaletaLiturgica de(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<TemaLiturgicoScope>()
          ?.paleta ??
      PaletaLiturgica.dourada;

  @override
  bool updateShouldNotify(TemaLiturgicoScope old) => old.paleta != paleta;
}

/// Cor de texto legível sobre [fundo]: tinta sobre claro, marfim sobre
/// escuro. Usada em selos e botões para nunca perder contraste.
Color corTextoSobre(Color fundo) =>
    fundo.computeLuminance() > 0.32 ? ShemaColors.tinta : ShemaColors.marfim;

/// Texto/ícone sobre botão de vidro translúcido tingido de
/// [cor] sobre a caverna escura: calcula sobre a cor já
/// misturada, para dourado/verde pedirem tinta e o resto
/// marfim.
Color corTextoSobreVidro(Color cor) =>
    Color.alphaBlend(
          cor.withValues(alpha: .57),
          ShemaColors.fundoLimpo,
        ).computeLuminance() >
        0.16
    ? ShemaColors.tinta
    : ShemaColors.marfim;

ThemeData shemaTheme([PaletaLiturgica paleta = PaletaLiturgica.dourada]) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: estiloLimpoAtivo
        ? ShemaColors.fundoLimpo
        : ShemaColors.noite,
    colorScheme: ColorScheme.dark(
      primary: paleta.acento,
      onPrimary: corTextoSobre(paleta.acento),
      secondary: ShemaColors.tijolo,
      onSecondary: ShemaColors.marfim,
      surface: estiloLimpoAtivo
          ? ShemaColors.superficieLimpa
          : Color.lerp(ShemaColors.superficie, paleta.ceu, 0.35)!,
      onSurface: ShemaColors.marfim,
      error: ShemaColors.tijolo,
      onError: ShemaColors.marfim,
    ),
    fontFamily: 'Roboto',
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: ShemaColors.marfim,
      displayColor: ShemaColors.marfim,
    ),
    iconTheme: const IconThemeData(color: ShemaColors.marfim),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: paleta.acentoClaro,
        textStyle: const TextStyle(
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: estiloLimpoAtivo
          ? Colors.white.withValues(alpha: .06)
          : ShemaColors.superficie.withValues(alpha: .55),
      hintStyle: const TextStyle(color: ShemaColors.areia),
      labelStyle: const TextStyle(color: ShemaColors.areia),
      floatingLabelStyle: const TextStyle(
        color: ShemaColors.douradoClaro,
        fontWeight: FontWeight.w800,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      // Campo de vidro: sem borda, só o preenchimento translúcido.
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
    dialogTheme: DialogThemeData(
      backgroundColor: estiloLimpoAtivo
          ? ShemaColors.superficieLimpa
          : ShemaColors.superficie.withValues(alpha: .96),
      surfaceTintColor: Colors.transparent,
      elevation: 24,
      shadowColor: const Color(0xB3000000),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      titleTextStyle: estiloTitulo(25),
      contentTextStyle: const TextStyle(
        fontFamily: 'Roboto',
        color: ShemaColors.marfim,
        fontSize: 16,
        height: 1.45,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // Botões do app inteiro em vidro translúcido, como a
        // barra inferior (Cainã, 2026-12-22): a cor tinge, o
        // fundo aparece por trás, a borda fina segura a forma.
        backgroundColor: ShemaColors.dourado.withValues(alpha: .62),
        foregroundColor: ShemaColors.tinta,
        elevation: 6,
        shadowColor: ShemaColors.dourado.withValues(alpha: .35),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: BorderSide(
            color: ShemaColors.dourado.withValues(alpha: .85),
            width: 1.4,
          ),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: estiloLimpoAtivo
          ? ShemaColors.superficieLimpa
          : ShemaColors.superficieAlta,
      contentTextStyle: const TextStyle(
        fontFamily: 'Roboto',
        color: ShemaColors.marfim,
        fontWeight: FontWeight.w700,
      ),
      elevation: 14,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: paleta.acento),
  );
}

/// Título na serifada da casa: é a voz do missal, não a fonte padrão
/// pesada de todo app. Sem sombra — o véu das ilustrações e a cor
/// chapada do fundo já dão o contraste.
TextStyle estiloTitulo(double tamanho, {Color cor = ShemaColors.marfim}) =>
    TextStyle(
      fontSize: tamanho,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.2,
      color: cor,
      height: 1.08,
      shadows: estiloLimpoAtivo
          ? null
          : const [
              Shadow(
                color: Color(0x66000000),
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
    );

/// Rótulo curto de seção: caixa alta espaçada com filete, como cabeçalho
/// de página de missal. Usar pouco — nunca sobre todo título.
TextStyle estiloRotulo({Color cor = ShemaColors.areia}) => TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  letterSpacing: 2.2,
  color: cor,
);

/// Sombras de quem flutua sobre a caverna: uma escura e macia que
/// descola a peça do fundo e um halo curto na cor da peça. Nada de
/// sombra dura deslocada — é ela que fazia o card parecer colado.
List<BoxShadow> sombrasFlutuantes(Color cor, {double elevacao = 1}) =>
    estiloLimpoAtivo
    ? [
        // Limpo: uma sombra neutra e curta, sem halo colorido.
        BoxShadow(
          color: const Color(0x40000000),
          offset: Offset(0, 4 * elevacao),
          blurRadius: 16 * elevacao,
          spreadRadius: -6,
        ),
      ]
    : [
        BoxShadow(
          color: const Color(0x73000000),
          offset: Offset(0, 10 * elevacao),
          blurRadius: 24 * elevacao,
          spreadRadius: -4,
        ),
        BoxShadow(
          color: cor.withValues(alpha: .20),
          offset: Offset(0, 5 * elevacao),
          blurRadius: 28 * elevacao,
          spreadRadius: -8,
        ),
      ];

/// Decoração de vidro: degradê translúcido com brilho no canto
/// superior esquerdo, aprofundando para a base, sem borda nenhuma.
/// Peça clara fica mais opaca para o texto escuro continuar legível;
/// peça escura deixa a caverna aparecer por trás.
BoxDecoration decoracaoVidro({
  required Color cor,
  BorderRadius raio = const BorderRadius.all(Radius.circular(24)),
  double? alphaTopo,
  double? alphaBase,
  bool sombra = true,
  double elevacao = 1,
  Color? bordaCor,
  double bordaLargura = 1.4,
}) {
  if (estiloLimpoAtivo) {
    // Flutuante relativamente transparente (Cainã, 2026-12-21):
    // quem pede alfa de vidro recebe esse alfa também no limpo,
    // para o conteúdo aparecer por trás e dar a sensação de
    // flutuar de verdade. Sem alfa pedido, continua chapado.
    final alfa = alphaTopo == null
        ? null
        : ((alphaTopo + (alphaBase ?? alphaTopo)) / 2).clamp(0.0, 1.0);
    return decoracaoLimpa(
      cor: cor,
      raio: raio,
      sombra: sombra,
      elevacao: elevacao,
      alpha: alfa,
      bordaCor: bordaCor,
      bordaLargura: bordaLargura,
    );
  }
  final clara = cor.computeLuminance() > 0.32;
  final topo = alphaTopo ?? (clara ? .90 : .66);
  final base = alphaBase ?? (clara ? .82 : .50);
  return BoxDecoration(
    borderRadius: raio,
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(cor, Colors.white, .20)!.withValues(alpha: topo),
        cor.withValues(alpha: (topo + base) / 2),
        Color.lerp(cor, ShemaColors.noite, .22)!.withValues(alpha: base),
      ],
      stops: const [0, .45, 1],
    ),
    border: bordaCor == null
        ? null
        : Border.all(color: bordaCor, width: bordaLargura),
    boxShadow: sombra ? sombrasFlutuantes(cor, elevacao: elevacao) : null,
  );
}

/// Decoração do teste limpo: superfície plana, sem degradê.
/// Peça de cor viva ou clara fica chapada na própria cor (a
/// personalidade continua); peça escura e apagada vira a superfície
/// neutra com um fio de borda e só um respiro da cor original.
BoxDecoration decoracaoLimpa({
  required Color cor,
  BorderRadius raio = const BorderRadius.all(Radius.circular(24)),
  bool sombra = true,
  double elevacao = 1,
  double? alpha,
  Color? bordaCor,
  double bordaLargura = 1.4,
}) {
  final hsl = HSLColor.fromColor(cor);
  final viva =
      cor.computeLuminance() > 0.32 ||
      (hsl.saturation > 0.45 && hsl.lightness > 0.25);
  final fundo = viva
      ? cor
      : Color.lerp(ShemaColors.superficieLimpa, cor, 0.22)!;
  return BoxDecoration(
    borderRadius: raio,
    color: alpha == null ? fundo : fundo.withValues(alpha: alpha),
    border: bordaCor != null
        ? Border.all(color: bordaCor, width: bordaLargura)
        : viva
        ? null
        : Border.all(color: ShemaColors.bordaLimpa, width: 1),
    boxShadow: sombra ? sombrasFlutuantes(cor, elevacao: elevacao) : null,
  );
}

/// Peça de vidro flutuante: tinge com a cor translúcida e flutua
/// sobre sombra macia. É a superfície de cards, barras e elementos
/// do topo — sem borda em nenhum deles.
///
/// Desempenho (relato do Cainã no aparelho, 2026-12-20: troca de
/// página travando): o desfoque de fundo ([BackdropFilter]) é a
/// operação mais cara do app — cada peça refaz o blur da caverna a
/// cada frame do gesto, e uma página tinha de 9 a 29 peças com
/// sigma 14 (área desfocada de até 1,3 tela). Por isso o padrão é
/// **sem desfoque**: o gradiente translúcido + sombra já dão a
/// sensação de vidro sobre a caverna escura, onde o blur quase não
/// se via. O desfoque real fica só onde o conteúdo passa por trás
/// da peça — elementos flutuantes do topo, barra inferior e
/// cabeçalho — passando [desfoque] explicitamente nesses lugares.
class Vidro extends StatelessWidget {
  const Vidro({
    super.key,
    required this.child,
    this.cor = ShemaColors.superficie,
    this.raio = const BorderRadius.all(Radius.circular(24)),
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.desfoque = 0,
    this.alphaTopo,
    this.alphaBase,
    this.elevacao = 1,
    this.bordaCor,
    this.bordaLargura = 1.4,
  });

  final Widget child;
  final Color cor;
  final BorderRadius raio;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double desfoque;
  final double? alphaTopo;
  final double? alphaBase;
  final double elevacao;
  final Color? bordaCor;
  final double bordaLargura;

  @override
  Widget build(BuildContext context) {
    if (estiloLimpoAtivo) {
      // Limpo: plano e neutro; o vidro leve fica só onde o
      // conteúdo passa por trás (topo, barra inferior, cabeçalho),
      // como superfície translúcida sobre desfoque curto.
      Widget conteudoLimpo = Container(
        padding: padding,
        decoration: decoracaoLimpa(
          cor: cor,
          raio: raio,
          sombra: false,
          // Alfa pedido manda também com desfoque: é ele que
          // faz o botão vitrificado translúcido (Cainã,
          // 2026-12-22). Sem alfa pedido, o vidro leve padrão.
          alpha: alphaTopo == null
              ? (desfoque > 0 ? 0.58 : null)
              : ((alphaTopo! + (alphaBase ?? alphaTopo!)) / 2).clamp(0.0, 1.0),
          bordaCor: bordaCor,
          bordaLargura: bordaLargura,
        ),
        child: child,
      );
      if (onTap != null) {
        conteudoLimpo = Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: raio,
            child: conteudoLimpo,
          ),
        );
      }
      return Container(
        decoration: BoxDecoration(
          borderRadius: raio,
          boxShadow: sombrasFlutuantes(cor, elevacao: elevacao),
        ),
        child: ClipRRect(
          borderRadius: raio,
          child: desfoque <= 0
              ? conteudoLimpo
              : BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: conteudoLimpo,
                ),
        ),
      );
    }
    Widget conteudo = Container(
      padding: padding,
      decoration: decoracaoVidro(
        cor: cor,
        raio: raio,
        alphaTopo: alphaTopo,
        alphaBase: alphaBase,
        sombra: false,
        bordaCor: bordaCor,
        bordaLargura: bordaLargura,
      ),
      child: child,
    );
    if (onTap != null) {
      conteudo = Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: raio, child: conteudo),
      );
    }
    return Container(
      decoration: BoxDecoration(
        borderRadius: raio,
        boxShadow: sombrasFlutuantes(cor, elevacao: elevacao),
      ),
      child: ClipRRect(
        borderRadius: raio,
        child: desfoque <= 0
            ? conteudo
            : BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: desfoque, sigmaY: desfoque),
                child: conteudo,
              ),
      ),
    );
  }
}

/// Botão redondo de mostrar/esconder os filtros da página
/// (Cainã, 2026-12-22): filtros nascem escondidos; o botão fica
/// embaixo à esquerda, simétrico ao de escanear ficha embaixo à
/// direita, do mesmo tamanho (64), e os filtros aparecem no
/// topo, abaixo da logo e do título. Mesma regra em toda página
/// com filtro.
class BotaoFiltrosRedondo extends StatelessWidget {
  const BotaoFiltrosRedondo({
    super.key,
    required this.visiveis,
    required this.onTap,
    this.cor = ShemaColors.dourado,
  });

  final bool visiveis;
  final VoidCallback onTap;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: visiveis ? 'Esconder filtros' : 'Mostrar filtros',
      child: Vidro(
        cor: visiveis ? cor : ShemaColors.superficieLimpa,
        raio: BorderRadius.circular(999),
        alphaTopo: .62,
        alphaBase: .52,
        desfoque: 10,
        elevacao: 1.3,
        bordaCor: cor,
        bordaLargura: 1.4,
        padding: EdgeInsets.zero,
        onTap: onTap,
        // 61,2 + borda de vidro dos dois lados = 64, igual ao
        // botão de escanear ficha.
        child: SizedBox(
          width: 61.2,
          height: 61.2,
          child: Icon(
            Icons.filter_alt,
            size: 31,
            color: visiveis ? ShemaColors.tinta : ShemaColors.douradoClaro,
          ),
        ),
      ),
    );
  }
}

/// Superfície da casa: vidro flutuante tingido pela cor da área e
/// pela cor do tempo, sem borda. A caverna aparece translúcida por
/// trás e a sombra macia descola o card do fundo.
class ShemaCard extends StatelessWidget {
  const ShemaCard({
    super.key,
    required this.child,
    this.cor = ShemaColors.superficie,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.rotacao = 0,
    this.alpha,
    this.elevacao = 1,
    this.bordaCor,
    this.bordaLargura = 1.4,
    this.raio = 24,
  });

  final Widget child;
  final Color cor;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double rotacao;

  /// Raio dos cantos; card dentro de card usa raio concêntrico
  /// (raio do card de fora menos o respiro), para o conteúdo
  /// acompanhar o arredondamento (Cainã, 2026-12-24).
  final double raio;

  /// Transparência do fundo (0–1); nulo = padrão do vidro.
  final double? alpha;
  final double elevacao;
  final Color? bordaCor;
  final double bordaLargura;

  @override
  Widget build(BuildContext context) {
    final paleta = TemaLiturgicoScope.de(context);
    final raio = BorderRadius.circular(this.raio);
    // Cor viva da área, temperada pela cor do tempo sem apagar.
    final fundo = Color.lerp(
      cor,
      paleta.acento,
      estiloLimpoAtivo ? 0.05 : 0.14,
    )!;
    final card = LayoutBuilder(
      builder: (context, limites) {
        final vidro = Vidro(
          cor: fundo,
          raio: raio,
          padding: padding,
          onTap: onTap,
          alphaTopo: alpha,
          alphaBase: alpha == null ? null : (alpha! * .8).clamp(0.0, 1.0),
          elevacao: elevacao,
          bordaCor: bordaCor,
          bordaLargura: bordaLargura,
          child: child,
        );
        return limites.hasBoundedHeight
            ? SizedBox(height: limites.maxHeight, child: vidro)
            : vidro;
      },
    );
    return rotacao == 0 ? card : Transform.rotate(angle: rotacao, child: card);
  }
}

/// Ícone de área sobre campo de cor viva, canto reto: a cor é o
/// reconhecimento, o desenho é próprio (ver icones_areas.dart).
class MedallhaoArea extends StatelessWidget {
  const MedallhaoArea({
    super.key,
    required this.icone,
    required this.cor,
    this.tamanho = 56,
  });

  final IconData icone;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: decoracaoVidro(
        cor: cor,
        raio: BorderRadius.circular(18),
        alphaTopo: .62,
        alphaBase: .52,
        bordaCor: cor,
        bordaLargura: 1.4,
        elevacao: .55,
      ),
      child: Icon(icone, size: tamanho * 0.5, color: corTextoSobreVidro(cor)),
    );
  }
}

/// Botão principal grande, sempre embaixo, sempre no mesmo lugar.
/// Pílula de vidro translúcido vitrificado, como a barra inferior
/// (Cainã, 2026-12-22): a cor tinge o vidro, o fundo aparece
/// desfocado por trás e uma bordinha na cor segura a forma —
/// nada de fundo sólido chapado. Encolhe um fio ao toque.
class BotaoPrincipal extends StatefulWidget {
  const BotaoPrincipal({
    super.key,
    required this.texto,
    required this.onPressed,
    this.cor = ShemaColors.tijolo,
    this.icone,
    this.altura = 62,
    this.selecionado = false,
    this.compacto = false,
  });

  final String texto;
  final VoidCallback? onPressed;
  final Color cor;
  final IconData? icone;
  final double altura;

  /// Botão escolhido entre opções: o vidro fica um fio mais
  /// presente e ganha o fio claro de seleção.
  final bool selecionado;

  /// Três botões lado a lado: ícone e texto um fio menores
  /// para os rótulos caberem no mesmo tamanho.
  final bool compacto;

  @override
  State<BotaoPrincipal> createState() => _BotaoPrincipalState();
}

class _BotaoPrincipalState extends State<BotaoPrincipal> {
  bool _pressionado = false;

  @override
  Widget build(BuildContext context) {
    final ativo = widget.onPressed != null;
    final alturaEfetiva = MediaQuery.sizeOf(context).height < 520
        ? math.min(widget.altura, 46.0)
        : widget.altura;
    final fundo = widget.cor;
    // Texto sobre o vidro já misturado com a caverna escura:
    // cor clara (dourado, verde) pede tinta; as outras, marfim.
    final frente = corTextoSobreVidro(fundo);
    final raio = BorderRadius.circular(999);
    final alfaTopo = !ativo
        ? .34
        : widget.selecionado
        ? .74
        : .62;
    final alfaBase = !ativo
        ? .28
        : widget.selecionado
        ? .64
        : .52;
    return SizedBox(
      width: double.infinity,
      height: alturaEfetiva,
      child: AnimatedScale(
        scale: _pressionado ? 0.98 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          borderRadius: raio,
          child: InkWell(
            onTap: widget.onPressed,
            onTapDown: ativo
                ? (_) => setState(() => _pressionado = true)
                : null,
            onTapUp: ativo ? (_) => setState(() => _pressionado = false) : null,
            onTapCancel: ativo
                ? () => setState(() => _pressionado = false)
                : null,
            borderRadius: raio,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: raio,
                boxShadow: sombrasFlutuantes(
                  fundo,
                  elevacao: _pressionado ? .45 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: raio,
                child: BackdropFilter(
                  // Vitrificado de verdade, como a barra inferior:
                  // o que rola por baixo aparece desfocado.
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: raio,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(
                            fundo,
                            Colors.white,
                            .22,
                          )!.withValues(alpha: alfaTopo),
                          fundo.withValues(alpha: (alfaTopo + alfaBase) / 2),
                          Color.lerp(
                            fundo,
                            ShemaColors.noite,
                            .20,
                          )!.withValues(alpha: alfaBase),
                        ],
                        stops: const [0, .45, 1],
                      ),
                      border: Border.all(
                        color: widget.selecionado
                            ? ShemaColors.marfim
                            : fundo.withValues(alpha: ativo ? .85 : .45),
                        width: widget.selecionado ? 2 : 1.4,
                      ),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.compacto ? 6 : 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icone != null) ...[
                          Icon(
                            widget.icone,
                            color: frente,
                            size: widget.compacto ? 18 : 25,
                          ),
                          SizedBox(width: widget.compacto ? 4 : 10),
                        ],
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.texto,
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: frente,
                                fontSize: widget.compacto ? 13.5 : 18,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal padrão do Dabar: folha escura flutuante, medalhão dourado,
/// título centrado e respiro de verdade entre texto, campos e ações.
/// Substitui o AlertDialog cru do Material nos diálogos do app —
/// nada de rótulo colado no texto nem botão roxo padrão.
class ModalDabar extends StatelessWidget {
  const ModalDabar({
    super.key,
    required this.titulo,
    this.icone,
    this.corIcone = ShemaColors.dourado,
    this.conteudo,
    this.acoes = const [],
    this.larguraMaxima = 440,
  });

  final String titulo;
  final IconData? icone;
  final Color corIcone;
  final Widget? conteudo;
  final List<Widget> acoes;
  final double larguraMaxima;

  @override
  Widget build(BuildContext context) {
    final teclado = MediaQuery.viewInsetsOf(context).bottom;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.fromLTRB(20, 24, 20, 24 + teclado * 0.35),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: larguraMaxima),
        child: Vidro(
          cor: Color.lerp(ShemaColors.superficieLimpa, corIcone, 0.07)!,
          raio: BorderRadius.circular(30),
          alphaTopo: 0.98,
          alphaBase: 0.94,
          elevacao: 1.5,
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
          child: Material(
            type: MaterialType.transparency,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (icone != null) ...[
                    Center(
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: decoracaoVidro(
                          cor: corIcone,
                          raio: BorderRadius.circular(999),
                          alphaTopo: .62,
                          alphaBase: .52,
                          bordaCor: corIcone,
                          bordaLargura: 1.4,
                          elevacao: .8,
                        ),
                        child: Icon(
                          icone,
                          size: 31,
                          color: corTextoSobreVidro(corIcone),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: estiloTitulo(26),
                  ),
                  if (conteudo != null) ...[
                    const SizedBox(height: 18),
                    conteudo!,
                  ],
                  if (acoes.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    ...acoes,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo do Dabar com o rótulo **acima** da caixa, nunca flutuando
/// sobre o texto: rótulo, respiro, caixa alta com ícone e dica
/// dentro. É o campo dos modais (Conta da IA e afins).
class CampoDabar extends StatelessWidget {
  const CampoDabar({
    super.key,
    required this.rotulo,
    required this.controller,
    this.dica,
    this.icone,
    this.obscuro = false,
    this.teclado,
    this.autofillHints,
    this.autofocus = false,
    this.maxLength,
    this.acaoFinal,
    this.aoEnviar,
    this.aoMudar,
  });

  final String rotulo;
  final TextEditingController controller;
  final String? dica;
  final IconData? icone;
  final bool obscuro;
  final TextInputType? teclado;
  final List<String>? autofillHints;
  final bool autofocus;
  final int? maxLength;
  final Widget? acaoFinal;
  final ValueChanged<String>? aoEnviar;
  final ValueChanged<String>? aoMudar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            rotulo,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: .4,
              color: ShemaColors.douradoClaro,
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscuro,
          keyboardType: teclado,
          autofillHints: autofillHints,
          autofocus: autofocus,
          maxLength: maxLength,
          textInputAction: aoEnviar == null
              ? TextInputAction.next
              : TextInputAction.done,
          onSubmitted: aoEnviar,
          onChanged: aoMudar,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: ShemaColors.marfim,
          ),
          decoration: InputDecoration(
            hintText: dica,
            counterText: '',
            filled: true,
            fillColor: Colors.white.withValues(alpha: .06),
            prefixIcon: icone == null
                ? null
                : Icon(icone, color: ShemaColors.areia, size: 22),
            suffixIcon: acaoFinal,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 17,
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
              borderSide: const BorderSide(
                color: ShemaColors.dourado,
                width: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Botão secundário de modal: texto claro, sem fundo, altura de toque.
class BotaoModalTexto extends StatelessWidget {
  const BotaoModalTexto({
    super.key,
    required this.texto,
    required this.onPressed,
  });
  final String texto;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: ShemaColors.areia,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      textStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
    child: Text(texto),
  );
}

/// Símbolo do Dabar — ver marca.dart (sol nascente no arco).
class SimboloShema extends StatelessWidget {
  const SimboloShema({super.key, this.tamanho = 120, this.corSol});
  final double tamanho;
  final Color? corSol;
  @override
  Widget build(BuildContext context) =>
      MarcaSimbolo(tamanho: tamanho, corSol: corSol ?? ShemaColors.dourado);
}

/// Fundo de página: interior de caverna desenhado só com vetor em
/// código — boca de pedra irregular, estratos, estalactites,
/// estalagmites, fissuras e grão mineral. Fundo padrão de todas
/// as páginas (decisão do Cainã, 2026-12-21, pelo print dos
/// Cantos roxo ao lado de Minhas intenções preta): a mesma
/// caverna preta/escura de Minhas intenções em todo o app, sem
/// tingimento do tempo litúrgico nem cor própria de página —
/// a cor do tempo fica nos detalhes e acentos, não no fundo.
/// Nenhuma imagem de fundo.
/// Fundo único fixo da casca principal (Cainã, 2026-12-21):
/// ao arrastar entre páginas principais, só os elementos por
/// cima trocam — não quatro fundos deslizando. Dentro deste
/// escopo, [FundoShema] fica transparente e só aplica o
/// SafeArea; o fundo é pintado uma vez atrás do PageView.
class FundoFixoScope extends InheritedWidget {
  const FundoFixoScope({super.key, required super.child});
  static bool de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FundoFixoScope>() != null;
  @override
  bool updateShouldNotify(FundoFixoScope old) => false;
}

class FundoShema extends StatelessWidget {
  const FundoShema({
    super.key,
    required this.child,
    this.corCeu,
    this.forcaCaverna = 1,
    this.cavernaRealista = false,
    this.seguroTopo = true,
  });

  final Widget child;

  /// Mantido só para as chamadas existentes não quebrarem: o
  /// fundo padrão é o mesmo em todas as páginas e esta cor não
  /// tinge mais a caverna.
  final Color? corCeu;

  /// 1 é a caverna suave do estilo limpo; acima disso a pedra e
  /// as bocas da gruta aparecem mais.
  final double forcaCaverna;

  /// Caverna de pedra de verdade, preta e acinzentada, sem
  /// iluminação no centro (terço, decisão do Cainã): textura
  /// densa de rocha, estratos, fissuras e grão em tons de cinza,
  /// sem tingir pela cor do tempo litúrgico.
  final bool cavernaRealista;

  /// Páginas com rolagem flutuante desligam o recorte do topo:
  /// a lista atravessa a tela inteira e passa por trás dos
  /// elementos flutuantes, em vez de ser cortada abaixo deles.
  final bool seguroTopo;

  @override
  Widget build(BuildContext context) {
    if (!cavernaRealista && FundoFixoScope.de(context)) {
      return SafeArea(top: seguroTopo, child: child);
    }
    // Paleta fixa do fundo padrão: a mesma combinação que
    // Minhas intenções tinha no print aprovado (paleta dourada
    // com céu vinho profundo), agora em todas as páginas —
    // nada de roxo do Advento nas laterais dos Cantos.
    const paleta = PaletaLiturgica.dourada;
    // Preto/acinzentado de Minhas intenções em todas as
    // páginas (Cainã, 2026-12-21): céu neutro, sem azulado
    // nem vinho tingindo o fundo.
    final ceu = estiloLimpoAtivo
        ? ShemaColors.superficieLimpa
        : Color.lerp(ShemaColors.pastelVinho, paleta.ceu, 0.45)!;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Teste pedido pelo Cainã (2026-12-21): fundo do app
        // inteiro com a caverna do story 1, entrada um pouco
        // mais escura e véu preto para leitura, no lugar do
        // vetorizado. Aguardando aprovação pelos prints.
        if (estiloLimpoAtivo) ...[
          Image.asset(
            'assets/fundo/caverna.webp',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x59000000),
                  Color(0x73000000),
                  Color(0x8C000000),
                ],
                stops: [0, 0.45, 1],
              ),
            ),
          ),
        ] else
          RepaintBoundary(
            child: CustomPaint(
              painter: _FundoPainter(
                ceu,
                paleta,
                suave: estiloLimpoAtivo,
                forcaCaverna: forcaCaverna,
                realista: cavernaRealista,
              ),
            ),
          ),
        SafeArea(top: seguroTopo, child: child),
      ],
    );
  }
}

class _FundoPainter extends CustomPainter {
  _FundoPainter(
    this.corCeu,
    this.paleta, {
    this.suave = false,
    this.forcaCaverna = 1,
    this.realista = false,
  });
  final Color corCeu;
  final PaletaLiturgica paleta;
  final double forcaCaverna;

  /// Pedra preta e acinzentada, sem luz no centro (terço).
  final bool realista;

  /// Estilo limpo aprovado: a mesma caverna, bem mais suave e
  /// escura, sobre a tonalidade quase preta do fundo limpo.
  final bool suave;

  double get _forca => realista ? 1.0 : (suave ? 0.32 : 1.0) * forcaCaverna;

  // Ruído determinístico: a mesma caverna em toda página e print,
  // sem depender de Random a cada pintura.
  double _ruido(int i, [int sal = 0]) {
    var x = (i + 1) * 374761393 + (sal + 17) * 668265263;
    x = (x ^ (x >> 13)) * 1274126177;
    return ((x ^ (x >> 16)) & 0xffff) / 0xffff;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    var pedraClara = Color.lerp(paleta.colina, paleta.acento, .34)!;
    var pedra = Color.lerp(paleta.colina, paleta.acento, .18)!;
    var pedraFunda = Color.lerp(const Color(0xFF0B0B0C), paleta.colina, .58)!;
    var luz = Color.lerp(corCeu, paleta.acento, .42)!;
    if (realista) {
      // Tons de pedra molhada: cinzas frios sobre preto, sem
      // nenhum tingimento da cor do tempo.
      pedraClara = const Color(0xFF9A9DA2);
      pedra = const Color(0xFF43464B);
      pedraFunda = const Color(0xFF1B1C1F);
      luz = const Color(0xFF0B0B0C);
    } else if (suave) {
      // Pedra e luz puxadas para o quase preto: textura presente,
      // sem competir com o conteúdo. Com forcaCaverna maior a
      // mistura recua e a gruta aparece mais.
      final recuo = (forcaCaverna - 1).clamp(0.0, 1.0) * .30;
      // Pedra cinza neutra (preto/acinzentado das intenções),
      // sem o tingimento quente/azulado da paleta.
      pedraClara = Color.lerp(
        const Color(0xFF9A9DA2),
        ShemaColors.fundoLimpo,
        .62 - recuo,
      )!;
      pedra = Color.lerp(
        const Color(0xFF43464B),
        ShemaColors.fundoLimpo,
        .68 - recuo,
      )!;
      pedraFunda = Color.lerp(
        const Color(0xFF1B1C1F),
        ShemaColors.fundoLimpo,
        .55 - recuo,
      )!;
      luz = Color.lerp(
        const Color(0xFF232428),
        ShemaColors.fundoLimpo,
        .78 - recuo,
      )!;
    }

    if (realista) {
      // Fundo da gruta sem iluminação no centro: preto
      // acinzentado quase chapado, só um fio mais claro no alto
      // da abóbada e escurecendo para o chão, como pedra longe
      // de qualquer luz.
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF141518), Color(0xFF0A0A0B), Color(0xFF050506)],
            stops: [0, .55, 1],
          ).createShader(rect),
      );
    } else {
      // Profundidade da gruta: luz do tempo no alto/centro, pedra
      // escurecendo para as bordas e para o chão.
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, -.48),
            radius: 1.28,
            colors: suave
                ? [
                    luz,
                    Color.lerp(corCeu, ShemaColors.fundoLimpo, .88)!,
                    ShemaColors.fundoLimpo,
                  ]
                : [
                    Color.lerp(luz, paleta.acentoClaro, .14)!,
                    Color.lerp(corCeu, const Color(0xFF0B0B0C), .42)!,
                    const Color(0xFF0B0B0C),
                  ],
            stops: const [0, .52, 1],
          ).createShader(rect),
      );
    }

    _manchasPedra(canvas, size, pedraClara);
    _graoMineral(canvas, size, pedraClara);
    _fissuras(canvas, size, pedraClara);

    // Três camadas de boca de caverna. A mais funda é só contorno
    // luminoso; as da frente são pedra com borda irregular. O miolo
    // continua livre para cards e texto.
    _bocaCaverna(
      canvas,
      size,
      recuo: .105,
      cor: pedraFunda.withValues(alpha: .42 * _forca),
      contorno: (realista ? pedraClara : paleta.acentoClaro).withValues(
        alpha: .20 * _forca,
      ),
      sal: 3,
    );
    _bocaCaverna(
      canvas,
      size,
      recuo: .062,
      cor: pedra.withValues(alpha: .72 * _forca),
      contorno: pedraClara.withValues(alpha: .34 * _forca),
      sal: 11,
    );
    _bocaCaverna(
      canvas,
      size,
      recuo: .026,
      cor: pedraFunda.withValues(
        alpha: realista
            ? .94
            : suave
            ? (.55 * forcaCaverna).clamp(0.0, .92)
            : .96,
      ),
      contorno:
          (realista
                  ? pedraClara
                  : Color.lerp(pedraClara, paleta.acentoClaro, .28)!)
              .withValues(alpha: .46 * _forca),
      sal: 23,
    );

    _facetas(canvas, size, pedra, pedraClara);
    _estalactites(canvas, size, pedra, pedraClara);
    _chao(canvas, size, pedraFunda, pedraClara);
  }

  /// Moldura rochosa: desenha pedra fora de uma abertura irregular.
  /// [recuo] é fração da menor dimensão; em paisagem a abertura abre
  /// mais para não espremer o conteúdo.
  void _bocaCaverna(
    Canvas canvas,
    Size size, {
    required double recuo,
    required Color cor,
    required Color contorno,
    required int sal,
  }) {
    final menor = math.min(size.width, size.height);
    final deitado = size.width > size.height;
    final margemX = menor * recuo * (deitado ? .72 : 1);
    final margemTopo = menor * recuo * (deitado ? .58 : .92);
    final margemBase = menor * recuo * .72;
    final abertura = Path();
    const passos = 28;

    // Contorno da abertura, do canto inferior esquerdo ao direito,
    // subindo pelas paredes e fechando pela abóbada irregular.
    for (var i = 0; i <= passos; i++) {
      final t = i / passos;
      final angulo = math.pi + t * math.pi; // meia volta superior
      final tremor = (_ruido(i, sal) - .5) * menor * .052;
      final x =
          size.width / 2 +
          math.cos(angulo) * (size.width / 2 - margemX + tremor);
      final y = t == 0 || t == 1
          ? size.height - margemBase
          : margemTopo +
                (1 - math.sin(t * math.pi)) * size.height * .30 +
                (_ruido(i, sal + 1) - .5) * menor * .034;
      i == 0 ? abertura.moveTo(x, y) : abertura.lineTo(x, y);
    }
    abertura
      ..lineTo(size.width - margemX * .45, size.height)
      ..lineTo(margemX * .45, size.height)
      ..close();

    final pedraPath = Path()
      ..addRect(Offset.zero & size)
      ..addPath(abertura, Offset.zero)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(pedraPath, Paint()..color = cor);
    canvas.drawPath(
      abertura,
      Paint()
        ..color = contorno
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );

    // Estratos curtos acompanhando a parede, sem virar listra.
    // Um caminho só com todos os segmentos: mesmo desenho, uma
    // chamada de pintura em vez de dezoito.
    final estratos = Path();
    for (var i = 0; i < (realista ? 44 : 18); i++) {
      final esquerda = i.isEven;
      final y = size.height * (.16 + .72 * _ruido(i, sal + 5));
      final alcance = menor * (.018 + .045 * _ruido(i, sal + 6));
      final x0 = esquerda ? margemX * .25 : size.width - margemX * .25;
      final x1 = esquerda ? x0 + alcance : x0 - alcance;
      estratos
        ..moveTo(x0, y)
        ..lineTo(x1, y + (_ruido(i, sal + 7) - .5) * 9);
    }
    canvas.drawPath(
      estratos,
      Paint()
        ..color = contorno.withValues(alpha: contorno.a * .55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round,
    );
  }

  void _estalactites(Canvas canvas, Size size, Color pedra, Color pedraClara) {
    final deitado = size.width > size.height;
    final quantidade = deitado ? 17 : 13;
    // Todas as formas num caminho e todos os fios de luz noutro:
    // mesmo desenho, duas chamadas em vez de duas por estalactite.
    final formas = Path();
    final fios = Path();
    for (var i = 0; i < quantidade; i++) {
      final t = (i + .18 + _ruido(i, 41) * .64) / quantidade;
      final cx = size.width * t;
      // Mais longas perto das paredes; no centro só pontas curtas,
      // para não competir com título e elementos flutuantes.
      final distanciaCentro = (t - .5).abs() * 2;
      final comprimento =
          size.height *
          (deitado ? .045 : .035) *
          (.45 + distanciaCentro) *
          (.65 + _ruido(i, 42) * .8);
      final largura = 9 + _ruido(i, 43) * 22;
      final ponta = Offset(cx + (_ruido(i, 44) - .5) * 8, comprimento);
      formas
        ..moveTo(cx - largura / 2, -2)
        ..quadraticBezierTo(
          cx - largura * .18,
          comprimento * .48,
          ponta.dx,
          ponta.dy,
        )
        ..quadraticBezierTo(
          cx + largura * .20,
          comprimento * .44,
          cx + largura / 2,
          -2,
        )
        ..close();
      fios
        ..moveTo(cx - largura * .14, 2)
        ..lineTo(ponta.dx, ponta.dy - 3);
    }
    canvas.drawPath(
      formas,
      Paint()..color = Color.lerp(pedra, const Color(0xFF0B0B0C), .28)!,
    );
    canvas.drawPath(
      fios,
      Paint()
        ..color = pedraClara.withValues(alpha: .34 * _forca)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _chao(Canvas canvas, Size size, Color pedraFunda, Color pedraClara) {
    final base = size.height * .955;
    final chao = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, base);
    const passos = 18;
    for (var i = 1; i <= passos; i++) {
      final t = i / passos;
      final borda = math.pow((t - .5).abs() * 2, 2).toDouble();
      final y =
          base -
          size.height * (.008 + .035 * borda) -
          _ruido(i, 61) * size.height * .012;
      chao.lineTo(size.width * t, y);
    }
    chao
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(chao, Paint()..color = pedraFunda);
    canvas.drawPath(
      chao,
      Paint()
        ..color = pedraClara.withValues(alpha: .28 * _forca)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    // Estalagmites só nos cantos, fora do caminho dos botões.
    for (final lado in [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        final cx = lado < 0 ? 12.0 + i * 24 : size.width - 12.0 - i * 24;
        final altura = 24 + _ruido(i, lado < 0 ? 71 : 72) * 42;
        final largura = 16 + _ruido(i, 73) * 18;
        final forma = Path()
          ..moveTo(cx - largura / 2, size.height)
          ..quadraticBezierTo(
            cx - largura * .16,
            size.height - altura * .55,
            cx,
            size.height - altura,
          )
          ..quadraticBezierTo(
            cx + largura * .18,
            size.height - altura * .52,
            cx + largura / 2,
            size.height,
          )
          ..close();
        canvas.drawPath(forma, Paint()..color = pedraFunda);
      }
    }
  }

  void _graoMineral(Canvas canvas, Size size, Color pedraClara) {
    // Grão fino e pontos minerais, mais densos perto das paredes.
    // Um único Paint reaproveitado (a cor muda por grão) em vez de
    // alocar um objeto por círculo.
    final grao = Paint();
    for (var i = 0; i < (realista ? 900 : 340); i++) {
      final x = _ruido(i, 81) * size.width;
      final y = _ruido(i, 82) * size.height;
      final distanciaParede = math.min(
        math.min(x, size.width - x) / size.width,
        math.min(y, size.height - y) / size.height,
      );
      final alpha = (.025 + math.max(0, .16 - distanciaParede) * .65) * _forca;
      grao.color = pedraClara.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), .55 + _ruido(i, 83) * 1.25, grao);
    }
    // Brilhos minerais: todos na mesma cor, um caminho só.
    final brilhos = Path();
    for (var i = 0; i < 42; i++) {
      final esquerda = i.isEven;
      final x = esquerda
          ? _ruido(i, 91) * size.width * .16
          : size.width * (.84 + _ruido(i, 91) * .16);
      final y = _ruido(i, 92) * size.height;
      final raio = .8 + _ruido(i, 93) * 1.5;
      brilhos.addOval(Rect.fromCircle(center: Offset(x, y), radius: raio));
    }
    canvas.drawPath(
      brilhos,
      Paint()
        ..color = (realista ? pedraClara : paleta.acentoClaro).withValues(
          alpha: .20 * _forca,
        ),
    );
  }

  void _fissuras(Canvas canvas, Size size, Color pedraClara) {
    final paint = Paint()
      ..color = pedraClara.withValues(alpha: .17 * _forca)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < (realista ? 30 : 12); i++) {
      final esquerda = i.isEven;
      var ponto = Offset(
        esquerda
            ? size.width * (.015 + _ruido(i, 101) * .07)
            : size.width * (.915 + _ruido(i, 101) * .07),
        size.height * (.08 + _ruido(i, 102) * .76),
      );
      final caminho = Path()..moveTo(ponto.dx, ponto.dy);
      for (var j = 0; j < 4; j++) {
        ponto += Offset(
          (esquerda ? 1 : -1) * (4 + _ruido(i * 7 + j, 103) * 13),
          9 + _ruido(i * 7 + j, 104) * 24,
        );
        caminho.lineTo(ponto.dx, ponto.dy);
      }
      canvas.drawPath(caminho, paint);
    }
  }

  /// Manchas grandes e irregulares na parede do fundo: quebra o
  /// degradê liso e dá matéria de pedra atrás do conteúdo.
  void _manchasPedra(Canvas canvas, Size size, Color pedraClara) {
    for (var i = 0; i < (realista ? 130 : 26); i++) {
      final cx = _ruido(i, 121) * size.width;
      final cy = _ruido(i, 122) * size.height;
      final raio = realista
          ? 16 + _ruido(i, 123) * 52
          : 34 + _ruido(i, 123) * 110;
      final forma = Path();
      const vertices = 7;
      for (var j = 0; j < vertices; j++) {
        final angulo = j / vertices * math.pi * 2;
        final r = raio * (.55 + _ruido(i * 11 + j, 124) * .65);
        final ponto = Offset(
          cx + math.cos(angulo) * r,
          cy + math.sin(angulo) * r * .72,
        );
        j == 0
            ? forma.moveTo(ponto.dx, ponto.dy)
            : forma.lineTo(ponto.dx, ponto.dy);
      }
      forma.close();
      canvas.drawPath(
        forma,
        Paint()
          ..color = (i.isEven ? pedraClara : const Color(0xFF0B0B0C))
              .withValues(
                alpha:
                    (realista
                        ? (i.isEven ? .085 : .16)
                        : (i.isEven ? .055 : .10)) *
                    _forca,
              ),
      );
    }
  }

  /// Facetas de pedra nas paredes laterais e na abóbada: polígonos
  /// vizinhos com tons alternados, como rocha quebrada.
  void _facetas(Canvas canvas, Size size, Color pedra, Color pedraClara) {
    void faceta(Offset centro, double raioBruto, int semente) {
      final raio = realista ? raioBruto * .55 : raioBruto;
      final forma = Path();
      const vertices = 6;
      for (var j = 0; j < vertices; j++) {
        final angulo = j / vertices * math.pi * 2 + _ruido(semente, 131);
        final r = raio * (.62 + _ruido(semente * 7 + j, 132) * .55);
        final ponto = Offset(
          centro.dx + math.cos(angulo) * r,
          centro.dy + math.sin(angulo) * r * .82,
        );
        j == 0
            ? forma.moveTo(ponto.dx, ponto.dy)
            : forma.lineTo(ponto.dx, ponto.dy);
      }
      forma.close();
      final claro = semente.isEven;
      canvas.drawPath(
        forma,
        Paint()
          ..color = (claro ? pedraClara : const Color(0xFF0B0B0C)).withValues(
            alpha: (claro ? .16 : .20) * _forca,
          ),
      );
      canvas.drawPath(
        forma,
        Paint()
          ..color = pedraClara.withValues(alpha: .13 * _forca)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    final passoY = size.height / 9;
    for (var i = 0; i < 9; i++) {
      final y = passoY * (i + .5);
      faceta(Offset(size.width * .018, y), 30 + _ruido(i, 141) * 28, i);
      faceta(
        Offset(size.width * .982, y + passoY * .22),
        30 + _ruido(i, 142) * 28,
        i + 20,
      );
      if (i.isEven) {
        faceta(Offset(size.width * .075, y), 20 + _ruido(i, 143) * 18, i + 40);
        faceta(Offset(size.width * .925, y), 20 + _ruido(i, 144) * 18, i + 60);
      }
    }
    final passoX = size.width / 8;
    for (var i = 0; i < 8; i++) {
      faceta(
        Offset(passoX * (i + .5), size.height * .012),
        26 + _ruido(i, 151) * 24,
        i + 80,
      );
    }
  }

  @override
  bool shouldRepaint(_FundoPainter old) =>
      old.corCeu != corCeu ||
      old.paleta != paleta ||
      old.suave != suave ||
      old.forcaCaverna != forcaCaverna ||
      old.realista != realista;
}

/// Tela inteira vetorizada: fundo em código na cor do tempo, símbolo
/// grande ao centro e conteúdo por cima. Sem imagem de fundo — decisão
/// do Cainã em 2026-12-20. [caminho] fica só por compatibilidade.
class IlustracaoTelaInteira extends StatelessWidget {
  const IlustracaoTelaInteira({
    super.key,
    required this.caminho,
    required this.child,
    this.simbolo = true,
  });
  final String caminho;
  final Widget child;
  final bool simbolo;
  @override
  Widget build(BuildContext context) {
    final paleta = TemaLiturgicoScope.de(context);
    return FundoShema(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (simbolo && MediaQuery.sizeOf(context).height >= 520)
            Align(
              alignment: const Alignment(0, -.60),
              child: Opacity(
                opacity: .9,
                child: SimboloShema(tamanho: 165, corSol: paleta.acento),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Lista de cards que preenche a página sem rolagem: uma coluna em
/// pé e duas (ou três) deitado, para card nenhum virar uma tirinha
/// cortada quando o celular gira.
class ListaCardsAjustada extends StatelessWidget {
  const ListaCardsAjustada({
    super.key,
    required this.children,
    this.colunasLargas = 2,
    this.espaco = 8,
  });

  final List<Widget> children;
  final int colunasLargas;
  final double espaco;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, limites) {
        final colunas = limites.maxWidth > 620 ? colunasLargas : 1;
        final fileiras = (children.length / colunas).ceil();
        return Column(
          children: [
            for (var f = 0; f < fileiras; f++) ...[
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < colunas; c++) ...[
                      Expanded(
                        child: f * colunas + c < children.length
                            ? children[f * colunas + c]
                            : const SizedBox.shrink(),
                      ),
                      if (c < colunas - 1) SizedBox(width: espaco),
                    ],
                  ],
                ),
              ),
              if (f < fileiras - 1) SizedBox(height: espaco),
            ],
          ],
        );
      },
    );
  }
}

/// Cabeçalho sem barra (decisão do Cainã, 2026-12-21): nada de
/// card enchendo a largura. Título da página **sem card atrás**
/// (correção dele pelos prints de Cantos e Minhas intenções):
/// o título fica solto, centralizado sobre o fundo, em todas as
/// páginas. Voltar e cada ação continuam elementos separados,
/// cada um no seu próprio fundo flutuante — Minhas intenções e
/// o + seguem dois elementos distintos.
class Cabecalho extends StatelessWidget {
  const Cabecalho({
    super.key,
    required this.titulo,
    this.acao,
    this.acoes = const [],
    this.compacto = false,
    this.centro,
    this.voltar = true,
  });
  final String titulo;

  /// Setinha de voltar à esquerda. Nas páginas principais da
  /// barra inferior (Preparação, Cantos, Orações, Bíblia) ela
  /// não aparece: não há para onde voltar, a navegação é pela
  /// barra e pelo gesto lateral (Cainã, 2026-12-22). Nas telas
  /// de detalhe continua, quando há página anterior.
  final bool voltar;

  /// Uma ação só, no seu próprio fundo flutuante.
  final Widget? acao;

  /// Várias ações: cada uma no seu próprio fundo, separadas.
  final List<Widget> acoes;

  /// Quando presente, ocupa o centro no lugar do texto do título.
  final Widget? centro;

  /// Versão baixa para telas que precisam devolver o topo ao
  /// conteúdo — no terço, a volta das contas sobe até o título.
  final bool compacto;

  /// Ações efetivas: uma [Row] passada em [acao] se divide nos
  /// seus elementos, para nenhum fundo abrigar dois botões.
  List<Widget> get _acoes {
    final lista = <Widget>[];
    void juntar(Widget? w) {
      if (w == null) return;
      if (w is Row) {
        for (final filho in w.children) {
          if (filho is! SizedBox) juntar(filho);
        }
      } else {
        lista.add(w);
      }
    }

    juntar(acao);
    for (final a in acoes) {
      juntar(a);
    }
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    final podeVoltar = voltar && Navigator.of(context).canPop();
    final baixa = MediaQuery.sizeOf(context).height < 520;
    final lado = compacto ? 38.0 : 44.0;
    final acoes = _acoes;

    Widget flutuante(Widget filho, {EdgeInsets? padding}) => Vidro(
      cor: ShemaColors.superficieLimpa,
      raio: BorderRadius.circular(999),
      // Flutua sobre o conteúdo: aqui o desfoque se vê.
      desfoque: 10,
      padding: padding ?? EdgeInsets.all(compacto ? 1 : 2),
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: IconButton.styleFrom(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: Size(compacto ? 34 : 40, compacto ? 34 : 40),
            padding: EdgeInsets.zero,
          ),
        ),
        child: filho,
      ),
    );

    return Container(
      // Título e filtros baixos e perto do topo (print dos Cantos,
      // 2026-12-21): margem mínima em cima e embaixo.
      margin: EdgeInsets.fromLTRB(2, compacto ? 1 : 2, 2, compacto ? 3 : 6),
      child: LayoutBuilder(
        builder: (context, limites) {
          // Reserva simétrica dos dois lados: o título fica no
          // centro de verdade, mesmo com ações só de um lado.
          final larguraAcoes = acoes.isEmpty
              ? 0.0
              : acoes.length * lado + (acoes.length - 1) * 8;
          final reserva = [
            podeVoltar ? lado : 0.0,
            larguraAcoes,
          ].reduce((a, b) => a > b ? a : b);
          final larguraTitulo = limites.maxWidth.isFinite
              ? (limites.maxWidth - 2 * reserva - 16).clamp(
                  64.0,
                  limites.maxWidth,
                )
              : null;
          return Stack(
            alignment: Alignment.center,
            children: [
              Row(
                children: [
                  if (podeVoltar)
                    flutuante(
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        constraints: BoxConstraints.tightFor(
                          width: compacto ? 34 : 40,
                          height: compacto ? 34 : 40,
                        ),
                        icon: Icon(Icons.arrow_back, size: compacto ? 22 : 26),
                        color: ShemaColors.douradoClaro,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  const Spacer(),
                  for (var i = 0; i < acoes.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    flutuante(acoes[i]),
                  ],
                ],
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: larguraTitulo ?? double.infinity,
                ),
                // Título solto sobre o fundo, sem card atrás
                // (Cainã, 2026-12-21); o respiro mantém a
                // altura do cabeçalho e o título longe das
                // ações separadas.
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compacto ? 14 : 18,
                    vertical: compacto ? 5 : 7,
                  ),
                  child:
                      centro ??
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          titulo,
                          textAlign: TextAlign.center,
                          style: estiloTitulo(
                            compacto ? (baixa ? 17 : 19) : (baixa ? 19 : 21),
                          ),
                          maxLines: 1,
                        ),
                      ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Selo pequeno (pontos, BOT...). O texto se ajusta ao fundo.
class Selo extends StatelessWidget {
  const Selo({
    super.key,
    required this.texto,
    this.cor = ShemaColors.dourado,
    this.icone,
  });

  final String texto;
  final Color cor;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final frente = corTextoSobreVidro(cor);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: decoracaoVidro(
        cor: cor,
        raio: BorderRadius.circular(999),
        alphaTopo: .62,
        alphaBase: .52,
        bordaCor: cor,
        bordaLargura: 1.2,
        elevacao: .5,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 15, color: frente),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                texto,
                maxLines: 1,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: 0.4,
                  color: frente,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
