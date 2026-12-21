/// Comentários ligados aos versículos: tocar num versículo com a
/// chama acesa abre o comentário daquela passagem, para se aprofundar
/// e entender o que se está lendo.
///
/// Primeira leva (2.12.0): os quatro Evangelhos, nas passagens
/// centrais. Os textos são redação própria do Shemá, fiéis à tradição
/// da Igreja, e a folha do versículo diz isso com todas as letras
/// ("Comentário do Shemá") — nada copiado de obra protegida, nada
/// atribuído a santo ou Padre sem fonte. A estrutura guarda autor e
/// fonte por comentário para as próximas levas entrarem livro a livro
/// (Atos, cartas, Salmos...) e, um dia, comentários patrísticos em
/// tradução de domínio público, sempre com a fonte registrada em
/// CREDITOS.md.
library;

/// Um comentário sobre uma passagem (versículo único ou faixa).
class ComentarioVersiculo {
  const ComentarioVersiculo({
    required this.livro,
    required this.capitulo,
    required this.inicio,
    required this.fim,
    required this.titulo,
    required this.texto,
    this.autor = 'Comentário do Shemá',
    this.fonte = 'Redação do Shemá, na tradição da Igreja',
  });

  /// Código do livro na Bíblia do app (MAT, MRK, LUK, JHN...).
  final String livro;
  final int capitulo;

  /// Faixa de versículos comentada (inclusive).
  final int inicio;
  final int fim;

  /// Título curto da passagem: "Deus conosco", "O filho pródigo".
  final String titulo;
  final String texto;

  /// Quem assina o comentário, como se mostra na folha do versículo.
  final String autor;

  /// De onde o texto vem (redação própria ou obra de domínio
  /// público), registrado também em CREDITOS.md.
  final String fonte;

  bool contem(String livroCodigo, int capituloVersiculo, int versiculo) =>
      livro == livroCodigo &&
      capitulo == capituloVersiculo &&
      versiculo >= inicio &&
      versiculo <= fim;

  /// "Mt 5,1-12" ou "Jo 8,12".
  String get referencia {
    final abrev = abreviaturaDoLivro(livro);
    return inicio == fim
        ? '$abrev $capitulo,$inicio'
        : '$abrev $capitulo,$inicio-$fim';
  }
}

/// Abreviatura de exibição pelo código do livro da Bíblia do app.
String abreviaturaDoLivro(String codigo) => switch (codigo) {
  'GEN' => 'Gn',
  'EXO' => 'Ex',
  'LEV' => 'Lv',
  'NUM' => 'Nm',
  'DEU' => 'Dt',
  'JOS' => 'Js',
  'JDG' => 'Jz',
  'RUT' => 'Rt',
  '1SA' => '1Sm',
  '2SA' => '2Sm',
  '1KI' => '1Rs',
  '2KI' => '2Rs',
  '1CH' => '1Cr',
  '2CH' => '2Cr',
  'EZR' => 'Esd',
  'NEH' => 'Ne',
  'TOB' => 'Tb',
  'JDT' => 'Jt',
  'ESG' => 'Est',
  '1MA' => '1Mc',
  '2MA' => '2Mc',
  'JOB' => 'Jó',
  'PSA' => 'Sl',
  'PRO' => 'Pr',
  'ECC' => 'Ecl',
  'SNG' => 'Ct',
  'WIS' => 'Sb',
  'SIR' => 'Eclo',
  'ISA' => 'Is',
  'JER' => 'Jr',
  'LAM' => 'Lm',
  'BAR' => 'Br',
  'EZK' => 'Ez',
  'DAG' => 'Dn',
  'HOS' => 'Os',
  'JOL' => 'Jl',
  'AMO' => 'Am',
  'OBA' => 'Ab',
  'JON' => 'Jn',
  'MIC' => 'Mq',
  'NAM' => 'Na',
  'HAB' => 'Hab',
  'ZEP' => 'Sf',
  'HAG' => 'Ag',
  'ZEC' => 'Zc',
  'MAL' => 'Ml',
  'MAT' => 'Mt',
  'MRK' => 'Mc',
  'LUK' => 'Lc',
  'JHN' => 'Jo',
  'ACT' => 'At',
  'ROM' => 'Rm',
  '1CO' => '1Cor',
  '2CO' => '2Cor',
  'GAL' => 'Gl',
  'EPH' => 'Ef',
  'PHP' => 'Fl',
  'COL' => 'Cl',
  '1TH' => '1Ts',
  '2TH' => '2Ts',
  '1TI' => '1Tm',
  '2TI' => '2Tm',
  'TIT' => 'Tt',
  'PHM' => 'Fm',
  'HEB' => 'Hb',
  'JAS' => 'Tg',
  '1PE' => '1Pd',
  '2PE' => '2Pd',
  '1JN' => '1Jo',
  '2JN' => '2Jo',
  '3JN' => '3Jo',
  'JUD' => 'Jd',
  'REV' => 'Ap',
  _ => codigo,
};

/// Os comentários embutidos, livro a livro. Cresce a cada leva sem
/// mudar a estrutura: basta acrescentar entradas aqui.
const comentariosBiblia = <ComentarioVersiculo>[
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 1,
    inicio: 18,
    fim: 25,
    titulo: 'Deus conosco',
    texto:
        'Mateus mostra que Jesus nasce por obra do Espírito Santo e '
        'recebe o nome que significa Deus salva, cumprindo a promessa '
        'do Emanuel, Deus conosco. José, justo e obediente, acolhe '
        'Maria e o Menino sem compreender tudo. A fé começa assim: '
        'confiar na palavra de Deus e fazer espaço para Cristo na '
        'própria casa.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 2,
    inicio: 1,
    fim: 12,
    titulo: 'A estrela dos magos',
    texto:
        'Os magos vêm de longe guiados por uma estrela e encontram '
        'o Rei não num palácio, mas numa casa simples, com Maria. '
        'Oferecem ouro, incenso e mirra e voltam por outro caminho. '
        'Quem encontra Cristo de verdade não volta igual: muda a '
        'rota, os planos e o coração, e aprende a adorar antes de '
        'pedir.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 3,
    inicio: 13,
    fim: 17,
    titulo: 'O Filho amado',
    texto:
        'Jesus entra nas águas do Jordão e se mistura aos pecadores, '
        'embora não tenha pecado. O céu se abre, o Espírito desce '
        'como pomba e o Pai o declara Filho amado. No batismo '
        'recebemos essa mesma filiação: somos filhos no Filho, '
        'amados antes de qualquer mérito, chamados a viver dessa '
        'graça.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 4,
    inicio: 1,
    fim: 11,
    titulo: 'Vencer a tentação',
    texto:
        'No deserto, Jesus enfrenta as tentações do pão fácil, do '
        'espetáculo e do poder, e responde sempre com a Escritura. '
        'Ele não usa Deus para si, mas confia no Pai. A tentação '
        'costuma propor atalhos; a palavra de Deus, guardada no '
        'coração, ensina a esperar, a servir e a adorar somente '
        'ao Senhor.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 4,
    inicio: 18,
    fim: 22,
    titulo: 'Seguir sem demora',
    texto:
        'Junto ao mar da Galileia, Jesus chama Simão, André, Tiago '
        'e João no meio do trabalho, e eles deixam redes e barco '
        'para segui-lo. O chamado não espera o momento perfeito. '
        'Cristo entra na vida comum e faz pescadores de homens: '
        'quem o segue aprende a pescar pessoas para a vida, com '
        'paciência e amor.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 5,
    inicio: 1,
    fim: 12,
    titulo: 'As bem-aventuranças',
    texto:
        'No monte, Jesus declara felizes os pobres de espírito, os '
        'que choram, os mansos, os misericordiosos e os '
        'perseguidos por causa da justiça. É o retrato dele mesmo '
        'e o caminho do Reino. A felicidade cristã não é ausência '
        'de dor, mas a certeza de que Deus está do lado de quem '
        'ama e espera.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 5,
    inicio: 13,
    fim: 16,
    titulo: 'Sal e luz',
    texto:
        'Jesus chama os discípulos de sal da terra e luz do mundo. '
        'O sal dá sabor e conserva; a luz não se esconde, mas '
        'ilumina a casa inteira. A fé não é enfeite privado: '
        'aparece nas obras boas, feitas sem vaidade, para que os '
        'outros vejam e glorifiquem não a nós, mas ao Pai que '
        'está nos céus.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 5,
    inicio: 21,
    fim: 26,
    titulo: 'Reconciliar primeiro',
    texto:
        'Jesus leva o mandamento de não matar até a raiz: a ira, '
        'o insulto e o desprezo já ferem o irmão. Por isso, antes '
        'de apresentar a oferta no altar, é preciso reconciliar-se. '
        'Deus não quer um culto que conviva com o rancor. Pedir '
        'perdão e perdoar depressa é parte verdadeira da oração.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 5,
    inicio: 38,
    fim: 48,
    titulo: 'Amar os inimigos',
    texto:
        'Contra a lei da vingança, Jesus propõe oferecer a outra '
        'face, caminhar a segunda milha e amar até os inimigos, '
        'rezando por quem persegue. Assim somos filhos do Pai, '
        'que faz o sol nascer sobre bons e maus. Amar só quem nos '
        'ama é pouco; o amor cristão vence o mal com o bem.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 6,
    inicio: 5,
    fim: 15,
    titulo: 'O Pai nosso',
    texto:
        'Jesus ensina a rezar sem exibição, na intimidade com o '
        'Pai que vê no segredo. O Pai nosso põe primeiro o nome, '
        'o Reino e a vontade de Deus, e depois o pão, o perdão e '
        'a libertação do mal. Quem reza assim aprende a desejar '
        'o que Deus deseja e a perdoar como foi perdoado.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 6,
    inicio: 19,
    fim: 24,
    titulo: 'Onde está o tesouro',
    texto:
        'Tesouros da terra enferrujam e podem ser roubados; o '
        'tesouro do céu permanece. Onde está o tesouro, aí estará '
        'também o coração, e ninguém pode servir a Deus e ao '
        'dinheiro. Jesus não condena os bens, mas a escravidão a '
        'eles. Generosidade e desapego mantêm o olho luminoso e o '
        'coração livre.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 6,
    inicio: 25,
    fim: 34,
    titulo: 'Confiar na providência',
    texto:
        'Jesus convida a olhar os pássaros do céu e os lírios do '
        'campo: o Pai cuida deles e cuidará muito mais de nós. '
        'A ansiedade não acrescenta um dia à vida. Buscar primeiro '
        'o Reino e a sua justiça ordena as preocupações: trabalhar '
        'com responsabilidade, sem deixar que o medo do amanhã '
        'roube o hoje.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 7,
    inicio: 7,
    fim: 11,
    titulo: 'Pedir com confiança',
    texto:
        'Pedi e recebereis, buscai e achareis, batei e abrir-se-vos-á: '
        'Jesus garante que o Pai dá coisas boas a quem lhe pede, '
        'como um pai que não entrega pedra a quem pede pão. A '
        'oração perseverante não força Deus; ela alarga o coração '
        'para reconhecer e acolher o dom que ele prepara.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 7,
    inicio: 21,
    fim: 27,
    titulo: 'A casa sobre a rocha',
    texto:
        'Não basta dizer Senhor, Senhor; é preciso fazer a vontade '
        'do Pai. Quem ouve as palavras de Jesus e as pratica é '
        'como quem constrói sobre a rocha: vêm chuva, rios e '
        'ventos, e a casa permanece. A fé se prova na obediência '
        'diária, sobretudo nas pequenas escolhas que ninguém vê.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 8,
    inicio: 5,
    fim: 13,
    titulo: 'A fé do centurião',
    texto:
        'Um oficial romano pede por seu servo doente e confessa '
        'que não é digno de receber Jesus em casa: basta uma '
        'palavra. Jesus se admira dessa fé, maior que a encontrada '
        'em Israel, e cura à distância. A Igreja repete essas '
        'palavras antes da comunhão: humildade e confiança abrem '
        'a porta à graça.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 9,
    inicio: 9,
    fim: 13,
    titulo: 'Chamado de Mateus',
    texto:
        'Jesus vê Mateus sentado na coletoria de impostos e diz '
        'apenas: segue-me. Ele se levanta e o segue, e logo Jesus '
        'come com publicanos e pecadores. Aos que criticam, '
        'responde que veio chamar não os justos, mas os pecadores, '
        'e que Deus quer misericórdia, não sacrifício. Ninguém '
        'está fora do alcance desse chamado.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 11,
    inicio: 25,
    fim: 30,
    titulo: 'Vinde a mim',
    texto:
        'Jesus louva o Pai porque revela os mistérios do Reino aos '
        'pequeninos e convida os cansados e sobrecarregados a ir '
        'a ele para encontrar descanso. Seu jugo é suave e seu '
        'fardo é leve, porque ele é manso e humilde de coração. '
        'Aprender com Jesus é trocar o peso da autossuficiência '
        'pela confiança filial.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 13,
    inicio: 3,
    fim: 9,
    titulo: 'O semeador',
    texto:
        'A semente é a palavra do Reino, lançada com generosidade '
        'em toda parte: caminho, pedras, espinhos e terra boa. O '
        'fruto depende do terreno que a acolhe. Jesus não desiste '
        'de semear; cabe a nós preparar o coração, tirar as pedras '
        'e os espinhos das distrações, para que a palavra crie '
        'raiz e dê fruto.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 13,
    inicio: 24,
    fim: 30,
    titulo: 'Trigo e joio',
    texto:
        'No campo do Reino crescem juntos trigo e joio, e o dono '
        'manda esperar a colheita para não arrancar o trigo junto. '
        'Deus é paciente e não julga antes do tempo; a separação '
        'final pertence a ele. A nós cabe crescer como trigo bom, '
        'sem escândalo nem pressa de condenar, confiando na '
        'justiça e na misericórdia do Pai.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 13,
    inicio: 44,
    fim: 46,
    titulo: 'O tesouro escondido',
    texto:
        'Um homem encontra um tesouro escondido no campo e, cheio '
        'de alegria, vende tudo para comprar aquele campo; o '
        'mercador faz o mesmo pela pérola preciosa. O Reino vale '
        'mais que tudo e não se compra com tristeza, mas com '
        'alegria. Quem descobre Cristo percebe que deixar o resto '
        'não é perda, é ganho.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 14,
    inicio: 22,
    fim: 33,
    titulo: 'Jesus sobre as águas',
    texto:
        'De madrugada, Jesus vem ao encontro dos discípulos '
        'caminhando sobre o mar agitado e diz: coragem, sou eu, '
        'não tenhais medo. Pedro caminha sobre as águas enquanto '
        'olha para ele; ao duvidar, começa a afundar e é segurado '
        'pela mão do Senhor. Nas tempestades, a fé é manter os '
        'olhos em Cristo e clamar por socorro.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 15,
    inicio: 21,
    fim: 28,
    titulo: 'A fé da cananeia',
    texto:
        'Uma mulher estrangeira insiste pela filha atormentada e, '
        'mesmo diante do silêncio e de respostas duras, não '
        'desiste: até os cachorrinhos comem das migalhas da mesa. '
        'Jesus elogia sua grande fé e cura a menina. A oração '
        'humilde e perseverante atravessa fronteiras e alcança a '
        'misericórdia de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 16,
    inicio: 13,
    fim: 20,
    titulo: 'Tu és o Cristo',
    texto:
        'Em Cesareia de Filipe, Pedro confessa: tu és o Cristo, o '
        'Filho do Deus vivo. Jesus o chama pedra e promete edificar '
        'sobre ele a sua Igreja, entregando-lhe as chaves do Reino. '
        'A fé da Igreja nasce dessa confissão: Jesus não é apenas '
        'um mestre entre outros, mas o Messias e Senhor da vida.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 16,
    inicio: 24,
    fim: 28,
    titulo: 'Tomar a cruz',
    texto:
        'Quem quiser seguir Jesus deve renunciar a si mesmo, tomar '
        'a sua cruz e segui-lo. Quem guarda a própria vida a '
        'perde; quem a perde por Cristo a encontra. Não se trata '
        'de buscar sofrimento, mas de amar até o fim, sem colocar '
        'nada acima dele, nem mesmo a própria segurança.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 17,
    inicio: 1,
    fim: 9,
    titulo: 'A transfiguração',
    texto:
        'No monte alto, o rosto de Jesus brilha como o sol e suas '
        'roupas ficam brancas como a luz, diante de Moisés e '
        'Elias. A voz do Pai manda: este é meu Filho amado, '
        'escutai-o. A glória antecipa a ressurreição e fortalece '
        'os discípulos para a cruz. Escutar Jesus é o caminho da '
        'vida nova.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 18,
    inicio: 1,
    fim: 5,
    titulo: 'Como as crianças',
    texto:
        'À pergunta sobre quem é o maior no Reino, Jesus coloca '
        'uma criança no meio e diz que é preciso converter-se e '
        'tornar-se como ela. Grandeza, para Deus, é humildade, '
        'confiança e pequenez sem cálculo. Quem acolhe um '
        'pequenino em nome de Jesus acolhe o próprio Jesus.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 18,
    inicio: 21,
    fim: 35,
    titulo: 'Perdoar sem medida',
    texto:
        'Pedro pergunta quantas vezes deve perdoar, e Jesus '
        'responde: setenta vezes sete, ou seja, sempre. A parábola '
        'do servo perdoado de uma dívida imensa, que depois não '
        'perdoa uma dívida pequena, mostra o escândalo de receber '
        'misericórdia sem misericordiar. Quem foi perdoado por Deus '
        'aprende a perdoar de coração.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 19,
    inicio: 16,
    fim: 26,
    titulo: 'O jovem rico',
    texto:
        'Um jovem rico cumpre os mandamentos, mas se afasta triste '
        'quando Jesus lhe pede vender os bens, dar aos pobres e '
        'segui-lo. É mais fácil um camelo passar pelo buraco da '
        'agulha do que um rico entrar no Reino, mas para Deus '
        'tudo é possível. O apego fecha o coração; a graça pode '
        'abri-lo.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 20,
    inicio: 1,
    fim: 16,
    titulo: 'Os operários da vinha',
    texto:
        'O dono da vinha chama operários em horas diferentes e '
        'paga a todos o mesmo salário, provocando a murmuração dos '
        'primeiros. Deus não é injusto: cumpre o combinado e é '
        'generoso com os últimos. A parábola cura a inveja e '
        'ensina que a salvação é dom, não prêmio calculado pelo '
        'tempo de serviço.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 20,
    inicio: 25,
    fim: 28,
    titulo: 'Servir, não dominar',
    texto:
        'Enquanto os discípulos disputam os primeiros lugares, '
        'Jesus inverte a lógica do poder: entre vós não deve ser '
        'assim; quem quiser ser grande seja servo de todos. Ele '
        'mesmo veio não para ser servido, mas para servir e dar a '
        'vida em resgate por muitos. Autoridade cristã é serviço '
        'concreto e humilde.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 21,
    inicio: 1,
    fim: 11,
    titulo: 'Entrada em Jerusalém',
    texto:
        'Jesus entra em Jerusalém montado num jumentinho, aclamado '
        'pela multidão com ramos e hosanas ao Filho de Davi. É um '
        'Rei manso, que vem não com exércitos, mas para dar a '
        'vida. A mesma cidade que o aclama o verá na cruz dias '
        'depois. A fé verdadeira permanece fiel também na hora da '
        'provação.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 22,
    inicio: 34,
    fim: 40,
    titulo: 'O maior mandamento',
    texto:
        'Perguntado sobre o maior mandamento, Jesus resume toda a '
        'Lei e os Profetas: amar a Deus de todo o coração, de toda '
        'a alma e de todo o entendimento, e amar o próximo como a '
        'si mesmo. Não são dois amores rivais: quem ama a Deus de '
        'verdade aprende a amar o irmão.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 24,
    inicio: 36,
    fim: 44,
    titulo: 'Vigiar sempre',
    texto:
        'Ninguém sabe o dia nem a hora da vinda do Filho do Homem, '
        'nem os anjos, mas só o Pai. Como nos dias de Noé, a vida '
        'segue comum e a surpresa chega. Por isso Jesus manda '
        'vigiar e estar preparado. Vigilância cristã não é medo, '
        'mas viver cada dia em graça, fazendo o bem sem adiar.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 25,
    inicio: 1,
    fim: 13,
    titulo: 'As dez virgens',
    texto:
        'Dez virgens esperam o esposo com lâmpadas acesas; cinco '
        'levam óleo de reserva e cinco não. Quando o esposo tarda '
        'e chega à meia-noite, só as prudentes entram para a '
        'festa. O óleo é a fé viva, alimentada na oração e nas '
        'obras. Ninguém pode emprestar a própria preparação na '
        'hora decisiva.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 25,
    inicio: 31,
    fim: 46,
    titulo: 'O juízo final',
    texto:
        'O Filho do Homem separará as nações como o pastor separa '
        'ovelhas e cabritos, e o critério será o amor concreto: '
        'dar de comer, acolher, vestir, visitar. O que fizestes a '
        'um destes meus irmãos mais pequeninos, a mim o fizestes. '
        'Cristo se deixa encontrar nos pobres e sofredores de cada '
        'dia.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 26,
    inicio: 26,
    fim: 30,
    titulo: 'A última ceia',
    texto:
        'Na ceia, Jesus toma o pão e o cálice e diz: isto é o meu '
        'corpo, isto é o meu sangue da aliança, derramado para o '
        'perdão dos pecados. Nasce a Eucaristia, memorial vivo da '
        'sua entrega. Cada missa nos senta a essa mesa: recebemos '
        'Cristo e aprendemos a nos entregar pelos irmãos.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 26,
    inicio: 36,
    fim: 46,
    titulo: 'No Getsêmani',
    texto:
        'No Getsêmani, Jesus sente tristeza mortal e reza: meu Pai, '
        'se for possível, afasta de mim este cálice; contudo, não '
        'seja como eu quero, mas como tu queres. Os discípulos '
        'dormem, mas ele vela e se entrega. A oração na angústia '
        'não elimina a cruz; dá força para abraçá-la com o Pai.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 27,
    inicio: 45,
    fim: 54,
    titulo: 'A morte de Jesus',
    texto:
        'Do meio-dia às três da tarde, trevas cobrem a terra e '
        'Jesus clama o abandono do salmo, entregando o espírito. '
        'O véu do templo se rasga, a terra treme e o centurião '
        'confessa: verdadeiramente este era Filho de Deus. Na cruz, '
        'Deus se revela no amor que se entrega até o fim por nós.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 28,
    inicio: 1,
    fim: 10,
    titulo: 'Ele ressuscitou',
    texto:
        'Ao amanhecer do primeiro dia, as mulheres vão ao túmulo e '
        'ouvem do anjo: não está aqui, ressuscitou. Jesus mesmo '
        'vem ao encontro delas, e elas abraçam seus pés e o '
        'adoram. A ressurreição começa com medo e grande alegria, '
        'e com uma missão: ide anunciar aos irmãos que ele vive.',
  ),
  ComentarioVersiculo(
    livro: 'MAT',
    capitulo: 28,
    inicio: 16,
    fim: 20,
    titulo: 'Ide e fazei discípulos',
    texto:
        'No monte da Galileia, o Ressuscitado envia os onze a '
        'fazer discípulos de todas as nações, batizando em nome do '
        'Pai, do Filho e do Espírito Santo e ensinando a guardar '
        'seus mandamentos. E promete: eu estou convosco todos os '
        'dias, até o fim do mundo. A missão nasce dessa presença.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 1,
    inicio: 1,
    fim: 8,
    titulo: 'Preparar o caminho',
    texto:
        'Marcos abre o evangelho com João Batista no deserto, '
        'anunciando um batismo de conversão para o perdão dos '
        'pecados e apontando para alguém maior, que batizará com '
        'o Espírito Santo. Toda a gente da Judeia acudia a ele. '
        'Preparar o caminho do Senhor começa por reconhecer o '
        'pecado e deixar Deus endireitar a vida.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 1,
    inicio: 9,
    fim: 13,
    titulo: 'Batismo e deserto',
    texto:
        'Jesus é batizado por João no Jordão, vê o céu rasgar-se e '
        'ouve a voz do Pai: tu és meu Filho amado. Logo o Espírito '
        'o conduz ao deserto, onde é tentado por Satanás entre as '
        'feras, servido pelos anjos. Filho amado e combatente: '
        'assim começa a missão, na graça e na luta.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 1,
    inicio: 14,
    fim: 20,
    titulo: 'O Reino está próximo',
    texto:
        'Depois da prisão de João, Jesus anuncia na Galileia: o '
        'tempo se cumpriu e o Reino de Deus está próximo; '
        'convertei-vos e crede no evangelho. Em seguida chama '
        'pescadores que deixam tudo para segui-lo. Conversão e fé '
        'andam juntas: mudar de vida porque Deus se aproximou em '
        'Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 1,
    inicio: 29,
    fim: 39,
    titulo: 'Curar e rezar',
    texto:
        'Em Cafarnaum, Jesus cura a sogra de Pedro e, ao cair da '
        'tarde, muitos doentes e endemoninhados. De madrugada, '
        'porém, retira-se para rezar em lugar deserto e depois '
        'parte para anunciar também nas aldeias vizinhas. Ação e '
        'oração se sustentam: quem serve sem rezar se esgota; quem '
        'reza é enviado a servir.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 2,
    inicio: 1,
    fim: 12,
    titulo: 'O paralítico perdoado',
    texto:
        'Quatro homens descem um paralítico pelo telhado até diante '
        'de Jesus, que primeiro lhe perdoa os pecados e depois o '
        'faz levantar-se e andar. A cura visível confirma a '
        'autoridade invisível de perdoar. A fé dos amigos carrega '
        'quem não consegue andar sozinho: a Igreja intercede e '
        'conduz os feridos a Cristo.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 2,
    inicio: 13,
    fim: 17,
    titulo: 'Médico dos pecadores',
    texto:
        'Jesus chama Levi, o cobrador de impostos, e come em sua '
        'casa com publicanos e pecadores, escandalizando os '
        'escribas. Responde que os sãos não precisam de médico, '
        'mas os doentes, e que veio chamar os pecadores. A mesa '
        'de Cristo é lugar de cura e conversão, não de exclusão.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 3,
    inicio: 13,
    fim: 19,
    titulo: 'Os Doze apóstolos',
    texto:
        'No monte, Jesus chama os que ele quis e constitui os '
        'Doze para ficarem com ele e serem enviados a pregar, com '
        'autoridade sobre os demônios. Antes da missão vem a '
        'companhia: estar com Jesus. Todo apostolado nasce dessa '
        'intimidade; quem não permanece com ele, anuncia a si '
        'mesmo em vez do evangelho.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 4,
    inicio: 35,
    fim: 41,
    titulo: 'A tempestade acalmada',
    texto:
        'Na travessia do lago, uma tempestade enche o barco de '
        'água enquanto Jesus dorme na popa. Acordado pelos '
        'discípulos apavorados, ele repreende o vento e o mar, e '
        'vem uma grande calmaria. Por que tendes medo? Ainda não '
        'tendes fé? Cristo está no barco da Igreja e da vida, '
        'mesmo quando parece dormir.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 5,
    inicio: 25,
    fim: 34,
    titulo: 'Tocar com fé',
    texto:
        'Uma mulher que sofria havia doze anos aproxima-se por '
        'trás na multidão e toca o manto de Jesus, certa de que '
        'ficará curada. Ele percebe a força que saiu dele e a '
        'chama de filha: a tua fé te salvou, vai em paz. Tocar '
        'Cristo com fé, também nos sacramentos, cura e devolve a '
        'dignidade.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 6,
    inicio: 30,
    fim: 44,
    titulo: 'Pão para a multidão',
    texto:
        'Diante de uma multidão como ovelhas sem pastor, Jesus '
        'ensina longamente e depois multiplica cinco pães e dois '
        'peixes para alimentar cinco mil homens, com doze cestos '
        'de sobras. Ele manda os discípulos dar de comer ao povo. '
        'O pouco entregue a Cristo, partilhado, torna-se '
        'abundância para todos.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 8,
    inicio: 27,
    fim: 35,
    titulo: 'Confessar e seguir',
    texto:
        'Pedro confessa que Jesus é o Cristo, mas rejeita o '
        'anúncio da paixão e é repreendido: tu não pensas como '
        'Deus, mas como os homens. Seguir o Messias inclui '
        'renunciar a si, tomar a cruz e perder a vida pelo '
        'evangelho para salvá-la. Fé sem cruz vira religião de '
        'conveniência.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 9,
    inicio: 2,
    fim: 10,
    titulo: 'Escutai o Filho',
    texto:
        'No monte, Jesus se transfigura diante de Pedro, Tiago e '
        'João, conversando com Moisés e Elias, e a nuvem traz a '
        'voz do Pai: este é meu Filho amado, escutai-o. Ao descer, '
        'ele anuncia a ressurreição dos mortos. A glória vista no '
        'monte sustenta o caminho da cruz e da escuta obediente.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 9,
    inicio: 33,
    fim: 37,
    titulo: 'O último de todos',
    texto:
        'Os discípulos discutem quem é o maior, e Jesus, sentado, '
        'ensina que quem quiser ser o primeiro seja o último e '
        'servo de todos. Abraça uma criança e diz que quem acolhe '
        'um pequenino em seu nome acolhe a ele e ao Pai. A '
        'grandeza cristã se mede pelo serviço aos menores.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 10,
    inicio: 13,
    fim: 16,
    titulo: 'Deixai vir as crianças',
    texto:
        'Trazem crianças a Jesus e os discípulos as repreendem, '
        'mas ele se indigna: deixai vir a mim as crianças, porque '
        'delas é o Reino de Deus. Quem não acolhe o Reino como '
        'uma criança não entrará nele. Depois as abraça e abençoa. '
        'A fé é confiança simples de filho nos braços do Pai.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 10,
    inicio: 17,
    fim: 27,
    titulo: 'Uma só coisa falta',
    texto:
        'Um homem corre, ajoelha-se e pergunta pela vida eterna; '
        'Jesus olha para ele com amor e pede que venda tudo, dê '
        'aos pobres e o siga. Ele se afasta triste, pois tinha '
        'muitos bens. Para os homens é impossível, mas para Deus '
        'tudo é possível: só a graça liberta o coração apegado.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 10,
    inicio: 35,
    fim: 45,
    titulo: 'O cálice e o serviço',
    texto:
        'Tiago e João pedem os lugares de honra no Reino, e Jesus '
        'fala do cálice que há de beber e do batismo que há de '
        'receber. Entre os discípulos, grande é quem serve, pois '
        'o Filho do Homem veio para servir e dar a vida em resgate '
        'por muitos. Ambição se cura com a cruz e o serviço.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 10,
    inicio: 46,
    fim: 52,
    titulo: 'Bartimeu enxerga',
    texto:
        'À saída de Jericó, o cego Bartimeu grita por Jesus, filho '
        'de Davi, e não se cala diante da multidão. Lança fora o '
        'manto, levanta-se e pede: Mestre, que eu veja. A sua fé '
        'o salva e ele passa a seguir Jesus pelo caminho. Quem '
        'grita com perseverança é ouvido e curado.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 11,
    inicio: 15,
    fim: 19,
    titulo: 'Casa de oração',
    texto:
        'No templo, Jesus expulsa vendedores e cambistas e derruba '
        'as mesas, citando a Escritura: minha casa será chamada '
        'casa de oração para todas as nações, e vós fizestes dela '
        'um covil de ladrões. O zelo pela casa do Pai purifica o '
        'culto de interesses e devolve a oração ao centro.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 12,
    inicio: 28,
    fim: 34,
    titulo: 'Não longe do Reino',
    texto:
        'Um escriba pergunta pelo primeiro mandamento e Jesus '
        'responde com o amor a Deus de todo o coração e o amor ao '
        'próximo como a si mesmo. O escriba concorda que isso vale '
        'mais que holocaustos, e Jesus lhe diz: não estás longe do '
        'Reino de Deus. Amar é o coração de toda a Lei.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 12,
    inicio: 41,
    fim: 44,
    titulo: 'A viúva pobre',
    texto:
        'Sentado diante do cofre do templo, Jesus observa uma '
        'viúva pobre depositar duas moedinhas e declara que ela '
        'deu mais que todos: os ricos deram do que sobrava, ela '
        'deu tudo o que tinha para viver. Deus mede a oferta pelo '
        'coração e pela entrega, não pelo tamanho da quantia.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 13,
    inicio: 32,
    fim: 37,
    titulo: 'Vigiai sempre',
    texto:
        'Quanto ao dia e à hora, ninguém sabe, nem os anjos, nem o '
        'Filho, mas só o Pai. Por isso Jesus repete: vigiai, pois '
        'não sabeis quando o senhor da casa voltará, como servos '
        'encarregados de sua tarefa. A espera cristã é trabalho '
        'fiel e coração acordado, não curiosidade sobre datas.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 14,
    inicio: 22,
    fim: 25,
    titulo: 'Isto é meu corpo',
    texto:
        'Durante a ceia pascal, Jesus toma o pão, abençoa, parte e '
        'dá aos discípulos: tomai, isto é o meu corpo. Depois o '
        'cálice: isto é o meu sangue da aliança, derramado por '
        'muitos. E promete beber o vinho novo no Reino de Deus. A '
        'Eucaristia é entrega presente e esperança do banquete '
        'eterno.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 14,
    inicio: 32,
    fim: 42,
    titulo: 'Abba, Pai',
    texto:
        'No Getsêmani, Jesus se prostra e reza chamando Deus de '
        'Abba, Pai: tudo te é possível, afasta de mim este cálice; '
        'porém, não o que eu quero, mas o que tu queres. Pedro, '
        'Tiago e João dormem, e ele os desperta: vigiai e orai '
        'para não cairdes em tentação. A entrega nasce da oração '
        'filial.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 15,
    inicio: 33,
    fim: 39,
    titulo: 'Filho de Deus na cruz',
    texto:
        'Ao meio-dia, a treva cobre a terra e Jesus clama o '
        'abandono do salmo, dando um grande grito ao expirar. O '
        'véu do templo se rasga de alto a baixo e o centurião que '
        'o vigiava confessa: verdadeiramente este homem era Filho '
        'de Deus. Marcos revela a identidade de Jesus justamente '
        'na cruz.',
  ),
  ComentarioVersiculo(
    livro: 'MRK',
    capitulo: 16,
    inicio: 1,
    fim: 8,
    titulo: 'O túmulo vazio',
    texto:
        'Maria Madalena, Maria mãe de Tiago e Salomé vão ao túmulo '
        'com aromas e encontram a pedra removida e um jovem de '
        'branco que anuncia: Jesus, o Nazareno crucificado, '
        'ressuscitou, não está aqui. Elas fogem com medo e '
        'espanto. O evangelho termina aberto: cabe ao leitor '
        'anunciar e seguir o Ressuscitado.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 1,
    inicio: 26,
    fim: 38,
    titulo: 'O sim de Maria',
    texto:
        'Em Nazaré, cidade pequena e sem prestígio, o anjo anuncia a '
        'Maria que ela conceberá o Filho do Altíssimo. Ela pergunta, '
        'escuta e se entrega: faça-se em mim segundo a tua palavra. '
        'Deus não força a porta; ele espera um sim livre. A nossa '
        'história com ele também começa assim, escutando e '
        'confiando.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 1,
    inicio: 39,
    fim: 45,
    titulo: 'A visita que alegra',
    texto:
        'Maria parte às pressas para a casa de Isabel, já idosa e '
        'grávida. Ao ouvir a saudação, Isabel sente a criança saltar '
        'de alegria e reconhece nela a mãe do seu Senhor. Quem '
        'carrega Cristo não se fecha em si: vai ao encontro de quem '
        'precisa e leva uma alegria que os outros percebem antes das '
        'palavras.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 1,
    inicio: 46,
    fim: 55,
    titulo: 'O canto dos humildes',
    texto:
        'No Magnificat, Maria louva a Deus que olhou para a sua '
        'pequenez e fez nela grandes coisas. O canto anuncia uma '
        'reviravolta: os soberbos são dispersos, os humildes '
        'elevados, os famintos saciados. É a lógica do Reino, que '
        'Deus cumpre desde Abraão. Louvar assim é aprender a ver o '
        'mundo com os olhos de Deus.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 1,
    inicio: 67,
    fim: 79,
    titulo: 'A aurora que visita',
    texto:
        'Zacarias, recuperada a fala, bendiz a Deus pela visita que '
        'liberta o seu povo e anuncia o filho João como precursor do '
        'Senhor. A imagem final é forte: o sol nascente vem visitar '
        'os que jazem nas trevas e guiar os pés no caminho da paz. '
        'Nenhuma noite da nossa vida fica fora dessa visita.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 2,
    inicio: 8,
    fim: 20,
    titulo: 'Boa notícia aos pastores',
    texto:
        'O nascimento do Salvador é anunciado primeiro a pastores, '
        'gente simples que vigiava o rebanho de noite, e não aos '
        'poderosos de Jerusalém. O sinal é uma criança deitada numa '
        'manjedoura. Eles vão, veem, contam o que ouviram e voltam '
        'glorificando a Deus. A boa notícia continua chegando a quem '
        'está desperto e disposto a se pôr a caminho.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 2,
    inicio: 25,
    fim: 35,
    titulo: 'Simeão e a espada',
    texto:
        'Simeão esperava a consolação de Israel e, ao tomar o menino '
        'nos braços, reconhece a salvação preparada para todos os '
        'povos. Mas anuncia também a Maria que uma espada lhe '
        'traspassará a alma. Seguir Jesus traz luz e também dor: a '
        'fé não poupa do sofrimento, mas dá sentido a ele, porque '
        'Deus cumpre o que promete.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 2,
    inicio: 41,
    fim: 52,
    titulo: 'Na casa do Pai',
    texto:
        'Aos doze anos, Jesus fica em Jerusalém entre os mestres, '
        'ouvindo e perguntando, enquanto os pais o procuram aflitos. '
        'À mãe ele responde que devia estar na casa do Pai. Depois '
        'volta com eles e lhes é submisso, crescendo em sabedoria e '
        'graça. Nele, a obediência a Deus e o amor à família não se '
        'opõem: caminham juntos.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 4,
    inicio: 1,
    fim: 13,
    titulo: 'Tentado no deserto',
    texto:
        'Cheio do Espírito Santo, Jesus é conduzido ao deserto e '
        'tentado no pão, no poder e no espetáculo. A cada proposta '
        'responde com a Escritura, recusando atalhos para a missão. '
        'A tentação não é pecado; ceder a ela, sim. Como ele, '
        'vencemos não pela força bruta, mas permanecendo na Palavra '
        'e na confiança no Pai.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 4,
    inicio: 16,
    fim: 21,
    titulo: 'Hoje se cumpriu',
    texto:
        'Na sinagoga de Nazaré, Jesus lê Isaías: o Espírito do '
        'Senhor está sobre mim, para anunciar a boa nova aos pobres '
        'e libertar os cativos. Depois declara: hoje se cumpriu esta '
        'Escritura. A Palavra não é peça de museu; em Jesus ela '
        'acontece agora, e cada vez que a escutamos com fé, esse '
        'hoje se renova para nós.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 5,
    inicio: 1,
    fim: 11,
    titulo: 'Lançar as redes',
    texto:
        'Depois de uma noite sem pescar nada, Pedro obedece à '
        'palavra de Jesus e lança as redes em pleno dia: a pesca é '
        'tão grande que as redes se rompem. Diante do sinal, Pedro '
        'se reconhece pecador, e Jesus o chama a ser pescador de '
        'homens. A vocação nasce assim: da nossa fraqueza entregue à '
        'palavra dele, que faz o impossível.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 5,
    inicio: 27,
    fim: 32,
    titulo: 'Médico dos doentes',
    texto:
        'Jesus chama Levi, cobrador de impostos desprezado pelo '
        'povo, e senta-se à mesa com publicanos e pecadores. Aos que '
        'murmuram, responde que os sãos não precisam de médico, e '
        'sim os doentes: veio chamar pecadores à conversão. Ninguém '
        'está longe demais para ele. O primeiro passo é deixar-se '
        'encontrar, como Levi, que largou tudo e o seguiu.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 6,
    inicio: 20,
    fim: 26,
    titulo: 'Bem-aventurados e ais',
    texto:
        'Lucas apresenta as bem-aventuranças com dureza profética: '
        'bem-aventurados os pobres, os que têm fome, os que choram; '
        'e ai dos ricos, dos fartos, dos que riem agora. Não é '
        'elogio da miséria, mas anúncio de que o Reino pertence a '
        'quem nada tem para se apoiar senão Deus. Onde está o nosso '
        'tesouro, aí está a nossa segurança.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 6,
    inicio: 27,
    fim: 36,
    titulo: 'Amar os inimigos',
    texto:
        'Jesus pede o que parece impossível: amar os inimigos, fazer '
        'o bem a quem nos odeia, emprestar sem esperar retorno. O '
        'fundamento é o Pai, que é bom até para os ingratos e maus. '
        'Ser misericordioso como ele não é sentimento vago, é '
        'decisão concreta de não devolver o mal com o mal. É assim '
        'que nos tornamos filhos do Altíssimo.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 7,
    inicio: 11,
    fim: 17,
    titulo: 'Compaixão em Naim',
    texto:
        'À porta de Naim, Jesus encontra o cortejo do filho único de '
        'uma viúva. Ninguém lhe pede nada; ele vê, compadece-se e '
        'diz: não chores. Toca o caixão e devolve o jovem à mãe. A '
        'compaixão de Deus não espera ser chamada: ela se aproxima '
        'da nossa dor primeiro. E quem recebe essa visita torna-se '
        'testemunha de que Deus visitou o seu povo.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 7,
    inicio: 36,
    fim: 50,
    titulo: 'Muito amou, muito perdoado',
    texto:
        'Na casa do fariseu Simão, uma mulher conhecida como '
        'pecadora lava os pés de Jesus com lágrimas e os unge com '
        'perfume. Jesus conta a parábola dos dois devedores e '
        'declara: os muitos pecados dela foram perdoados, porque ela '
        'muito amou. O perdão recebido gera amor; e é esse amor, não '
        'o julgamento dos outros, que Jesus olha.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 9,
    inicio: 23,
    fim: 27,
    titulo: 'Tomar a cruz cada dia',
    texto:
        'Depois de anunciar a própria paixão, Jesus diz a todos: '
        'quem quer vir após mim, negue-se a si mesmo, tome a sua '
        'cruz cada dia e siga-me. Não é convite ao sofrimento pelo '
        'sofrimento, mas à entrega diária da própria vida. Quem '
        'guarda a vida para si a perde; quem a perde por ele, a '
        'salva. O seguimento é caminho de cada dia.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 9,
    inicio: 28,
    fim: 36,
    titulo: 'Escutai o meu Filho',
    texto:
        'No monte, enquanto orava, o rosto de Jesus se transfigura e '
        'Moisés e Elias falam com ele da sua partida em Jerusalém. '
        'Pedro quer armar tendas e ficar, mas a nuvem cobre todos e '
        'a voz do Pai ordena: este é o meu Filho, o Eleito; '
        'escutai-o. A glória não dispensa a cruz: ela confirma quem '
        'devemos escutar no caminho até ela.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 10,
    inicio: 25,
    fim: 37,
    titulo: 'O próximo é quem socorre',
    texto:
        'À pergunta sobre quem é o próximo, Jesus responde com a '
        'parábola do homem caído na estrada: sacerdote e levita '
        'passam adiante, e um samaritano, estrangeiro desprezado, '
        'para, cuida das feridas e paga a hospedagem. A pergunta '
        'muda de lado: não é quem merece o meu amor, mas de quem eu '
        'me faço próximo. Vai, e faze o mesmo.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 10,
    inicio: 38,
    fim: 42,
    titulo: 'A melhor parte',
    texto:
        'Marta recebe Jesus e se agita com muitos serviços; Maria '
        'senta-se aos pés dele para escutar a palavra. À queixa de '
        'Marta, Jesus responde com carinho: uma só coisa é '
        'necessária, e Maria escolheu a melhor parte. Não é desprezo '
        'pelo serviço, mas ordem do coração: sem escuta, até o bem '
        'que fazemos vira ansiedade e cobrança.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 11,
    inicio: 1,
    fim: 4,
    titulo: 'Ensina-nos a orar',
    texto:
        'Vendo Jesus orar, um discípulo pede: Senhor, ensina-nos a '
        'orar. Ele entrega o Pai-Nosso na forma breve de Lucas: '
        'santificar o nome, pedir o Reino, o pão de cada dia, o '
        'perdão ligado ao perdão que damos e a proteção na tentação. '
        'Orar não é técnica para convencer Deus, é entrar na relação '
        'de filho que ele mesmo nos ensina.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 11,
    inicio: 9,
    fim: 13,
    titulo: 'O Pai dá o Espírito',
    texto:
        'Pedi e recebereis, buscai e achareis, batei e '
        'abrir-se-vos-á. Jesus fundamenta a insistência na bondade '
        'do Pai: se nós, maus, damos coisas boas aos filhos, quanto '
        'mais o Pai do céu dará o Espírito Santo a quem lhe pede. O '
        'maior dom da oração não é uma coisa, é o próprio Espírito, '
        'que nos faz filhos e nos ensina a pedir bem.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 12,
    inicio: 13,
    fim: 21,
    titulo: 'O rico insensato',
    texto:
        'Um homem pede a Jesus que divida uma herança, e ele conta a '
        'parábola do rico que, diante da colheita abundante, só '
        'pensa em celeiros maiores e em gozar a vida. Naquela noite '
        'a vida lhe é pedida. A insensatez não é ter bens, é viver '
        'como se a vida dependesse deles, sem ser rico diante de '
        'Deus nem partilhar com ninguém.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 12,
    inicio: 22,
    fim: 32,
    titulo: 'Não vos preocupeis',
    texto:
        'Jesus manda olhar os corvos e os lírios: Deus alimenta e '
        'veste a criação, quanto mais cuidará dos seus filhos. A '
        'preocupação não acrescenta um dia à vida; o que importa é '
        'buscar o Reino, pois o Pai se compraz em dá-lo ao pequeno '
        'rebanho. Não é descuido com o trabalho, é confiança: o '
        'essencial já nos foi prometido.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 13,
    inicio: 6,
    fim: 9,
    titulo: 'A figueira e a paciência',
    texto:
        'A figueira plantada na vinha há três anos não dá fruto, e o '
        'dono quer cortá-la. O vinhateiro intercede: deixa-a ainda '
        'este ano, vou cavar em volta e adubar. A parábola fala da '
        'paciência de Deus, que não desiste de nós, mas também da '
        'urgência de frutificar. O tempo que recebemos é graça para '
        'converter a vida, não prazo infinito.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 14,
    inicio: 15,
    fim: 24,
    titulo: 'O banquete e os convidados',
    texto:
        'Na parábola do grande banquete, os convidados arranjam '
        'desculpas: um campo, juntas de bois, um casamento. O senhor '
        'manda então chamar pobres, aleijados, cegos e coxos, e '
        'depois quem estiver pelos caminhos, até encher a casa. O '
        'Reino é festa oferecida a todos; o risco é estar ocupado '
        'demais com as próprias coisas para aceitar o convite.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 15,
    inicio: 1,
    fim: 7,
    titulo: 'A ovelha perdida',
    texto:
        'Aos que murmuram porque Jesus acolhe pecadores e come com '
        'eles, ele conta do pastor que deixa as noventa e nove para '
        'buscar a ovelha perdida e, ao encontrá-la, a carrega nos '
        'ombros cheio de alegria. Assim há mais festa no céu por um '
        'pecador que se converte. Ninguém é número descartável para '
        'Deus: cada um é buscado pessoalmente.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 15,
    inicio: 11,
    fim: 24,
    titulo: 'O pai que corre',
    texto:
        'O filho mais novo pede a herança, parte, desperdiça tudo e, '
        'na miséria, decide voltar ensaiando um discurso de servo. O '
        'pai o vê ainda de longe, corre, abraça e manda preparar a '
        'festa: este meu filho estava morto e reviveu. Deus não '
        'espera de braços cruzados; ele corre ao nosso encontro '
        'antes mesmo de terminarmos de pedir perdão.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 15,
    inicio: 25,
    fim: 32,
    titulo: 'O filho mais velho',
    texto:
        'O filho mais velho, que nunca desobedeceu, recusa-se a '
        'entrar na festa e cobra do pai a recompensa que julga '
        'merecer. O pai sai também a suplicar-lhe: filho, tu estás '
        'sempre comigo e tudo o que é meu é teu. É possível estar '
        'dentro de casa e longe do coração do pai. A parábola fica '
        'aberta: entrar ou não, cabe a nós.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 16,
    inicio: 19,
    fim: 31,
    titulo: 'O rico e Lázaro',
    texto:
        'O rico banqueteava-se cada dia enquanto Lázaro, coberto de '
        'chagas, jazia à sua porta desejando migalhas. Depois da '
        'morte, os lugares se invertem, e nem um sinal '
        'extraordinário convenceria quem não escuta Moisés e os '
        'profetas. A parábola denuncia a cegueira de quem tem tudo e '
        'não vê o pobre à porta. A conversão começa enxergando quem '
        'está ao lado.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 17,
    inicio: 11,
    fim: 19,
    titulo: 'Um só voltou para agradecer',
    texto:
        'Dez leprosos são purificados no caminho, mas só um volta '
        'glorificando a Deus e se prostra aos pés de Jesus: e era '
        'samaritano, estrangeiro. Jesus pergunta pelos outros nove e '
        'diz ao que voltou: a tua fé te salvou. Receber a graça é '
        'dom; voltar para agradecer transforma cura em salvação. A '
        'gratidão é a memória do coração que reconhece o Doador.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 18,
    inicio: 9,
    fim: 14,
    titulo: 'O publicano justificado',
    texto:
        'Dois homens sobem ao templo para orar. O fariseu enumera os '
        'próprios méritos e despreza os outros; o publicano, de '
        'longe, bate no peito e só pede: ó Deus, tem piedade de mim, '
        'pecador. É este que volta justificado. Diante de Deus, não '
        'conta o currículo religioso, mas o coração humilde que se '
        'reconhece necessitado de misericórdia.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 18,
    inicio: 35,
    fim: 43,
    titulo: 'Jesus, filho de Davi',
    texto:
        'Perto de Jericó, um cego mendigo ouve que Jesus passa e '
        'grita: Jesus, filho de Davi, tem piedade de mim. Mandam-no '
        'calar, mas ele grita mais alto. Jesus para, pergunta o que '
        'ele quer e lhe devolve a vista: a tua fé te salvou. A '
        'oração perseverante, que não se cala diante dos obstáculos, '
        'faz Jesus parar também no nosso caminho.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 19,
    inicio: 1,
    fim: 10,
    titulo: 'Hoje, em tua casa',
    texto:
        'Zaqueu, chefe dos cobradores de impostos e homem rico, sobe '
        'numa árvore para ver Jesus passar. Jesus levanta os olhos e '
        'se convida: hoje devo ficar em tua casa. Acolhido com '
        'alegria, Zaqueu reparte os bens e restitui o que roubou. A '
        'salvação que entra em casa transforma a vida e o bolso: '
        'quem encontra Jesus aprende a reparar o mal feito.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 19,
    inicio: 28,
    fim: 40,
    titulo: 'Bendito o que vem',
    texto:
        'Jesus entra em Jerusalém montado num jumentinho, e a '
        'multidão dos discípulos estende mantos pelo caminho e louva '
        'a Deus: bendito o rei que vem em nome do Senhor. Aos '
        'fariseus que pedem silêncio, ele responde que, se eles se '
        'calarem, as pedras gritarão. É entrada de rei manso, que '
        'vem não para dominar, mas para entregar a vida.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 22,
    inicio: 14,
    fim: 20,
    titulo: 'Isto é o meu corpo',
    texto:
        'Na última ceia, Jesus toma o pão, dá graças, parte e diz: '
        'isto é o meu corpo, que é dado por vós; fazei isto em '
        'memória de mim. E o cálice: a nova aliança no meu sangue, '
        'derramado por vós. A Eucaristia nasce aqui, como dom e '
        'mandamento: cada missa torna presente esse amor que se '
        'entrega até o fim por nós.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 22,
    inicio: 39,
    fim: 46,
    titulo: 'Não a minha vontade',
    texto:
        'No monte das Oliveiras, Jesus ora em agonia: Pai, se '
        'queres, afasta de mim este cálice; contudo, não se faça a '
        'minha vontade, mas a tua. Um anjo o conforta, e o suor se '
        'torna como gotas de sangue. Ele conhece o medo por dentro e '
        'nos ensina a atravessá-lo orando, não fugindo. Aos '
        'discípulos sonolentos, pede: orai para não cairdes em '
        'tentação.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 23,
    inicio: 33,
    fim: 43,
    titulo: 'Hoje estarás comigo',
    texto:
        'Crucificado entre dois malfeitores, Jesus perdoa os que o '
        'executam e acolhe o ladrão arrependido que só lhe pede: '
        'lembra-te de mim quando vieres no teu Reino. A resposta é '
        'imediata: hoje estarás comigo no paraíso. Nem no último '
        'instante é tarde para se voltar para ele. A misericórdia de '
        'Deus não conhece prazo vencido.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 24,
    inicio: 1,
    fim: 12,
    titulo: 'Ele não está aqui',
    texto:
        'Ao amanhecer do primeiro dia da semana, as mulheres vão ao '
        'túmulo com perfumes e encontram a pedra removida e o corpo '
        'ausente. Dois mensageiros perguntam: por que buscais entre '
        'os mortos aquele que vive? Ele não está aqui, ressuscitou. '
        'Elas anunciam aos apóstolos, que julgam delírio, mas Pedro '
        'corre ao túmulo. A fé na ressurreição começa escutando '
        'testemunhas improváveis.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 24,
    inicio: 13,
    fim: 35,
    titulo: 'Coração ardendo em Emaús',
    texto:
        'Dois discípulos deixam Jerusalém desiludidos, e o '
        'Ressuscitado caminha com eles sem ser reconhecido, '
        'explicando as Escrituras. À mesa, ao partir o pão, os olhos '
        'se abrem: era ele. O coração ardia enquanto ele falava pelo '
        'caminho. É o retrato da nossa fé: a Palavra acende, a '
        'Eucaristia revela, e a missão recomeça na mesma hora, de '
        'volta à comunidade.',
  ),
  ComentarioVersiculo(
    livro: 'LUK',
    capitulo: 24,
    inicio: 36,
    fim: 49,
    titulo: 'Paz a vós',
    texto:
        'Jesus aparece no meio dos discípulos assustados e diz: paz '
        'a vós. Mostra as mãos e os pés, come diante deles e abre a '
        'inteligência para entenderem as Escrituras. Depois os envia '
        'como testemunhas e promete a força do alto, o Espírito '
        'Santo. O Ressuscitado não guarda a vitória para si: ele a '
        'entrega em missão a quem antes fugiu.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 1,
    inicio: 1,
    fim: 5,
    titulo: 'No princípio, a Palavra',
    texto:
        'João começa antes de Belém: no princípio era a Palavra, e a '
        'Palavra estava com Deus e era Deus. Por ela tudo foi feito, '
        'e nela estava a vida, luz dos homens. A luz brilha nas '
        'trevas, e as trevas não a venceram. Jesus não é um mestre a '
        'mais: é o próprio Deus que vem ao nosso encontro desde a '
        'eternidade.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 1,
    inicio: 9,
    fim: 14,
    titulo: 'A Palavra se fez carne',
    texto:
        'A luz verdadeira veio ao mundo, foi rejeitada pelos seus, '
        'mas a quem a acolhe dá o poder de se tornar filho de Deus. '
        'E a Palavra se fez carne e habitou entre nós, cheia de '
        'graça e de verdade. Deus não nos salva de longe: ele assume '
        'a nossa carne, a nossa história e a nossa fragilidade. Aí '
        'está o coração da fé cristã.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 1,
    inicio: 35,
    fim: 42,
    titulo: 'Vinde e vede',
    texto:
        'João Batista aponta Jesus como o Cordeiro de Deus, e dois '
        'discípulos o seguem. À pergunta sobre onde mora, Jesus '
        'responde: vinde e vede. André, depois de estar com ele, '
        'corre a buscar o irmão Simão: encontramos o Messias. A fé '
        'nasce de um encontro e logo vira anúncio a quem amamos. '
        'Ninguém guarda Jesus só para si.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 2,
    inicio: 1,
    fim: 11,
    titulo: 'Fazei o que ele disser',
    texto:
        'Nas bodas de Caná, falta o vinho e Maria intercede: eles '
        'não têm mais vinho. Aos servos, ela deixa a regra de ouro: '
        'fazei tudo o que ele vos disser. Jesus transforma a água em '
        'vinho excelente, e os discípulos creem nele. O primeiro '
        'sinal acontece numa festa de casamento: Deus quer a nossa '
        'alegria cheia, não pela metade.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 2,
    inicio: 13,
    fim: 22,
    titulo: 'A casa do Pai',
    texto:
        'Jesus expulsa do templo os vendedores e cambistas: não '
        'façais da casa de meu Pai uma casa de comércio. Ao pedido '
        'de um sinal, responde: destruí este templo e em três dias o '
        'levantarei, falando do próprio corpo. O lugar do encontro '
        'com Deus não é um mercado de favores: é a pessoa de Jesus, '
        'morto e ressuscitado por nós.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 3,
    inicio: 1,
    fim: 8,
    titulo: 'Nascer do alto',
    texto:
        'Nicodemos, fariseu e chefe dos judeus, procura Jesus de '
        'noite e ouve algo desconcertante: é preciso nascer do alto, '
        'da água e do Espírito, para entrar no Reino de Deus. O '
        'vento sopra onde quer; assim é quem nasceu do Espírito. A '
        'fé não é apenas melhorar o que somos: é receber uma vida '
        'nova, que só Deus pode gerar em nós.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 3,
    inicio: 14,
    fim: 21,
    titulo: 'Deus amou o mundo',
    texto:
        'Como Moisés levantou a serpente no deserto, assim o Filho '
        'do Homem será levantado, para que quem nele crê tenha a '
        'vida eterna. Deus amou tanto o mundo que deu o seu Filho '
        'único, não para condenar, mas para salvar. A cruz é a '
        'medida desse amor. Diante dela, a decisão é nossa: vir para '
        'a luz ou preferir as trevas.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 4,
    inicio: 19,
    fim: 26,
    titulo: 'Adorar em espírito e verdade',
    texto:
        'A samaritana pergunta onde se deve adorar, neste monte ou '
        'em Jerusalém. Jesus responde que chega a hora em que os '
        'verdadeiros adoradores adorarão o Pai em espírito e '
        'verdade, e se revela a ela: sou eu, o Messias, que falo '
        'contigo. Deus não se deixa prender a um lugar: ele procura '
        'quem o adore com o coração inteiro.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 5,
    inicio: 1,
    fim: 9,
    titulo: 'Levanta-te e anda',
    texto:
        'Junto à piscina de Betesda, um homem doente há trinta e '
        'oito anos espera alguém que o mergulhe na água. Jesus lhe '
        'pergunta: queres ficar curado? E ordena: levanta-te, pega a '
        'tua maca e anda. Na hora ele fica curado. Deus nos alcança '
        'onde a espera já virou resignação, e a palavra dele põe de '
        'pé quem não tinha ninguém.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 6,
    inicio: 1,
    fim: 15,
    titulo: 'Cinco pães e dois peixes',
    texto:
        'Diante da multidão faminta, André apresenta o pouco de um '
        'menino: cinco pães e dois peixes. Jesus dá graças, reparte, '
        'e todos comem à vontade, sobrando ainda doze cestos. O '
        'milagre começa com o pouco entregue nas mãos dele. O que '
        'temos parece nada, mas partilhado com fé se torna alimento '
        'para muitos. E Jesus foge de ser feito rei à força.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 6,
    inicio: 35,
    fim: 40,
    titulo: 'O pão da vida',
    texto:
        'Jesus se apresenta: eu sou o pão da vida; quem vem a mim '
        'não terá fome, e quem crê em mim nunca terá sede. Ele não '
        'veio fazer a própria vontade, mas a do Pai, que quer que '
        'nenhum dos que lhe foram dados se perca. A nossa fome mais '
        'profunda não se sacia com coisas: ela pede uma pessoa, e '
        'essa pessoa é ele.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 6,
    inicio: 51,
    fim: 58,
    titulo: 'Quem come a minha carne',
    texto:
        'Jesus aprofunda o discurso: o pão que ele dará é a sua '
        'carne, para a vida do mundo; quem come a sua carne e bebe o '
        'seu sangue tem a vida eterna e permanece nele. É a promessa '
        'da Eucaristia, escândalo para muitos ouvintes. Deus não se '
        'contenta em nos visitar: ele quer ser nosso alimento e '
        'morar em nós.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 6,
    inicio: 60,
    fim: 69,
    titulo: 'A quem iremos, Senhor',
    texto:
        'O discurso do pão da vida é duro, e muitos discípulos se '
        'afastam. Jesus pergunta aos Doze se também querem ir '
        'embora. Pedro responde por todos: Senhor, a quem iremos? Tu '
        'tens palavras de vida eterna. Seguir Jesus nem sempre é '
        'compreender tudo; é reconhecer que fora dele não há vida '
        'verdadeira e ficar, mesmo sem entender.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 7,
    inicio: 37,
    fim: 39,
    titulo: 'Rios de água viva',
    texto:
        'No último dia da festa, Jesus se levanta e grita: se alguém '
        'tem sede, venha a mim e beba. Do interior de quem crê '
        'correrão rios de água viva. João explica: ele falava do '
        'Espírito, que os crentes receberiam depois da sua '
        'glorificação. A fé não é cisterna fechada: quem recebe o '
        'Espírito torna-se fonte para os outros.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 8,
    inicio: 1,
    fim: 11,
    titulo: 'Nem eu te condeno',
    texto:
        'Trazem a Jesus uma mulher surpreendida em adultério, '
        'esperando a condenação. Ele escreve no chão e diz: quem não '
        'tiver pecado atire a primeira pedra. Um a um, todos se '
        'retiram. À mulher, Jesus declara: nem eu te condeno; vai e '
        'não peques mais. Misericórdia e verdade andam juntas: ele '
        'não aprova o pecado, mas salva a pecadora.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 8,
    inicio: 12,
    fim: 12,
    titulo: 'Luz do mundo',
    texto:
        'Eu sou a luz do mundo; quem me segue não andará nas trevas, '
        'mas terá a luz da vida. Jesus não oferece apenas bons '
        'conselhos para clarear o caminho: ele mesmo é a luz. '
        'Segui-lo é sair da escuridão das escolhas erradas e '
        'enxergar a vida como ela é, com verdade e esperança. Onde '
        'ele entra, nada precisa ficar escondido.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 8,
    inicio: 31,
    fim: 36,
    titulo: 'A verdade liberta',
    texto:
        'Se permanecerdes na minha palavra, sereis verdadeiramente '
        'meus discípulos, conhecereis a verdade e a verdade vos '
        'libertará. Jesus fala de uma escravidão mais funda que a '
        'política: quem comete pecado é escravo do pecado. Só o '
        'Filho pode libertar de verdade. Permanecer na palavra dele '
        'é o caminho diário dessa liberdade que ninguém nos tira.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 9,
    inicio: 35,
    fim: 41,
    titulo: 'Eu creio, Senhor',
    texto:
        'Expulso da sinagoga por defender quem o curou, o cego de '
        'nascença é encontrado por Jesus, que se revela como o Filho '
        'do Homem. Ele responde: eu creio, Senhor, e o adora. Já os '
        'fariseus, que dizem enxergar, permanecem no pecado. Há uma '
        'cegueira pior que a dos olhos: a de quem se julga justo e '
        'não precisa de ninguém.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 10,
    inicio: 1,
    fim: 10,
    titulo: 'Eu sou a porta',
    texto:
        'Jesus se apresenta como a porta das ovelhas: quem entra por '
        'ele será salvo, entrará e sairá e encontrará pastagem. O '
        'ladrão vem para roubar, matar e destruir; ele veio para que '
        'tenhamos vida, e vida em abundância. Nem toda voz que nos '
        'chama quer o nosso bem. A dele se reconhece porque conduz à '
        'vida plena.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 10,
    inicio: 11,
    fim: 18,
    titulo: 'O bom pastor',
    texto:
        'Eu sou o bom pastor: o bom pastor dá a vida pelas ovelhas, '
        'ao contrário do mercenário, que foge diante do lobo. Jesus '
        'conhece as suas ovelhas e é conhecido por elas, e sonha com '
        'um só rebanho e um só pastor. Ninguém tira a vida dele: ele '
        'a entrega livremente. Ser dele é ser conhecido pelo nome e '
        'guardado com amor.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 11,
    inicio: 17,
    fim: 27,
    titulo: 'Eu sou a ressurreição',
    texto:
        'Marta sai ao encontro de Jesus com a dor da morte do irmão: '
        'se estivesses aqui, meu irmão não teria morrido. Jesus lhe '
        'revela: eu sou a ressurreição e a vida; quem crê em mim, '
        'mesmo que morra, viverá. E ela professa a fé: sim, Senhor, '
        'eu creio que tu és o Cristo. A esperança cristã tem rosto e '
        'nome.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 11,
    inicio: 32,
    fim: 44,
    titulo: 'Lázaro, vem para fora',
    texto:
        'Diante do túmulo de Lázaro, Jesus se comove e chora: o '
        'Filho de Deus não é indiferente à nossa dor. Depois, com '
        'voz forte, chama: Lázaro, vem para fora. E manda desatar as '
        'faixas do que voltou à vida. Ele é Senhor também da morte. '
        'E à comunidade cabe ajudar a desamarrar quem ele liberta.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 12,
    inicio: 1,
    fim: 8,
    titulo: 'O perfume de Maria',
    texto:
        'Em Betânia, Maria unge os pés de Jesus com perfume '
        'caríssimo e os enxuga com os cabelos; a casa se enche da '
        'fragrância. Judas critica o desperdício, mas Jesus a '
        'defende: ela guardou isso para o dia da minha sepultura. O '
        'amor verdadeiro não calcula custo. Há gestos que só o '
        'coração entende, e Jesus os recebe com gratidão.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 12,
    inicio: 20,
    fim: 26,
    titulo: 'O grão de trigo',
    texto:
        'Alguns gregos querem ver Jesus, e ele anuncia a sua hora: '
        'se o grão de trigo não cair na terra e morrer, fica só; '
        'mas, se morrer, produz muito fruto. Quem ama a própria vida '
        'a perde; quem a entrega a conserva para a vida eterna. A '
        'fecundidade do Reino passa pela entrega, não pelo acúmulo. '
        'É a lei da cruz e da nossa vida.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 13,
    inicio: 1,
    fim: 15,
    titulo: 'Lavar os pés',
    texto:
        'Sabendo que chegara a sua hora, Jesus se levanta da mesa, '
        'tira o manto e lava os pés dos discípulos, serviço de '
        'escravo. A Pedro, que resiste, diz que sem isso não terá '
        'parte com ele. Depois deixa o exemplo: como eu fiz, fazei '
        'também vós. A grandeza no Reino se mede pela toalha na '
        'cintura, não pelo lugar de honra.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 13,
    inicio: 31,
    fim: 35,
    titulo: 'Um mandamento novo',
    texto:
        'Saído Judas, Jesus entrega o mandamento novo: amai-vos uns '
        'aos outros como eu vos amei. O critério não é mais apenas '
        'amar o próximo como a si mesmo, mas com a medida do amor '
        'dele, que vai até a cruz. Nisto todos reconhecerão os seus '
        'discípulos: não por discursos, mas pelo amor concreto entre '
        'eles. É a nossa identidade.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 14,
    inicio: 1,
    fim: 7,
    titulo: 'Caminho, verdade e vida',
    texto:
        'Não se perturbe o vosso coração: credes em Deus, crede '
        'também em mim. Jesus promete preparar lugar na casa do Pai '
        'e voltar para nos levar consigo. A Tomé, que não sabe o '
        'caminho, ele responde: eu sou o caminho, a verdade e a '
        'vida. Não seguimos um mapa, seguimos uma pessoa. Quem o '
        'conhece, conhece também o Pai.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 14,
    inicio: 15,
    fim: 21,
    titulo: 'Não vos deixarei órfãos',
    texto:
        'Se me amais, guardareis os meus mandamentos, diz Jesus, e '
        'promete outro Defensor, o Espírito da verdade, que estará '
        'conosco para sempre. Não vos deixarei órfãos: voltarei a '
        'vós. Amar Jesus e guardar a sua palavra são a mesma coisa, '
        'e quem o ama é amado pelo Pai, que nele faz morada. Deus '
        'quer habitar em nós.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 14,
    inicio: 25,
    fim: 27,
    titulo: 'Deixo-vos a paz',
    texto:
        'Jesus promete que o Espírito Santo ensinará tudo e '
        'recordará tudo o que ele disse. E deixa a sua herança: '
        'deixo-vos a paz, a minha paz vos dou; não como o mundo a '
        'dá. Não se perturbe nem se acovarde o vosso coração. A paz '
        'dele não é ausência de problemas, é presença dele no meio '
        'deles, guardando o coração.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 15,
    inicio: 1,
    fim: 8,
    titulo: 'Permanecer na videira',
    texto:
        'Eu sou a videira verdadeira e vós, os ramos. Quem permanece '
        'em mim e eu nele, esse dá muito fruto, porque sem mim nada '
        'podeis fazer. O Pai poda o ramo que frutifica, para que '
        'frutifique mais. A vida cristã não é esforço solitário: é '
        'permanecer ligado a Jesus pela oração, pela palavra e pelos '
        'sacramentos, e deixar a seiva dele circular.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 15,
    inicio: 9,
    fim: 17,
    titulo: 'Já não servos, amigos',
    texto:
        'Permanecei no meu amor, pede Jesus, e o mandamento é este: '
        'amai-vos uns aos outros como eu vos amei. Ninguém tem maior '
        'amor do que quem dá a vida pelos amigos. Ele já não nos '
        'chama servos, mas amigos, porque nos deu a conhecer o que '
        'ouviu do Pai. E nos escolheu para dar fruto que permaneça. '
        'A amizade com ele é dom e missão.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 16,
    inicio: 5,
    fim: 15,
    titulo: 'O Espírito da verdade',
    texto:
        'Jesus anuncia que a sua partida é vantagem para os '
        'discípulos: se ele não for, o Defensor não virá. O Espírito '
        'convencerá o mundo do pecado, da justiça e do juízo, e '
        'guiará os discípulos à verdade plena, sem falar por si, mas '
        'anunciando o que ouvir. A Igreja não caminha sozinha nem às '
        'cegas: o Espírito a conduz por dentro.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 17,
    inicio: 20,
    fim: 26,
    titulo: 'Que todos sejam um',
    texto:
        'Na oração sacerdotal, Jesus reza não só pelos discípulos, '
        'mas por todos os que crerão pela palavra deles: que todos '
        'sejam um, como o Pai está nele e ele no Pai, para que o '
        'mundo creia. A unidade dos cristãos não é enfeite: é '
        'condição para o anúncio ser crível. E ele quer que '
        'estejamos com ele onde ele está.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 18,
    inicio: 33,
    fim: 38,
    titulo: 'O que é a verdade',
    texto:
        'Diante de Pilatos, Jesus declara: o meu Reino não é deste '
        'mundo; se fosse, os meus servos lutariam. Ele veio ao mundo '
        'para dar testemunho da verdade, e quem é da verdade escuta '
        'a sua voz. Pilatos pergunta o que é a verdade e sai sem '
        'esperar resposta. A verdade estava diante dele, de pé e '
        'amarrada. Escutá-la exige ficar e olhar.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 19,
    inicio: 25,
    fim: 30,
    titulo: 'Tudo está consumado',
    texto:
        'Junto à cruz estão Maria e o discípulo amado. Jesus os '
        'entrega um ao outro: mulher, eis o teu filho; eis a tua '
        'mãe. Depois diz: tenho sede, recebe o vinagre e declara: '
        'tudo está consumado. Inclinando a cabeça, entrega o '
        'espírito. A obra da salvação se cumpre no amor até o fim, e '
        'Maria nos é dada como mãe nesse momento.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 20,
    inicio: 1,
    fim: 10,
    titulo: 'Viu e acreditou',
    texto:
        'Maria Madalena encontra a pedra removida e corre a avisar '
        'Pedro e o outro discípulo. Eles correm ao túmulo: veem as '
        'faixas no chão e o sudário dobrado à parte. O discípulo '
        'amado viu e acreditou, mesmo sem ainda compreender a '
        'Escritura. A fé pascal nasce de sinais lidos com amor. O '
        'túmulo vazio não é fim da história: é começo.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 20,
    inicio: 11,
    fim: 18,
    titulo: 'Maria, pelo nome',
    texto:
        'Maria Madalena chora junto ao túmulo e confunde Jesus com o '
        'jardineiro, até que ele a chama pelo nome: Maria. Ela se '
        'volta e responde: Raboni, Mestre. Jesus a envia como '
        'primeira testemunha da ressurreição aos irmãos. O '
        'Ressuscitado nos conhece pelo nome e nos envia. Quem o '
        'encontra de verdade não pode guardar a notícia só para si.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 20,
    inicio: 19,
    fim: 23,
    titulo: 'Recebei o Espírito Santo',
    texto:
        'Na tarde do primeiro dia, com as portas fechadas por medo, '
        'Jesus aparece no meio dos discípulos: paz a vós. Mostra as '
        'mãos e o lado, envia-os como o Pai o enviou e sopra sobre '
        'eles: recebei o Espírito Santo. A quem perdoardes os '
        'pecados, serão perdoados. A Igreja nasce do sopro do '
        'Ressuscitado, com missão e poder de perdoar.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 20,
    inicio: 24,
    fim: 29,
    titulo: 'Meu Senhor e meu Deus',
    texto:
        'Tomé não estava presente e exige tocar as chagas para crer. '
        'Oito dias depois, Jesus volta e o convida: põe aqui o dedo '
        'e vê as minhas mãos; não sejas incrédulo, mas crente. Tomé '
        'professa a fé mais alta: meu Senhor e meu Deus. E Jesus '
        'declara bem-aventurados os que creem sem ter visto: somos '
        'nós, sustentados pelo testemunho deles.',
  ),
  ComentarioVersiculo(
    livro: 'JHN',
    capitulo: 21,
    inicio: 15,
    fim: 19,
    titulo: 'Apascenta as minhas ovelhas',
    texto:
        'Junto ao lago, o Ressuscitado pergunta três vezes a Pedro: '
        'tu me amas? Às três negações correspondem três confissões '
        'de amor, e a cada uma, uma missão: apascenta as minhas '
        'ovelhas. Depois anuncia a morte com que Pedro glorificará a '
        'Deus e renova o chamado: segue-me. A queda não é a última '
        'palavra: o amor confiante recomeça o caminho.',
  ),
];

/// Comentários que cobrem um versículo (pode haver mais de um quando
/// as faixas se cruzam numa próxima leva).
List<ComentarioVersiculo> comentariosDoVersiculo(
  String livroCodigo,
  int capitulo,
  int versiculo,
) => [
  for (final comentario in comentariosBiblia)
    if (comentario.contem(livroCodigo, capitulo, versiculo)) comentario,
];

bool versiculoTemComentario(String livroCodigo, int capitulo, int versiculo) =>
    comentariosDoVersiculo(livroCodigo, capitulo, versiculo).isNotEmpty;

/// Livros que já têm comentário, na ordem em que aparecem.
List<String> get livrosComComentario {
  final livros = <String>[];
  for (final comentario in comentariosBiblia) {
    if (!livros.contains(comentario.livro)) livros.add(comentario.livro);
  }
  return livros;
}

/// Quantos versículos distintos já têm comentário.
int get versiculosComComentario {
  final versiculos = <String>{};
  for (final comentario in comentariosBiblia) {
    for (var v = comentario.inicio; v <= comentario.fim; v++) {
      versiculos.add('${comentario.livro}|${comentario.capitulo}|$v');
    }
  }
  return versiculos.length;
}
