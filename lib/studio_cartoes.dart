/// Studio de cartões comemorativos do Dabar.
///
/// Começa pelo Natal (pedido do Cainã, 2026-12-24: mandar Feliz
/// Natal para a família). A estrutura de temas/modelos já nasce
/// preparada para outros temas depois (Páscoa, aniversário,
/// batismo...), mas só entra tema com conteúdo de verdade.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:path_provider/path_provider.dart';

import 'roteiro_arte.dart' show partilharImagemArte, salvarImagemArte;
import 'theme.dart';

/// Verdadeiro enquanto o dedo está mexendo no cartão do Studio
/// (arrastar bloco/pinça). A casca principal ouve isto e trava a
/// troca de página por arrasto nesse momento: mexer no cartão
/// nunca vira arrasto para trocar de tela (Cainã, 2026-12-24).
final studioTocandoCartao = ValueNotifier<bool>(false);

/// Um modelo de cartão: arte vetorial própria desenhada em código,
/// cor de texto padrão e posição do bloco de texto.
enum ModeloCartao {
  presepio('Presépio', Color(0xFFFFF3DC), .545),
  estrela('Estrela de Belém', Color(0xFFFFF3DC), .13),
  dourado('Dourado', Color(0xFF4A2F14), .30),
  verde('Pinheiro', Color(0xFFFFF3DC), .34),
  caverna('Caverna', Color(0xFFFFF3DC), .52),
  festa('Festa', Color(0xFFFFF3DC), .38);

  const ModeloCartao(this.nome, this.corTextoPadrao, this.topoTexto);
  final String nome;
  final Color corTextoPadrao;

  /// Onde o bloco de texto começa, em fração da altura do cartão.
  final double topoTexto;
}

/// Ornamento vetorial que entra sobre o cartão.
enum OrnamentoCartao {
  nenhum('Nenhum'),
  estrela('Estrela'),
  sino('Sino'),
  vela('Vela'),
  azevinho('Azevinho'),
  anjo('Anjo'),
  luzinhas('Luzinhas'),
  guirlanda('Guirlanda'),
  presente('Presente'),
  floco('Flocos');

  const OrnamentoCartao(this.nome);
  final String nome;
}

/// Moldura desenhada por cima da arte.
enum MolduraCartao {
  nenhuma('Sem moldura'),
  dourada('Dourada'),
  ornamentada('Ornamentada'),
  azevinho('Azevinho'),
  arco('Arco'),
  festiva('Luzinhas'),
  neve('Neve'),
  simples('Simples');

  const MolduraCartao(this.nome);
  final String nome;
}

/// Fundo do cartão: imagem gerada detalhada ou arte vetorial.
enum FundoCartao {
  imgPresepio('Presépio', 'assets/studio_b64/fundo-presepio.webp.b64', .515),
  imgBelem('Belém à noite', 'assets/studio_b64/fundo-belem.webp.b64', .545),
  imgPinheiro('Pinheiro', 'assets/studio_b64/fundo-pinheiro.webp.b64', .545),
  imgVela('Vela e azevinho', 'assets/studio_b64/fundo-vela.webp.b64', .08),
  imgVitral('Vitral', 'assets/studio_b64/fundo-vitral.webp.b64', .655),
  imgJanela('Janela e neve', 'assets/studio_b64/fundo-janela.webp.b64', .06),
  vetPresepio('Presépio vetorial', null, .545, ModeloCartao.presepio),
  vetEstrela('Estrela vetorial', null, .13, ModeloCartao.estrela),
  vetDourado('Dourado vetorial', null, .30, ModeloCartao.dourado),
  vetVerde('Pinheiro vetorial', null, .34, ModeloCartao.verde),
  vetCaverna('Caverna vetorial', null, .52, ModeloCartao.caverna),
  vetFesta('Festa vetorial', null, .38, ModeloCartao.festa);

  const FundoCartao(this.nome, this.asset, this.topoTexto, [this.modelo]);
  final String nome;
  final String? asset;
  final double topoTexto;
  final ModeloCartao? modelo;
  Color get corTextoPadrao => modelo?.corTextoPadrao ?? const Color(0xFFFFF3DC);
}

/// Textura desenhada por cima do fundo, sob o texto.
enum TexturaCartao {
  nenhuma('Nenhuma'),
  neve('Neve caindo'),
  brilho('Brilho dourado'),
  estrelas('Estrelas'),
  pergaminho('Pergaminho'),
  vinheta('Vinheta'),
  luz('Luz suave');

  const TexturaCartao(this.nome);
  final String nome;
}

/// Onde o elemento por cima fica.
enum PosicaoElemento {
  cantos('Cantos'),
  topo('Topo'),
  base('Base');

  const PosicaoElemento(this.nome);
  final String nome;
}

/// Elemento solto no cartão (Cainã, 2026-12-24): objeto livre,
/// sem posição predefinida — arrasta para qualquer lugar e muda
/// de tamanho com pinça. Vários podem conviver no mesmo cartão,
/// cada um independente, sempre abaixo do texto.
class ElementoSoltoCartao {
  ElementoSoltoCartao({
    required this.id,
    required this.ornamento,
    required this.centro,
    this.escala = .55,
  });

  final int id;
  OrnamentoCartao ornamento;

  /// Centro do elemento, em fração do cartão (x da largura,
  /// y da altura).
  Offset centro;

  /// Tamanho do elemento (1 = caixa de 42% da largura).
  double escala;

  ElementoSoltoCartao copia(int novoId) => ElementoSoltoCartao(
    id: novoId,
    ornamento: ornamento,
    centro: centro,
    escala: escala,
  );
}

/// Tamanho inicial de cada elemento ao entrar no cartão.
double escalaInicialElemento(OrnamentoCartao o) => switch (o) {
  OrnamentoCartao.luzinhas => 1,
  OrnamentoCartao.guirlanda => .75,
  OrnamentoCartao.vela => .6,
  _ => .55,
};

/// O toque (em fração do cartão) caiu sobre este elemento?
bool elementoSoltoContem(ElementoSoltoCartao e, Offset pontoFrac) {
  final raio = math.max(.07, .21 * e.escala);
  final dx = (pontoFrac.dx - e.centro.dx) / raio;
  final dy = (pontoFrac.dy - e.centro.dy) / raio;
  return dx * dx + dy * dy <= 1;
}

/// Fonte do cartão: identidade própria, com ajuste de tamanho para
/// cada desenho (caligráfica pede maior, solene pede menor).
/// Todas livres (OFL), embutidas em base64 em
/// assets/fontes_b64/ e carregadas em tempo de execução
/// (a rota de publicação só aceita texto) — ver CREDITOS.md.
class FonteCartao {
  const FonteCartao(
    this.nome,
    this.familia, {
    this.escalaTitulo = 1,
    this.escalaMensagem = 1,
    this.espacamentoTitulo = 0,
  });
  final String nome;
  final String? familia;
  final double escalaTitulo;
  final double escalaMensagem;
  final double espacamentoTitulo;
}

const fontesCartao = <FonteCartao>[
  FonteCartao('Clássica', 'ShemaSerif'),
  FonteCartao('Elegante', 'PlayfairDisplay', escalaTitulo: 1.02),
  FonteCartao(
    'Caligráfica',
    'GreatVibes',
    escalaTitulo: 1.38,
    escalaMensagem: 1.42,
  ),
  FonteCartao(
    'Manuscrita',
    'DancingScript',
    escalaTitulo: 1.22,
    escalaMensagem: 1.24,
  ),
  FonteCartao(
    'Natalina',
    'MountainsOfChristmas',
    escalaTitulo: 1.18,
    escalaMensagem: 1.22,
  ),
  FonteCartao(
    'Solene',
    'Cinzel',
    escalaTitulo: .9,
    escalaMensagem: .96,
    espacamentoTitulo: 1.6,
  ),
  FonteCartao(
    'Delicada',
    'CormorantGaramond',
    escalaTitulo: 1.14,
    escalaMensagem: 1.16,
  ),
  FonteCartao('Redonda', 'Quicksand', escalaTitulo: .96, escalaMensagem: .98),
  FonteCartao(
    'Editorial',
    'Oswald',
    escalaTitulo: 1.04,
    escalaMensagem: 1.02,
    espacamentoTitulo: .6,
  ),
  FonteCartao('Moderna', 'Montserrat', escalaTitulo: .92, escalaMensagem: .94),
  FonteCartao('Simples', null),
];

/// Arquivos (base64) de cada família nova do Studio.
const _arquivosFontesStudio = <String, List<String>>{
  'PlayfairDisplay': [
    'PlayfairDisplay-Regular.ttf',
    'PlayfairDisplay-Bold.ttf',
  ],
  'GreatVibes': ['GreatVibes-Regular.ttf'],
  'DancingScript': ['DancingScript-Bold.ttf'],
  'MountainsOfChristmas': ['MountainsOfChristmas-Bold.ttf'],
  'Cinzel': ['Cinzel-Bold.ttf'],
  'CormorantGaramond': [
    'CormorantGaramond-SemiBold.ttf',
    'CormorantGaramond-SemiBoldItalic.ttf',
  ],
  'Quicksand': ['Quicksand-Medium.ttf', 'Quicksand-Bold.ttf'],
  'Oswald': ['Oswald-Medium.ttf', 'Oswald-SemiBold.ttf'],
  'Montserrat': ['Montserrat-Regular.ttf', 'Montserrat-SemiBold.ttf'],
};

Future<void>? _fontesStudioCarregando;

/// Carrega as fontes do Studio uma única vez. Chamado ao abrir a
/// página do Studio e o editor; quem chama redesenha ao terminar.
Future<void> carregarFontesStudio() => _fontesStudioCarregando ??= () async {
  for (final familia in _arquivosFontesStudio.entries) {
    try {
      final loader = FontLoader(familia.key);
      for (final arquivo in familia.value) {
        final b64 = await rootBundle.loadString(
          'assets/fontes_b64/$arquivo.b64',
        );
        final bytes = base64Decode(b64.replaceAll(RegExp(r'\s'), ''));
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    } catch (_) {
      // Sem a fonte, o cartão cai na fonte do sistema.
    }
  }
}();

FonteCartao fonteCartaoPorNome(String nome) => fontesCartao.firstWhere(
  (f) => f.nome == nome,
  orElse: () => fontesCartao.first,
);

/// Estilo pronto: combinação completa aplicável num toque.
class EstiloPronto {
  const EstiloPronto({
    required this.nome,
    required this.fundo,
    required this.textura,
    required this.moldura,
    required this.ornamento,
    this.posicao = PosicaoElemento.cantos,
    this.corTexto = const Color(0xFFFFF3DC),
    this.fonteTitulo = 'Clássica',
    this.fonteMensagem = 'Clássica',
    this.faixa = true,
  });
  final String nome;
  final FundoCartao fundo;
  final TexturaCartao textura;
  final MolduraCartao moldura;
  final OrnamentoCartao ornamento;
  final PosicaoElemento posicao;
  final Color corTexto;
  final String fonteTitulo;
  final String fonteMensagem;
  final bool faixa;

  /// Elemento solto inicial do estilo: entra livre no cartão,
  /// para arrastar e redimensionar à vontade.
  ElementoSoltoCartao elementoInicial(int id) => ElementoSoltoCartao(
    id: id,
    ornamento: ornamento,
    centro: switch (posicao) {
      PosicaoElemento.cantos => const Offset(.84, .12),
      PosicaoElemento.topo => const Offset(.5, .14),
      PosicaoElemento.base => const Offset(.5, .88),
    },
    escala: escalaInicialElemento(ornamento),
  );
}

const estilosProntosNatal = <EstiloPronto>[
  EstiloPronto(
    nome: 'Noite Santa',
    fundo: FundoCartao.imgPresepio,
    textura: TexturaCartao.brilho,
    moldura: MolduraCartao.ornamentada,
    ornamento: OrnamentoCartao.estrela,
    fonteTitulo: 'Caligráfica',
    fonteMensagem: 'Delicada',
  ),
  EstiloPronto(
    nome: 'Belém',
    fundo: FundoCartao.imgBelem,
    textura: TexturaCartao.estrelas,
    moldura: MolduraCartao.dourada,
    ornamento: OrnamentoCartao.anjo,
    fonteTitulo: 'Solene',
    fonteMensagem: 'Elegante',
  ),
  EstiloPronto(
    nome: 'Pinheiro da Família',
    fundo: FundoCartao.imgPinheiro,
    textura: TexturaCartao.neve,
    moldura: MolduraCartao.azevinho,
    ornamento: OrnamentoCartao.luzinhas,
    posicao: PosicaoElemento.topo,
    fonteTitulo: 'Natalina',
    fonteMensagem: 'Redonda',
  ),
  EstiloPronto(
    nome: 'Luz da Vela',
    fundo: FundoCartao.imgVela,
    textura: TexturaCartao.luz,
    moldura: MolduraCartao.arco,
    ornamento: OrnamentoCartao.vela,
    posicao: PosicaoElemento.base,
    fonteTitulo: 'Manuscrita',
    fonteMensagem: 'Delicada',
  ),
  EstiloPronto(
    nome: 'Vitral da Igreja',
    fundo: FundoCartao.imgVitral,
    textura: TexturaCartao.brilho,
    moldura: MolduraCartao.ornamentada,
    ornamento: OrnamentoCartao.sino,
    fonteTitulo: 'Solene',
    fonteMensagem: 'Clássica',
  ),
  EstiloPronto(
    nome: 'Neve na Janela',
    fundo: FundoCartao.imgJanela,
    textura: TexturaCartao.neve,
    moldura: MolduraCartao.neve,
    ornamento: OrnamentoCartao.floco,
    fonteTitulo: 'Manuscrita',
    fonteMensagem: 'Redonda',
  ),
  EstiloPronto(
    nome: 'Dourado Clássico',
    fundo: FundoCartao.vetDourado,
    textura: TexturaCartao.pergaminho,
    moldura: MolduraCartao.ornamentada,
    ornamento: OrnamentoCartao.azevinho,
    corTexto: Color(0xFF4A2F14),
    faixa: false,
    fonteTitulo: 'Elegante',
    fonteMensagem: 'Delicada',
  ),
  EstiloPronto(
    nome: 'Festa em Família',
    fundo: FundoCartao.vetFesta,
    textura: TexturaCartao.neve,
    moldura: MolduraCartao.festiva,
    ornamento: OrnamentoCartao.presente,
    posicao: PosicaoElemento.base,
    fonteTitulo: 'Natalina',
    fonteMensagem: 'Moderna',
  ),
  EstiloPronto(
    nome: 'Caverna de Belém',
    fundo: FundoCartao.vetCaverna,
    textura: TexturaCartao.vinheta,
    moldura: MolduraCartao.arco,
    ornamento: OrnamentoCartao.vela,
    posicao: PosicaoElemento.base,
    fonteTitulo: 'Clássica',
    fonteMensagem: 'Clássica',
  ),
];

/// Mensagens prontas de Natal para escolher e depois editar.
const mensagensNatal = <String>[
  'Que o Menino Jesus, nascido em Belém, encha a nossa família de paz, alegria e amor. Um Natal santo para todos vocês!',
  'Hoje nasceu para nós o Salvador! Que a luz de Cristo ilumine a nossa casa e o nosso coração neste Natal e sempre.',
  'Glória a Deus nas alturas e paz na terra! Desejamos um Natal cheio da presença de Jesus para toda a família.',
  'Que Maria, que guardava tudo no coração, guarde também a nossa família neste Natal. Muita paz e alegria!',
];

/// Tema comemorativo do Studio. Hoje só o Natal tem conteúdo.
class TemaCartao {
  const TemaCartao({
    required this.nome,
    required this.tituloPadrao,
    required this.mensagemPadrao,
    required this.modelos,
  });
  final String nome;
  final String tituloPadrao;
  final String mensagemPadrao;
  final List<ModeloCartao> modelos;
}

const temasStudio = <TemaCartao>[
  TemaCartao(
    nome: 'Natal',
    tituloPadrao: 'Feliz Natal!',
    mensagemPadrao:
        'Que o Menino Jesus, nascido em Belém, encha a nossa '
        'família de paz, alegria e amor. Um Natal santo para '
        'todos vocês!',
    modelos: ModeloCartao.values,
  ),
];

const _coresTexto = <Color>[
  Color(0xFFFFF3DC),
  Color(0xFFF6D47C),
  Color(0xFFFFFFFF),
  Color(0xFF4A2F14),
  Color(0xFF7A1F24),
];

/// Página do Studio na barra inferior: abre direto no editor
/// de cartões de Natal, sem página de entrada com um card só
/// (pedido do Cainã, 2026-12-24). Temas futuros entram depois
/// dentro do próprio Studio.
class StudioScreen extends StatelessWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      EditorCartaoScreen(tema: temasStudio.first, embutido: true);
}

/// Editor do cartão: prévia ao vivo, modelos, textos e partilha.
class EditorCartaoScreen extends StatefulWidget {
  const EditorCartaoScreen({
    super.key,
    required this.tema,
    this.embutido = false,
  });
  final TemaCartao tema;

  /// Dentro da casca principal (aba Studio): sem Scaffold/fundo
  /// próprios, sem botão de voltar e com folga para a barra
  /// inferior flutuante.
  final bool embutido;

  @override
  State<EditorCartaoScreen> createState() => _EditorCartaoScreenState();
}

class _EditorCartaoScreenState extends State<EditorCartaoScreen> {
  @override
  void initState() {
    super.initState();
    carregarFontesStudio().then((_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final fundo in FundoCartao.values) {
        if (fundo.asset != null) {
          _ImagemFundoCartao.precarregar(context, fundo.asset!);
        }
      }
    });
  }

  final _chaveCartao = GlobalKey();
  FundoCartao _fundo = FundoCartao.imgPresepio;
  TexturaCartao _textura = TexturaCartao.brilho;
  double _intensidadeTextura = .7;
  // Elementos soltos no cartão: vários, cada um arrastável e
  // redimensionável com pinça, sem posição predefinida.
  final List<ElementoSoltoCartao> _elementos = [
    ElementoSoltoCartao(
      id: 0,
      ornamento: OrnamentoCartao.estrela,
      centro: const Offset(.84, .12),
    ),
  ];
  int _proximoIdElemento = 1;
  int? _elementoSelecionado;

  /// Verdadeiro depois que ele adiciona/move/redimensiona um
  /// elemento: a partir daí trocar de estilo não mexe nos
  /// elementos dele. Antes disso, o estilo semeia o elemento
  /// dele no lugar do estilo.
  bool _elementosMexidos = false;
  bool _faixaTexto = true;
  String? _estiloNome = 'Noite Santa';
  late final _titulo = TextEditingController(text: widget.tema.tituloPadrao);
  late final _mensagem = TextEditingController(
    text: widget.tema.mensagemPadrao,
  );
  final _assinatura = TextEditingController(text: 'Com carinho, nossa família');
  FonteCartao _fonteTitulo = fontesCartao[2]; // Caligráfica (Noite Santa)
  FonteCartao _fonteMensagem = fontesCartao[6]; // Delicada
  Color? _corTexto;
  MolduraCartao _moldura = MolduraCartao.ornamentada;
  TextAlign _alinhamento = TextAlign.center;
  // Título e mensagem são blocos separados: cada um arrasta com
  // um dedo e aumenta/diminui com pinça de dois dedos.
  double _escalaTitulo = 1;
  double _escalaMensagem = 1;
  bool _ocupado = false;
  int _ferramenta = 0;
  final _paginasFerramentas = PageController();
  Offset _deslocamentoTitulo = Offset.zero;
  Offset _deslocamentoMensagem = Offset.zero;
  double _alturaTitulo = .12;
  double _alturaMensagem = .24;
  final _chaveBlocoTitulo = GlobalKey();
  final _chaveBlocoMensagem = GlobalKey();
  bool _pincaNoTitulo = true;
  bool _pincaNoElemento = false;
  double _escalaInicialElementoPinca = .55;
  double _escalaInicialPinca = 1;
  // Sombra por baixo do texto (0 = sem sombra, 1 = bem escura).
  double _sombraTexto = .5;
  // Bloco selecionado: true = título, false = texto, null =
  // nenhum. A marcação (borda/alça/selo) só aparece no bloco
  // tocado; sem seleção a prévia fica limpa, igual ao cartão
  // final (Cainã, 2026-12-24).
  bool? _blocoSelecionado;
  // Dedos no cartão, acompanhados direto (Listener, fora da
  // arena de gestos): um dedo arrasta o bloco, dois fazem pinça.
  final _dedos = <int, Offset>{};
  bool _arrastandoBloco = false;
  double _distanciaInicialPinca = 0;
  Offset _meioAnteriorPinca = Offset.zero;

  void _medirTexto() {
    final cartao =
        _chaveCartao.currentContext?.findRenderObject() as RenderBox?;
    if (cartao == null || !cartao.hasSize || cartao.size.height <= 0) return;
    double? fracao(GlobalKey chave) {
      final bloco = chave.currentContext?.findRenderObject() as RenderBox?;
      if (bloco == null || !bloco.hasSize) return null;
      return (bloco.size.height / cartao.size.height).clamp(.05, .9);
    }

    final titulo = fracao(_chaveBlocoTitulo);
    final mensagem = fracao(_chaveBlocoMensagem);
    if (!mounted) return;
    if ((titulo != null && (titulo - _alturaTitulo).abs() > .012) ||
        (mensagem != null && (mensagem - _alturaMensagem).abs() > .012)) {
      setState(() {
        if (titulo != null) _alturaTitulo = titulo;
        if (mensagem != null) _alturaMensagem = mensagem;
      });
    }
  }

  double get _topoTitulo => topoTextoSeguroCartao(
    _fundo.topoTexto,
    _deslocamentoTitulo.dy,
    _moldura,
    _alturaTitulo,
  );

  double get _topoMensagem => topoTextoSeguroCartao(
    _fundo.topoTexto + _alturaTitulo + .018,
    _deslocamentoMensagem.dy,
    _moldura,
    _alturaMensagem,
  );

  void _voltarTextoAoLugar() {
    _deslocamentoTitulo = Offset.zero;
    _deslocamentoMensagem = Offset.zero;
  }

  Color get _cor => _corTexto ?? _fundo.corTextoPadrao;

  @override
  void dispose() {
    _paginasFerramentas.dispose();
    _titulo.dispose();
    _mensagem.dispose();
    _assinatura.dispose();
    super.dispose();
  }

  /// Troca o fundo mantendo título e texto exatamente onde
  /// estão (posição absoluta e tamanho): testar outra imagem
  /// não pode reiniciar o texto para o lugar inicial. Só
  /// "Voltar texto ao lugar" recoloca (Cainã, 2026-12-24).
  void _trocarFundoPreservandoTexto(FundoCartao novo) {
    final topoTitulo = _topoTitulo;
    final topoMensagem = _topoMensagem;
    _fundo = novo;
    _deslocamentoTitulo = Offset(
      _deslocamentoTitulo.dx,
      topoTitulo - novo.topoTexto,
    );
    _deslocamentoMensagem = Offset(
      _deslocamentoMensagem.dx,
      topoMensagem - (novo.topoTexto + _alturaTitulo + .018),
    );
  }

  void _aplicarEstilo(EstiloPronto e) {
    setState(() {
      _estiloNome = e.nome;
      _trocarFundoPreservandoTexto(e.fundo);
      _textura = e.textura;
      _moldura = e.moldura;
      // Elementos que ele já mexeu ficam exatamente onde estão
      // (posição, tamanho e desenho) ao trocar de estilo. Sem
      // ele ter mexido, o estilo semeia o elemento dele.
      if (!_elementosMexidos) {
        _elementos
          ..clear()
          ..add(e.elementoInicial(_proximoIdElemento++));
        _elementoSelecionado = null;
      }
      _corTexto = e.corTexto;
      _fonteTitulo = fonteCartaoPorNome(e.fonteTitulo);
      _fonteMensagem = fonteCartaoPorNome(e.fonteMensagem);
      _faixaTexto = e.faixa;
    });
  }

  ElementoSoltoCartao? get _elementoAtual {
    for (final e in _elementos) {
      if (e.id == _elementoSelecionado) return e;
    }
    return null;
  }

  /// Tocar num cartãozinho adiciona o elemento solto no cartão
  /// (já selecionado, para arrastar/pinçar na hora). "Nenhum"
  /// limpa todos.
  void _adicionarElemento(OrnamentoCartao o) {
    setState(() {
      _estiloNome = null;
      _elementosMexidos = true;
      if (o == OrnamentoCartao.nenhum) {
        _elementos.clear();
        _elementoSelecionado = null;
        return;
      }
      final desloc = (_elementos.length % 5) * .055;
      final novo = ElementoSoltoCartao(
        id: _proximoIdElemento++,
        ornamento: o,
        centro: Offset(.38 + desloc, .36 + desloc),
        escala: escalaInicialElemento(o),
      );
      _elementos.add(novo);
      _elementoSelecionado = novo.id;
      _blocoSelecionado = null;
    });
  }

  void _removerElementoSelecionado() {
    setState(() {
      _elementosMexidos = true;
      _elementos.removeWhere((e) => e.id == _elementoSelecionado);
      _elementoSelecionado = null;
      _estiloNome = null;
    });
  }

  void _duplicarElementoSelecionado() {
    final atual = _elementoAtual;
    if (atual == null) return;
    setState(() {
      _elementosMexidos = true;
      final copia = atual.copia(_proximoIdElemento++)
        ..centro = Offset(
          (atual.centro.dx + .07).clamp(.04, .96),
          (atual.centro.dy + .055).clamp(.03, .97),
        );
      _elementos.add(copia);
      _elementoSelecionado = copia.id;
      _estiloNome = null;
    });
  }

  Future<Uint8List?> _pngCartao() async {
    final fronteira =
        _chaveCartao.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (fronteira == null) return null;
    final imagem = await fronteira.toImage(pixelRatio: 3.5);
    final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
    return dados?.buffer.asUint8List();
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _compartilhar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final png = await _pngCartao();
    var ok = false;
    if (png != null) {
      final dir = await getApplicationDocumentsDirectory();
      final arquivo = File(
        '${dir.path}/cartao_natal_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await arquivo.writeAsBytes(png);
      ok = await partilharImagemArte(arquivo.path, _titulo.text.trim());
    }
    if (mounted) setState(() => _ocupado = false);
    if (!ok) _aviso('Não consegui abrir a partilha.');
  }

  Future<void> _salvar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final png = await _pngCartao();
    final ok = png != null && await salvarImagemArte(png, 'cartao-natal.png');
    if (mounted) setState(() => _ocupado = false);
    _aviso(ok ? 'Cartão salvo na galeria.' : 'Não consegui salvar o cartão.');
  }

  static const _ferramentas = <(String, IconData)>[
    ('Estilos', Icons.auto_awesome_rounded),
    ('Fundo', Icons.image_rounded),
    ('Textura', Icons.grain_rounded),
    ('Moldura', Icons.crop_square_rounded),
    ('Elementos', Icons.star_rounded),
    ('Texto', Icons.text_fields_rounded),
    ('Fontes', Icons.font_download_rounded),
  ];

  void _irParaFerramenta(int i) {
    setState(() => _ferramenta = i);
    _paginasFerramentas.animateToPage(
      i,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  /// Tocar num bloco seleciona ele (a marcação aparece só
  /// nele); tocar fora limpa a seleção e a prévia fica igual ao
  /// cartão final. Um dedo arrasta o bloco selecionado e dois
  /// dedos em pinça aumentam/diminuem ele. Os dedos são
  /// acompanhados direto com Listener, fora da arena de gestos,
  /// e a casca trava a troca de página enquanto o dedo está no
  /// cartão: mexer no cartão nunca troca de tela.
  bool _dentroDoBloco(Offset local, Size tamanho, bool titulo) {
    if (tamanho.height <= 0) return false;
    final y = local.dy / tamanho.height;
    final topo = titulo ? _topoTitulo : _topoMensagem;
    final altura = titulo ? _alturaTitulo : _alturaMensagem;
    return y >= topo - .03 && y <= topo + altura + .03;
  }

  /// Elemento solto sob o toque (o de cima, último da lista),
  /// ou null. O elemento é pequeno e o texto é uma faixa larga:
  /// tocar no elemento seleciona ele mesmo sob a faixa do texto.
  ElementoSoltoCartao? _elementoSobToque(Offset local, Size tamanho) {
    if (tamanho.width <= 0 || tamanho.height <= 0) return null;
    final frac = Offset(local.dx / tamanho.width, local.dy / tamanho.height);
    for (final e in _elementos.reversed) {
      if (elementoSoltoContem(e, frac)) return e;
    }
    return null;
  }

  void _dedoDesceu(PointerDownEvent e, Size tamanho) {
    studioTocandoCartao.value = true;
    _dedos[e.pointer] = e.localPosition;
    setState(() {
      if (_dedos.length == 1) {
        final elemento = _elementoSobToque(e.localPosition, tamanho);
        if (elemento != null) {
          _elementoSelecionado = elemento.id;
          _blocoSelecionado = null;
          _arrastandoBloco = true;
        } else if (_dentroDoBloco(e.localPosition, tamanho, true)) {
          _blocoSelecionado = true;
          _elementoSelecionado = null;
          _arrastandoBloco = true;
        } else if (_dentroDoBloco(e.localPosition, tamanho, false)) {
          _blocoSelecionado = false;
          _elementoSelecionado = null;
          _arrastandoBloco = true;
        } else {
          _blocoSelecionado = null;
          _elementoSelecionado = null;
          _arrastandoBloco = false;
        }
      } else if (_dedos.length == 2) {
        final dedos = _dedos.values.toList();
        final meio = (dedos[0] + dedos[1]) / 2;
        if (_elementoSelecionado == null && _blocoSelecionado == null) {
          final elemento = _elementoSobToque(meio, tamanho);
          if (elemento != null) {
            _elementoSelecionado = elemento.id;
          } else {
            _blocoSelecionado =
                _dentroDoBloco(meio, tamanho, false) &&
                    !_dentroDoBloco(meio, tamanho, true)
                ? false
                : true;
          }
        }
        _arrastandoBloco = true;
        _pincaNoElemento = _elementoSelecionado != null;
        _escalaInicialElementoPinca = _elementoAtual?.escala ?? .55;
        _pincaNoTitulo = _blocoSelecionado ?? true;
        _escalaInicialPinca = _pincaNoTitulo ? _escalaTitulo : _escalaMensagem;
        _distanciaInicialPinca = (dedos[0] - dedos[1]).distance;
        _meioAnteriorPinca = meio;
      }
    });
  }

  void _moverBloco(Offset delta, Size tamanho) {
    final elemento = _elementoAtual;
    if (elemento != null) {
      _elementosMexidos = true;
      elemento.centro = Offset(
        (elemento.centro.dx + delta.dx / tamanho.width).clamp(.04, .96),
        (elemento.centro.dy + delta.dy / tamanho.height).clamp(.03, .97),
      );
      return;
    }
    Offset mover(Offset atual) => Offset(
      (atual.dx + delta.dx / tamanho.width).clamp(-.25, .25),
      (atual.dy + delta.dy / tamanho.height).clamp(-.65, .65),
    );
    if (_blocoSelecionado == true) {
      _deslocamentoTitulo = mover(_deslocamentoTitulo);
    } else if (_blocoSelecionado == false) {
      _deslocamentoMensagem = mover(_deslocamentoMensagem);
    }
  }

  void _dedoMoveu(PointerMoveEvent e, Size tamanho) {
    final anterior = _dedos[e.pointer];
    if (anterior == null || tamanho.width <= 0 || tamanho.height <= 0) {
      return;
    }
    _dedos[e.pointer] = e.localPosition;
    if (!_arrastandoBloco ||
        (_blocoSelecionado == null && _elementoSelecionado == null)) {
      return;
    }
    setState(() {
      if (_dedos.length == 1) {
        _moverBloco(e.localPosition - anterior, tamanho);
      } else if (_dedos.length >= 2) {
        final dedos = _dedos.values.toList();
        final meio = (dedos[0] + dedos[1]) / 2;
        _moverBloco(meio - _meioAnteriorPinca, tamanho);
        _meioAnteriorPinca = meio;
        if (_distanciaInicialPinca > 0) {
          final fator = (dedos[0] - dedos[1]).distance / _distanciaInicialPinca;
          if (_pincaNoElemento) {
            _elementosMexidos = true;
            _elementoAtual?.escala = (_escalaInicialElementoPinca * fator)
                .clamp(.25, 2.2);
          } else if (_pincaNoTitulo) {
            _escalaTitulo = (_escalaInicialPinca * fator).clamp(.55, 1.8);
          } else {
            _escalaMensagem = (_escalaInicialPinca * fator).clamp(.55, 1.7);
          }
        }
      }
    });
  }

  void _dedoSubiu(PointerEvent e) {
    _dedos.remove(e.pointer);
    if (_dedos.isEmpty) {
      _arrastandoBloco = false;
      studioTocandoCartao.value = false;
    } else if (_dedos.length == 1) {
      // Sobra um dedo: ele continua arrastando sem pulo, pois a
      // posição dele já está registrada.
      _arrastandoBloco =
          _blocoSelecionado != null || _elementoSelecionado != null;
    }
  }

  Widget _cartaoFixo() {
    return LayoutBuilder(
      builder: (context, limites) {
        final largura = math.min(limites.maxWidth, limites.maxHeight * 4 / 5);
        final tamanho = Size(largura, largura * 5 / 4);
        return Center(
          child: SizedBox(
            width: tamanho.width,
            height: tamanho.height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    key: _chaveCartao,
                    child: CartaoNatalArte(
                      modelo: _fundo.modelo ?? ModeloCartao.presepio,
                      fundo: _fundo,
                      textura: _textura,
                      intensidadeTextura: _intensidadeTextura,
                      elementos: _elementos,
                      faixaTexto: _faixaTexto,
                      titulo: _titulo.text,
                      mensagem: _mensagem.text,
                      assinatura: _assinatura.text,
                      fonteTitulo: _fonteTitulo,
                      fonteMensagem: _fonteMensagem,
                      corTexto: _cor,
                      moldura: _moldura,
                      alinhamento: _alinhamento,
                      escalaTitulo: _escalaTitulo,
                      escalaMensagem: _escalaMensagem,
                      deslocamentoTitulo: _deslocamentoTitulo,
                      deslocamentoMensagem: _deslocamentoMensagem,
                      alturaTitulo: _alturaTitulo,
                      alturaMensagem: _alturaMensagem,
                      sombraTexto: _sombraTexto,
                      chaveBlocoTitulo: _chaveBlocoTitulo,
                      chaveBlocoMensagem: _chaveBlocoMensagem,
                    ),
                  ),
                ),
                // Camada de arrastar por cima, fora da imagem final:
                // pega o gesto e mostra a alça do bloco de texto.
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) => _dedoDesceu(e, tamanho),
                    onPointerMove: (e) => _dedoMoveu(e, tamanho),
                    onPointerUp: _dedoSubiu,
                    onPointerCancel: _dedoSubiu,
                    child: Stack(
                      children: [
                        // Marcação só no bloco tocado; sem seleção
                        // a prévia fica limpa, igual ao cartão
                        // final.
                        if (_blocoSelecionado == true)
                          _AlcaTexto(
                            rotulo: 'Título',
                            topoFrac: _topoTitulo,
                            alturaFrac: _alturaTitulo,
                            deslocamentoX: _deslocamentoTitulo.dx,
                            margemFrac: margemSeguraCartao(_moldura),
                          ),
                        if (_blocoSelecionado == false)
                          _AlcaTexto(
                            rotulo: 'Texto',
                            topoFrac: _topoMensagem,
                            alturaFrac: _alturaMensagem,
                            deslocamentoX: _deslocamentoMensagem.dx,
                            margemFrac: margemSeguraCartao(_moldura),
                          ),
                        if (_elementoAtual != null)
                          _AlcaElemento(elemento: _elementoAtual!),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _barraFerramentas() {
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _ferramentas.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final (nome, icone) = _ferramentas[i];
          final ativa = i == _ferramenta;
          return GestureDetector(
            onTap: () => _irParaFerramenta(i),
            child: Container(
              width: 50,
              decoration: BoxDecoration(
                color: ativa
                    ? ShemaColors.dourado.withValues(alpha: .18)
                    : Colors.white.withValues(alpha: .05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: ativa
                      ? ShemaColors.dourado
                      : Colors.white.withValues(alpha: .16),
                  width: ativa ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icone,
                    size: 20,
                    color: ativa ? ShemaColors.douradoClaro : ShemaColors.areia,
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      nome,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: ativa ? FontWeight.w800 : FontWeight.w500,
                        color: ativa
                            ? ShemaColors.douradoClaro
                            : ShemaColors.areia,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _paginaFerramenta(Widget conteudo) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: conteudo,
    );
  }

  Widget _miniaturaCartao({
    required bool escolhido,
    required String nome,
    required Widget arte,
    required VoidCallback aoTocar,
  }) {
    return GestureDetector(
      onTap: aoTocar,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 62,
            height: 78,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: escolhido
                    ? ShemaColors.dourado
                    : Colors.white.withValues(alpha: .18),
                width: escolhido ? 2.4 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            // Arte recortada no raio concêntrico (12 menos a
            // borda): sem isso ela pintava sobre o anel diagonal
            // da borda e o canto ficava cortado (Cainã,
            // 2026-12-24).
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12 - (escolhido ? 2.4 : 1)),
              child: arte,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 84,
            child: Text(
              nome,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: escolhido ? FontWeight.w800 : FontWeight.w500,
                color: escolhido ? ShemaColors.douradoClaro : ShemaColors.areia,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Cartãozinho de prévia ISOLADA (pedido do Cainã em
  /// 24/12/2026): mostra só aquele elemento, sobre fundo
  /// escuro neutro — a prévia do cartão montado já fica fixa
  /// em cima, então aqui nada de cartão inteiro.
  static const _fundoCartaozinho = Color(0xFF0B0F1E);

  Widget _cartaozinhoIsolado(Widget elemento) {
    return ColoredBox(color: _fundoCartaozinho, child: elemento);
  }

  /// Textura sozinha: cartãozinho preto com a textura por cima.
  Widget _miniTextura(TexturaCartao t) {
    // A vinheta é escura: no cartãozinho ela entra sobre um
    // fundo médio, senão some no escuro e não dá para ver a
    // força dela.
    if (t == TexturaCartao.vinheta) {
      return ColoredBox(
        color: const Color(0xFF46587E),
        child: CustomPaint(painter: _PintorTextura(t, .95)),
      );
    }
    return _cartaozinhoIsolado(
      t == TexturaCartao.nenhuma
          ? const SizedBox.expand()
          : CustomPaint(painter: _PintorTextura(t, .95)),
    );
  }

  /// Moldura sozinha no cartãozinho escuro.
  Widget _miniMoldura(MolduraCartao m) {
    return _cartaozinhoIsolado(
      m == MolduraCartao.nenhuma
          ? const SizedBox.expand()
          : CustomPaint(painter: _PintorMoldura(m)),
    );
  }

  /// Elemento sozinho, grande, no meio do cartãozinho.
  Widget _miniElemento(OrnamentoCartao o) {
    return _cartaozinhoIsolado(
      o == OrnamentoCartao.nenhum
          ? const SizedBox.expand()
          : CustomPaint(painter: _PintorOrnamento.isolado(o)),
    );
  }

  /// Fonte: só o texto de amostra, no meio do cartãozinho,
  /// naquela fonte.
  Widget _miniFonte(FonteCartao fonte, String texto, {required bool titulo}) {
    return _cartaozinhoIsolado(
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 52,
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: fonte.familia,
                  fontSize:
                      (titulo ? 15 : 13.5) *
                      (titulo ? fonte.escalaTitulo : fonte.escalaMensagem),
                  letterSpacing: titulo ? fonte.espacamentoTitulo * .5 : 0,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: const Color(0xFFFFF3DC),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _paginaEstilos() {
    return _paginaFerramenta(
      Wrap(
        spacing: 8,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: [
          for (final estilo in estilosProntosNatal)
            _miniaturaCartao(
              escolhido: estilo.nome == _estiloNome,
              nome: estilo.nome,
              aoTocar: () => _aplicarEstilo(estilo),
              arte: CartaoNatalArte(
                modelo: estilo.fundo.modelo ?? ModeloCartao.presepio,
                fundo: estilo.fundo,
                textura: estilo.textura,
                titulo: 'Feliz Natal!',
                mensagem: '',
                assinatura: '',
                fonteTitulo: fonteCartaoPorNome(estilo.fonteTitulo),
                fonteMensagem: fonteCartaoPorNome(estilo.fonteMensagem),
                corTexto: estilo.corTexto,
                ornamento: estilo.ornamento,
                moldura: estilo.moldura,
                posicaoElemento: estilo.posicao,
                faixaTexto: estilo.faixa,
                compacto: true,
              ),
            ),
        ],
      ),
    );
  }

  Widget _paginaFundo() {
    return _paginaFerramenta(
      Wrap(
        spacing: 8,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: [
          for (final fundo in FundoCartao.values)
            _miniaturaCartao(
              escolhido: fundo == _fundo,
              nome: fundo.nome,
              aoTocar: () => setState(() {
                _trocarFundoPreservandoTexto(fundo);
                _estiloNome = null;
              }),
              arte: CartaoNatalArte(
                modelo: fundo.modelo ?? ModeloCartao.presepio,
                fundo: fundo,
                titulo: '',
                mensagem: '',
                assinatura: '',
                fonteTitulo: _fonteTitulo,
                fonteMensagem: _fonteMensagem,
                corTexto: fundo.corTextoPadrao,
                compacto: true,
              ),
            ),
        ],
      ),
    );
  }

  Widget _paginaTextura() {
    return _paginaFerramenta(
      Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              for (final t in TexturaCartao.values)
                _miniaturaCartao(
                  escolhido: _textura == t,
                  nome: t.nome,
                  aoTocar: () => setState(() {
                    _textura = t;
                    _estiloNome = null;
                  }),
                  arte: _miniTextura(t),
                ),
            ],
          ),
          Row(
            children: [
              const Icon(
                Icons.opacity_rounded,
                size: 18,
                color: ShemaColors.areia,
              ),
              Expanded(
                child: Slider(
                  value: _intensidadeTextura,
                  min: .15,
                  max: 1,
                  divisions: 17,
                  activeColor: ShemaColors.dourado,
                  onChanged: (v) => setState(() => _intensidadeTextura = v),
                ),
              ),
              const Icon(
                Icons.opacity_rounded,
                size: 28,
                color: ShemaColors.areia,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _paginaMoldura() {
    return _paginaFerramenta(
      Wrap(
        spacing: 8,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        children: [
          for (final m in MolduraCartao.values)
            _miniaturaCartao(
              escolhido: _moldura == m,
              nome: m.nome,
              aoTocar: () => setState(() {
                _moldura = m;
                _estiloNome = null;
              }),
              arte: _miniMoldura(m),
            ),
        ],
      ),
    );
  }

  Widget _paginaElementos() {
    final atual = _elementoAtual;
    return _paginaFerramenta(
      Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              for (final o in OrnamentoCartao.values)
                _miniaturaCartao(
                  escolhido: atual?.ornamento == o,
                  nome: o.nome,
                  aoTocar: () => _adicionarElemento(o),
                  arte: _miniElemento(o),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Duplicar'),
                onPressed: atual == null ? null : _duplicarElementoSelecionado,
              ),
              ActionChip(
                avatar: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Remover'),
                onPressed: atual == null ? null : _removerElementoSelecionado,
              ),
            ],
          ),
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: 18,
                color: ShemaColors.areia,
              ),
              Expanded(
                child: Slider(
                  value: (atual?.escala ?? .55).clamp(.25, 2.2),
                  min: .25,
                  max: 2.2,
                  divisions: 39,
                  activeColor: ShemaColors.dourado,
                  onChanged: atual == null
                      ? null
                      : (v) => setState(() {
                          _elementosMexidos = true;
                          atual.escala = v;
                        }),
                ),
              ),
              const Icon(
                Icons.star_rounded,
                size: 30,
                color: ShemaColors.areia,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sliderTamanho({
    required String rotulo,
    required double valor,
    required double maximo,
    required ValueChanged<double> aoMudar,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 132,
          child: Text(
            rotulo,
            style: const TextStyle(fontSize: 13, color: ShemaColors.areia),
          ),
        ),
        const Icon(
          Icons.text_fields_rounded,
          size: 18,
          color: ShemaColors.areia,
        ),
        Expanded(
          child: Slider(
            value: valor,
            min: .55,
            max: maximo,
            divisions: 25,
            activeColor: ShemaColors.dourado,
            onChanged: aoMudar,
          ),
        ),
        const Icon(
          Icons.text_fields_rounded,
          size: 28,
          color: ShemaColors.areia,
        ),
      ],
    );
  }

  Widget _controlesTexto() {
    return Column(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('Faixa de leitura'),
              selected: _faixaTexto,
              onSelected: (v) => setState(() => _faixaTexto = v),
            ),
            ChoiceChip(
              label: const Text('Centralizado'),
              selected: _alinhamento == TextAlign.center,
              onSelected: (_) =>
                  setState(() => _alinhamento = TextAlign.center),
            ),
            ChoiceChip(
              label: const Text('À esquerda'),
              selected: _alinhamento == TextAlign.left,
              onSelected: (_) => setState(() => _alinhamento = TextAlign.left),
            ),
            ActionChip(
              avatar: const Icon(Icons.restart_alt_rounded, size: 18),
              label: const Text('Voltar texto ao lugar'),
              onPressed: () => setState(_voltarTextoAoLugar),
            ),
          ],
        ),
        _sliderTamanho(
          rotulo: 'Tamanho do título',
          valor: _escalaTitulo,
          maximo: 1.8,
          aoMudar: (v) => setState(() => _escalaTitulo = v),
        ),
        _sliderTamanho(
          rotulo: 'Tamanho da mensagem',
          valor: _escalaMensagem,
          maximo: 1.7,
          aoMudar: (v) => setState(() => _escalaMensagem = v),
        ),
        Row(
          children: [
            const SizedBox(
              width: 132,
              child: Text(
                'Sombra do texto',
                style: TextStyle(fontSize: 13, color: ShemaColors.areia),
              ),
            ),
            const Icon(
              Icons.wb_sunny_rounded,
              size: 18,
              color: ShemaColors.areia,
            ),
            Expanded(
              child: Slider(
                value: _sombraTexto,
                min: 0,
                max: 1,
                divisions: 20,
                activeColor: ShemaColors.dourado,
                onChanged: (v) => setState(() => _sombraTexto = v),
              ),
            ),
            const Icon(
              Icons.nightlight_round,
              size: 24,
              color: ShemaColors.areia,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final cor in _coresTexto)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _corTexto = cor),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: cor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _cor == cor
                            ? ShemaColors.dourado
                            : Colors.white.withValues(alpha: .25),
                        width: _cor == cor ? 2.6 : 1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _paginaTexto() {
    return _paginaFerramenta(
      Column(
        children: [
          _CampoCartao(
            controlador: _titulo,
            rotulo: 'Título',
            aoMudar: () => setState(() {}),
          ),
          const SizedBox(height: 10),
          _CampoCartao(
            controlador: _mensagem,
            rotulo: 'Mensagem',
            linhas: 3,
            aoMudar: () => setState(() {}),
          ),
          const SizedBox(height: 10),
          _CampoCartao(
            controlador: _assinatura,
            rotulo: 'Assinatura',
            aoMudar: () => setState(() {}),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < mensagensNatal.length; i++)
                ChoiceChip(
                  label: Text('Mensagem ${i + 1}'),
                  selected: _mensagem.text == mensagensNatal[i],
                  onSelected: (_) =>
                      setState(() => _mensagem.text = mensagensNatal[i]),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _controlesTexto(),
        ],
      ),
    );
  }

  Widget _seletorFontesCartao({
    required FonteCartao escolhida,
    required ValueChanged<FonteCartao> aoEscolher,
    required String textoAmostra,
    required bool titulo,
  }) {
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: fontesCartao.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final fonte = fontesCartao[i];
          return _miniaturaCartao(
            escolhido: fonte.nome == escolhida.nome,
            nome: fonte.nome,
            aoTocar: () => aoEscolher(fonte),
            arte: _miniFonte(fonte, textoAmostra, titulo: titulo),
          );
        },
      ),
    );
  }

  Widget _paginaFontes() {
    return _paginaFerramenta(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RotuloStudio('Fonte do título'),
          _seletorFontesCartao(
            escolhida: _fonteTitulo,
            aoEscolher: (f) => setState(() => _fonteTitulo = f),
            textoAmostra: _titulo.text.trim().isEmpty
                ? 'Feliz Natal!'
                : _titulo.text,
            titulo: true,
          ),
          const SizedBox(height: 14),
          _RotuloStudio('Fonte da mensagem'),
          _seletorFontesCartao(
            escolhida: _fonteMensagem,
            aoEscolher: (f) => setState(() => _fonteMensagem = f),
            textoAmostra: 'Paz e alegria',
            titulo: false,
          ),
          const SizedBox(height: 14),
          _controlesTexto(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mede o bloco de texto depois de desenhar, para limitar o
    // arrasto e a alça à área segura sem cortar nada.
    WidgetsBinding.instance.addPostFrameCallback((_) => _medirTexto());
    final alturaTeclado = MediaQuery.viewInsetsOf(context).bottom;
    final conteudo = SafeArea(
      // Embutido na casca, o respiro do topo já vem da casca
      // (padding do MediaQuery) e embaixo é preciso parar acima
      // da barra inferior flutuante.
      bottom: !widget.embutido,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                if (widget.embutido)
                  const SizedBox(width: 48)
                else
                  _BotaoVidro(
                    icone: Icons.arrow_back_rounded,
                    rotulo: 'Voltar',
                    aoTocar: () => Navigator.of(context).pop(),
                  ),
                Expanded(
                  child: Text(
                    'Cartão de ${widget.tema.nome}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'ShemaSerif',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: ShemaColors.marfim,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          // O cartão fica fixo e sempre visível enquanto edita.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
              child: _cartaoFixo(),
            ),
          ),
          _barraFerramentas(),
          SizedBox(
            height: alturaTeclado > 0
                ? 190
                : widget.embutido
                ? 204
                : 232,
            child: PageView(
              controller: _paginasFerramentas,
              onPageChanged: (i) => setState(() => _ferramenta = i),
              children: [
                _paginaEstilos(),
                _paginaFundo(),
                _paginaTextura(),
                _paginaMoldura(),
                _paginaElementos(),
                _paginaTexto(),
                _paginaFontes(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _ocupado ? null : _compartilhar,
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Compartilhar'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      textStyle: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _ocupado ? null : _salvar,
                    icon: const Icon(Icons.download_rounded),
                    label: const Text('Salvar'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      foregroundColor: ShemaColors.douradoClaro,
                      side: BorderSide(
                        color: ShemaColors.dourado.withValues(alpha: .6),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.embutido)
            // Para acima da barra inferior flutuante, somando o
            // inset real do aparelho.
            SizedBox(
              height:
                  folgaBarraInferior + 6 + MediaQuery.paddingOf(context).bottom,
            ),
        ],
      ),
    );
    if (widget.embutido) return conteudo;
    return Scaffold(body: FundoShema(child: conteudo));
  }
}

/// Margem segura do texto dentro do cartão, em fração da largura,
/// conforme a moldura: o texto nunca fica sob a moldura.
double margemSeguraCartao(MolduraCartao moldura) => switch (moldura) {
  MolduraCartao.nenhuma => .06,
  MolduraCartao.ornamentada || MolduraCartao.azevinho => .095,
  MolduraCartao.arco => .10,
  _ => .075,
};

/// Topo do bloco de texto já limitado à área segura: nem acima da
/// moldura, nem com a base cortada embaixo.
double topoTextoSeguroCartao(
  double topoPadrao,
  double deslocamentoY,
  MolduraCartao moldura,
  double alturaTexto,
) {
  final margem = margemSeguraCartao(moldura) * .8;
  final maximo = math.max(margem, 1 - margem - alturaTexto);
  return (topoPadrao + deslocamentoY).clamp(margem, maximo);
}

/// Alça do bloco de texto sobre o cartão (só no editor, fora da
/// imagem final): mostra onde o texto está e que dá para arrastar.
class _AlcaTexto extends StatelessWidget {
  const _AlcaTexto({
    required this.rotulo,
    required this.topoFrac,
    required this.alturaFrac,
    required this.deslocamentoX,
    required this.margemFrac,
  });
  final String rotulo;
  final double topoFrac;
  final double alturaFrac;
  final double deslocamentoX;
  final double margemFrac;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final l = limites.maxWidth;
        final a = limites.maxHeight;
        final margem = math.max(34 * l / 400, margemFrac * l);
        final esquerda = math.max(margem, margem + deslocamentoX * l);
        final direita = math.max(margem, margem - deslocamentoX * l);
        return Stack(
          children: [
            Positioned(
              left: esquerda - 8,
              right: direita - 8,
              top: topoFrac * a - 8,
              height: alturaFrac * a + 16,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: ShemaColors.dourado.withValues(alpha: .4),
                    width: 1.4,
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 10,
                      top: -11,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: .5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          rotulo,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: ShemaColors.douradoClaro,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: .45),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.open_with_rounded,
                          size: 15,
                          color: ShemaColors.douradoClaro,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Marcação do elemento solto selecionado (só no editor, fora
/// da imagem final): borda, nome e alça de arrastar.
class _AlcaElemento extends StatelessWidget {
  const _AlcaElemento({required this.elemento});
  final ElementoSoltoCartao elemento;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final l = limites.maxWidth;
        final a = limites.maxHeight;
        final lado = math.max(44.0, .42 * elemento.escala * l);
        final esquerda = math.min(
          math.max(0.0, elemento.centro.dx * l - lado / 2),
          math.max(0.0, l - lado),
        );
        final topo = math.min(
          math.max(0.0, elemento.centro.dy * a - lado / 2),
          math.max(0.0, a - lado),
        );
        return Stack(
          children: [
            Positioned(
              key: const Key('alca-elemento'),
              left: esquerda,
              top: topo,
              width: lado,
              height: lado,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: ShemaColors.dourado.withValues(alpha: .55),
                    width: 1.6,
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 6,
                      top: -11,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: .5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          elemento.ornamento.nome,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: ShemaColors.douradoClaro,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: .45),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.open_with_rounded,
                          size: 15,
                          color: ShemaColors.douradoClaro,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RotuloStudio extends StatelessWidget {
  const _RotuloStudio(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'ShemaSerif',
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: ShemaColors.douradoClaro,
        ),
      ),
    );
  }
}

class _BotaoVidro extends StatelessWidget {
  const _BotaoVidro({
    required this.icone,
    required this.rotulo,
    required this.aoTocar,
  });
  final IconData icone;
  final String rotulo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: rotulo,
      child: GestureDetector(
        onTap: aoTocar,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .08),
            shape: BoxShape.circle,
          ),
          child: Icon(icone, color: ShemaColors.marfim),
        ),
      ),
    );
  }
}

class _CampoCartao extends StatelessWidget {
  const _CampoCartao({
    required this.controlador,
    required this.rotulo,
    required this.aoMudar,
    this.linhas = 1,
  });
  final TextEditingController controlador;
  final String rotulo;
  final VoidCallback aoMudar;
  final int linhas;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controlador,
      maxLines: linhas,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 16, color: ShemaColors.marfim),
      decoration: InputDecoration(labelText: rotulo),
      onChanged: (_) => aoMudar(),
    );
  }
}

/// A arte do cartão em si: fundo vetorial do modelo + textos.
/// Escala tudo pela largura, para a prévia e o PNG saírem iguais.
class CartaoNatalArte extends StatelessWidget {
  const CartaoNatalArte({
    super.key,
    required this.modelo,
    required this.titulo,
    required this.mensagem,
    required this.assinatura,
    this.fonteTitulo = const FonteCartao('Clássica', 'ShemaSerif'),
    this.fonteMensagem = const FonteCartao('Clássica', 'ShemaSerif'),
    required this.corTexto,
    this.compacto = false,
    this.ornamento = OrnamentoCartao.nenhum,
    this.moldura = MolduraCartao.nenhuma,
    this.alinhamento = TextAlign.center,
    this.escalaTitulo = 1,
    this.escalaMensagem = 1,
    this.fundo,
    this.textura = TexturaCartao.nenhuma,
    this.intensidadeTextura = .7,
    this.posicaoElemento = PosicaoElemento.cantos,
    this.escalaElemento = 1,
    this.elementos = const [],
    this.faixaTexto = false,
    this.deslocamentoTitulo = Offset.zero,
    this.deslocamentoMensagem = Offset.zero,
    this.alturaTitulo = .12,
    this.alturaMensagem = .24,
    this.sombraTexto = .5,
    this.chaveBlocoTitulo,
    this.chaveBlocoMensagem,
  });

  final ModeloCartao modelo;
  final String titulo;
  final String mensagem;
  final String assinatura;
  final FonteCartao fonteTitulo;
  final FonteCartao fonteMensagem;
  final Color corTexto;

  /// Miniatura/galeria: só arte e título, sem mensagem.
  final bool compacto;
  final OrnamentoCartao ornamento;
  final MolduraCartao moldura;
  final TextAlign alinhamento;
  final double escalaTitulo;
  final double escalaMensagem;
  final FundoCartao? fundo;
  final TexturaCartao textura;
  final double intensidadeTextura;
  final PosicaoElemento posicaoElemento;
  final double escalaElemento;

  /// Elementos soltos do cartão (vários, livres). Sem lista,
  /// vale o ornamento único antigo (miniaturas de estilo).
  final List<ElementoSoltoCartao> elementos;
  final bool faixaTexto;

  /// Deslocamentos dos blocos separados de título e mensagem
  /// (fração do cartão), limitados à área segura da moldura.
  final Offset deslocamentoTitulo;
  final Offset deslocamentoMensagem;

  /// Alturas medidas dos blocos (fração), para não cortar.
  final double alturaTitulo;
  final double alturaMensagem;

  /// Sombra por baixo do texto: 0 = nenhuma, 1 = bem escura.
  final double sombraTexto;
  final GlobalKey? chaveBlocoTitulo;
  final GlobalKey? chaveBlocoMensagem;

  double get topoTexto => fundo?.topoTexto ?? modelo.topoTexto;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final l = limites.maxWidth;
        final a = limites.maxHeight;
        final u = l / 400;
        final margem = math.max(34 * u, margemSeguraCartao(moldura) * l);
        final margemY = margemSeguraCartao(moldura) * .8 * a;
        final topoBase = compacto && topoTexto > .42 ? .42 : topoTexto;
        final topoTitulo = topoTextoSeguroCartao(
          topoBase,
          compacto ? 0 : deslocamentoTitulo.dy,
          moldura,
          compacto ? .2 : alturaTitulo,
        );
        final topoMensagem = topoTextoSeguroCartao(
          topoBase + alturaTitulo + .018,
          deslocamentoMensagem.dy,
          moldura,
          alturaMensagem,
        );
        final temTitulo = titulo.trim().isNotEmpty;
        final temMensagem =
            !compacto &&
            (mensagem.trim().isNotEmpty || assinatura.trim().isNotEmpty);
        final sombras = sombraTexto <= .01
            ? null
            : [
                Shadow(
                  color: Colors.black.withValues(
                    alpha: (.95 * sombraTexto).clamp(0, 1),
                  ),
                  blurRadius: (4 + 14 * sombraTexto) * u,
                  offset: Offset(0, 3 * sombraTexto * u),
                ),
              ];

        Widget bloco({
          required double topo,
          required Offset deslocamento,
          required GlobalKey? chave,
          required Widget conteudo,
        }) {
          final esquerda = math.max(
            margem,
            margem + (compacto ? 0 : deslocamento.dx) * l,
          );
          final direita = math.max(
            margem,
            margem - (compacto ? 0 : deslocamento.dx) * l,
          );
          return Positioned(
            left: esquerda,
            right: direita,
            top: topo * a,
            bottom: margemY,
            child: Align(
              alignment: alinhamento == TextAlign.left
                  ? Alignment.topLeft
                  : Alignment.topCenter,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: alinhamento == TextAlign.left
                    ? Alignment.topLeft
                    : Alignment.topCenter,
                child: SizedBox(
                  width: l - esquerda - direita,
                  child: KeyedSubtree(key: chave, child: conteudo),
                ),
              ),
            ),
          );
        }

        final topoFaixa = math.min(
          temTitulo ? topoTitulo : 1,
          temMensagem ? topoMensagem : 1,
        );
        final baseFaixa = math.max(
          temTitulo ? topoTitulo + alturaTitulo : 0,
          temMensagem ? topoMensagem + alturaMensagem : 0,
        );
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (fundo?.asset != null)
                _ImagemFundoCartao(fundo!.asset!)
              else
                CustomPaint(painter: _PintorCartao(modelo)),
              if (textura != TexturaCartao.nenhuma)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PintorTextura(textura, intensidadeTextura),
                  ),
                ),
              if (moldura != MolduraCartao.nenhuma)
                Positioned.fill(
                  child: CustomPaint(painter: _PintorMoldura(moldura)),
                ),
              // Elementos soltos: acima de fundo/textura/moldura,
              // sempre abaixo da faixa e do texto.
              for (final elemento in elementos)
                Positioned.fill(
                  child: CustomPaint(painter: _PintorElementoSolto(elemento)),
                ),
              if (elementos.isEmpty && ornamento != OrnamentoCartao.nenhum)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PintorElementoSolto(
                      ElementoSoltoCartao(
                        id: -1,
                        ornamento: ornamento,
                        centro: switch (posicaoElemento) {
                          PosicaoElemento.cantos => const Offset(.84, .12),
                          PosicaoElemento.topo => const Offset(.5, .14),
                          PosicaoElemento.base => const Offset(.5, .88),
                        },
                        escala:
                            escalaInicialElemento(ornamento) * escalaElemento,
                      ),
                    ),
                  ),
                ),
              if (faixaTexto && (temTitulo || temMensagem))
                Positioned(
                  left: 0,
                  right: 0,
                  top: math.max(0, a * (topoFaixa - .06)),
                  bottom: math.max(0, a * (1 - baseFaixa - .06)),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: .55),
                          Colors.black.withValues(alpha: .62),
                          Colors.transparent,
                        ],
                        stops: const [0, .2, .8, 1],
                      ),
                    ),
                  ),
                ),
              if (temTitulo)
                bloco(
                  topo: topoTitulo,
                  deslocamento: deslocamentoTitulo,
                  chave: chaveBlocoTitulo,
                  conteudo: Text(
                    titulo.trim(),
                    textAlign: alinhamento,
                    style: TextStyle(
                      fontFamily: fonteTitulo.familia,
                      fontSize:
                          (compacto ? 44 : 43) *
                          u *
                          escalaTitulo *
                          fonteTitulo.escalaTitulo,
                      letterSpacing: fonteTitulo.espacamentoTitulo * u,
                      fontWeight: FontWeight.w700,
                      height: 1.12,
                      color: corTexto,
                      shadows: sombras,
                    ),
                  ),
                ),
              if (temMensagem)
                bloco(
                  topo: topoMensagem,
                  deslocamento: deslocamentoMensagem,
                  chave: chaveBlocoMensagem,
                  conteudo: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: alinhamento == TextAlign.left
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      if (mensagem.trim().isNotEmpty)
                        Text(
                          mensagem.trim(),
                          textAlign: alinhamento,
                          style: TextStyle(
                            fontFamily: fonteMensagem.familia,
                            fontSize:
                                17.5 *
                                u *
                                escalaMensagem *
                                fonteMensagem.escalaMensagem,
                            height: 1.42,
                            color: corTexto.withValues(alpha: .94),
                            shadows: sombras,
                          ),
                        ),
                      if (assinatura.trim().isNotEmpty) ...[
                        SizedBox(height: 14 * u),
                        Text(
                          assinatura.trim(),
                          textAlign: alinhamento,
                          style: TextStyle(
                            fontFamily: fonteMensagem.familia,
                            fontSize:
                                18 *
                                u *
                                escalaMensagem *
                                fonteMensagem.escalaMensagem,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w700,
                            color: corTexto,
                            shadows: sombras,
                          ),
                        ),
                      ],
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

/// Fundo gerado embutido em base64 (assets/studio_b64/), mesmo
/// padrão dos santos: decodifica com cache e pré-carrega.
class _ImagemFundoCartao extends StatelessWidget {
  const _ImagemFundoCartao(this.caminho);
  final String caminho;
  static final _cache = <String, Future<Uint8List>>{};
  static Future<Uint8List> _bytes(String caminho) =>
      _cache.putIfAbsent(caminho, () async {
        try {
          final b64 = await rootBundle.loadString(caminho);
          return base64Decode(b64.replaceAll(RegExp(r'\s'), ''));
        } catch (_) {
          _cache.remove(caminho);
          rethrow;
        }
      });

  static Future<void> precarregar(BuildContext context, String caminho) async {
    try {
      await _bytes(caminho);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _bytes(caminho),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const ColoredBox(color: Color(0xFF101A3A));
        }
        return Image.memory(
          snapshot.data!,
          fit: BoxFit.cover,
          cacheWidth: 900,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF101A3A)),
        );
      },
    );
  }
}

/// Caminho de uma estrela de verdade, com cinco pontas
/// (pontas externas e vales internos alternados).
Path caminhoEstrelaCartao(Offset centro, double raio, {double giro = -1.5708}) {
  final caminho = Path();
  for (var i = 0; i < 10; i++) {
    final r = i.isEven ? raio : raio * .45;
    final angulo = giro + i * math.pi / 5;
    final ponto = centro + Offset(math.cos(angulo) * r, math.sin(angulo) * r);
    if (i == 0) {
      caminho.moveTo(ponto.dx, ponto.dy);
    } else {
      caminho.lineTo(ponto.dx, ponto.dy);
    }
  }
  return caminho..close();
}

/// Quão escura a vinheta fica na borda, conforme a intensidade
/// escolhida: no máximo é uma vinheta forte e bem visível
/// (antes parava em .55 e ficava fraca — Cainã, 2026-12-24).
double alfaVinhetaCartao(double intensidade) =>
    (.92 * intensidade).clamp(0, .92);

/// Texturas por cima do fundo: neve, brilho, estrelas, papel,
/// vinheta e luz suave, com intensidade.
class _PintorTextura extends CustomPainter {
  const _PintorTextura(this.textura, this.intensidade);
  final TexturaCartao textura;
  final double intensidade;

  @override
  void paint(Canvas c, Size s) {
    final rnd = math.Random(42);
    switch (textura) {
      case TexturaCartao.nenhuma:
        break;
      case TexturaCartao.neve:
        for (var i = 0; i < 190; i++) {
          final r = s.width * (.0018 + rnd.nextDouble() * .006);
          c.drawCircle(
            Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height),
            r,
            Paint()
              ..color = Colors.white.withValues(
                alpha: (.25 + rnd.nextDouble() * .65) * intensidade,
              ),
          );
        }
      case TexturaCartao.brilho:
        for (var i = 0; i < 130; i++) {
          final centro = Offset(
            rnd.nextDouble() * s.width,
            rnd.nextDouble() * s.height,
          );
          final r = s.width * (.0025 + rnd.nextDouble() * .007);
          c.drawCircle(
            centro,
            r * 2.4,
            Paint()
              ..shader = RadialGradient(
                colors: [
                  const Color(0xFFFFD98A).withValues(alpha: .34 * intensidade),
                  const Color(0xFFFFD98A).withValues(alpha: 0),
                ],
              ).createShader(Rect.fromCircle(center: centro, radius: r * 2.4)),
          );
          c.drawCircle(
            centro,
            r * .45,
            Paint()
              ..color = const Color(0xFFFFE9A8)
                  .withValues(alpha: .9 * intensidade),
          );
        }
      case TexturaCartao.estrelas:
        // Estrelas de verdade, com pontas (não bolinhas),
        // variando tamanho, giro e brilho; as maiores ganham
        // um halo suave atrás.
        for (var i = 0; i < 110; i++) {
          final centro = Offset(
            rnd.nextDouble() * s.width,
            rnd.nextDouble() * s.height * .85,
          );
          final raio = s.width * (.006 + rnd.nextDouble() * .013);
          final alfa = (.35 + rnd.nextDouble() * .65) * intensidade;
          if (raio > s.width * .012) {
            c.drawCircle(
              centro,
              raio * 1.9,
              Paint()
                ..shader =
                    RadialGradient(
                      colors: [
                        const Color(0xFFFFE9A8).withValues(alpha: .30 * alfa),
                        const Color(0xFFFFE9A8).withValues(alpha: 0),
                      ],
                    ).createShader(
                      Rect.fromCircle(center: centro, radius: raio * 1.9),
                    ),
            );
          }
          c.drawPath(
            caminhoEstrelaCartao(
              centro,
              raio,
              giro: -1.5708 + (rnd.nextDouble() - .5) * .7,
            ),
            Paint()
              ..color = (i % 4 == 0 ? const Color(0xFFFFE9A8) : Colors.white)
                  .withValues(alpha: alfa.clamp(0, 1)),
          );
        }
      case TexturaCartao.pergaminho:
        for (var i = 0; i < 900; i++) {
          c.drawCircle(
            Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height),
            s.width * .0016,
            Paint()
              ..color = const Color(0xFF8A6A3A)
                  .withValues(alpha: .16 * intensidade),
          );
        }
        c.drawRect(
          Offset.zero & s,
          Paint()
            ..shader = RadialGradient(
              radius: 1,
              colors: [
                Colors.transparent,
                const Color(0xFF8A6A3A).withValues(alpha: .28 * intensidade),
              ],
            ).createShader(Offset.zero & s),
        );
      case TexturaCartao.vinheta:
        // Vinheta de verdade no máximo do slider: borda bem
        // escura e o escuro avançando mais para o centro
        // conforme a intensidade sobe.
        c.drawRect(
          Offset.zero & s,
          Paint()
            ..shader = RadialGradient(
              radius: .88,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: alfaVinhetaCartao(intensidade)),
              ],
              stops: [.62 - .34 * intensidade.clamp(0, 1), 1],
            ).createShader(Offset.zero & s),
        );
      case TexturaCartao.luz:
        c.drawRect(
          Offset.zero & s,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(0, -.35),
              radius: .9,
              colors: [
                const Color(0xFFFFD98A).withValues(alpha: .38 * intensidade),
                Colors.transparent,
              ],
            ).createShader(Offset.zero & s),
        );
    }
  }

  @override
  bool shouldRepaint(_PintorTextura old) =>
      old.textura != textura || old.intensidade != intensidade;
}

class _PintorCartao extends CustomPainter {
  const _PintorCartao(this.modelo);
  final ModeloCartao modelo;

  @override
  void paint(Canvas canvas, Size size) {
    switch (modelo) {
      case ModeloCartao.presepio:
        _presepio(canvas, size);
      case ModeloCartao.estrela:
        _estrela(canvas, size);
      case ModeloCartao.dourado:
        _dourado(canvas, size);
      case ModeloCartao.verde:
        _verde(canvas, size);
      case ModeloCartao.caverna:
        _caverna(canvas, size);
      case ModeloCartao.festa:
        _festa(canvas, size);
    }
  }

  @override
  bool shouldRepaint(_PintorCartao old) => old.modelo != modelo;

  // ---------- peças comuns ----------

  void _fundo(Canvas c, Size s, List<Color> cores) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: cores,
        ).createShader(Offset.zero & s),
    );
    // Vinheta suave: luz no centro, bordas mais fundas.
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = RadialGradient(
          radius: .95,
          colors: [
            Colors.white.withValues(alpha: .06),
            Colors.transparent,
            Colors.black.withValues(alpha: .22),
          ],
          stops: const [0, .55, 1],
        ).createShader(Offset.zero & s),
    );
  }

  void _estrelas(Canvas c, Size s, int n, double alfa) {
    final rnd = math.Random(7);
    final p = Paint()..color = Colors.white.withValues(alpha: alfa);
    for (var i = 0; i < n; i++) {
      final x = rnd.nextDouble() * s.width;
      final y = rnd.nextDouble() * s.height * .62;
      c.drawCircle(
        Offset(x, y),
        s.width * (.0016 + rnd.nextDouble() * .0034),
        p,
      );
    }
  }

  void _neve(Canvas c, Size s, int n) {
    final rnd = math.Random(25);
    final p = Paint()..color = Colors.white.withValues(alpha: .75);
    for (var i = 0; i < n; i++) {
      c.drawCircle(
        Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height),
        s.width * (.002 + rnd.nextDouble() * .005),
        p,
      );
    }
  }

  /// Estrela de Belém: núcleo brilhante, raios e cauda longa.
  void _estrelaBelem(Canvas c, Offset centro, double r, {bool cauda = true}) {
    final brilho = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFE9A8).withValues(alpha: .85),
          const Color(0xFFFFE9A8).withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: centro, radius: r * 3.4));
    c.drawCircle(centro, r * 3.4, brilho);
    if (cauda) {
      final caudaPath = Path()
        ..moveTo(centro.dx, centro.dy)
        ..lineTo(centro.dx - r * .22, centro.dy + r * 5.2)
        ..lineTo(centro.dx + r * .22, centro.dy + r * 5.2)
        ..close();
      c.drawPath(
        caudaPath,
        Paint()
          ..shader =
              LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFFFE9A8).withValues(alpha: .75),
                  const Color(0xFFFFE9A8).withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromLTWH(centro.dx - r, centro.dy, r * 2, r * 5.2),
              ),
      );
    }
    final raio = Paint()..color = const Color(0xFFFFF3C4);
    for (final (dx, dy, comp) in [
      (0.0, -1.0, 2.1),
      (0.0, 1.0, 1.5),
      (-1.0, 0.0, 1.5),
      (1.0, 0.0, 1.5),
      (-.7, -.7, 1.0),
      (.7, -.7, 1.0),
      (-.7, .7, .8),
      (.7, .7, .8),
    ]) {
      final ponta = Offset(
        centro.dx + dx * r * comp,
        centro.dy + dy * r * comp,
      );
      final perp = Offset(-dy, dx) * r * .16;
      c.drawPath(
        Path()
          ..moveTo(centro.dx + perp.dx, centro.dy + perp.dy)
          ..lineTo(ponta.dx, ponta.dy)
          ..lineTo(centro.dx - perp.dx, centro.dy - perp.dy)
          ..close(),
        raio,
      );
    }
    c.drawCircle(centro, r * .42, Paint()..color = Colors.white);
  }

  void _colina(Canvas c, Size s, double altura, Color cor, double onda) {
    final p = Path()..moveTo(0, s.height);
    p.lineTo(0, s.height - altura);
    p.quadraticBezierTo(
      s.width * .3,
      s.height - altura - onda,
      s.width * .55,
      s.height - altura + onda * .4,
    );
    p.quadraticBezierTo(
      s.width * .8,
      s.height - altura + onda,
      s.width,
      s.height - altura - onda * .3,
    );
    p.lineTo(s.width, s.height);
    p.close();
    c.drawPath(p, Paint()..color = cor);
  }

  // ---------- modelos ----------

  void _presepio(Canvas c, Size s) {
    _fundo(c, s, const [
      Color(0xFF101A3A),
      Color(0xFF27356B),
      Color(0xFF4A3A63),
    ]);
    _estrelas(c, s, 90, .8);
    _estrelaBelem(c, Offset(s.width * .5, s.height * .13), s.width * .045);
    _colina(c, s, s.height * .30, const Color(0xFF1B2347), s.height * .03);
    _colina(c, s, s.height * .20, const Color(0xFF121831), s.height * .025);

    // Estábulo em silhueta com a luz da manjedoura.
    final cx = s.width * .5;
    final baseY = s.height * .52;
    final largura = s.width * .52;
    final altura = s.height * .20;
    final madeira = Paint()..color = const Color(0xFF0A0D20);
    // Telhado.
    c.drawPath(
      Path()
        ..moveTo(cx - largura * .62, baseY - altura * .78)
        ..lineTo(cx, baseY - altura * 1.18)
        ..lineTo(cx + largura * .62, baseY - altura * .78)
        ..lineTo(cx + largura * .5, baseY - altura * .66)
        ..lineTo(cx, baseY - altura * 1.02)
        ..lineTo(cx - largura * .5, baseY - altura * .66)
        ..close(),
      madeira,
    );
    // Postes.
    for (final dx in [-.46, .46]) {
      c.drawRect(
        Rect.fromLTWH(
          cx + largura * dx - s.width * .012,
          baseY - altura * .72,
          s.width * .024,
          altura * .72,
        ),
        madeira,
      );
    }
    // Resplendor da manjedoura.
    final centroLuz = Offset(cx, baseY - altura * .18);
    c.drawCircle(
      centroLuz,
      largura * .34,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFFFFD98A).withValues(alpha: .95),
                const Color(0xFFFFB81F).withValues(alpha: .35),
                const Color(0xFFFFB81F).withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: centroLuz, radius: largura * .34),
            ),
    );
    // Manjedoura com o Menino.
    final manjedoura = Path()
      ..moveTo(cx - largura * .17, baseY - altura * .22)
      ..lineTo(cx + largura * .17, baseY - altura * .22)
      ..lineTo(cx + largura * .11, baseY - altura * .02)
      ..lineTo(cx - largura * .11, baseY - altura * .02)
      ..close();
    c.drawPath(manjedoura, Paint()..color = const Color(0xFF3A2412));
    for (final dx in [-.09, .09]) {
      c.drawLine(
        Offset(cx + largura * dx, baseY - altura * .02),
        Offset(cx + largura * dx * 1.5, baseY + altura * .1),
        Paint()
          ..color = const Color(0xFF3A2412)
          ..strokeWidth = s.width * .014
          ..strokeCap = StrokeCap.round,
      );
    }
    // Palha e Menino.
    c.drawOval(
      Rect.fromCenter(
        center: Offset(cx, baseY - altura * .24),
        width: largura * .34,
        height: altura * .12,
      ),
      Paint()..color = const Color(0xFFF2C96B),
    );
    c.drawCircle(
      Offset(cx, baseY - altura * .30),
      largura * .045,
      Paint()..color = const Color(0xFFFFE3C2),
    );
    // Maria e José ajoelhados, em silhueta.
    for (final lado in [-1, 1]) {
      final x = cx + lado * largura * .30;
      final corpo = Path()
        ..moveTo(x, baseY - altura * .52)
        ..quadraticBezierTo(
          x + lado * largura * .10,
          baseY - altura * .30,
          x + lado * largura * .13,
          baseY,
        )
        ..lineTo(x - lado * largura * .07, baseY)
        ..quadraticBezierTo(
          x - lado * largura * .05,
          baseY - altura * .34,
          x,
          baseY - altura * .52,
        )
        ..close();
      c.drawPath(corpo, Paint()..color = const Color(0xFF0A0D20));
      c.drawCircle(
        Offset(x, baseY - altura * .56),
        largura * .05,
        Paint()..color = const Color(0xFF0A0D20),
      );
    }
    _neve(c, s, 40);
  }

  void _estrela(Canvas c, Size s) {
    _fundo(c, s, const [
      Color(0xFF060B26),
      Color(0xFF12245E),
      Color(0xFF1D3A7A),
    ]);
    _estrelas(c, s, 140, .9);
    _estrelaBelem(c, Offset(s.width * .5, s.height * .60), s.width * .075);
    // Belém em silhueta no pé do cartão.
    final base = s.height;
    final casas = Paint()..color = const Color(0xFF05081A);
    final rnd = math.Random(3);
    var x = -s.width * .02;
    while (x < s.width) {
      final w = s.width * (.07 + rnd.nextDouble() * .08);
      final h = s.height * (.05 + rnd.nextDouble() * .07);
      c.drawRect(Rect.fromLTWH(x, base - h, w, h), casas);
      if (rnd.nextBool()) {
        c.drawCircle(Offset(x + w / 2, base - h), w * .42, casas);
      }
      // Janelinha acesa.
      if (rnd.nextDouble() < .75) {
        c.drawRect(
          Rect.fromLTWH(
            x + w * .3,
            base - h * .62,
            s.width * .012,
            s.height * .014,
          ),
          Paint()..color = const Color(0xFFFFC95E),
        );
      }
      x += w * .92;
    }
    // Palmeira.
    final tronco = Paint()
      ..color = const Color(0xFF05081A)
      ..strokeWidth = s.width * .016
      ..strokeCap = StrokeCap.round;
    final topo = Offset(s.width * .84, s.height * .82);
    c.drawPath(
      Path()
        ..moveTo(s.width * .88, s.height)
        ..quadraticBezierTo(s.width * .85, s.height * .9, topo.dx, topo.dy),
      tronco..style = PaintingStyle.stroke,
    );
    for (var i = 0; i < 6; i++) {
      final ang = math.pi * (.15 + i * .16);
      c.drawPath(
        Path()
          ..moveTo(topo.dx, topo.dy)
          ..quadraticBezierTo(
            topo.dx + math.cos(ang) * s.width * .09,
            topo.dy - math.sin(ang) * s.height * .035,
            topo.dx + math.cos(ang) * s.width * .15,
            topo.dy - math.sin(ang) * s.height * .01 + s.height * .02,
          ),
        tronco,
      );
    }
  }

  void _dourado(Canvas c, Size s) {
    _fundo(c, s, const [Color(0xFFFBF3DF), Color(0xFFF3E3BC)]);
    final ouro = Paint()
      ..color = const Color(0xFFB8862B)
      ..style = PaintingStyle.stroke;
    c.drawRect(
      Rect.fromLTWH(
        s.width * .045,
        s.height * .036,
        s.width * .91,
        s.height * .928,
      ),
      ouro..strokeWidth = s.width * .006,
    );
    c.drawRect(
      Rect.fromLTWH(
        s.width * .07,
        s.height * .056,
        s.width * .86,
        s.height * .888,
      ),
      ouro..strokeWidth = s.width * .0025,
    );
    // Cantos ornamentais.
    for (final (x, y, sx, sy) in [
      (.045, .036, 1.0, 1.0),
      (.955, .036, -1.0, 1.0),
      (.045, .964, 1.0, -1.0),
      (.955, .964, -1.0, -1.0),
    ]) {
      final cx = s.width * x;
      final cy = s.height * y;
      c.drawCircle(
        Offset(cx + sx * s.width * .035, cy + sy * s.height * .028),
        s.width * .012,
        Paint()..color = const Color(0xFFB8862B),
      );
    }
    _estrelaBelem(
      c,
      Offset(s.width * .5, s.height * .17),
      s.width * .04,
      cauda: false,
    );
    // Raminho de azevinho no pé.
    final folha = Paint()..color = const Color(0xFF2E5E3A);
    for (final lado in [-1, 1]) {
      for (var i = 0; i < 3; i++) {
        final centro = Offset(
          s.width * (.5 + lado * (.05 + i * .055)),
          s.height * (.90 - i * .012),
        );
        c.save();
        c.translate(centro.dx, centro.dy);
        c.rotate(lado * .7);
        c.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: s.width * .085,
            height: s.width * .032,
          ),
          folha,
        );
        c.restore();
      }
    }
    for (final dx in [-.018, .018, 0.0]) {
      c.drawCircle(
        Offset(s.width * (.5 + dx), s.height * (dx == 0 ? .885 : .905)),
        s.width * .016,
        Paint()..color = const Color(0xFFA61E28),
      );
    }
  }

  void _verde(Canvas c, Size s) {
    _fundo(c, s, const [
      Color(0xFF0B2E1F),
      Color(0xFF123F2A),
      Color(0xFF0A2418),
    ]);
    _neve(c, s, 70);
    // Galhos de pinheiro nos cantos superiores.
    void galho(Offset origem, double angulo, double comp) {
      final fim = Offset(
        origem.dx + math.cos(angulo) * comp,
        origem.dy + math.sin(angulo) * comp,
      );
      c.drawLine(
        origem,
        fim,
        Paint()
          ..color = const Color(0xFF1E5C3C)
          ..strokeWidth = s.width * .012
          ..strokeCap = StrokeCap.round,
      );
      final agulha = Paint()
        ..color = const Color(0xFF2E7D4F)
        ..strokeWidth = s.width * .006
        ..strokeCap = StrokeCap.round;
      for (var t = .12; t < 1; t += .09) {
        final ponto = Offset.lerp(origem, fim, t)!;
        final tam = comp * .16 * (1 - t * .55);
        for (final lado in [-1, 1]) {
          final a = angulo + lado * 1.05;
          c.drawLine(
            ponto,
            Offset(ponto.dx + math.cos(a) * tam, ponto.dy + math.sin(a) * tam),
            agulha,
          );
        }
      }
    }

    for (var i = 0; i < 4; i++) {
      galho(
        Offset(-s.width * .02, s.height * i * .045),
        .5 + i * .22,
        s.width * .42,
      );
      galho(
        Offset(s.width * 1.02, s.height * i * .045),
        math.pi - .5 - i * .22,
        s.width * .42,
      );
    }
    // Bolinhas e frutinhas.
    final rnd = math.Random(11);
    for (var i = 0; i < 16; i++) {
      final lado = i.isEven ? 0.0 : 1.0;
      final x =
          s.width *
          (lado == 0 ? rnd.nextDouble() * .3 : .7 + rnd.nextDouble() * .3);
      final y = s.height * rnd.nextDouble() * .24;
      c.drawCircle(
        Offset(x, y),
        s.width * .014,
        Paint()
          ..color = i % 3 == 0
              ? const Color(0xFFC1272D)
              : const Color(0xFFF2C96B),
      );
    }
    _estrelaBelem(
      c,
      Offset(s.width * .5, s.height * .20),
      s.width * .038,
      cauda: false,
    );
    _colina(
      c,
      s,
      s.height * .07,
      Colors.white.withValues(alpha: .92),
      s.height * .015,
    );
  }

  void _caverna(Canvas c, Size s) {
    _fundo(c, s, const [
      Color(0xFF17130F),
      Color(0xFF241B12),
      Color(0xFF120E0A),
    ]);
    // Boca da caverna: arco de pedra com a noite lá fora.
    final arco = Path()
      ..moveTo(s.width * .16, s.height * .46)
      ..quadraticBezierTo(
        s.width * .18,
        s.height * .10,
        s.width * .5,
        s.height * .07,
      )
      ..quadraticBezierTo(
        s.width * .82,
        s.height * .10,
        s.width * .84,
        s.height * .46,
      )
      ..lineTo(s.width * .84, s.height * .46)
      ..lineTo(s.width * .16, s.height * .46)
      ..close();
    c.save();
    c.clipPath(arco);
    _fundo(c, s, const [Color(0xFF0E1838), Color(0xFF2A3A72)]);
    _estrelas(c, s, 70, .85);
    _estrelaBelem(c, Offset(s.width * .5, s.height * .17), s.width * .04);
    _colina(c, s, s.height * .56, const Color(0xFF131C42), s.height * .02);
    c.restore();
    c.drawPath(
      arco,
      Paint()
        ..color = const Color(0xFF6B543A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width * .008,
    );
    // Vela acesa no chão da caverna.
    final cx = s.width * .5;
    final baseY = s.height * .47;
    c.drawCircle(
      Offset(cx, baseY - s.height * .045),
      s.width * .17,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFFFFC95E).withValues(alpha: .8),
                const Color(0xFFFFC95E).withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(cx, baseY - s.height * .045),
                radius: s.width * .17,
              ),
            ),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cx - s.width * .026,
          baseY - s.height * .035,
          s.width * .052,
          s.height * .045,
        ),
        Radius.circular(s.width * .01),
      ),
      Paint()..color = const Color(0xFFF6E7C8),
    );
    final chama = Path()
      ..moveTo(cx, baseY - s.height * .085)
      ..quadraticBezierTo(
        cx + s.width * .02,
        baseY - s.height * .055,
        cx,
        baseY - s.height * .038,
      )
      ..quadraticBezierTo(
        cx - s.width * .02,
        baseY - s.height * .055,
        cx,
        baseY - s.height * .085,
      )
      ..close();
    c.drawPath(chama, Paint()..color = const Color(0xFFFFB81F));
    c.drawCircle(
      Offset(cx, baseY - s.height * .052),
      s.width * .008,
      Paint()..color = Colors.white,
    );
  }

  void _festa(Canvas c, Size s) {
    _fundo(c, s, const [
      Color(0xFF5E1220),
      Color(0xFF7A1A2B),
      Color(0xFF4A0E1A),
    ]);
    _neve(c, s, 80);
    // Cordão de luzinhas no topo.
    for (var fio = 0; fio < 2; fio++) {
      final y0 = s.height * (.02 + fio * .075);
      final curva = Path()..moveTo(-s.width * .05, y0);
      curva.quadraticBezierTo(
        s.width * .5,
        y0 + s.height * .13,
        s.width * 1.05,
        y0,
      );
      c.drawPath(
        curva,
        Paint()
          ..color = Colors.black.withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.width * .005,
      );
      const cores = [
        Color(0xFFFFC95E),
        Color(0xFF57D977),
        Color(0xFFFF5A36),
        Color(0xFF38B6FF),
        Color(0xFFFF4D7E),
      ];
      for (var i = 0; i < 11; i++) {
        final t = .04 + i * .092;
        // Ponto na quadrática.
        final x =
            (1 - t) * (1 - t) * (-s.width * .05) +
            2 * (1 - t) * t * (s.width * .5) +
            t * t * (s.width * 1.05);
        final y =
            (1 - t) * (1 - t) * y0 +
            2 * (1 - t) * t * (y0 + s.height * .13) +
            t * t * y0;
        final cor = cores[(i + fio * 2) % cores.length];
        c.drawCircle(
          Offset(x, y + s.height * .016),
          s.width * .026,
          Paint()
            ..shader =
                RadialGradient(
                  colors: [
                    cor.withValues(alpha: .75),
                    cor.withValues(alpha: 0),
                  ],
                ).createShader(
                  Rect.fromCircle(
                    center: Offset(x, y + s.height * .016),
                    radius: s.width * .026,
                  ),
                ),
        );
        c.drawCircle(
          Offset(x, y + s.height * .016),
          s.width * .011,
          Paint()..color = cor,
        );
      }
    }
    // Pinheirinhos na base.
    void pinheiro(double cx, double altura) {
      final verde = Paint()..color = const Color(0xFF123F2A);
      for (var i = 0; i < 3; i++) {
        final largura = altura * (.62 - i * .15);
        final topo = s.height - altura + i * altura * .26;
        c.drawPath(
          Path()
            ..moveTo(cx, topo)
            ..lineTo(cx + largura / 2, topo + altura * .42)
            ..lineTo(cx - largura / 2, topo + altura * .42)
            ..close(),
          verde,
        );
      }
      c.drawRect(
        Rect.fromLTWH(
          cx - altura * .035,
          s.height - altura * .06,
          altura * .07,
          altura * .06,
        ),
        Paint()..color = const Color(0xFF3A2412),
      );
    }

    pinheiro(s.width * .14, s.height * .17);
    pinheiro(s.width * .86, s.height * .20);
    pinheiro(s.width * .68, s.height * .12);
    _colina(
      c,
      s,
      s.height * .045,
      Colors.white.withValues(alpha: .95),
      s.height * .012,
    );
  }
}

/// Desenha um elemento solto no centro e tamanho dele: a caixa
/// do elemento é 42% da largura do cartão na escala 1.
class _PintorElementoSolto extends CustomPainter {
  const _PintorElementoSolto(this.elemento);
  final ElementoSoltoCartao elemento;

  @override
  void paint(Canvas c, Size s) {
    final caixa = s.width * .42;
    c.save();
    c.translate(elemento.centro.dx * s.width, elemento.centro.dy * s.height);
    c.scale(elemento.escala);
    c.translate(-caixa / 2, -caixa * 1.25 / 2);
    _PintorOrnamento.isolado(elemento.ornamento)
        .paint(c, Size(caixa, caixa * 1.25));
    c.restore();
  }

  @override
  bool shouldRepaint(_PintorElementoSolto old) =>
      old.elemento.ornamento != elemento.ornamento ||
      old.elemento.centro != elemento.centro ||
      old.elemento.escala != elemento.escala;
}

/// Desenho vetorial de cada elemento, um só, grande, no meio
/// da caixa dele — o elemento solto posiciona e escala a caixa.
class _PintorOrnamento extends CustomPainter {
  const _PintorOrnamento.isolado(this.ornamento);

  final OrnamentoCartao ornamento;

  @override
  void paint(Canvas c, Size s) => _desenharIsolado(c, s);

  void _desenharIsolado(Canvas c, Size s) {
    final centro = Offset(s.width / 2, s.height / 2);
    switch (ornamento) {
      case OrnamentoCartao.nenhum:
        break;
      case OrnamentoCartao.estrela:
        _estrela(c, centro, s.width * .20);
      case OrnamentoCartao.sino:
        _sino(c, centro, s.width * .30);
      case OrnamentoCartao.vela:
        _vela(c, Offset(centro.dx, s.height * .88), s.width * .62);
      case OrnamentoCartao.azevinho:
        _azevinho(c, centro, s.width * 4.2);
      case OrnamentoCartao.anjo:
        _anjo(c, centro, s.width * .34);
      case OrnamentoCartao.luzinhas:
        c.save();
        c.translate(0, s.height * .30);
        _luzinhas(c, s);
        c.restore();
      case OrnamentoCartao.guirlanda:
        _guirlanda(c, centro, s.width * .34);
      case OrnamentoCartao.presente:
        _presente(c, Offset(centro.dx, s.height * .80), s.width * .30);
      case OrnamentoCartao.floco:
        _floco(c, centro, s.width * .30);
    }
  }

  @override
  bool shouldRepaint(_PintorOrnamento old) => old.ornamento != ornamento;

  void _luzinhas(Canvas c, Size s) {
    const cores = [
      Color(0xFFFFC95E),
      Color(0xFF57D977),
      Color(0xFFFF5A36),
      Color(0xFF38B6FF),
      Color(0xFFFF4D7E),
    ];
    for (var fio = 0; fio < 2; fio++) {
      final y0 = s.height * (.015 + fio * .07);
      final curva = Path()
        ..moveTo(-s.width * .05, y0)
        ..quadraticBezierTo(
          s.width * .5,
          y0 + s.height * .12,
          s.width * 1.05,
          y0,
        );
      c.drawPath(
        curva,
        Paint()
          ..color = Colors.black.withValues(alpha: .5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.width * .005,
      );
      for (var i = 0; i < 11; i++) {
        final t = .04 + i * .092;
        final x =
            (1 - t) * (1 - t) * (-s.width * .05) +
            2 * (1 - t) * t * (s.width * .5) +
            t * t * (s.width * 1.05);
        final y =
            (1 - t) * (1 - t) * y0 +
            2 * (1 - t) * t * (y0 + s.height * .12) +
            t * t * y0;
        final cor = cores[(i + fio * 2) % cores.length];
        c.drawCircle(
          Offset(x, y + s.height * .015),
          s.width * .024,
          Paint()
            ..shader =
                RadialGradient(
                  colors: [cor.withValues(alpha: .7), cor.withValues(alpha: 0)],
                ).createShader(
                  Rect.fromCircle(
                    center: Offset(x, y + s.height * .015),
                    radius: s.width * .024,
                  ),
                ),
        );
        c.drawCircle(
          Offset(x, y + s.height * .015),
          s.width * .010,
          Paint()..color = cor,
        );
      }
    }
  }

  void _guirlanda(Canvas c, Offset centro, double r) {
    for (var i = 0; i < 26; i++) {
      final ang = i * math.pi * 2 / 26;
      final ponto = Offset(
        centro.dx + math.cos(ang) * r,
        centro.dy + math.sin(ang) * r * .82,
      );
      c.save();
      c.translate(ponto.dx, ponto.dy);
      c.rotate(ang + .6);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * .42, height: r * .16),
        Paint()
          ..color = i.isEven
              ? const Color(0xFF2E7D4F)
              : const Color(0xFF1E5C3C),
      );
      c.restore();
      if (i % 4 == 0) {
        c.drawCircle(ponto, r * .075, Paint()..color = const Color(0xFFC1272D));
      }
      if (i % 6 == 3) {
        c.drawCircle(ponto, r * .06, Paint()..color = const Color(0xFFF2C96B));
      }
    }
    for (final lado in [-1, 1]) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(centro.dx + lado * r * .34, centro.dy + r * .92),
          width: r * .62,
          height: r * .3,
        ),
        Paint()..color = const Color(0xFFA61E28),
      );
    }
    c.drawCircle(
      Offset(centro.dx, centro.dy + r * .92),
      r * .13,
      Paint()..color = const Color(0xFF7A1F24),
    );
  }

  void _presente(Canvas c, Offset base, double r) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(base.dx - r, base.dy - r * 1.1, r * 2, r * 1.1),
        Radius.circular(r * .12),
      ),
      Paint()..color = const Color(0xFFA61E28),
    );
    c.drawRect(
      Rect.fromLTWH(base.dx - r * 1.08, base.dy - r * 1.38, r * 2.16, r * .34),
      Paint()..color = const Color(0xFF7A1F24),
    );
    c.drawRect(
      Rect.fromLTWH(base.dx - r * .14, base.dy - r * 1.38, r * .28, r * 1.38),
      Paint()..color = const Color(0xFFF2C96B),
    );
    for (final lado in [-1, 1]) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(base.dx + lado * r * .34, base.dy - r * 1.52),
          width: r * .66,
          height: r * .34,
        ),
        Paint()..color = const Color(0xFFF2C96B),
      );
    }
  }

  void _floco(Canvas c, Offset centro, double r) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .92)
      ..strokeWidth = r * .14
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 6; i++) {
      final ang = i * math.pi / 3;
      final ponta = Offset(
        centro.dx + math.cos(ang) * r,
        centro.dy + math.sin(ang) * r,
      );
      c.drawLine(centro, ponta, p);
      for (final t in [.55, .8]) {
        final ponto = Offset.lerp(centro, ponta, t)!;
        for (final lado in [-1, 1]) {
          final a = ang + lado * .8;
          c.drawLine(
            ponto,
            Offset(
              ponto.dx + math.cos(a) * r * .34,
              ponto.dy + math.sin(a) * r * .34,
            ),
            p,
          );
        }
      }
    }
  }

  void _estrela(Canvas c, Offset centro, double r) {
    c.drawCircle(
      centro,
      r * 2.6,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE9A8).withValues(alpha: .8),
            const Color(0xFFFFE9A8).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: centro, radius: r * 2.6)),
    );
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final ang = -math.pi / 2 + i * math.pi / 4;
      final raio = i.isEven ? r : r * .42;
      final ponto = Offset(
        centro.dx + math.cos(ang) * raio,
        centro.dy + math.sin(ang) * raio,
      );
      i == 0 ? p.moveTo(ponto.dx, ponto.dy) : p.lineTo(ponto.dx, ponto.dy);
    }
    p.close();
    c.drawPath(p, Paint()..color = const Color(0xFFFFD98A));
    c.drawCircle(centro, r * .22, Paint()..color = Colors.white);
  }

  void _sino(Canvas c, Offset centro, double r) {
    final ouro = Paint()..color = const Color(0xFFF2C96B);
    final corpo = Path()
      ..moveTo(centro.dx, centro.dy - r)
      ..quadraticBezierTo(
        centro.dx + r * .85,
        centro.dy - r * .55,
        centro.dx + r * .8,
        centro.dy + r * .45,
      )
      ..lineTo(centro.dx + r, centro.dy + r * .8)
      ..lineTo(centro.dx - r, centro.dy + r * .8)
      ..lineTo(centro.dx - r * .8, centro.dy + r * .45)
      ..quadraticBezierTo(
        centro.dx - r * .85,
        centro.dy - r * .55,
        centro.dx,
        centro.dy - r,
      )
      ..close();
    c.drawPath(corpo, ouro);
    c.drawCircle(Offset(centro.dx, centro.dy - r * 1.08), r * .22, ouro);
    c.drawCircle(
      Offset(centro.dx, centro.dy + r * .95),
      r * .3,
      Paint()..color = const Color(0xFFB8862B),
    );
    // Laço vermelho.
    for (final lado in [-1, 1]) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(centro.dx + lado * r * .42, centro.dy - r * 1.12),
          width: r * .8,
          height: r * .42,
        ),
        Paint()..color = const Color(0xFFA61E28),
      );
    }
  }

  void _vela(Canvas c, Offset base, double altura) {
    c.drawCircle(
      Offset(base.dx, base.dy - altura * .82),
      altura * .55,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFFFFC95E).withValues(alpha: .75),
                const Color(0xFFFFC95E).withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(base.dx, base.dy - altura * .82),
                radius: altura * .55,
              ),
            ),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          base.dx - altura * .17,
          base.dy - altura * .62,
          altura * .34,
          altura * .62,
        ),
        Radius.circular(altura * .06),
      ),
      Paint()..color = const Color(0xFFF6E7C8),
    );
    final chama = Path()
      ..moveTo(base.dx, base.dy - altura)
      ..quadraticBezierTo(
        base.dx + altura * .13,
        base.dy - altura * .8,
        base.dx,
        base.dy - altura * .66,
      )
      ..quadraticBezierTo(
        base.dx - altura * .13,
        base.dy - altura * .8,
        base.dx,
        base.dy - altura,
      )
      ..close();
    c.drawPath(chama, Paint()..color = const Color(0xFFFFB81F));
    // Raminhos na base.
    final folha = Paint()..color = const Color(0xFF2E7D4F);
    for (final lado in [-1, 1]) {
      c.save();
      c.translate(base.dx + lado * altura * .3, base.dy - altura * .04);
      c.rotate(lado * .6);
      c.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: altura * .5,
          height: altura * .16,
        ),
        folha,
      );
      c.restore();
    }
  }

  void _azevinho(Canvas c, Offset centro, double largura) {
    final folha = Paint()..color = const Color(0xFF2E5E3A);
    for (var i = 0; i < 4; i++) {
      final ang = i * math.pi / 2 + .4;
      c.save();
      c.translate(
        centro.dx + math.cos(ang) * largura * .035,
        centro.dy + math.sin(ang) * largura * .035,
      );
      c.rotate(ang);
      c.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: largura * .11,
          height: largura * .04,
        ),
        folha,
      );
      c.restore();
    }
    for (final d in const [
      Offset(0, 0),
      Offset(.022, .018),
      Offset(-.02, .02),
    ]) {
      c.drawCircle(
        Offset(centro.dx + d.dx * largura, centro.dy + d.dy * largura),
        largura * .017,
        Paint()..color = const Color(0xFFC1272D),
      );
    }
  }

  void _anjo(Canvas c, Offset centro, double r) {
    final branco = Paint()..color = const Color(0xFFFFF6E0);
    // Asas.
    for (final lado in [-1, 1]) {
      final asa = Path()
        ..moveTo(centro.dx, centro.dy)
        ..quadraticBezierTo(
          centro.dx + lado * r * 1.25,
          centro.dy - r * .95,
          centro.dx + lado * r * 1.35,
          centro.dy - r * .15,
        )
        ..quadraticBezierTo(
          centro.dx + lado * r * .75,
          centro.dy + r * .1,
          centro.dx,
          centro.dy + r * .25,
        )
        ..close();
      c.drawPath(
        asa,
        Paint()..color = const Color(0xFFFFF6E0).withValues(alpha: .92),
      );
    }
    // Túnica.
    final tunica = Path()
      ..moveTo(centro.dx, centro.dy - r * .25)
      ..quadraticBezierTo(
        centro.dx + r * .55,
        centro.dy + r * .55,
        centro.dx + r * .62,
        centro.dy + r * 1.05,
      )
      ..lineTo(centro.dx - r * .62, centro.dy + r * 1.05)
      ..quadraticBezierTo(
        centro.dx - r * .55,
        centro.dy + r * .55,
        centro.dx,
        centro.dy - r * .25,
      )
      ..close();
    c.drawPath(tunica, branco);
    // Cabeça e auréola.
    c.drawCircle(
      Offset(centro.dx, centro.dy - r * .55),
      r * .34,
      Paint()..color = const Color(0xFFFFE3C2),
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(centro.dx, centro.dy - r * 1.02),
        width: r * .85,
        height: r * .3,
      ),
      Paint()
        ..color = const Color(0xFFF2C96B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .09,
    );
  }
}

/// Molduras sobre a arte.
class _PintorMoldura extends CustomPainter {
  const _PintorMoldura(this.moldura);
  final MolduraCartao moldura;

  @override
  void paint(Canvas c, Size s) {
    switch (moldura) {
      case MolduraCartao.nenhuma:
        break;
      case MolduraCartao.dourada:
        final ouro = Paint()
          ..color = const Color(0xFFF2C96B)
          ..style = PaintingStyle.stroke;
        c.drawRect(
          Rect.fromLTWH(
            s.width * .035,
            s.height * .028,
            s.width * .93,
            s.height * .944,
          ),
          ouro..strokeWidth = s.width * .007,
        );
        c.drawRect(
          Rect.fromLTWH(
            s.width * .058,
            s.height * .046,
            s.width * .884,
            s.height * .908,
          ),
          ouro..strokeWidth = s.width * .003,
        );
        for (final (x, y) in const [
          (.035, .028),
          (.965, .028),
          (.035, .972),
          (.965, .972),
        ]) {
          c.drawCircle(
            Offset(s.width * x, s.height * y),
            s.width * .013,
            Paint()..color = const Color(0xFFF2C96B),
          );
        }
      case MolduraCartao.ornamentada:
        final ouro = Paint()
          ..color = const Color(0xFFF2C96B)
          ..style = PaintingStyle.stroke;
        c.drawRect(
          Rect.fromLTWH(
            s.width * .03,
            s.height * .024,
            s.width * .94,
            s.height * .952,
          ),
          ouro..strokeWidth = s.width * .009,
        );
        c.drawRect(
          Rect.fromLTWH(
            s.width * .052,
            s.height * .042,
            s.width * .896,
            s.height * .916,
          ),
          ouro..strokeWidth = s.width * .003,
        );
        // Losangos e pontos ao longo da moldura.
        void losango(Offset centro, double r) {
          c.drawPath(
            Path()
              ..moveTo(centro.dx, centro.dy - r)
              ..lineTo(centro.dx + r * .7, centro.dy)
              ..lineTo(centro.dx, centro.dy + r)
              ..lineTo(centro.dx - r * .7, centro.dy)
              ..close(),
            Paint()..color = const Color(0xFFF2C96B),
          );
        }
        for (var i = 0; i <= 8; i++) {
          final x = s.width * (.03 + i * .1175);
          losango(Offset(x, s.height * .024), s.width * .016);
          losango(Offset(x, s.height * .976), s.width * .016);
        }
        for (var i = 1; i < 10; i++) {
          final y = s.height * (.024 + i * .0952);
          losango(Offset(s.width * .03, y), s.width * .016);
          losango(Offset(s.width * .97, y), s.width * .016);
        }
        for (final (x, y) in const [
          (.03, .024),
          (.97, .024),
          (.03, .976),
          (.97, .976),
        ]) {
          c.drawCircle(
            Offset(s.width * x, s.height * y),
            s.width * .026,
            Paint()..color = const Color(0xFFB8862B),
          );
          c.drawCircle(
            Offset(s.width * x, s.height * y),
            s.width * .013,
            Paint()..color = const Color(0xFFFFE9A8),
          );
        }
      case MolduraCartao.azevinho:
        final linha = Paint()
          ..color = const Color(0xFFF2C96B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.width * .005;
        c.drawRect(
          Rect.fromLTWH(
            s.width * .035,
            s.height * .028,
            s.width * .93,
            s.height * .944,
          ),
          linha,
        );
        void ramo(Offset centro, double anguloBase) {
          for (var i = 0; i < 5; i++) {
            final ang = anguloBase + (i - 2) * .42;
            final ponto = Offset(
              centro.dx + math.cos(ang) * s.width * .045,
              centro.dy + math.sin(ang) * s.width * .045,
            );
            c.save();
            c.translate(ponto.dx, ponto.dy);
            c.rotate(ang);
            c.drawOval(
              Rect.fromCenter(
                center: Offset.zero,
                width: s.width * .085,
                height: s.width * .03,
              ),
              Paint()
                ..color = i.isEven
                    ? const Color(0xFF2E7D4F)
                    : const Color(0xFF1E5C3C),
            );
            c.restore();
          }
          for (final d in const [
            Offset(0, 0),
            Offset(.02, .016),
            Offset(-.018, .018),
          ]) {
            c.drawCircle(
              Offset(centro.dx + d.dx * s.width, centro.dy + d.dy * s.width),
              s.width * .015,
              Paint()..color = const Color(0xFFC1272D),
            );
          }
        }
        ramo(Offset(s.width * .07, s.height * .055), .8);
        ramo(Offset(s.width * .93, s.height * .055), math.pi - .8);
        ramo(Offset(s.width * .07, s.height * .945), -.8);
        ramo(Offset(s.width * .93, s.height * .945), math.pi + .8);
      case MolduraCartao.arco:
        final ouro = Paint()
          ..color = const Color(0xFFF2C96B)
          ..style = PaintingStyle.stroke;
        final arco = Path()
          ..moveTo(s.width * .05, s.height * .97)
          ..lineTo(s.width * .05, s.height * .30)
          ..quadraticBezierTo(
            s.width * .07,
            s.height * .05,
            s.width * .5,
            s.height * .035,
          )
          ..quadraticBezierTo(
            s.width * .93,
            s.height * .05,
            s.width * .95,
            s.height * .30,
          )
          ..lineTo(s.width * .95, s.height * .97)
          ..close();
        c.drawPath(arco, ouro..strokeWidth = s.width * .008);
        final arco2 = Path()
          ..moveTo(s.width * .075, s.height * .95)
          ..lineTo(s.width * .075, s.height * .31)
          ..quadraticBezierTo(
            s.width * .095,
            s.height * .075,
            s.width * .5,
            s.height * .06,
          )
          ..quadraticBezierTo(
            s.width * .905,
            s.height * .075,
            s.width * .925,
            s.height * .31,
          )
          ..lineTo(s.width * .925, s.height * .95)
          ..close();
        c.drawPath(arco2, ouro..strokeWidth = s.width * .003);
        c.drawCircle(
          Offset(s.width * .5, s.height * .035),
          s.width * .02,
          Paint()..color = const Color(0xFFF2C96B),
        );
      case MolduraCartao.festiva:
        const cores = [
          Color(0xFFFFC95E),
          Color(0xFF57D977),
          Color(0xFFFF5A36),
          Color(0xFF38B6FF),
          Color(0xFFFF4D7E),
        ];
        final fio = Paint()
          ..color = Colors.black.withValues(alpha: .45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s.width * .004;
        c.drawRect(
          Rect.fromLTWH(
            s.width * .04,
            s.height * .032,
            s.width * .92,
            s.height * .936,
          ),
          fio,
        );
        var indice = 0;
        void luzinha(Offset ponto) {
          final cor = cores[indice++ % cores.length];
          c.drawCircle(
            ponto,
            s.width * .022,
            Paint()
              ..shader =
                  RadialGradient(
                    colors: [
                      cor.withValues(alpha: .65),
                      cor.withValues(alpha: 0),
                    ],
                  ).createShader(
                    Rect.fromCircle(center: ponto, radius: s.width * .022),
                  ),
          );
          c.drawCircle(ponto, s.width * .009, Paint()..color = cor);
        }
        for (var i = 0; i <= 12; i++) {
          luzinha(Offset(s.width * (.04 + i * .0767), s.height * .032));
          luzinha(Offset(s.width * (.04 + i * .0767), s.height * .968));
        }
        for (var i = 1; i < 15; i++) {
          luzinha(Offset(s.width * .04, s.height * (.032 + i * .0624)));
          luzinha(Offset(s.width * .96, s.height * (.032 + i * .0624)));
        }
      case MolduraCartao.simples:
        c.drawRect(
          Rect.fromLTWH(
            s.width * .04,
            s.height * .032,
            s.width * .92,
            s.height * .936,
          ),
          Paint()
            ..color = Colors.white.withValues(alpha: .85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.width * .005,
        );
      case MolduraCartao.neve:
        final rnd = math.Random(31);
        final p = Paint()..color = Colors.white.withValues(alpha: .9);
        for (var i = 0; i < 130; i++) {
          // Flocos concentrados nas bordas.
          final lado = rnd.nextInt(4);
          final t = rnd.nextDouble();
          final d = rnd.nextDouble() * rnd.nextDouble() * .09;
          final ponto = switch (lado) {
            0 => Offset(s.width * t, s.height * d),
            1 => Offset(s.width * t, s.height * (1 - d)),
            2 => Offset(s.width * d, s.height * t),
            _ => Offset(s.width * (1 - d), s.height * t),
          };
          c.drawCircle(ponto, s.width * (.004 + rnd.nextDouble() * .009), p);
        }
    }
  }

  @override
  bool shouldRepaint(_PintorMoldura old) => old.moldura != moldura;
}
