/// O Shemá acompanha o tempo litúrgico: cor, decoração e conteúdo do
/// dia sobre a base escura/dourada. Ao entrar, já se sabe a cor do
/// tempo. Frases originais do Shemá; celebrações e títulos tradicionais.
library;

import 'liturgia.dart';
import 'theme.dart';

enum AcaoTempo { intencao, foto, preparacao, canto, silencio }

class DecoracaoTempo {
  const DecoracaoTempo({
    required this.liturgia,
    required this.paleta,
    required this.imagem,
    required this.tituloCurto,
    required this.frase,
    required this.acao,
    required this.ehFesta,
  });

  final LiturgiaDia liturgia;
  final PaletaLiturgica paleta;
  final String imagem;
  final String tituloCurto;
  final String frase;
  final AcaoTempo acao;

  /// Festa/solenidade/dia especial: abertura e home decoradas.
  final bool ehFesta;

  String get nomeTempo => liturgia.tempo;
  String get nomeCor => paleta.nomeCor;
  bool get temSanto => liturgia.santo.isNotEmpty;
}

String _imagem(LiturgiaDia l) {
  final t = l.titulo.toLowerCase();
  if (t.contains('pentecostes')) return 'assets/capas/pentecostes.webp';
  if (t.contains('natal') ||
      t.contains('sagrada família') ||
      t.contains('epifania') ||
      t.contains('mãe de deus')) {
    return 'assets/capas/natal.webp';
  }
  if (t.contains('páscoa') ||
      t.contains('ressurreição') ||
      t.contains('vigília pascal') ||
      t.contains('ascensão')) {
    return 'assets/capas/pascoa.webp';
  }
  if (l.tempo == 'Quaresma' || l.tempo == 'Tríduo Pascal') {
    return 'assets/capas/quaresma.webp';
  }
  if (l.tempo == 'Advento') return 'assets/capas/advento.webp';
  if (l.tempo == 'Tempo do Natal') return 'assets/capas/natal.webp';
  if (l.tempo == 'Tempo Pascal') return 'assets/capas/pascoa.webp';
  if (t.contains('todos os santos')) return 'assets/capas/festival.webp';
  if (t.contains('assunção') || t.contains('maria')) {
    return 'assets/capas/mural.webp';
  }
  return 'assets/capas/home.webp';
}

(String, String, AcaoTempo) _programacao(LiturgiaDia l) {
  final t = l.titulo.toLowerCase();
  final d = l.data;

  // Antífonas do Ó e vigília.
  if (d.month == 12 && d.day >= 17 && d.day <= 24 && l.tempo == 'Advento') {
    return switch (d.day) {
      17 => (
        'Ó Sabedoria',
        'Ensina-nos a escolher o que dura.',
        AcaoTempo.silencio,
      ),
      18 => ('Ó Adonai', 'Guia quem atravessa o deserto.', AcaoTempo.intencao),
      19 => (
        'Ó Raiz de Jessé',
        'Do tronco seco, Deus faz brotar vida.',
        AcaoTempo.foto,
      ),
      20 => (
        'Ó Chave de Davi',
        'Abre a porta que ninguém consegue abrir.',
        AcaoTempo.intencao,
      ),
      21 => (
        'Ó Sol Nascente',
        'Ilumina quem ainda está na sombra.',
        AcaoTempo.silencio,
      ),
      22 => (
        'Ó Rei das Nações',
        'Junta os povos numa só mesa.',
        AcaoTempo.preparacao,
      ),
      23 => ('Ó Emanuel', 'Deus conosco: falta só um dia.', AcaoTempo.canto),
      _ => (
        'Esta noite',
        'O céu desce e faz morada na terra.',
        AcaoTempo.preparacao,
      ),
    };
  }

  // Celebrações nomeadas.
  final nomeadas = <String, (String, String, AcaoTempo)>{
    'natal do senhor': (
      'Nasceu para nós',
      'Deus pequeno, nos braços de uma mãe.',
      AcaoTempo.foto,
    ),
    'sagrada família': (
      'Casa de Nazaré',
      'Deus quis crescer numa família.',
      AcaoTempo.foto,
    ),
    'mãe de deus': (
      'Mãe de Deus',
      'O ano começa no colo de Maria.',
      AcaoTempo.intencao,
    ),
    'epifania': (
      'A estrela parou',
      'Quem procura de verdade, encontra.',
      AcaoTempo.preparacao,
    ),
    'batismo do senhor': (
      'Águas abertas',
      'O céu se abre sobre o Filho amado.',
      AcaoTempo.intencao,
    ),
    'cinzas': (
      'Pó e sopro',
      'Somos pó, mas pó amado por Deus.',
      AcaoTempo.silencio,
    ),
    'ramos': ('Hosana', 'Ramos nas mãos, cruz no horizonte.', AcaoTempo.foto),
    'ceia do senhor': (
      'Pão partido',
      'Amar é lavar os pés uns dos outros.',
      AcaoTempo.preparacao,
    ),
    'paixão do senhor': (
      'A cruz',
      'Hoje o céu guarda silêncio.',
      AcaoTempo.silencio,
    ),
    'sábado santo': (
      'Espera',
      'A pedra ainda está no lugar.',
      AcaoTempo.silencio,
    ),
    'vigília pascal': (
      'Luz na noite',
      'Uma chama acende todas as outras.',
      AcaoTempo.canto,
    ),
    'páscoa da ressurreição': (
      'Ele vive',
      'O túmulo ficou vazio.',
      AcaoTempo.foto,
    ),
    'ascensão': ('Céu aberto', 'Ele sobe e nos leva com Ele.', AcaoTempo.canto),
    'pentecostes': (
      'Fogo e vento',
      'O Espírito desce e a Igreja nasce.',
      AcaoTempo.canto,
    ),
    'trindade': (
      'Deus é comunhão',
      'O amor não vive sozinho.',
      AcaoTempo.silencio,
    ),
    'corpo e sangue': (
      'Pão do caminho',
      'Ele se faz comida para a viagem.',
      AcaoTempo.foto,
    ),
    'sagrado coração': (
      'Coração aberto',
      'Um coração que não se fecha para ninguém.',
      AcaoTempo.intencao,
    ),
    'joão batista': (
      'Voz no deserto',
      'Ele apontou para o Cordeiro e saiu de cena.',
      AcaoTempo.preparacao,
    ),
    'pedro e são paulo': (
      'Colunas da Igreja',
      'Dois homens frágeis, uma fé firme.',
      AcaoTempo.preparacao,
    ),
    'assunção': (
      'Maria sobe ao céu',
      'A Mãe chega em casa, de corpo e alma.',
      AcaoTempo.canto,
    ),
    'aparecida': (
      'Mãe Aparecida',
      'Das águas do rio, uma Mãe para o Brasil.',
      AcaoTempo.foto,
    ),
    'todos os santos': (
      'Multidão de luz',
      'O céu está cheio de gente como a gente.',
      AcaoTempo.foto,
    ),
    'fiéis defuntos': (
      'Saudade e esperança',
      'Quem amamos não se perdeu: foi na frente.',
      AcaoTempo.intencao,
    ),
    'rei do universo': (
      'Rei do Universo',
      'O trono dele é a cruz, a coroa é de espinhos.',
      AcaoTempo.canto,
    ),
    'imaculada': (
      'Cheia de graça',
      'Deus preparou a casa antes de morar nela.',
      AcaoTempo.intencao,
    ),
    'são josé, esposo': (
      'O justo silencioso',
      'Ele cuidou de Deus sem dizer palavra.',
      AcaoTempo.silencio,
    ),
    'anunciação': ('Faça-se', 'Um sim mudou a história.', AcaoTempo.intencao),
  };
  for (final e in nomeadas.entries) {
    if (t.contains(e.key)) return e.value;
  }

  // Por tempo e semana: a programação muda ao longo do caminho.
  return switch (l.tempo) {
    'Advento' => switch (l.semana) {
      1 => (
        'Vigia',
        'A noite é longa, mas já tem luz no caminho.',
        AcaoTempo.silencio,
      ),
      2 => (
        'Prepara o caminho',
        'Endireita por dentro o que está torto por fora.',
        AcaoTempo.preparacao,
      ),
      3 => ('Alegra-te', 'A espera já tem gosto de festa.', AcaoTempo.canto),
      _ => (
        'Ele está perto',
        'A casa se arruma porque o hóspede vem.',
        AcaoTempo.intencao,
      ),
    },
    'Tempo do Natal' => (
      'Oito dias de festa',
      'Cada dia, o Natal de novo.',
      AcaoTempo.canto,
    ),
    'Quaresma' => switch (l.semana) {
      0 => (
        'Pó e sopro',
        'Somos pó, mas pó amado por Deus.',
        AcaoTempo.silencio,
      ),
      1 => ('Deserto', 'No silêncio, a gente se escuta.', AcaoTempo.silencio),
      2 => ('Monte', 'Sobe para ver mais longe.', AcaoTempo.preparacao),
      3 => ('Água viva', 'Quem tem sede, venha beber.', AcaoTempo.intencao),
      4 => (
        'Alegra-te no caminho',
        'A Páscoa já se enxerga daqui.',
        AcaoTempo.canto,
      ),
      5 => (
        'Vida nova',
        'O grão que morre dá muito fruto.',
        AcaoTempo.intencao,
      ),
      _ => (
        'Com Ele',
        'Fica perto, sem pressa de entender.',
        AcaoTempo.silencio,
      ),
    },
    'Tríduo Pascal' => (
      'Com Ele',
      'Fica perto, sem pressa de entender.',
      AcaoTempo.silencio,
    ),
    'Tempo Pascal' => switch (l.semana) {
      1 => (
        'Oito dias de aleluia',
        'A alegria não cabe num dia só.',
        AcaoTempo.canto,
      ),
      2 => (
        'Paz a vós',
        'As feridas viraram sinal de amor.',
        AcaoTempo.intencao,
      ),
      3 => (
        'Caminho de Emaús',
        'Ele caminha com quem vai triste.',
        AcaoTempo.preparacao,
      ),
      4 => ('Bom Pastor', 'Ele conhece cada um pelo nome.', AcaoTempo.silencio),
      5 => ('Videira', 'Ligado a Ele, o ramo dá fruto.', AcaoTempo.intencao),
      6 => ('Amigos', 'Já não vos chamo servos, mas amigos.', AcaoTempo.foto),
      _ => (
        'Vem, Espírito',
        'Coração aberto, à espera do fogo.',
        AcaoTempo.silencio,
      ),
    },
    _ => switch (l.semana) {
      <= 1 => (
        'Segue-me',
        'O chamado acontece no meio do trabalho.',
        AcaoTempo.preparacao,
      ),
      <= 8 => (
        'Palavra semeada',
        'A semente cresce sem a gente ver.',
        AcaoTempo.silencio,
      ),
      <= 17 => (
        'Reino escondido',
        'O Reino começa pequeno, como fermento.',
        AcaoTempo.intencao,
      ),
      <= 26 => (
        'Pão para todos',
        'Quem partilha, nunca fica sem.',
        AcaoTempo.preparacao,
      ),
      _ => (
        'Vigia e espera',
        'O fim do ano pede coração acordado.',
        AcaoTempo.silencio,
      ),
    },
  };
}

DecoracaoTempo decoracaoDoDia([DateTime? data]) {
  final l = liturgiaDoDia(data);
  final (tituloCurto, frase, acao) = _programacao(l);
  final ehFesta =
      l.grau == 'Solenidade' ||
      l.grau == 'Festa' ||
      l.grau == 'Comemoração' ||
      l.tempo == 'Tríduo Pascal' ||
      l.antifonaEspecial.isNotEmpty ||
      l.titulo.contains('Natal do Senhor') ||
      l.titulo.contains('Páscoa da Ressurreição') ||
      l.titulo.contains('Pentecostes') ||
      l.titulo.contains('Epifania');
  return DecoracaoTempo(
    liturgia: l,
    paleta: paletaLiturgica(cor: l.cor, tempo: l.tempo, titulo: l.titulo),
    imagem: _imagem(l),
    tituloCurto: tituloCurto,
    frase: frase,
    acao: acao,
    ehFesta: ehFesta,
  );
}

/// Frase da tela do santo, por tipo conhecido do nome/grau/cor.
/// Sem biografia inventada: só nome, frase e ação.
String fraseDoSanto(LiturgiaDia l) {
  final nome = l.santo.toLowerCase();
  final martir = l.cor == 'Vermelho';
  if (martir) {
    return l.data.day.isEven
        ? 'Deu a vida sem perder a fé.'
        : 'Não trocou Cristo por nada deste mundo.';
  }
  if (nome.contains('maria') ||
      nome.contains('nossa senhora') ||
      nome.contains('imaculada')) {
    return 'Guardou tudo no coração.';
  }
  if (nome.contains('josé') || nome.contains('joaquim')) {
    return 'Cuidou em silêncio, com mãos de pai.';
  }
  if (nome.contains('francisco')) return 'Pobre de coisas, rico de Deus.';
  if (nome.contains('teresinha') || nome.contains('luzia')) {
    return 'Floresceu no escondimento.';
  }
  if (nome.contains('agostinho') ||
      nome.contains('ambrósio') ||
      nome.contains('joão da cruz')) {
    return 'A verdade, dita com amor, liberta.';
  }
  if (nome.contains('bento') || nome.contains('antônio')) {
    return 'Deixou tudo para seguir o Tudo.';
  }
  return l.data.day.isEven
      ? 'Uma vida que aponta para o céu.'
      : 'Hoje o céu celebra um dos seus.';
}
