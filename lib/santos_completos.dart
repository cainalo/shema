/// Páginas completas de santos (leva martirológio 2026-12-22):
/// história em parágrafos próprios, oração tradicional, atributos
/// e pintura clássica real verificada (domínio público, sem marca
/// d'água; créditos em CREDITOS.md). A rotina diária vai completando
/// os demais; sem entrada aqui, a página mostra os fatos da base.
///
/// Regra do perfil (Cainã, 2026-12-23): cada parte é uma parte
/// DIFERENTE da vida do santo, sem repetir o mesmo conteúdo em
/// formatos diferentes. Bio diz quem ele é; destaques/stories
/// são o dia a dia dele (selfie/cena, frase curta, imagem e
/// música); publicações são momentos marcantes datados, oração
/// fixada e frase com fonte; História é a vida inteira em texto
/// corrido. Fato que aparece numa parte, nas outras só é
/// mencionado de passagem, nunca recontado igual.
///
/// Nome (Cainã, 2026-12-23): nome de santo sempre traduzido,
/// na forma tradicional portuguesa (ex.: São João Câncio em
/// 23/12), mesmo quando o calendário atual usa a forma
/// estrangeira/de origem (João de Kęty) — essa só como menção
/// secundária, uma vez, na bio ou na História. Vale para
/// página, Liturgia, lista/busca e notificações.
///
/// Dia com dois ou mais santos (Cainã, 2026-12-23): cada
/// santo tem seu próprio perfil completo e separado — bio,
/// stories, feed e História próprios, sem misturar nem
/// repetir o do outro; a troca entre eles é pelos chips.
/// Entrada combinada num nome só se separa em uma por santo
/// nomeado quando chegar a vez do dia.
library;

/// Tela curta de um story do perfil do santo: situação real da
/// vida, contada em poucas linhas. Só fato verificado.
class SantoTelaStory {
  const SantoTelaStory(
    this.titulo,
    this.texto, {
    this.quando = '',
    this.imagem = '',
  });
  final String titulo;

  /// Frase curta do momento, como legenda de story: o santo
  /// mostrando o dia a dia dele (Cainã, 2026-12-23).
  final String texto;
  final String quando; // ano/local, quando conhecido

  /// Cena do dia a dia em tela cheia (assets/santos_b64/),
  /// gerada das características pesquisadas; sem imagem, a
  /// tela fica no texto sobre a caverna.
  final String imagem;
}

/// Destaque (círculo) do perfil: História, Oração, situações...
class SantoDestaque {
  const SantoDestaque(this.titulo, this.telas);
  final String titulo;
  final List<SantoTelaStory> telas;
}

/// Publicação do feed do perfil: momento datado, frase com fonte
/// ou foto/pintura com legenda. Texto sem card, sobre a caverna.
class SantoPost {
  const SantoPost({
    required this.titulo,
    required this.texto,
    this.quando = '',
    this.imagem = '',
    this.legenda = '',
  });
  final String titulo;
  final String texto;
  final String quando;
  final String imagem;
  final String legenda;
}

class SantoCompleto {
  const SantoCompleto({
    this.historia = const [],
    this.oracao = '',
    this.atributos = '',
    this.imagem = '',
    this.imagemCredito = '',
    this.arroba = '',
    this.bio = '',
    this.localAnos = '',
    this.destaques = const [],
    this.posts = const [],
  });
  final List<String> historia;
  final String oracao;
  final String atributos;
  final String imagem;
  final String imagemCredito;

  /// Perfil social do santo (Cainã, 2026-12-22): @ fictício e
  /// reverente, bio curta fiel, destaques em stories e feed de
  /// momentos. Nada inventado: frase só com fonte, fato só
  /// verificado; sem dado, o destaque/post simplesmente não entra.
  final String arroba;
  final String bio;
  final String localAnos;
  final List<SantoDestaque> destaques;
  final List<SantoPost> posts;
}

const santosCompletos = <String, SantoCompleto>{
  'São Francisco de Assis': SantoCompleto(
    arroba: '@francisco.deassis',
    bio: 'Pobre de Assis, irmão de todas as criaturas. Viver o Evangelho sem nada de próprio.',
    localAnos: 'Assis, Itália · 1181–1226',
    destaques: [
      SantoDestaque('Conversão', [
        SantoTelaStory(
          'O crucifixo falou',
          'Diante do crucifixo da igrejinha de São Damião, Francisco ouviu: «Vai e reconstrói a minha Igreja».',
          quando: 'São Damião, Assis',
        ),
        SantoTelaStory(
          'Renúncia',
          'Diante do pai e do bispo, devolveu tudo: dinheiro, roupas, herança. Saiu pobre, livre para seguir Cristo pobre.',
        ),
      ]),
      SantoDestaque('Pobres', [
        SantoTelaStory(
          'Entre os leprosos',
          'O jovem que tinha horror a leprosos passou a cuidar deles com as próprias mãos.',
        ),
        SantoTelaStory(
          'Sem bolsa nem bastão',
          'Ao ouvir o Evangelho do envio dos apóstolos, entendeu o caminho: nada de próprio, só o Evangelho à letra.',
        ),
      ]),
      SantoDestaque('Paz', [
        SantoTelaStory(
          'Diante do sultão',
          'Em plena cruzada, atravessou as linhas de guerra para falar de paz com o sultão do Egito.',
          quando: '1219 · Egito',
        ),
        SantoTelaStory(
          'Reconciliador',
          'Pregava a paz e reconciliava inimigos por onde passava.',
        ),
      ]),
      SantoDestaque('Criaturas', [
        SantoTelaStory(
          'Irmão sol, irmã lua',
          'Chamava o sol de irmão e a lua de irmã: em toda criatura via um dom do Pai.',
        ),
        SantoTelaStory(
          'Cântico',
          'Cego e doente, ditou o Cântico das Criaturas, louvor a Deus por tudo o que existe.',
        ),
      ]),
      SantoDestaque('Chagas', [
        SantoTelaStory(
          'Monte Alverne',
          'Recebeu os estigmas, as chagas de Cristo no próprio corpo.',
          quando: '1224 · Alverne',
        ),
        SantoTelaStory(
          'Morreu cantando',
          'Na noite de 3 para 4 de outubro de 1226, morreu cantando. Canonizado dois anos depois.',
          quando: '1226 · Assis',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        quando: '1223 · Greccio',
        titulo: 'O primeiro presépio',
        texto: 'Francisco montou em Greccio o primeiro presépio vivo, para que todos vissem com os olhos a pobreza do nascimento de Jesus.',
      ),
      SantoPost(
        quando: '1219 · Egito',
        titulo: 'Paz no meio da guerra',
        texto: 'Sem armas e sem exército, atravessou as linhas da cruzada para conversar com o sultão. Foi recebido e voltou em paz.',
      ),
      SantoPost(
        quando: '1224 · Alverne',
        titulo: 'As chagas',
        texto: 'No monte Alverne, em oração, recebeu os estigmas. Carregou no corpo os sinais da Paixão até a morte.',
      ),
    ],
    atributos: 'Hábito marrom com cordão, estigmas, crucifixo, lobo',
    imagem: 'assets/santos_b64/francisco-assis.jpg.b64',
    imagemCredito: 'Ludovico Cigoli, São Francisco em oração (séc. XVI-XVII), domínio público via Wikimedia Commons.',
    historia: [
      'Francisco nasceu em Assis, na Itália, por volta de 1181, filho de um rico mercador de tecidos. Jovem festivo e sonhador com a glória das armas, foi preso numa guerra entre cidades e voltou doente e mudado. Diante do crucifixo da igrejinha de São Damião, ouviu o chamado: «Francisco, vai e reconstrói a minha Igreja».',
      'Renunciou publicamente à herança do pai, despojando-se até das roupas, e passou a viver pobre entre os pobres, cuidando de leprosos e reparando capelas em ruínas. Ao ouvir o Evangelho do envio dos apóstolos sem bolsa nem bastão, entendeu o seu caminho: viver o Evangelho à letra, sem nada de próprio.',
      'Logo se juntaram a ele companheiros, e nasceu a Ordem dos Frades Menores, aprovada pelo papa Inocêncio III. Francisco pregou a paz, reconciliou inimigos e, em 1219, atravessou as linhas da cruzada para falar com o sultão do Egito. Chamava o sol de irmão e a lua de irmã, vendo em toda criatura um dom do Pai.',
      'Em 1224, no monte Alverne, recebeu os estigmas, as chagas de Cristo no próprio corpo. Cego e doente, ditou o Cântico das Criaturas e morreu em Assis na noite de 3 para 4 de outubro de 1226, cantando. Foi canonizado dois anos depois e é padroeiro da Itália e dos que cuidam da criação.',
    ],
    oracao: 'Senhor, fazei de mim um instrumento de vossa paz. Onde houver ódio, que eu leve o amor; onde houver ofensa, que eu leve o perdão; onde houver discórdia, que eu leve a união; onde houver dúvida, que eu leve a fé; onde houver erro, que eu leve a verdade; onde houver desespero, que eu leve a esperança; onde houver tristeza, que eu leve a alegria; onde houver trevas, que eu leve a luz. (Oração atribuída a São Francisco)',
  ),
  'Santo Antônio de Pádua': SantoCompleto(
    arroba: '@antonio.depadua',
    bio: 'Franciscano de Lisboa, pregador das multidões e defensor dos pobres.',
    localAnos: 'Lisboa · Pádua · c. 1195–1231',
    destaques: [
      SantoDestaque('Lisboa', [
        SantoTelaStory(
          'Fernando Martins',
          'Nasceu em Lisboa por volta de 1195. Cônego agostiniano, grande estudioso da Escritura.',
          quando: 'Lisboa',
        ),
        SantoTelaStory(
          'Cinco mártires',
          'Comoveu-se com cinco franciscanos mortos no Marrocos e pediu para entrar na Ordem de São Francisco. Virou Antônio.',
        ),
      ]),
      SantoDestaque('Pregação', [
        SantoTelaStory(
          'De improviso',
          'Faltou pregador um dia; chamaram Antônio. Revelou-se um dos maiores pregadores da Igreja.',
        ),
        SantoTelaStory(
          'Defensor dos pobres',
          'Lutou contra a usura e a injustiça. Multidões o ouviam; os pobres achavam nele um defensor.',
        ),
      ]),
      SantoDestaque('Mestre', [
        SantoTelaStory(
          'Primeiro professor',
          'Francisco o nomeou primeiro professor de teologia dos frades — sem deixar o estudo apagar a oração.',
        ),
      ]),
      SantoDestaque('Pádua', [
        SantoTelaStory(
          'Morte jovem',
          'Morreu perto de Pádua em 13 de junho de 1231, com apenas 35 anos.',
          quando: '1231 · Pádua',
        ),
        SantoTelaStory(
          'Canonizado rápido',
          'Em menos de um ano já era santo. Doutor da Igreja em 1946.',
          quando: '1232 · 1946',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        quando: 'Junho · Brasil',
        titulo: 'Festa junina',
        texto: 'No Brasil, sua festa mistura devoção, fogueiras e partilha do pão dos pobres — Santo Antônio é dos santos mais amados do povo.',
      ),
      SantoPost(
        quando: '1231 · Pádua',
        titulo: 'Palavra e caridade',
        texto: 'Pregou no norte da Itália e no sul da França. Santo de palavra forte e de coração pelos pobres.',
      ),
    ],
    atributos: 'Hábito franciscano, Menino Jesus, lírio, livro',
    imagem: 'assets/santos_b64/antonio-padua.jpg.b64',
    imagemCredito: 'Bartolomé Esteban Murillo, A visão de Santo Antônio de Pádua (séc. XVII), domínio público via Wikimedia Commons.',
    historia: [
      'Antônio nasceu em Lisboa por volta de 1195, com o nome de Fernando Martins. Cônego agostiniano e grande estudioso da Escritura, comoveu-se com o martírio de cinco franciscanos mortos no Marrocos e pediu para entrar na Ordem de São Francisco, tomando o nome de Antônio.',
      'Partiu como missionário, mas a doença o desviou para a Itália. Num dia em que faltou pregador, foi chamado a falar de improviso e revelou-se um dos maiores pregadores da Igreja: multidões o ouviam, hereges se convertiam e os pobres encontravam defensor. Santo de palavra e de caridade, lutou contra a usura e a injustiça.',
      'Francisco o nomeou primeiro professor de teologia dos frades, com a condição de que o estudo não apagasse o espírito de oração. Antônio pregou sobretudo no norte da Itália e no sul da França, e fixou-se em Pádua, onde morreu em 13 de junho de 1231, com apenas 35 anos.',
      'Canonizado em menos de um ano, é doutor da Igreja e um dos santos mais amados do povo, invocado para achar o que se perdeu e para as necessidades da família. No Brasil, sua festa em junho mistura devoção, fogueiras e partilha do pão dos pobres.',
    ],
    oracao: 'Se milagres desejais, recorrei a Santo Antônio: vereis fugir o demônio e as tentações infernais. Recupera-se o perdido, rompe-se a dura prisão e, no auge do furacão, cede o mar embravecido. (Responsório tradicional de Santo Antônio)',
  ),
  'Santo Agostinho': SantoCompleto(
    arroba: '@agostinho.dehipona',
    bio: 'Bispo de Hipona. Buscou a verdade longe e a encontrou dentro: o coração só descansa em Deus.',
    localAnos: 'Tagaste · Hipona · 354–430',
    destaques: [
      SantoDestaque('Busca', [
        SantoTelaStory(
          'Filho de Mônica',
          'Brilhante nos estudos, professor de retórica. A mãe, Mônica, rezou por ele durante anos.',
          quando: 'Tagaste, África',
        ),
        SantoTelaStory(
          'Longe da fé',
          'Buscou a verdade em filosofias e seitas, vivendo longe da fé da mãe.',
        ),
      ]),
      SantoDestaque('Conversão', [
        SantoTelaStory(
          'Milão',
          'Ouvindo o bispo Ambrósio e lendo São Paulo, converteu-se.',
          quando: 'Milão',
        ),
        SantoTelaStory(
          'Batismo',
          'Foi batizado na Páscoa de 387.',
          quando: '387 · Milão',
        ),
      ]),
      SantoDestaque('Hipona', [
        SantoTelaStory(
          'Bispo quase à força',
          'Ordenado padre quase à força, depois bispo de Hipona: pregou, escreveu e defendeu a fé por quase quarenta anos.',
          quando: 'Hipona',
        ),
        SantoTelaStory(
          'Morte no cerco',
          'Morreu em 430, durante o cerco de Hipona, rezando os salmos penitenciais.',
          quando: '430 · Hipona',
        ),
      ]),
      SantoDestaque('Obras', [
        SantoTelaStory(
          'Confissões',
          'Contou a própria vida como louvor a Deus. Um clássico da literatura cristã.',
        ),
        SantoTelaStory(
          'Cidade de Deus',
          'Leu a história inteira à luz da eternidade.',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        quando: 'Confissões, I, 1',
        titulo: 'Coração inquieto',
        texto: '«Fizeste-nos para ti, Senhor, e o nosso coração anda inquieto enquanto não repousa em ti».',
      ),
      SantoPost(
        quando: '387 · Milão',
        titulo: 'Tarde te amei',
        texto: 'A conversão de Agostinho é das mais contadas da Igreja: anos de busca, lágrimas de uma mãe e um coração que enfim repousa.',
      ),
    ],
    atributos: 'Mitra e báculo de bispo, livro, coração flamejante',
    imagem: 'assets/santos_b64/agostinho.jpg.b64',
    imagemCredito: 'Philippe de Champaigne, Santo Agostinho (séc. XVII), domínio público via Wikimedia Commons.',
    historia: [
      'Agostinho nasceu em Tagaste, no norte da África, em 354, filho de Patrício, pagão, e de Mônica, cristã que rezou por ele durante anos. Brilhante nos estudos, tornou-se professor de retórica e buscou a verdade em filosofias e seitas, vivendo longe da fé da mãe.',
      'Em Milão, ouvindo o bispo Ambrósio e lendo São Paulo, converteu-se e foi batizado na Páscoa de 387. Voltou à África, foi ordenado padre quase à força e depois bispo de Hipona, onde pregou, escreveu e defendeu a fé contra heresias durante quase quarenta anos.',
      'Suas «Confissões» contam a própria vida como louvor a Deus e são um clássico da literatura cristã; «A Cidade de Deus» lê a história à luz da eternidade. Doutor da graça, ensinou que o coração humano só descansa em Deus: «Fizeste-nos para ti, Senhor, e o nosso coração anda inquieto enquanto não repousa em ti».',
      'Morreu em 430, durante o cerco de Hipona pelos vândalos, rezando os salmos penitenciais. É um dos maiores doutores da Igreja do Ocidente.',
    ],
    oracao: 'Tarde te amei, ó Beleza tão antiga e tão nova, tarde te amei! Estavas dentro de mim e eu fora, e fora te procurava. Chamaste, gritaste e rompeste a minha surdez; brilhaste, resplandeceste e dissipaste a minha cegueira. (Confissões, X, 27)',
  ),
  'Santo Tomás de Aquino': SantoCompleto(
    arroba: '@tomas.deaquino',
    bio: 'Dominicano. Fé e razão vêm do mesmo Deus e não se contradizem.',
    localAnos: 'Roccasecca · Paris · c. 1225–1274',
    destaques: [
      SantoDestaque('Boi mudo', [
        SantoTelaStory(
          'Contra a família',
          'De família nobre, entrou nos dominicanos contra a vontade dos pais.',
          quando: 'Itália',
        ),
        SantoTelaStory(
          'A profecia',
          'Alberto Magno disse do aluno calado: o «boi mudo» um dia mugiria para o mundo inteiro.',
          quando: 'Colônia',
        ),
      ]),
      SantoDestaque('Suma', [
        SantoTelaStory(
          'Professor',
          'Ensinou em Paris, Nápoles e Roma, unindo fé e razão com clareza rara.',
          quando: 'Paris',
        ),
        SantoTelaStory(
          'Suma Teológica',
          'Sua obra maior ordena toda a doutrina cristã em perguntas e respostas.',
        ),
      ]),
      SantoDestaque('Eucaristia', [
        SantoTelaStory(
          'Hinos que ficam',
          'Escreveu o «Adoro te devote» e o «Pange lingua», cantados pela Igreja até hoje.',
        ),
      ]),
      SantoDestaque('Palha', [
        SantoTelaStory(
          'Tudo é palha',
          'Depois de uma experiência mística, disse que tudo o que escrevera lhe parecia palha diante do que vira.',
        ),
        SantoTelaStory(
          'Morte a caminho',
          'Morreu em 1274 a caminho do Concílio de Lião. Doutor da Igreja, padroeiro das escolas católicas.',
          quando: '1274',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        quando: 'Paris',
        titulo: 'Fé e razão',
        texto: 'A verdade revelada e a verdade descoberta pela inteligência vêm do mesmo Deus — não se contradizem.',
      ),
      SantoPost(
        quando: 'Adoro te devote',
        titulo: 'Deus escondido',
        texto: 'O teólogo mais racional da Igreja foi também poeta da Eucaristia: «Adoro-te devotamente, ó Deus escondido».',
      ),
    ],
    atributos: 'Hábito dominicano, livro, sol no peito, boi',
    imagem: 'assets/santos_b64/tomas-aquino.jpg.b64',
    imagemCredito: 'Carlo Crivelli, São Tomás de Aquino (séc. XV), domínio público via Wikimedia Commons.',
    historia: [
      'Tomás nasceu por volta de 1225 no castelo de Roccasecca, na Itália, de família nobre. Contra a vontade dos pais, entrou nos dominicanos e estudou em Paris e Colônia com Santo Alberto Magno, que profetizou: o «boi mudo» um dia mugiria para o mundo inteiro.',
      'Professor em Paris, Nápoles e Roma, uniu fé e razão com uma clareza rara: mostrou que a verdade revelada e a verdade descoberta pela inteligência vêm do mesmo Deus e não se contradizem. Sua obra maior, a «Suma Teológica», ordena toda a doutrina cristã em perguntas e respostas.',
      'Homem de oração profunda, escreveu hinos eucarísticos que a Igreja canta até hoje, como o «Adoro te devote» e o «Pange lingua». No fim da vida, depois de uma experiência mística, disse que tudo o que escrevera lhe parecia palha diante do que vira.',
      'Morreu em 1274 a caminho do Concílio de Lião. Canonizado em 1323 e proclamado doutor da Igreja, é padroeiro das escolas e universidades católicas.',
    ],
    oracao: 'Adoro-te devotamente, ó Deus escondido, que verdadeiramente te ocultas sob estas aparências. A ti se submete todo o meu coração, porque, ao contemplar-te, todo ele desfalece. (Adoro te devote, de São Tomás)',
  ),
  'Santa Teresinha do Menino Jesus': SantoCompleto(
    arroba: '@teresinha.delisieux',
    bio:
        'Carmelita de Lisieux. A pequena via: coisas pequenas com grande amor.',
    localAnos: 'Alençon · Lisieux · 1873–1897',
    destaques: [
      SantoDestaque('Carmelo', [
        SantoTelaStory(
          'Aos quinze anos',
          'Insistiu até entrar no Carmelo de Lisieux aos quinze anos, onde já estavam duas irmãs.',
          quando: 'Lisieux',
        ),
        SantoTelaStory(
          'Sem grandes feitos',
          'No mosteiro, nada de extraordinário por fora. Por dentro, uma descoberta enorme.',
        ),
      ]),
      SantoDestaque('Pequena via', [
        SantoTelaStory(
          'Pequeno com amor',
          'Fazer as coisas pequenas com grande amor e confiar em Deus como criança no colo do pai.',
        ),
        SantoTelaStory(
          'História de uma alma',
          'Escreveu a autobiografia por obediência. Virou um dos livros espirituais mais lidos do mundo.',
        ),
      ]),
      SantoDestaque('Missões', [
        SantoTelaStory(
          'Da clausura',
          'Sem sair do mosteiro, rezou pelos sacerdotes e missionários. Padroeira das missões.',
        ),
      ]),
      SantoDestaque('Rosas', [
        SantoTelaStory(
          'Chuva de rosas',
          'Prometeu passar o céu fazendo o bem na terra e «fazer cair uma chuva de rosas».',
        ),
        SantoTelaStory(
          'Eu vos amo',
          'Morreu aos 24 anos, em 30 de setembro de 1897, dizendo: «Meu Deus, eu vos amo».',
          quando: '1897 · Lisieux',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        quando: 'Manuscrito B',
        titulo: 'Eu serei o amor',
        texto: '«No coração da Igreja, minha Mãe, eu serei o amor, e assim serei tudo».',
      ),
      SantoPost(
        quando: '1997',
        titulo: 'Doutora da Igreja',
        texto: 'Canonizada em 1925, proclamada doutora da Igreja em 1997 — a pequena via virou caminho para o mundo inteiro.',
      ),
    ],
    atributos: 'Hábito carmelita, rosas, crucifixo',
    historia: [
      'Teresa Martin nasceu em Alençon, na França, em 1873, caçula de uma família profundamente cristã. Perdeu a mãe aos quatro anos e, ainda adolescente, insistiu até conseguir entrar no Carmelo de Lisieux aos quinze anos, onde já estavam duas irmãs.',
      'No mosteiro, sem grandes feitos exteriores, descobriu a sua «pequena via»: fazer as coisas pequenas com grande amor, confiar em Deus como criança no colo do pai e aceitar a própria fraqueza como caminho de santidade. Escreveu sua autobiografia, «História de uma alma», por obediência.',
      'Ofereceu-se como vítima ao amor misericordioso e rezou pelos sacerdotes e missionários, sem sair da clausura. Morreu de tuberculose em 30 de setembro de 1897, aos 24 anos, dizendo: «Meu Deus, eu vos amo».',
      'Canonizada em 1925 e proclamada doutora da Igreja em 1997, é padroeira das missões. Prometeu passar o céu fazendo o bem na terra e «fazer cair uma chuva de rosas».',
    ],
    oracao: 'Ó Jesus, meu amor, minha vocação é o amor. No coração da Igreja, minha Mãe, eu serei o amor, e assim serei tudo. (Manuscrito B, História de uma alma)',
  ),
  'São João Bosco': SantoCompleto(
    arroba: '@joao.bosco',
    bio: 'Padre dos jovens. Razão, religião e amor: conquistar com mansidão, nunca com pancadas.',
    localAnos: 'Piemonte · Turim · 1815–1888',
    destaques: [
      SantoDestaque('Sonho', [
        SantoTelaStory(
          'Aos nove anos',
          'Sonhou com jovens brigando e uma Senhora que ensinou: conquistar com mansidão, não com pancadas.',
          quando: 'Piemonte',
        ),
        SantoTelaStory(
          'Menino pobre',
          'Família camponesa pobre; perdeu o pai aos dois anos. Reunia os colegas para histórias e oração.',
        ),
      ]),
      SantoDestaque('Oratório', [
        SantoTelaStory(
          'Jovens das ruas',
          'Padre em Turim, viu multidões de jovens pobres e abandonados nas ruas e nas prisões.',
          quando: 'Turim',
        ),
        SantoTelaStory(
          'Brincar e aprender',
          'O oratório: brincar, aprender um ofício, estudar e rezar. Nasceu a obra salesiana.',
        ),
      ]),
      SantoDestaque('Método', [
        SantoTelaStory(
          'Preventivo',
          'Razão, religião e amor: estar no meio dos jovens, nunca humilhar, corrigir com paciência.',
        ),
      ]),
      SantoDestaque('Auxiliadora', [
        SantoTelaStory(
          'Família salesiana',
          'Fundou os Salesianos e, com Santa Maria Mazzarello, as Filhas de Maria Auxiliadora.',
        ),
        SantoTelaStory(
          'Padroeiro dos jovens',
          'Morreu em Turim em 31 de janeiro de 1888. Canonizado em 1934.',
          quando: '1888 · Turim',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        quando: 'Turim',
        titulo: 'Escolas e oficinas',
        texto: 'Escolas, oficinas e internatos: a obra de Dom Bosco se espalhou pelo mundo inteiro, também pelo Brasil.',
      ),
      SantoPost(
        quando: 'Método preventivo',
        titulo: 'Nunca humilhar',
        texto: 'Corrigir com paciência, estar presente no meio dos jovens: o método de Dom Bosco continua formando educadores.',
      ),
    ],
    atributos: 'Batina, jovens ao redor, Nossa Senhora Auxiliadora',
    historia: [
      'João Bosco nasceu em 1815 numa família camponesa pobre do Piemonte, na Itália, e perdeu o pai aos dois anos. Desde menino reunia os colegas para ouvir histórias e rezar; aos nove anos sonhou com jovens brigando e uma Senhora que lhe ensinou a conquistá-los com mansidão, não com pancadas.',
      'Ordenado padre em Turim, viu multidões de jovens pobres e abandonados nas ruas e nas prisões. Começou um oratório onde eles podiam brincar, aprender um ofício, estudar e rezar: nasceu a obra salesiana, com escolas, oficinas e internatos.',
      'Seu método, chamado preventivo, apoia-se em razão, religião e amor: estar presente no meio dos jovens, nunca humilhar, corrigir com paciência. Fundou os Salesianos e, com Santa Maria Mazzarello, as Filhas de Maria Auxiliadora.',
      'Morreu em Turim em 31 de janeiro de 1888. Canonizado em 1934, é padroeiro dos jovens e dos aprendizes; sua obra se espalhou pelo mundo inteiro, também pelo Brasil.',
    ],
    oracao: 'Ó Maria Auxiliadora, mãe e mestra dos jovens, guardai os que vos são confiados, afastai-os do mal e conduzi-os a Jesus. São João Bosco, rogai por nós.',
  ),
  'Santa Paula Isabel Cerioli': SantoCompleto(
    arroba: '@paulaisabel.cerioli',
    bio: 'Viúva e mãe que perdeu os filhos e se tornou mãe dos órfãos. Fundadora das Irmãs e dos Irmãos da Sagrada Família de Bérgamo.',
    localAnos: 'Soncino e Comonte de Seriate, Itália · 1816-1865',
    destaques: [
      SantoDestaque('Comonte', [
        SantoTelaStory(
          'Casa aberta',
          'Viúva, abriu seu palácio de Comonte às meninas pobres do campo, sem família.',
          quando: 'Comonte, perto de Bérgamo',
        ),
      ]),
      SantoDestaque('Fundação', [
        SantoTelaStory(
          'Irmãs da Sagrada Família',
          'Com seis companheiras, fundou o Instituto das Irmãs da Sagrada Família e tomou o nome de Paula Isabel.',
          quando: '8 de dezembro de 1857',
        ),
        SantoTelaStory(
          'Irmãos da Sagrada Família',
          'Fundou também o instituto masculino, para o socorro material e a educação moral e religiosa dos camponeses, então os mais excluídos.',
          quando: '4 de novembro de 1863',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Modelo de Nazaré',
        texto: 'Escolheu a Sagrada Família como modelo: queria comunidades semelhantes a famílias cristãs acolhedoras, trabalhadoras e caritativas, com Maria e José acolhendo Jesus para doá-lo ao mundo.',
        quando: '1857-1863',
      ),
      SantoPost(
        titulo: 'Véspera do Natal',
        texto: 'Morreu em Comonte em 24 de dezembro de 1865, deixando o instituto feminino já bem estabelecido e a semente do masculino.',
        quando: '24 de dezembro de 1865',
      ),
      SantoPost(
        titulo: 'Canonização',
        texto: 'Beatificada por Pio XII em 19 de março de 1950, foi canonizada por São João Paulo II em 16 de maio de 2004, na Praça de São Pedro.',
        quando: '16 de maio de 2004, Roma',
      ),
    ],
    historia: [
      'Costanza Onorata Cerioli nasceu em 28 de janeiro de 1816 em Soncino, na província de Cremona, no norte da Itália, em uma família nobre e rica. Casou-se e foi mãe, mas a vida lhe reservou uma sequência de perdas: os filhos morreram ainda pequenos e, depois, ela ficou viúva. Em vez de se fechar na dor ou no conforto de sua condição, transformou a própria casa em lugar de acolhida.',
      'Em Comonte, perto de Bérgamo, abriu as portas a meninas pobres do campo, órfãs e sem recursos. Em 8 de dezembro de 1857, com seis companheiras, fundou o Instituto das Irmãs da Sagrada Família e, na vida religiosa, tomou o nome de Paula Isabel. O modelo era a casa de Nazaré: Maria e José que acolhem Jesus para doá-lo ao mundo, e comunidades que aprendessem a ser famílias cristãs acolhedoras, unidas no amor, na fraternidade serena e em uma fé simples e confiante.',
      'Em 4 de novembro de 1863 realizou também a fundação masculina, os Irmãos da Sagrada Família, voltados ao socorro material e à educação moral e religiosa da classe camponesa, então a mais excluída e pobre da sociedade italiana. Escreveu pessoalmente as Constituições dos dois institutos. Morreu em Comonte em 24 de dezembro de 1865, véspera do Natal, deixando o instituto feminino já consolidado. Foi beatificada por Pio XII em 1950 e canonizada por São João Paulo II em 16 de maio de 2004.',
    ],
    oracao: '',
    atributos: 'Hábito religioso; a Sagrada Família como modelo; crianças pobres acolhidas.',
  ),

  'São José Allamano': SantoCompleto(
    arroba: '@jose.allamano',
    bio: 'Padre de Turim, reitor do Santuário da Consolata e fundador dos Missionários e das Irmãs Missionárias da Consolata. Missionário sem sair de sua terra.',
    localAnos: 'Castelnuovo e Turim, Itália · 1851-1926',
    destaques: [
      SantoDestaque('Consolata', [
        SantoTelaStory(
          'Reitor do santuário',
          'Aos 29 anos, tornou-se reitor do Santuário da Consolata, em Turim, e fez dele um centro de renovação espiritual.',
          quando: 'outubro de 1880, Turim',
        ),
      ]),
      SantoDestaque('Missões', [
        SantoTelaStory(
          'Instituto Missões Consolata',
          'Fundou o instituto missionário para padres e leigos; no ano seguinte, os primeiros missionários chegaram ao Quênia.',
          quando: '29 de janeiro de 1901',
        ),
        SantoTelaStory(
          'Irmãs Missionárias',
          'Na mesma data, nove anos depois, fundou as Irmãs Missionárias da Consolata.',
          quando: '29 de janeiro de 1910',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Primeiro santos',
        texto: 'Aos missionários do instituto que fundou, ensinava que era preciso ser primeiro santos, depois missionários: a santidade vem antes da missão.',
        quando: 'Turim',
      ),
      SantoPost(
        titulo: 'Sem sair de Turim',
        texto: 'Nunca foi missionário fora de sua terra, mas formou missionários que levaram o Evangelho a lugares remotos da África, da Ásia e da América do Sul.',
        quando: '1851-1926',
      ),
      SantoPost(
        titulo: 'Canonização',
        texto: 'Beatificado em 7 de outubro de 1990, foi canonizado pelo Papa Francisco em 20 de outubro de 2024, no Dia Mundial das Missões.',
        quando: '20 de outubro de 2024, Roma',
      ),
    ],
    historia: [
      'José Allamano nasceu em 21 de janeiro de 1851 em Castelnuovo, no norte da Itália, em família camponesa. Tornou-se padre diocesano e, em outubro de 1880, aos 29 anos, foi nomeado reitor do Santuário da Consolata, em Turim, que transformou em fonte de renovação espiritual para os fiéis. Ali passou a maior parte da vida, entre a direção espiritual, a formação de padres e o cuidado do santuário.',
      'Ao se recuperar de uma doença grave em 1891, fez o voto de fundar uma sociedade missionária. Em 29 de janeiro de 1901 nasceu o Instituto Missões Consolata, para padres e leigos; em 1902 os primeiros missionários chegaram ao Quênia. Em 29 de janeiro de 1910 fundou também as Irmãs Missionárias da Consolata. Ele mesmo nunca partiu como missionário para fora de sua terra: sua missão foi formar, sustentar e enviar, ensinando que era preciso ser primeiro santos, depois missionários.',
      'Morreu em Turim em 16 de fevereiro de 1926, junto ao santuário que servira por mais de quatro décadas. Foi beatificado por São João Paulo II em 7 de outubro de 1990 e canonizado pelo Papa Francisco em 20 de outubro de 2024, entre catorze novos santos, no Dia Mundial das Missões.',
    ],
    oracao: '',
    atributos: 'Batina de padre diocesano; Nossa Senhora Consolata; o globo das missões.',
  ),

  'Santa Gertrudes Comensoli': SantoCompleto(
    arroba: '@gertrudes.comensoli',
    bio: 'Fundadora das Irmãs Sacramentinas de Bérgamo, para a adoração perpétua do Santíssimo Sacramento e a educação da juventude.',
    localAnos: 'Bienno e Bérgamo, Itália · 1847-1903',
    destaques: [
      SantoDestaque('Roma', [
        SantoTelaStory(
          'Com Leão XIII',
          'Em Roma, conseguiu falar com o Papa Leão XIII do projeto de um instituto dedicado à adoração da Eucaristia.',
          quando: '1880, Roma',
        ),
      ]),
      SantoDestaque('Adoração', [
        SantoTelaStory(
          'Primeira hora',
          'Com duas companheiras, começou as Irmãs Sacramentinas de Bérgamo com a primeira hora de adoração do Santíssimo Sacramento.',
          quando: '15 de dezembro de 1882',
        ),
        SantoTelaStory(
          'Novo nome',
          'Tomou o nome de Irmã Gertrudes do Santíssimo Sacramento.',
          quando: '15 de dezembro de 1884',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Reconhecimento',
        texto: 'Superadas inúmeras dificuldades, o instituto recebeu reconhecimento canônico por decreto de 8 de setembro de 1891.',
        quando: '8 de setembro de 1891',
      ),
      SantoPost(
        titulo: 'Último dia',
        texto: 'Morreu em Bérgamo em 18 de fevereiro de 1903; os pobres e humildes, suas pessoas prediletas, já a chamavam de santa.',
        quando: '18 de fevereiro de 1903, Bérgamo',
      ),
      SantoPost(
        titulo: 'Canonização',
        texto: 'Beatificada por São João Paulo II em 1º de outubro de 1989, foi canonizada por Bento XVI em 26 de abril de 2009.',
        quando: '26 de abril de 2009, Roma',
      ),
    ],
    historia: [
      'Caterina Comensoli nasceu em 18 de janeiro de 1847 em Bienno, na província de Bréscia, em família pobre mas profundamente religiosa. Trabalhou anos como empregada doméstica, sustentando também os pais, enquanto crescia nela o desejo de se consagrar inteiramente a Deus e de fundar um instituto dedicado à adoração do Santíssimo Sacramento. Em 1880, estando em Roma, conseguiu falar com o Papa Leão XIII sobre esse projeto.',
      'Com o apoio do novo bispo de Bérgamo, Dom Guindani, e do padre Francisco Spinelli, seu diretor espiritual, em 15 de dezembro de 1882 Caterina, com duas companheiras, deu início à Congregação das Irmãs Sacramentinas de Bérgamo, começando com a primeira hora de adoração. Em 15 de dezembro de 1884 tomou o nome de Irmã Gertrudes do Santíssimo Sacramento. As dificuldades foram muitas, incluindo a pobreza partilhada com as filhas, mas em 8 de setembro de 1891 o instituto recebeu reconhecimento canônico, e em 1892 ela retornou a Bérgamo para lhe dar direção firme e decisiva.',
      'Garantiu a continuação da adoração perpétua e pública de Jesus no Santíssimo Sacramento e uniu a ela a educação da juventude, sobretudo das jovens trabalhadoras. Morreu em Bérgamo em 18 de fevereiro de 1903. Foi beatificada por São João Paulo II em 1989 e canonizada por Bento XVI em 26 de abril de 2009.',
    ],
    oracao: '',
    atributos: 'Hábito religioso; ostensório e adoração eucarística.',
  ),

  'Santo Etelberto de Kent': SantoCompleto(
    arroba: '@etelberto.dekent',
    bio: 'Rei de Kent que acolheu Santo Agostinho e os missionários de São Gregório Magno, abrindo a Inglaterra anglo-saxã ao Evangelho, sem impor o batismo a ninguém.',
    localAnos: 'Kent e Cantuária, Inglaterra · cerca de 552-616',
    destaques: [
      SantoDestaque('Berta', [
        SantoTelaStory(
          'Rainha cristã',
          'Casado com Berta, princesa cristã filha do rei dos francos, permitiu que ela praticasse sua fé na antiga igreja de São Martinho, em Cantuária, embora ele ainda fosse pagão.',
          quando: 'Cantuária, antes de 597',
        ),
      ]),
      SantoDestaque('597', [
        SantoTelaStory(
          'Chegada de Agostinho',
          'Acolheu Santo Agostinho e os missionários enviados pelo Papa São Gregório Magno e permitiu que pregassem livremente na capital.',
          quando: '597, ilha de Thanet e Cantuária',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Batismo sem imposição',
        texto: 'Convertido e batizado, apoiou a missão e a fundação de igrejas, mas nunca obrigou seus súditos pagãos a receber o batismo.',
        quando: 'depois de 597',
      ),
      SantoPost(
        titulo: 'Cantuária e Rochester',
        texto: 'Favoreceu a catedral e o mosteiro de São Pedro e São Paulo em Cantuária e a catedral de Rochester para o bispo Justo.',
        quando: 'Kent',
      ),
      SantoPost(
        titulo: 'Morte',
        texto: 'Morreu em 24 de fevereiro de 616, após um reinado que São Beda descreve como de 56 anos, e foi sepultado em Cantuária.',
        quando: '24 de fevereiro de 616',
      ),
    ],
    historia: [
      'Etelberto, rei de Kent no sudeste da Inglaterra, nasceu por volta de 552 e sucedeu ao pai no trono por volta de 560. Casou-se com Berta, princesa cristã filha de Cariberto, rei dos francos, com o acordo de que ela poderia praticar livremente sua fé: deu-lhe a antiga igreja romano-britânica de São Martinho, em sua capital, Cantuária, onde ela rezava com seu capelão, embora o rei, criado no paganismo anglo-saxão, ainda não partilhasse da fé da esposa. Depois de 593, Etelberto tornou-se o rei mais poderoso do sul da Britânia.',
      'Em 597, Santo Agostinho e cerca de quarenta monges, enviados pelo Papa São Gregório Magno, desembarcaram na ilha de Thanet. Etelberto os ouviu, acolheu-os em Cantuária e permitiu que pregassem livremente e usassem a igreja de São Martinho. O rei se converteu e foi batizado — a data exata não é registrada por Beda nem por Gregório, a tradição posterior a situa em 597, e é certo que em 601 ele já era cristão. Milhares de seus súditos seguiram seu exemplo, mas ele nunca obrigou os pagãos ao batismo.',
      'Etelberto tornou-se o protetor da Igreja nascente entre os anglo-saxões: favoreceu a fundação da catedral de Cantuária, que se tornaria a sede primacial da Inglaterra, do mosteiro de São Pedro e São Paulo e da catedral de Rochester, e influenciou outros reis, como seu sobrinho Seberto de Essex e Redvaldo da Ânglia Oriental, a acolher o cristianismo. Morreu em 24 de fevereiro de 616 e foi sepultado em Cantuária.',
    ],
    oracao: '',
    atributos: 'Coroa e manto de rei; igreja de Cantuária.',
  ),

  'Santo Osvaldo de Worcester': SantoCompleto(
    arroba: '@osvaldo.deworcester',
    bio: 'Monge beneditino, bispo de Worcester e arcebispo de York. Renovador da vida monástica na Inglaterra e servidor dos pobres até o último dia.',
    localAnos: 'Worcester e York, Inglaterra · século X, morreu em 992',
    destaques: [
      SantoDestaque('Fleury', [
        SantoTelaStory(
          'Monge na França',
          'Formado sob a orientação do tio, Santo Odo de Cantuária, tomou o hábito monástico na abadia de Fleury, na França.',
          quando: 'antes de 959',
        ),
      ]),
      SantoDestaque('Reforma', [
        SantoTelaStory(
          'Mosteiros beneditinos',
          'Introduziu a Regra de São Bento em muitos mosteiros, como Ramsey, Westbury, Pershore e Winchcombe, e restaurou Ripon.',
          quando: '972 em diante',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Duas sés',
        texto: 'Feito arcebispo de York em 972, conservou também a diocese de Worcester, com sanção do Papa, para cuidar de perto da reforma monástica.',
        quando: '972, York e Worcester',
      ),
      SantoPost(
        titulo: 'Pés dos pobres',
        texto: 'Na Quaresma, lavava todos os dias os pés de doze pobres e os servia à mesa; morreu em 29 de fevereiro de 992 ao fim desse serviço.',
        quando: '29 de fevereiro de 992, Worcester',
      ),
      SantoPost(
        titulo: 'Memória',
        texto: 'O Martirológio Romano o inscreve em 29 de fevereiro; nos anos não bissextos, sua memória é lida em 28 de fevereiro.',
        quando: '29 de fevereiro',
      ),
    ],
    historia: [
      'Osvaldo era sobrinho de Santo Odo, arcebispo de Cantuária, e de Oscetel, bispo de Dorchester e depois de York. Educado pelo tio, foi cônego e deão de Winchester, mas buscou a vida monástica e tomou o hábito na abadia de Fleury, na França. Chamado de volta à Inglaterra, ganhou a confiança de São Dunstan, que o fez consagrar bispo de Worcester por volta de 961-962, com o apoio do rei Edgar.',
      'Com São Dunstan e Santo Etelvoldo de Winchester, Osvaldo liderou a renovação da vida beneditina na Inglaterra depois das invasões vikings: substituiu comunidades de cônegos por monges onde havia fundações monásticas e estabeleceu monges em Westbury, Pershore, Winchcombe e no próprio Worcester, além de fundar a grande abadia de Ramsey e restaurar Ripon. Em 972 foi feito arcebispo de York e foi a Roma receber o pálio do Papa João XIII, conservando, com sanção papal, também a sé de Worcester, onde residia com frequência junto aos monges de Santa Maria.',
      'Era descrito como mestre afável, alegre e douto, incansável em visitar a diocese, pregar e corrigir abusos, e grande incentivador do estudo. Na Quaresma, lavava todos os dias os pés de doze pobres e os servia à mesa. Foi ao fim desse serviço, em 29 de fevereiro de 992, que morreu em Worcester, onde foi sepultado na igreja de Santa Maria. Não deve ser confundido com Santo Osvaldo da Nortúmbria, o rei guerreiro morto três séculos antes.',
    ],
    oracao: '',
    atributos: 'Hábito beneditino e mitra de bispo; bacia e toalha do lava-pés dos pobres.',
  ),

  'São Davi de Gales': SantoCompleto(
    arroba: '@davi.degales',
    bio: 'Monge e bispo de Menevia, fundador de mosteiro austero no extremo ocidental do País de Gales. Padroeiro do País de Gales.',
    localAnos: 'Mynyw, hoje St Davids, País de Gales · século VI, morreu por volta de 589',
    destaques: [
      SantoDestaque('Menevia', [
        SantoTelaStory(
          'Mosteiro austero',
          'Fundou em Mynyw, em latim Menevia, um mosteiro de regra austera; no lugar fica hoje a catedral de St Davids.',
          quando: 'século VI, Pembrokeshire',
        ),
      ]),
      SantoDestaque('Missão', [
        SantoTelaStory(
          'Monges evangelizadores',
          'Do seu mosteiro partiram muitos monges para evangelizar o País de Gales, a Irlanda, a Cornualha e a Bretanha.',
          quando: 'século VI',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Padroeiro de Gales',
        texto: 'É o padroeiro do País de Gales, e 1º de março, dia de sua memória, é também o dia nacional galês, celebrado com alho-poró e narcisos.',
        quando: '1º de março',
      ),
      SantoPost(
        titulo: 'Santuário',
        texto: 'Seu santuário em St Davids tornou-se notável lugar de peregrinação, especialmente na Idade Média.',
        quando: 'St Davids',
      ),
      SantoPost(
        titulo: 'Fontes tardias',
        texto: 'A principal vida de São Davi foi escrita séculos depois de sua morte; datas e muitos episódios pertencem à tradição e são aproximados.',
        quando: 'cerca de 1090',
      ),
    ],
    historia: [
      'Davi, em galês Dewi Sant, foi um monge e bispo galês do século VI. As fontes sobre sua vida são tardias — a principal, a Vida de São Davi, foi composta por volta de 1090, séculos depois de sua morte —, por isso datas e muitos episódios devem ser lidos como tradição: nasceu provavelmente por volta de 500 e a tradição situa sua morte em 1º de março, por volta de 589, embora uma crônica galesa registre o ano de 601.',
      'O que a tradição conserva com mais firmeza é o seu mosteiro: Davi fundou em Mynyw, em latim Menevia, no extremo ocidental de Pembrokeshire, uma comunidade de regra austera, governada, como diz o Martirológio Romano, seguindo o exemplo dos Padres do Oriente. Para lá transferiu a sede episcopal, e do mosteiro partiram muitos monges para evangelizar o País de Gales, a Irlanda, a Cornualha e a Bretanha. A catedral de St Davids ergue-se hoje no lugar do mosteiro que ele fundou.',
      'Sepultado em St Davids, seu santuário tornou-se grande lugar de peregrinação na Idade Média. Com o tempo, Davi tornou-se o santo nacional e padroeiro do País de Gales, e 1º de março, o Dia de São Davi, é celebrado pelos galeses no mundo inteiro, com alho-poró e narcisos como emblemas.',
    ],
    oracao: '',
    atributos: 'Mitra e báculo de bispo; pomba sobre o ombro; alho-poró e narciso de Gales.',
  ),

  'São João Câncio': SantoCompleto(
    arroba: '@joao.cancio',
    bio: 'Padre, professor e peregrino na Cracóvia do século XV. Ensinar, repartir, rezar: nessa ordem, todo dia.',
    localAnos: 'Kęty · Cracóvia, Polônia · c. 1390–1473',
    // Stories = dia a dia dele, cada cena uma parte diferente;
    // nada aqui se repete no feed nem na História.
    destaques: [
      SantoDestaque('Bom dia', [
        SantoTelaStory(
          'Bom dia, Cracóvia',
          'Primeiro a Missa, depois os livros. O dia só começa depois de rezar.',
          quando: 'Cedo · a caminho da igreja',
          imagem: 'assets/santos_b64/joao-cancio-story-bom-dia.webp.b64',
        ),
      ]),
      SantoDestaque('Aula', [
        SantoTelaStory(
          'Hora da aula',
          'Meus alunos acham que sei tudo. Eu só copiei muito — e rezei mais ainda.',
          quando: 'Universidade de Cracóvia',
          imagem: 'assets/santos_b64/joao-cancio-story-aula.webp.b64',
        ),
      ]),
      SantoDestaque('Rua', [
        SantoTelaStory(
          'Na rua',
          'Este pão não é meu. Eu só estava guardando para ele.',
          quando: 'Neve em Cracóvia',
          imagem: 'assets/santos_b64/joao-cancio-story-rua.webp.b64',
        ),
      ]),
      SantoDestaque('Noite', [
        SantoTelaStory(
          'À luz de vela',
          'Copiando à mão, para os que vêm depois de mim também poderem aprender.',
          quando: 'Noite · meu quarto',
          imagem: 'assets/santos_b64/joao-cancio-story-noite.webp.b64',
        ),
      ]),
    ],
    // Feed = momentos marcantes datados; as cenas do dia a dia
    // ficam só nos stories.
    posts: [
      SantoPost(
        quando: 'Frase atribuída',
        titulo: 'Armas de mansidão',
        texto: '«Combatei todas as opiniões falsas, mas vossas armas sejam a paciência, a doçura e o amor. A aspereza faz mal à própria alma e prejudica a melhor das causas».',
      ),
      SantoPost(
        quando: '1421–1429 · Miechów',
        titulo: 'Mestre dos cônegos',
        texto: 'Por oito anos dirigiu a escola dos cônegos regulares de Miechów, formando os jovens no estudo e na fé, antes de voltar de vez para a universidade.',
      ),
      SantoPost(
        quando: 'A pé · Roma e Jerusalém',
        titulo: 'Peregrino',
        texto: 'Peregrinou a pé a Roma — a tradição fala em quatro vezes — e também a Jerusalém, em penitência e oração, como um pobre entre os pobres do caminho.',
      ),
      SantoPost(
        quando: '1737 · 1767',
        titulo: 'Padroeiro e santo',
        texto: 'Declarado padroeiro da Polônia e da Lituânia em 1737, foi canonizado por Clemente XIII em 16 de julho de 1767. A festa ficou em 23 de dezembro, véspera do dia da morte.',
      ),
    ],
    atributos:
        'Beca de professor, livro, jarro remendado, manto dado aos pobres',
    imagem: 'assets/santos_b64/joao-cancio.jpg.b64',
    imagemCredito: 'Tadeusz Kuntze, O milagre de São João Câncio (c. 1767), Museu Nacional de Cracóvia, domínio público via Wikimedia Commons. Cenas dos stories geradas das características pesquisadas dele.',
    historia: [
      'Jan Kanty, João Câncio — na liturgia atual, João de Kęty — nasceu por volta de 1390 numa família simples da diocese de Cracóvia. O rapaz de cidade pequena chegou à Universidade de Cracóvia em 1413 e nunca mais saiu de verdade daquela cidade: formou-se em artes, ordenou-se padre e passou a ensinar filosofia e teologia, tornando-se um dos mestres mais prestigiados da universidade, a atual Universidade Jaguelônica.',
      'O traço que mais revela o homem é a consciência. Foi pároco por um tempo e pediu para deixar o cargo: reconhecendo que não cumpria bem aquele dever, não queria receber rendimentos que não seriam justos. Preferiu a sala de aula, onde copiou à mão dezenas de volumes de obras filosóficas e teológicas — muitos ainda guardados na Biblioteca Jaguelônica — e formou gerações de estudantes, inclusive como preceptor dos príncipes poloneses.',
      'Mas quem o conhecia guardava sobretudo a caridade. O salário virava comida, roupa e calçado para os pobres que ele procurava pelas ruas; dormia pouco, no chão, e jejuava com frequência. A tradição contou depois o jarro de leite quebrado por uma criada e refeito pela sua oração, e o mendigo tremendo de frio na neve que recebeu o seu próprio manto. E havia a mansidão: depois das reuniões de mestres, ele procurava quem pudesse ter ficado magoado com suas palavras, para se reconciliar antes do fim do dia.',
      'João morreu em Cracóvia em 24 de dezembro de 1473, na véspera do Natal — o Vatican News conta que durante a Missa dessa noite — e foi sepultado na igreja de Santa Ana, ligada à universidade, onde o túmulo virou lugar de peregrinação. É padroeiro de professores, estudantes e seminaristas: o mestre que ensinou, com a própria vida, que a verdadeira sabedoria floresce quando o conhecimento é vivido com fé e caridade.',
    ],
    oracao: 'Santo padre, modelo das virtudes, fazei crescer em nós as virtudes mais necessárias para a realização da nossa vocação particular. A cada um dê o que lhe cabe. Pedimos oportunidades para que essas virtudes sejam exercidas. Amém. São João Câncio, rogai por nós! (Oração devocional tradicional)',
  ),
  'Santo Estêvão, primeiro mártir': SantoCompleto(
    arroba: '@estevao.protomartir',
    bio: 'Um dos Sete de Jerusalém, primeiro mártir de Cristo. Servir às mesas e anunciar Jesus: caridade e anúncio juntos.',
    localAnos: 'Jerusalém · século I · martírio c. 34–36',
    // Stories = dia a dia dele, cada cena uma parte diferente;
    // nada aqui se repete no feed nem na História.
    destaques: [
      SantoDestaque('Mesas', [
        SantoTelaStory(
          'Servindo às mesas',
          'Hoje o serviço é simples: que nenhuma viúva fique esquecida na distribuição.',
          quando: 'Jerusalém · distribuição diária',
          imagem: 'assets/santos_b64/estevao-story-mesas.webp.b64',
        ),
      ]),
      SantoDestaque('Anúncio', [
        SantoTelaStory(
          'Pregando',
          'Não consigo separar o pão que reparto da Palavra que anuncio.',
          quando: 'Entre os helenistas',
          imagem: 'assets/santos_b64/estevao-story-pregando.webp.b64',
        ),
      ]),
      SantoDestaque('Conselho', [
        SantoTelaStory(
          'Diante do Sinédrio',
          'Perguntaram se era verdade. Vou contar a história inteira, de Abraão até aqui.',
          quando: 'Jerusalém · At 7',
          imagem: 'assets/santos_b64/estevao-story-sinedrio.webp.b64',
        ),
      ]),
      SantoDestaque('Céu aberto', [
        SantoTelaStory(
          'Vejo o céu aberto',
          '«Eis que vejo os céus abertos e o Filho do Homem, de pé, à direita de Deus».',
          quando: 'At 7,56',
          imagem: 'assets/santos_b64/estevao-story-ceu-aberto.webp.b64',
        ),
      ]),
    ],
    // Feed = oração fixada, frase com fonte e momentos marcantes
    // datados; as cenas do dia a dia ficam só nos stories.
    posts: [
      SantoPost(
        quando: 'Fixada · At 7,59',
        titulo: 'Oração fixada',
        texto: '«Senhor Jesus, recebe o meu espírito». A oração que fica fixada neste perfil: entregar a vida a Jesus, como ele entregou a sua por nós.',
      ),
      SantoPost(
        quando: 'At 7,60',
        titulo: 'Perdão até o fim',
        texto: 'De joelhos, a última palavra foi perdão: «Senhor, não lhes imputes este pecado».',
      ),
      SantoPost(
        quando: 'Jerusalém · At 6,5-6',
        titulo: 'O primeiro dos Sete',
        texto: 'Escolhido pela comunidade, o nome de Estêvão — «homem cheio de fé e do Espírito Santo» — abre a lista dos Sete. Os apóstolos rezaram e lhes impuseram as mãos.',
      ),
      SantoPost(
        quando: 'Depois do martírio · At 7,58; 8,1-2',
        titulo: 'Saulo e a dispersão',
        texto: 'As testemunhas deixaram os mantos aos pés de um jovem chamado Saulo, que aprovava aquela morte. Veio uma grande perseguição: os discípulos se dispersaram, homens piedosos sepultaram Estêvão com grande pranto — e o Evangelho saiu de Jerusalém.',
      ),
      SantoPost(
        quando: '26 de dezembro',
        titulo: 'Dia seguinte ao Natal',
        texto: 'A Igreja celebra Estêvão logo depois do Natal: ontem o Senhor nasceu na terra, para que Estêvão nascesse no céu. É padroeiro dos diáconos — e não é o rei Santo Estêvão da Hungria, de mil anos depois.',
      ),
    ],
    atributos: 'Dalmática de diácono, palma do martírio, pedras, livro',
    imagem: 'assets/santos_b64/estevao.jpg.b64',
    imagemCredito: 'Carlo Crivelli, Santo Estêvão (1476), National Gallery, Londres, domínio público via Wikimedia Commons. Cenas dos stories geradas das características pesquisadas dele.',
    historia: [
      'Quase tudo o que sabemos de Estêvão vem de uma só fonte: os capítulos 6 a 8 dos Atos dos Apóstolos. Nem o lugar de nascimento é dito; o nome grego, Stéphanos, «coroa», sugere um judeu helenista, de língua e cultura gregas, talvez vindo da diáspora. Ele aparece quando a comunidade de Jerusalém, já crescida, se queixa: na distribuição diária, as viúvas dos helenistas estavam sendo esquecidas. Os Doze, reservando-se à oração e ao serviço da Palavra, mandam escolher sete homens de boa reputação, cheios do Espírito e de sabedoria — a tradição da Igreja vê nesse grupo a semente do ministério dos diáconos, embora os Atos não usem esse nome.',
      'Estêvão não ficou só nas mesas. «Cheio de graça e de fortaleza, fazia grandes prodígios e sinais entre o povo» e anunciava Jesus entre os judeus de língua grega. Membros da sinagoga dos Libertos — gente de Cirene, Alexandria, Cilícia e Ásia — puseram-se a discutir com ele e «não podiam resistir à sabedoria e ao Espírito com que falava». Então subornaram testemunhas que o acusaram de blasfêmia contra Moisés e contra Deus, de falar contra o Templo e a Lei. Arrastado diante do Sinédrio, todos os que estavam sentados viram o seu rosto «como o rosto de um anjo».',
      'A resposta de Estêvão ocupa quase todo o capítulo 7 e é o discurso mais longo dos Atos: ele relê a história de Israel, de Abraão a José, de Moisés aos profetas e ao Templo, mostrando como o povo resistiu, vez após vez, aos enviados de Deus — até entregar e matar o Justo anunciado pelos profetas. O Conselho enfureceu-se; Estêvão, cheio do Espírito Santo, viu a glória de Deus, foi arrastado para fora da cidade e apedrejado, rezando como Jesus na cruz: entregou o espírito ao Senhor e pediu perdão para os que o matavam. Foi o primeiro discípulo a derramar o sangue por Cristo, por isso chamado protomártir, o primeiro mártir. A Bíblia não dá a data; situa-se o martírio por volta dos anos 34 a 36.',
      'A morte de Estêvão não calou a Igreja: a perseguição que se seguiu dispersou os discípulos pela Judeia e pela Samaria, e o anúncio chegou a novos povos — Filipe, um dos Sete, evangelizou a Samaria. A tradição coloca o lugar do martírio um pouco fora da Porta de Damasco, ao norte de Jerusalém, onde depois houve uma basílica em sua honra; as notícias sobre as suas relíquias remontam ao ano 400, e a tradição do século V conta a descoberta do túmulo em 415. A festa, em 26 de dezembro, dentro da Oitava do Natal, é das mais antigas do calendário, e o seu nome está no Cânon Romano. Santo Estêvão ensina que o compromisso social da caridade nunca se separa do anúncio corajoso da fé.',
    ],
    oracao: 'Concedei-nos, Senhor, imitar o que celebramos, para aprendermos a amar até os inimigos, pois celebramos o nascimento para o céu daquele que soube rezar pelos seus perseguidores. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo. Amém. Santo Estêvão, rogai por nós! (Oração coleta da festa de Santo Estêvão, 26 de dezembro)',
  ),
  'São João, evangelista': SantoCompleto(
    arroba: '@joao.evangelista',
    bio: 'Apóstolo e evangelista, filho de Zebedeu e irmão de Tiago. A tradição me reconhece no discípulo que Jesus amava: perto do Mestre, de Maria e da Palavra.',
    localAnos: 'Galileia · Ásia Menor · século I',
    // Stories = dia a dia dele, cada cena uma parte diferente;
    // nada aqui se repete no feed nem é recontado na História.
    destaques: [
      SantoDestaque('Lago', [
        SantoTelaStory(
          'Redes na mão',
          'Consertando as redes com meu pai e meu irmão. Dia comum de pescador — por enquanto.',
          quando: 'Lago de Tiberíades · Galileia',
          imagem: 'assets/santos_b64/joao-evangelista-story-pescador.webp.b64',
        ),
      ]),
      SantoDestaque('Ceia', [
        SantoTelaStory(
          'Perto do peito dele',
          'Reclinado junto ao Mestre, ouvi o coração dele antes de entender as palavras.',
          quando: 'Última Ceia · Jerusalém (tradição)',
          imagem: 'assets/santos_b64/joao-evangelista-story-ceia.webp.b64',
        ),
      ]),
      SantoDestaque('Cruz', [
        SantoTelaStory(
          'Não saí daqui',
          'Fiquei junto à cruz, com Maria. Ele me confiou a mãe dele — e eu a recebi em casa.',
          quando: 'Gólgota · Jerusalém (tradição)',
          imagem: 'assets/santos_b64/joao-evangelista-story-cruz.webp.b64',
        ),
      ]),
      SantoDestaque('Escrita', [
        SantoTelaStory(
          'Velho, escrevendo',
          'A mão já treme, mas a Palavra não. Escrevo para que creiam e tenham vida.',
          quando: 'Éfeso / Patmos · velhice (tradição)',
          imagem: 'assets/santos_b64/joao-evangelista-story-escrita.webp.b64',
        ),
      ]),
    ],
    // Feed = momentos marcantes datados e frase com fonte; as
    // cenas do dia a dia ficam só nos stories, e a oração fixada
    // vai no campo `oracao`, abaixo.
    posts: [
      SantoPost(
        quando: '1Jo 4,16',
        titulo: 'Deus é amor',
        texto: '«Nós conhecemos e cremos no amor que Deus tem por nós. Deus é amor: quem permanece no amor permanece em Deus, e Deus permanece nele».',
      ),
      SantoPost(
        quando: 'Manhã da Páscoa · Jo 20,2-8',
        titulo: 'Corri ao túmulo',
        texto: 'Ao ouvir de Maria Madalena que o túmulo estava vazio, o discípulo amado correu com Pedro, chegou primeiro, viu as faixas no chão — e creu.',
      ),
      SantoPost(
        quando: 'Jerusalém · Gl 2,9',
        titulo: 'Coluna da Igreja',
        texto: 'Paulo o nomeia entre as «colunas» da Igreja de Jerusalém, ao lado de Tiago e de Cefas: a mão direita da comunhão, para que uns fossem aos gentios e outros aos circuncisos.',
      ),
      SantoPost(
        quando: 'Fim do século I · Ap 1,9',
        titulo: 'Patmos',
        texto: '«Eu, João, vosso irmão e companheiro na tribulação, estava na ilha chamada Patmos, por causa da Palavra de Deus e do testemunho de Jesus». A tradição situa o exílio na perseguição de Domiciano.',
      ),
    ],
    atributos: 'Águia, livro do Evangelho, pena de escrever, cálice com serpente (tradição da taça envenenada)',
    imagem: 'assets/santos_b64/joao-evangelista.jpg.b64',
    imagemCredito: 'Domenichino (Domenico Zampieri), São João Evangelista (1621–1629), National Gallery, Londres, domínio público via Wikimedia Commons. Cenas dos stories geradas das características pesquisadas dele.',
    historia: [
      'João, filho de Zebedeu e irmão de Tiago, era pescador na Galileia quando Jesus o chamou, e o seu nome aparece em todas as listas dos Doze. Com Pedro e Tiago, formava o círculo mais próximo do Mestre, presente em momentos reservados como a Transfiguração e a agonia no Getsêmani. Mas o jovem João estava longe de ser o contemplativo sereno das pinturas: Jesus chamou a ele e ao irmão «filhos do trovão», os dois pediram os primeiros lugares no Reino e quiseram fazer cair fogo do céu sobre uma aldeia samaritana que não os acolheu. A amizade com Cristo foi, para ele, uma longa escola de mansidão.',
      'O quarto Evangelho fala muitas vezes de um discípulo sem nome, «o discípulo que Jesus amava» — reclinado junto ao Mestre na Ceia, de pé junto à cruz, correndo ao túmulo vazio. Desde Santo Ireneu, no século II, a tradição da Igreja identifica esse discípulo com João, embora Bento XVI recorde que os estudiosos debatem essa identificação até hoje. Depois da Páscoa, os Atos dos Apóstolos mostram João ao lado de Pedro em Jerusalém: curando, pregando, sendo preso e descendo à Samaria para impor as mãos sobre os novos crentes.',
      'A tradição atribui a João o quarto Evangelho, três cartas e o Apocalipse — atribuição antiga, mas discutida desde o século III, sobretudo quanto ao Apocalipse, cujo autor se chama simplesmente João. Seja como for, esses escritos marcaram para sempre a fé da Igreja: o Evangelho que começa no alto, «No princípio era o Verbo», e desce até «o Verbo se fez carne»; as cartas que repetem, como um refrão de velho mestre, que Deus é amor e que quem ama nasceu de Deus. Por esse voo tão alto sobre o mistério de Cristo, o símbolo de João evangelista é a águia, e o Oriente o chama simplesmente «o Teólogo».',
      'Uma tradição antiga, recolhida por Ireneu e Eusébio, situa a última etapa da sua vida em Éfeso, na Ásia Menor, guiando as Igrejas da região, com o exílio em Patmos pelo caminho. Teria morrido ali em idade muito avançada, no tempo do imperador Trajano — por volta do ano 100, ou 104, segundo as fontes —, sendo, segundo a tradição, o único dos Doze a não morrer mártir. No século VI, Justiniano levantou em Éfeso uma grande basílica sobre o lugar do seu túmulo. A Igreja celebra a sua festa em 27 de dezembro, dentro da Oitava do Natal: o discípulo que reclinou a cabeça sobre o peito do Senhor, a dois dias do nascimento do Verbo feito carne.',
    ],
    oracao: 'Ó Deus, que nos revelastes pelo apóstolo São João os mistérios do vosso Verbo, concedei-nos a graça de compreender e amar as maravilhas que por sua pregação nos fez conhecer. Por nosso Senhor Jesus Cristo, vosso Filho, que é Deus, e convosco vive e reina, na unidade do Espírito Santo, por todos os séculos dos séculos. Amém. (Coleta da festa de São João, apóstolo e evangelista, Missal Romano)',
  ),
  'Santos Inocentes': SantoCompleto(
    arroba: '@inocentes.debelem',
    bio: 'Meninos de Belém mortos por ordem de Herodes, que procurava o Menino Jesus. Sem nomes nem número conhecido: mártires antes de poder falar.',
    localAnos: 'Belém e arredores · nos dias do nascimento de Jesus',
    // Stories = cenas do dia a dia em Belém, cada uma uma parte
    // diferente; nada aqui se repete no feed nem na História.
    destaques: [
      SantoDestaque('Famílias', [
        SantoTelaStory(
          'Manhã em Belém',
          'Casas de pedra, cestos e jarros — e no colo das mães, a vida pequena que Deus confiou a Belém.',
          quando: 'Belém · vida das famílias',
          imagem: 'assets/santos_b64/inocentes-story-familias.webp.b64',
        ),
      ]),
      SantoDestaque('Estrela', [
        SantoTelaStory(
          'Uma estrela sobre Belém',
          'Na noite do nascimento, o céu apontava para uma criança. Belém dormia sem saber o que o rei tramava.',
          quando: 'Noite · sobre os telhados',
          imagem: 'assets/santos_b64/inocentes-story-estrela.webp.b64',
        ),
      ]),
      SantoDestaque('Fuga', [
        SantoTelaStory(
          'O caminho do Egito',
          'Um anjo avisou José em sonho, e a Sagrada Família partiu de noite. Quem ficou em Belém não teve aviso.',
          quando: 'Mt 2,13-14 · de noite',
          imagem: 'assets/santos_b64/inocentes-story-fuga.webp.b64',
        ),
      ]),
      SantoDestaque('Memória', [
        SantoTelaStory(
          'A Igreja guarda',
          'Velas, lírios e palmas: séculos depois, a Igreja ainda acende luz por quem não pôde falar.',
          quando: '28 de dezembro · memória da Igreja',
          imagem: 'assets/santos_b64/inocentes-story-memoria.webp.b64',
        ),
      ]),
    ],
    // Feed = momentos datados, frase com fonte e oração; as
    // cenas do dia a dia ficam só nos stories.
    posts: [
      SantoPost(
        quando: 'Mt 2,16 · Belém e arredores',
        titulo: 'A ordem de Herodes',
        texto: 'Vendo-se enganado pelos magos, Herodes mandou matar os meninos de dois anos para baixo de Belém e de todo o território vizinho, conforme o tempo que havia indagado deles. Mateus não registra nomes nem número: quantos foram, ninguém sabe.',
      ),
      SantoPost(
        quando: 'Jr 31,15 · citado em Mt 2,17-18',
        titulo: 'Raquel chora',
        texto: '«Ouviu-se uma voz em Ramá, choro e grande lamento: é Raquel que chora os seus filhos e não quer ser consolada, porque já não existem».',
      ),
      SantoPost(
        quando: 'Fim do século V · 28 de dezembro',
        titulo: 'Na oitava do Natal',
        texto: 'A festa já aparece num livro litúrgico romano do fim do século V, colocada logo depois do Natal, entre Santo Estêvão e São João Evangelista: a alegria do nascimento não esconde a dor de Belém.',
      ),
      SantoPost(
        quando: '28/12/2016 · Papa Francisco',
        titulo: 'Defendei as crianças',
        texto: 'No dia dos Santos Inocentes, o Papa Francisco escreveu aos bispos pedindo que ouvissem o grito e as lágrimas das mães e defendessem as crianças dos novos Herodes do nosso tempo. Santos Inocentes, rogai pelas crianças de hoje.',
      ),
    ],
    atributos: 'Palma do martírio, vestes brancas, lírios',
    imagem: '',
    imagemCredito: 'Cenas dos stories geradas das características pesquisadas, sem violência e sem obra do Kiko. Imagem principal ainda por verificar: pintura clássica reverente em domínio público.',
    historia: [
      'A história dos Santos Inocentes cabe em poucos versículos e é contada por um só evangelista. Mateus narra que os magos, vindos do Oriente, procuraram o rei dos judeus recém-nascido, e que Herodes, temendo perder o trono, tentou usá-los para encontrar a criança. Enganado por eles, que voltaram por outro caminho, o rei mandou matar em Belém e nos arredores todos os meninos de dois anos para baixo, conforme o tempo que havia indagado dos magos (Mt 2,16). Nenhum outro Evangelho conta o episódio, e o historiador Flávio Josefo, que descreveu muitas crueldades de Herodes, não o menciona. Mateus também não dá nomes nem número de vítimas: quantas crianças foram, ninguém sabe, e as cifras enormes de tradições posteriores não têm base no Evangelho.',
      'O que Mateus guarda, em vez de números, é um choro. Ele lê a dor daquelas mães à luz do profeta Jeremias: Raquel, mãe do povo, chora os seus filhos e não quer ser consolada, porque já não existem (Jr 31,15; Mt 2,17-18). O Evangelho não apressa esse luto nem o explica: coloca-o dentro do Natal, a poucos dias do nascimento, como se a alegria da manjedoura e a dor de Belém tivessem de ser olhadas juntas. Enquanto Jesus era levado para longe do perigo, as famílias de Belém ficavam com o vazio — e é esse vazio, sem enfeite, que a Igreja se recusa a esquecer.',
      'Desde os primeiros séculos, a Igreja venera essas crianças como mártires. Elas não pregaram, não escolheram, não sabiam falar: morreram por causa de Cristo e, de certo modo, no lugar dele, antes mesmo de o conhecerem. A coleta da festa resume esse mistério numa frase que atravessou os séculos: eles confessaram a glória de Deus não por palavras, mas pela própria morte. Por isso a festa ficou em 28 de dezembro, dentro da oitava do Natal, logo depois de Santo Estêvão, o primeiro mártir, e de São João Evangelista — como se a Igreja pusesse, lado a lado, o mártir que falou, o apóstolo que escreveu e as crianças que só puderam calar.',
      'A memória dos Inocentes não é só olhar para trás. Ela interroga cada época sobre o que faz com as crianças que não têm voz nem defesa, e transforma o luto de Belém em súplica: que nenhuma criança seja tratada como descartável diante do medo e da ambição dos poderosos. Ao mesmo tempo, a fé lê aquela noite à luz da ressurreição: os pequenos que a terra perdeu não estão perdidos para Deus, e o choro de Raquel não é a última palavra. Celebrá-los é, ao mesmo tempo, chorar com as mães de Belém e confiar que o Cordeiro que eles, sem saber, anunciaram já os acolheu.',
    ],
    oracao: 'Ó Deus, hoje os Santos Inocentes proclamam vossa glória não por palavras, mas pela própria morte; dai-nos também testemunhar com a nossa vida o que os nossos lábios professam. Por nosso Senhor Jesus Cristo, vosso Filho, na unidade do Espírito Santo. Amém. Santos Inocentes, rogai por nós! (Coleta da festa, 28 de dezembro)',
  ),
  'São Tomás Becket': SantoCompleto(
    arroba: '@tomas.becket',
    bio: 'Londrino de família normanda. Fui chanceler do rei e arcebispo de Cantuária: troquei o favor da corte pela liberdade da Igreja.',
    localAnos: 'Londres · Cantuária, Inglaterra · c. 1119–1170',
    // Stories = dia a dia dele, cada cena uma fase diferente;
    // nada aqui se repete no feed nem na História.
    destaques: [
      SantoDestaque('Corte', [
        SantoTelaStory(
          'Selando o dia',
          'Cartas, selos e decisões: meu trabalho é fazer o reino andar, ao lado do rei.',
          quando: '1155–1162 · corte de Henrique II',
          imagem: 'assets/santos_b64/becket-story-chanceler.webp.b64',
        ),
      ]),
      SantoDestaque('Cantuária', [
        SantoTelaStory(
          'Antes de tudo, os pobres',
          'Começo o dia lavando os pés de quem não tem nada. Depois vêm os assuntos da diocese.',
          quando: 'Manhã · Cantuária',
          imagem: 'assets/santos_b64/becket-story-arcebispo.webp.b64',
        ),
      ]),
      SantoDestaque('Exílio', [
        SantoTelaStory(
          'Longe de casa',
          'No claustro de Pontigny, entre monges de hábito branco, espero e escrevo. Cantuária ficou do outro lado do mar.',
          quando: '1164–1166 · Pontigny, França',
          imagem: 'assets/santos_b64/becket-story-exilio.webp.b64',
        ),
      ]),
      SantoDestaque('Retorno', [
        SantoTelaStory(
          'De volta a Cantuária',
          'Seis anos depois, entro de novo na minha catedral. O povo me recebe com velas acesas.',
          quando: 'Dezembro de 1170 · Cantuária',
          imagem: 'assets/santos_b64/becket-story-retorno.webp.b64',
        ),
      ]),
    ],
    // Feed = frase com fonte e momentos marcantes datados; as
    // cenas do dia a dia ficam só nos stories.
    posts: [
      SantoPost(
        quando: '29 de dezembro de 1170 · Edward Grim',
        titulo: 'Pronto para abraçar a morte',
        texto: '«Pelo nome de Jesus e pela proteção da Igreja, estou pronto para abraçar a morte». Últimas palavras relatadas por Edward Grim, testemunha que estava ao lado dele na catedral.',
      ),
      SantoPost(
        quando: '3 de junho de 1162 · Cantuária',
        titulo: 'O chanceler vira arcebispo',
        texto: 'Ordenado padre na véspera, Tomás foi sagrado arcebispo de Cantuária. Henrique II esperava um aliado à frente da Igreja inglesa; Tomás renunciou à chancelaria e passou a governar como pastor, não como ministro do rei.',
      ),
      SantoPost(
        quando: 'Janeiro de 1164 · Clarendon',
        titulo: 'O selo que faltou',
        texto: 'Henrique II mandou escrever os «costumes» que submetiam a Igreja ao poder real — entre eles, julgar clérigos nos tribunais do rei e limitar as apelações a Roma. Pressionado, Tomás chegou a assentir, mas arrependeu-se e recusou selar as Constituições de Clarendon. A amizade com o rei não sobreviveu.',
      ),
      SantoPost(
        quando: '1173–1174 · Cantuária',
        titulo: 'Santo, e o rei de joelhos',
        texto: 'O papa Alexandre III canonizou Tomás em 21 de fevereiro de 1173, pouco mais de dois anos depois da morte. Em julho de 1174, Henrique II entrou descalço em Cantuária e fez penitência pública diante do túmulo. A peregrinação a Cantuária tornou-se uma das maiores da Europa medieval.',
      ),
    ],
    atributos: 'Mitra e báculo de arcebispo, pálio, cruz arquiepiscopal',
    imagemCredito:
        'Cenas dos stories geradas das características pesquisadas dele.',
    historia: [
      'Tomás nasceu em Londres, por volta de 1119, no bairro mercantil de Cheapside, filho de Gilberto e Matilde, comerciantes vindos da Normandia. Formou-se com os cônegos de Merton e estudou no continente, inclusive direito, até entrar para a casa de Teobaldo, arcebispo de Cantuária, que percebeu o talento do jovem clérigo e o fez arquidiácono em 1154.',
      'No ano seguinte, Teobaldo o recomendou ao novo rei, Henrique II, que o nomeou chanceler do reino. Tomás tornou-se o homem de maior confiança do rei e seu amigo próximo, vivendo com o esplendor da corte. Quando Teobaldo morreu, Henrique o fez arcebispo de Cantuária, certo de que teria a Igreja inglesa sob controle. Aconteceu o contrário: sagrado bispo em 1162, Tomás mudou de vida — jejum, vigílias, cilício sob as vestes e esmolas constantes — e começou a defender os direitos da Igreja contra o antigo amigo.',
      'O conflito explodiu em 1164: acusado pelo rei num conselho em Northampton, Tomás fugiu de noite para a França e passou seis anos de exílio, primeiro entre os cistercienses de Pontigny e depois em Sens, protegido por Luís VII e apoiado pelo papa Alexandre III, que recusou sua renúncia. Uma reconciliação frágil com Henrique permitiu a volta em dezembro de 1170, mas a disputa recomeçou de imediato, por causa das excomunhões que ele trazia contra os bispos que haviam coroado o filho do rei. Na tarde de 29 de dezembro, durante as Vésperas, quatro cavaleiros do rei o assassinaram dentro da própria catedral; ele proibiu que fechassem as portas da igreja e não fugiu.',
      'A Europa inteira se comoveu: canonizado pouco depois da morte, Tomás virou um dos santos mais venerados da Idade Média. Em 1220 suas relíquias foram levadas para um santuário esplêndido em Cantuária, destino da peregrinação que Chaucer eternizou nos «Contos da Cantuária». O santuário foi destruído em 1538, por ordem de Henrique VIII, que mandou apagar até o nome do santo dos livros — mas a memória dele resistiu, e a Igreja o celebra em 29 de dezembro, na oitava do Natal, como o pastor que preferiu perder o favor do rei, o exílio e a vida a entregar a liberdade da Igreja.',
    ],
    oracao: 'Ó Deus, que destes ao mártir São Tomás Becket a coragem de entregar a vida pela justiça, concedei-nos, por sua intercessão, renunciar à nossa vida por Cristo neste mundo, para encontrá-la no céu. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. Amém. (Coleta da memória de São Tomás Becket, Missal Romano)',
  ),
  'São Félix I': SantoCompleto(
    arroba: '@felix.de.roma',
    bio: 'Bispo de Roma, 26º sucessor de Pedro. Guardar a fé em Cristo, verdadeiro Deus e verdadeiro homem, e a comunhão entre as Igrejas.',
    localAnos: 'Roma · papa de 269 a 274',
    // Stories = dia a dia dele, cada cena uma parte diferente;
    // nada aqui se repete no feed nem na História.
    destaques: [
      SantoDestaque('Amanhecer', [
        SantoTelaStory(
          'Bom dia, Roma',
          'Antes de a cidade acordar, entrego a Deus esta Igreja e o dia que começa.',
          quando: 'Amanhecer · Roma',
          imagem: 'assets/santos_b64/felix-story-amanhecer.webp.b64',
        ),
      ]),
      SantoDestaque('Catacumbas', [
        SantoTelaStory(
          'Junto aos mártires',
          'Celebramos sobre a memória de quem deu a vida por Cristo. Eles continuam conosco.',
          quando: 'Catacumbas de Roma',
          imagem: 'assets/santos_b64/felix-story-catacumbas.webp.b64',
        ),
      ]),
      SantoDestaque('Carta', [
        SantoTelaStory(
          'Escrevendo para longe',
          'Uma carta também pastoreia: que as Igrejas do Oriente saibam que estamos em comunhão.',
          quando: 'Noite · Roma',
          imagem: 'assets/santos_b64/felix-story-carta.webp.b64',
        ),
      ]),
      SantoDestaque('Visita', [
        SantoTelaStory(
          'Perto de quem sofre',
          'Hoje o lugar do bispo é aqui: segurar a mão de quem sofre pela fé.',
          quando: 'Visita pastoral · Roma',
          imagem: 'assets/santos_b64/felix-story-visita.webp.b64',
        ),
      ]),
    ],
    // Feed = oração fixada, momentos marcantes datados e frase
    // com fonte; as cenas do dia a dia ficam só nos stories.
    posts: [
      SantoPost(
        quando: 'Fixada · Oração',
        titulo: 'Reza comigo',
        texto: 'Senhor Jesus, verdadeiro Deus e verdadeiro homem, guarda a tua Igreja na unidade da fé. Dá aos pastores coragem serena, aos que sofrem por ti consolo, e a todos nós um coração em comunhão. Amém. (Oração devocional composta para este perfil; nenhuma oração de São Félix I chegou até nós.)',
      ),
      SantoPost(
        quando: '269 · Roma',
        titulo: 'Uma carta chega a Roma',
        texto: 'O sínodo de Antioquia depôs o bispo Paulo de Samósata pelo seu ensino sobre Cristo e escreveu a Roma contando a decisão. A carta era para o papa Dionísio, que acabara de morrer: quem a recebeu, já como novo bispo de Roma, foi Félix.',
      ),
      SantoPost(
        quando: '272 · Antioquia',
        titulo: 'Comunhão com Roma',
        texto: 'Paulo, deposto, recusava-se a deixar a casa da Igreja de Antioquia. Chamado a decidir, o imperador Aureliano — ainda pagão — mandou entregar a casa a quem estivesse em comunhão com os bispos da Itália e de Roma. Sem querer, fez da comunhão com o bispo de Roma o critério público da verdadeira Igreja naquela cidade.',
      ),
      SantoPost(
        quando: 'Liber Pontificalis · século VI',
        titulo: 'Sobre a memória dos mártires',
        texto: '«Constituit supra memorias martyrum missas celebrare» — «determinou que se celebrassem missas sobre a memória dos mártires». É assim que o Liber Pontificalis, séculos depois, atribui a Félix esse costume. Os historiadores veem aí mais o registro de uma prática já viva em Roma do que um decreto comprovado dele — mas a frase guarda bem o espírito do seu tempo.',
      ),
      SantoPost(
        quando: '30 de dezembro de 274 · Via Ápia',
        titulo: 'Entre os papas das catacumbas',
        texto: 'Félix morreu no fim de 274 e foi sepultado na catacumba de São Calisto, na Via Ápia, entre os bispos de Roma dos primeiros séculos. É esse dia, 30 de dezembro, que a Igreja guarda como a sua memória.',
      ),
    ],
    atributos: 'Túnica simples de bispo romano, rolo de carta, lamparina, túmulo de mártir',
    imagemCredito: 'Sem retrato antigo conhecido. Cenas dos stories geradas das características pesquisadas dele: bispo romano do século III, túnica simples, sem insígnias de épocas posteriores.',
    historia: [
      'De São Félix I sabe-se pouco, e é bom dizer isso de saída. Não conhecemos a data do seu nascimento; a tradição posterior o apresenta como romano de nascimento. Ele se tornou bispo de Roma no começo de janeiro de 269, logo depois da morte do papa Dionísio, como 26º sucessor de Pedro, e governou a Igreja até o fim de 274, nos anos do imperador Aureliano — um tempo de relativa paz para os cristãos, entre as grandes perseguições de antes e as que ainda viriam.',
      'O grande caso do seu pontificado veio de longe: em Antioquia, o bispo Paulo de Samósata ensinava sobre Cristo de um modo que diminuía a sua divindade, e um sínodo de bispos do Oriente o depôs. Félix respondeu por carta, confessando a unidade de Cristo, verdadeiro Deus e verdadeiro homem; essa carta, dirigida a Máximo de Alexandria, foi lida mais de um século e meio depois no Concílio de Éfeso, em 431 — embora o texto que chegou até nós tenha sido retocado por discípulos de Apolinário, de modo que nem tudo nele pode ser atribuído a Félix com certeza. O desfecho do caso, em 272, fez da comunhão com Roma o critério reconhecido até pelo imperador pagão para saber quem era o verdadeiro bispo de Antioquia.',
      'Félix morreu em 30 de dezembro de 274 e foi sepultado na cripta dos Papas da catacumba de São Calisto, na Via Ápia. A tradição posterior passou a venerá-lo como mártir, e durante séculos a sua festa foi celebrada em 30 de maio como «papa e mártir»; mas os calendários romanos mais antigos, do século IV, o colocam entre os bispos, e não entre os mártires, e os historiadores explicam o título por uma confusão com outro Félix, mártir sepultado na Via Aurélia. Desde a reforma litúrgica de 1969, a Igreja o comemora em 30 de dezembro, dia do seu sepultamento, sem o título de mártir: um pastor que guardou a fé e a comunhão das Igrejas em tempos difíceis, sem que saibamos muito mais dele — e isso basta.',
    ],
    oracao: 'São Félix I, pastor da Igreja de Roma, que confessastes Cristo como uma só pessoa, verdadeiro Deus e verdadeiro homem, e velastes pela comunhão entre as Igrejas: rogai por nós, para que guardemos a fé recebida dos Apóstolos, amemos a unidade da Igreja e sirvamos sem buscar reconhecimento. Amém. (Oração devocional composta para este perfil; nenhuma oração tradicional a São Félix I chegou até nós.)',
  ),
  'São Silvestre I': SantoCompleto(
    arroba: '@silvestre.papa',
    bio: 'Bispo de Roma, o primeiro papa de uma Igreja livre para rezar à luz do dia. Guardar a fé e abrir as portas.',
    localAnos: 'Roma · papa de 314 a 335',
    // Stories = dia a dia dele, cada cena uma parte diferente;
    // nada aqui se repete no feed nem na História.
    destaques: [
      SantoDestaque('Missa pública', [
        SantoTelaStory(
          'À luz do dia',
          'Hoje ninguém precisou se esconder para rezar. Roma inteira pôde ouvir os cantos.',
          quando: 'Roma · depois de 313',
          imagem: 'assets/santos_b64/silvestre-story-missa-publica.webp.b64',
        ),
      ]),
      SantoDestaque('Niceia', [
        SantoTelaStory(
          'Eles voltaram',
          'Vito e Vicente chegaram de Niceia: Cristo é Deus verdadeiro de Deus verdadeiro. Guardei o rolo como um tesouro.',
          quando: '325 · Roma',
          imagem: 'assets/santos_b64/silvestre-story-legados-niceia.webp.b64',
        ),
      ]),
      SantoDestaque('Obra', [
        SantoTelaStory(
          'Poeira e pedra',
          'Passei na obra da basílica. Cada coluna que sobe é um lugar a mais para o povo rezar.',
          quando: 'Roma · anos 320',
          imagem: 'assets/santos_b64/silvestre-story-obra-basilica.webp.b64',
        ),
      ]),
      SantoDestaque('Fim de ano', [
        SantoTelaStory(
          'Última noite do ano',
          'Agradecer pelo ano que passou e entregar o que vem. Que Deus guarde Roma — e você também.',
          quando: '31 de dezembro · noite',
          imagem: 'assets/santos_b64/silvestre-story-fim-de-ano.webp.b64',
        ),
      ]),
    ],
    // Feed = momentos marcantes datados e frase com fonte; a
    // oração fixada vem do campo oracao, as cenas ficam nos stories.
    posts: [
      SantoPost(
        quando: '314 · Arles',
        titulo: 'O sínodo sem ele',
        texto: 'Logo no primeiro ano de pontificado, os bispos do Ocidente reuniram-se em Arles para julgar o cisma donatista. Silvestre não viajou: mandou representantes e recebeu a decisão por carta.',
      ),
      SantoPost(
        quando: 'Frase com fonte · carta de Arles, 314',
        titulo: 'Onde os Apóstolos têm a sua sede',
        texto: '«Não podias deixar a cidade onde os Apóstolos têm a sua sede.» — os bispos de Arles a Silvestre, lamentando a ausência dele no sínodo. Nenhuma frase autêntica do próprio Silvestre chegou até nós.',
      ),
      SantoPost(
        quando: 'c. 324 · Latrão',
        titulo: 'A catedral de Roma',
        texto: 'Por volta de 324, Silvestre celebrou a dedicação da basílica do Latrão, dedicada ao Santíssimo Salvador: a primeira grande igreja pública de Roma e, até hoje, a catedral do papa.',
      ),
      SantoPost(
        quando: 'Lenda · séculos depois',
        titulo: 'O batismo que não houve',
        texto: 'A lenda contou que Silvestre curou Constantino da lepra e o batizou em Roma, recebendo em troca a chamada Doação de Constantino. É lenda: o imperador foi batizado em 337, perto de Nicomédia, dois anos depois da morte do papa — e a Doação é um documento forjado no século VIII.',
      ),
      SantoPost(
        quando: '31/12/335 · Priscila',
        titulo: 'O último dia do ano',
        texto: 'Silvestre morreu em 31 de dezembro de 335 e foi sepultado no cemitério de Priscila, na Via Salária. A data da morte virou a festa dele — e, no Brasil, sinônimo da virada do ano.',
      ),
    ],
    atributos:
        'Vestes de papa e cruz processional nas representações posteriores',
    imagem: '',
    imagemCredito: 'Cenas dos stories geradas das características pesquisadas dele (Roma do século IV).',
    historia: [
      'Silvestre era um presbítero romano — o Liber Pontificalis, escrito séculos depois, diz que era filho de um certo Rufino — e foi eleito bispo de Roma em 31 de janeiro de 314, sucedendo a Milcíades. Era o 33.º papa e governaria por quase 22 anos, mas quase nada da vida pessoal dele chegou até nós: o que a história guarda é o tempo em que ele viveu. Um ano antes, em 313, Constantino e Licínio tinham dado aos cristãos plena liberdade de culto; Silvestre foi, por isso, o primeiro papa de uma Igreja que já não precisava se esconder nas catacumbas.',
      'Nos anos dele, Roma mudou de rosto. Constantino mandou erguer as primeiras grandes basílicas cristãs: a do Latrão, com seu batistério, junto ao palácio onde o papa passou a morar; a de São Pedro, na colina do Vaticano, sobre o túmulo do apóstolo; a da Santa Cruz em Jerusalém e a de São Paulo fora dos Muros, sobre os túmulos dos mártires. Quem construiu foi o imperador, e o papel pessoal de Silvestre nas obras é pouco documentado; a tradição liga a ele uma igreja no terreno de um presbítero chamado Equício, origem da atual San Martino ai Monti.',
      'O outro grande momento do pontificado aconteceu longe de Roma. Em 325, Constantino convocou em Niceia o primeiro concílio ecumênico da história, para enfrentar a doutrina de Ário, que negava que Jesus fosse Deus como o Pai. Silvestre, já idoso, não foi pessoalmente: enviou dois presbíteros romanos, Vito e Vicente, que assinaram as atas logo depois de Ósio de Córdova. Do concílio saiu o Credo que ainda rezamos, confessando o Filho «consubstancial ao Pai», gerado, não criado.',
      'Silvestre morreu em Roma em 31 de dezembro de 335 e foi sepultado no cemitério de Priscila; a festa dele ficou no último dia do ano. A fama posterior cresceu sobre lendas: os relatos de que teria batizado e curado Constantino e recebido a Doação de Constantino são criações de séculos depois, sem base histórica — e é justamente separando o fato da lenda que se vê a grandeza real dele: o pastor silencioso da Igreja que saía das catacumbas para a luz do dia.',
    ],
    oracao: 'Vinde, Senhor, em auxílio do vosso povo, que confia na intercessão do papa são Silvestre, para que, conduzido por Vós ao longo da vida presente, mereça alcançar a felicidade da vida eterna. Por nosso Senhor Jesus Cristo, vosso Filho, que é Deus e convosco vive e reina, na unidade do Espírito Santo, por todos os séculos dos séculos. Amém. São Silvestre I, rogai por nós! (Oração coleta da memória de São Silvestre I)',
  ),
  'Santa Maria, Mãe de Deus': SantoCompleto(
    arroba: '@maria.maededeus',
    bio: 'Mãe de Jesus, verdadeiro Deus e verdadeiro homem. Serva do Senhor: guardava tudo e meditava no coração.',
    localAnos: 'Nazaré · Belém · Jerusalém · século I',
    destaques: [
      SantoDestaque('Nazaré', [
        SantoTelaStory(
          'O anjo chegou',
          'Em Nazaré, o anjo Gabriel me anunciou que conceberia o Filho do Altíssimo. Respondi: eis a serva do Senhor.',
          quando: 'Nazaré · Lc 1,26-38',
        ),
      ]),
      SantoDestaque('Belém', [
        SantoTelaStory(
          'Na manjedoura',
          'Dei à luz o meu primogênito, envolvi-o em panos e deitei-o numa manjedoura, porque não havia lugar para nós na hospedaria.',
          quando: 'Belém · Lc 2,7',
        ),
      ]),
      SantoDestaque('Caná', [
        SantoTelaStory(
          'Fazei o que ele vos disser',
          'Nas bodas de Caná, faltou o vinho. Disse aos serventes: fazei tudo o que ele vos disser.',
          quando: 'Caná da Galileia · Jo 2,5',
        ),
      ]),
      SantoDestaque('Cenáculo', [
        SantoTelaStory(
          'Com os discípulos',
          'Depois da Ascensão, permaneci em oração com os apóstolos, esperando o Espírito Santo prometido.',
          quando: 'Jerusalém · At 1,14',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Magnificat',
        texto: '«A minha alma engrandece o Senhor, e o meu espírito se alegra em Deus, meu Salvador, porque olhou para a humildade da sua serva» (Lc 1,46-48).',
        quando: 'Frase · Lc 1',
      ),
      SantoPost(
        titulo: 'Theotókos',
        texto: 'No Concílio de Éfeso, em 431, a Igreja confessou solenemente Maria como Theotókos, Mãe de Deus: não porque ela seja origem da divindade, mas porque o Filho nascido dela é uma só Pessoa, verdadeiro Deus e verdadeiro homem.',
        quando: '431 · Éfeso',
      ),
      SantoPost(
        titulo: 'Junto à cruz',
        texto: 'Maria permaneceu de pé junto à cruz do Filho e ali ouviu: «Mulher, eis o teu filho» — e ao discípulo amado: «Eis a tua mãe» (Jo 19,26-27).',
        quando: 'Calvário · Jo 19',
      ),
      SantoPost(
        titulo: '1º de janeiro',
        texto: 'A solenidade abre o ano civil, na Oitava do Natal, recordando também o dia em que Jesus recebeu o nome. Paulo VI restaurou em 1969 a antiga festa romana de Maria, Mãe de Deus, neste dia, que é também o Dia Mundial da Paz.',
        quando: '1º de janeiro',
      ),
    ],
    historia: [
      'Maria de Nazaré é apresentada pelos Evangelhos como a jovem que recebe o anúncio do anjo Gabriel e responde com o seu sim: «Eis a serva do Senhor; faça-se em mim segundo a tua palavra» (Lc 1,38). Concebe Jesus pelo Espírito Santo, visita a prima Isabel e canta o Magnificat, o cântico dos humildes exaltados por Deus. Com José, dá à luz em Belém, apresenta o menino no Templo, foge para o Egito diante da ameaça de Herodes e depois vive os anos escondidos de Nazaré, guardando e meditando tudo no coração.',
      'Na vida pública do Filho, Maria aparece em Caná, onde a sua intercessão antecede o primeiro sinal de Jesus, e no caminho da cruz, permanecendo de pé junto a ele até o fim. Ali, Jesus a entrega ao discípulo amado como mãe. Depois da Ressurreição e da Ascensão, ela está no Cenáculo com os apóstolos, em oração, na espera do Pentecostes. Os Evangelhos não contam a sua morte; a tradição da Igreja confessa que, terminado o curso da vida terrena, foi assumida em corpo e alma à glória do céu.',
      'O título que a solenidade de 1º de janeiro celebra diz, antes de tudo, quem é Jesus. Desde os primeiros séculos os cristãos chamaram Maria de Theotókos, Mãe de Deus, e o Concílio de Éfeso, em 431, o definiu contra quem separava em Cristo o homem e Deus como se fossem duas pessoas. Porque o Filho de Maria é o Filho eterno do Pai feito homem, ela é verdadeiramente Mãe de Deus — sem ser, por isso, origem da natureza divina. O Catecismo resume: Maria é Mãe de Deus porque é Mãe de Jesus, verdadeiro Deus e verdadeiro homem.',
      'A Igreja também confessa que Maria foi preservada do pecado original desde a concepção, pela graça do Filho, e que a sua maternidade se estende a todos os discípulos de Cristo, que a invocam como mãe e intercessora. Começar o ano com ela é começar como ela começou: escutando a Palavra, guardando-a no coração e dizendo sim.',
    ],
    oracao: 'Ave Maria, cheia de graça, o Senhor é convosco; bendita sois vós entre as mulheres, e bendito é o fruto do vosso ventre, Jesus. Santa Maria, Mãe de Deus, rogai por nós, pecadores, agora e na hora da nossa morte. Amém. (Oração tradicional da Igreja)',
    atributos: 'Manto azul; o Menino Jesus nos braços; coroa de doze estrelas.',
  ),

  'São Basílio Magno': SantoCompleto(
    arroba: '@basilio.magno',
    bio: 'Bispo de Cesareia da Capadócia, monge e doutor da Igreja. Regra para os monges, hospital para os pobres, fé de Niceia sem medo do imperador.',
    localAnos: 'Cesareia da Capadócia · c. 329-379',
    destaques: [
      SantoDestaque('Ponto', [
        SantoTelaStory(
          'Mosteiro no rio Íris',
          'Deixei a carreira de retórico e fui viver como monge nas terras da família, no Ponto. Vida comum: oração, trabalho e estudo, juntos.',
          quando: 'Ponto · depois de 356',
        ),
      ]),
      SantoDestaque('Fome', [
        SantoTelaStory(
          'Servindo à mesa',
          'Na fome de 368, vendi o que restava da minha herança, abri cozinhas para os famintos e servi eu mesmo às mesas.',
          quando: 'Cesareia · 368',
        ),
      ]),
      SantoDestaque('Basiliade', [
        SantoTelaStory(
          'A cidade nova',
          'Fora dos muros, levantei hospital, hospedaria, casa para os pobres e um bairro para os leprosos, que eu mesmo cuidava e abraçava.',
          quando: 'Cesareia · c. 372',
        ),
      ]),
      SantoDestaque('Estudo', [
        SantoTelaStory(
          'Noite de cartas',
          'Escrevo a bispos, monges e amigos: a Igreja se defende também com cartas, uma por uma, até de madrugada.',
          quando: 'Cesareia',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O pão guardado',
        texto: '«O pão que guardas pertence ao faminto; o manto que jaz no teu armário pertence ao nu; os sapatos que deixas apodrecer pertencem ao descalço» (Homilia sobre Lc 12,18, «Destruirei os meus celeiros»).',
        quando: 'Frase · homilia',
      ),
      SantoPost(
        titulo: 'Diante do prefeito',
        texto: 'O prefeito Modesto, enviado pelo imperador ariano Valente, ameaçou-o com confisco, exílio, tortura e morte. Basílio respondeu que nada tinha para confiscar, que toda terra é de Deus e que a morte o enviaria mais cedo para casa. Modesto disse que ninguém lhe falara assim; Basílio: «Talvez nunca tenhas encontrado um bispo» (relato de São Gregório Nazianzeno, Discurso 43).',
        quando: '372 · Cesareia',
      ),
      SantoPost(
        titulo: 'Bispo de Cesareia',
        texto: 'Eleito bispo de Cesareia e metropolita da Capadócia em 370, governou uma província imensa defendendo a fé de Niceia contra o arianismo, sem romper a caridade nem com os adversários.',
        quando: '370-379',
      ),
      SantoPost(
        titulo: 'Morte e memória',
        texto: 'Morreu em 1º de janeiro de 379, esgotado aos cerca de 49 anos, pouco antes do Concílio de Constantinopla que confirmaria a fé que ele defendeu. No Ocidente, é celebrado em 2 de janeiro, junto ao amigo Gregório.',
        quando: '1º de janeiro de 379',
      ),
    ],
    historia: [
      'Basílio nasceu por volta de 329 em Cesareia da Capadócia, numa família cristã rica e culta que daria vários santos à Igreja: a avó Macrina, os pais Basílio e Emélia, a irmã Macrina, o irmão Gregório de Nissa. Estudou em Cesareia, Constantinopla e Atenas, onde selou a amizade com Gregório Nazianzeno, e voltou para casa com reputação de grande retórico. Então fez o que ninguém esperava: distribuiu os bens, visitou os monges do Egito, da Palestina e da Mesopotâmia e retirou-se para a vida monástica nas terras da família, junto ao rio Íris, no Ponto.',
      'Ali deu forma à vida comum dos monges — oração, trabalho e refeição em comunidade, sob um superior — nas Regras que até hoje moldam o monaquismo oriental. Ordenado padre por volta de 362, tornou-se o braço direito do bispo de Cesareia; na grande fome de 368, vendeu a herança, organizou a distribuição de alimentos e pregou contra os ricos que escondiam o trigo esperando o preço subir. Em 370, morto o bispo, foi eleito seu sucessor, apesar da oposição, e passou a governar a vasta província da Capadócia.',
      'O episcopado de Basílio foi uma luta em duas frentes. Contra o imperador ariano Valente, que depunha bispos fiéis a Niceia, ele não cedeu um palmo, nem diante das ameaças do prefeito Modesto. E, ao mesmo tempo, construiu: fora dos muros de Cesareia ergueu a Basiliade, um complexo com hospital de pessoal permanente, hospedaria para viajantes, casa para os pobres, oficinas e um setor para leprosos — chamado pelo povo de «cidade nova» e contado entre os primeiros hospitais da história. Escreveu ainda o tratado Sobre o Espírito Santo, as homilias do Hexaémero sobre a criação e centenas de cartas.',
      'Com o amigo Gregório Nazianzeno e o irmão Gregório de Nissa, Basílio forma o trio dos Padres Capadócios, que deram à fé de Niceia a sua expressão definitiva sobre a Trindade. Morreu em 1º de janeiro de 379, com o corpo gasto pelo ascetismo e pelo trabalho, dois anos antes do Concílio de Constantinopla. A Igreja o venera como doutor, e a liturgia bizantina ainda celebra a Divina Liturgia que leva o seu nome.',
    ],
    oracao: '',
    atributos: 'Mitra e livro; o hospital da Basiliade; hábito de monge sob as vestes de bispo.',
  ),

  'São Gregório Nazianzeno': SantoCompleto(
    arroba: '@gregorio.nazianzeno',
    bio: 'Bispo, pregador e poeta da Capadócia, chamado o Teólogo. Queria o silêncio; a Igreja lhe pediu a palavra — e ele a deu como ninguém.',
    localAnos: 'Arianzos · Nazianzo · Constantinopla · c. 329-390',
    destaques: [
      SantoDestaque('Atenas', [
        SantoTelaStory(
          'Estudante em Atenas',
          'Anos de estudo de retórica em Atenas, morando e rezando com o meu amigo Basílio: uma só alma em dois corpos.',
          quando: 'Atenas · c. 350-358',
        ),
      ]),
      SantoDestaque('Fuga', [
        SantoTelaStory(
          'Ordenado à força',
          'Meu pai me ordenou padre quase de surpresa, no Natal. Fugi para o mosteiro de Basílio no Ponto; voltei na Páscoa para explicar a fuga.',
          quando: 'Nazianzo e Ponto · 361-362',
        ),
      ]),
      SantoDestaque('Anastásia', [
        SantoTelaStory(
          'Capela da Ressurreição',
          'Em Constantinopla, os arianos tinham todas as igrejas. Preguei numa casa, que chamei Anastásia: a fé haveria de ressuscitar ali.',
          quando: 'Constantinopla · 379-380',
        ),
      ]),
      SantoDestaque('Arianzos', [
        SantoTelaStory(
          'Velhice escrevendo',
          'De volta à terra da família, passo os últimos anos entre a oração e a poesia, contando a minha própria vida em versos.',
          quando: 'Arianzos · depois de 383',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Luz três vezes',
        texto: '«O Pai era a Luz verdadeira que ilumina todo homem que vem a este mundo; o Filho era a Luz verdadeira; o outro Consolador era a Luz verdadeira. Era, era e era — mas era uma só coisa: luz repetida três vezes, mas uma só Luz e um só Deus» (Discurso teológico 31).',
        quando: 'Frase · 380',
      ),
      SantoPost(
        titulo: 'Os cinco discursos',
        texto: 'Na pequena capela da Anastásia, pregou em 380 os cinco Discursos teológicos sobre a Trindade e a divindade do Filho e do Espírito Santo — os sermões que lhe valeram o título de o Teólogo, dado na tradição só também a São João Evangelista.',
        quando: '380 · Constantinopla',
      ),
      SantoPost(
        titulo: 'Renúncia no concílio',
        texto: 'Instalado na catedral pelo imperador Teodósio e presidente do Concílio de Constantinopla em 381 após a morte de Melécio, viu a sua transferência de Sásima ser contestada. Para não dividir a Igreja, renunciou, fez o discurso de despedida e voltou para casa.',
        quando: '381 · Constantinopla',
      ),
      SantoPost(
        titulo: 'Morte e memória',
        texto: 'Morreu em Arianzos em 25 de janeiro de 390, depois de anos escrevendo cartas, discursos e quase dezoito mil versos de poesia. No Ocidente é celebrado em 2 de janeiro, junto ao amigo Basílio.',
        quando: '25 de janeiro de 390',
      ),
    ],
    historia: [
      'Gregório nasceu por volta de 329 em Arianzos, perto de Nazianzo, na Capadócia, filho de Gregório, o Velho, bispo de Nazianzo, e de Nona, mulher de fé forte que o consagrou a Deus desde o ventre. Estudou em Cesareia, na Palestina, em Alexandria e por cerca de dez anos em Atenas, onde fez amizade definitiva com Basílio e conheceu o futuro imperador Juliano. Na viagem de navio para Atenas, uma tempestade quase o matou ainda catecúmeno, e ele fez voto de se entregar a Deus se sobrevivesse.',
      'De volta à Capadócia, foi batizado e dividiu o tempo entre ajudar o pai idoso e o retiro monástico de Basílio no Ponto, onde os dois compuseram juntos a Filocalia, antologia dos escritos de Orígenes. O que Gregório queria era silêncio, estudo e oração; o que recebeu foi o contrário. O pai o ordenou padre quase à força, no Natal de 361, e ele fugiu para o Ponto; voltou na Páscoa seguinte e explicou a fuga no Discurso 2, que se tornou o primeiro grande tratado sobre o sacerdócio. Em 372, Basílio o consagrou bispo de Sásima, uma aldeia miserável num posto de estrada, que Gregório nunca chegou a ocupar — episódio que abalou a amizade dos dois.',
      'Em 379, morto Basílio, a pequena comunidade fiel a Niceia chamou Gregório para Constantinopla, capital onde os arianos detinham todas as igrejas havia quarenta anos. Ele pregou numa casa transformada em capela, a Anastásia, e ali pronunciou os cinco Discursos teológicos, exposição clássica da doutrina da Trindade. No fim de 380, o imperador Teodósio devolveu as igrejas aos nicenos e o instalou na catedral; em 381, o concílio o confirmou bispo da capital e, morto o presidente Melécio, Gregório presidiu as sessões. Contestada a sua transferência, renunciou pelo bem da paz, despediu-se num discurso célebre e retirou-se.',
      'Governou ainda por um tempo a igreja de Nazianzo, combateu a heresia de Apolinário e, enfim, recolheu-se a Arianzos, onde passou os últimos anos escrevendo: quarenta e cinco discursos, cartas e uma vasta obra poética, incluindo o poema autobiográfico Sobre a própria vida, fonte principal do que sabemos dele. Morreu em 25 de janeiro de 390. Com Basílio e Gregório de Nissa, forma os três Padres Capadócios, e a Igreja o venera como doutor, com o título de o Teólogo.',
    ],
    oracao: '',
    atributos:
        'Mitra e livro dos discursos; pena de poeta; a capela da Anastásia.',
  ),

  'Santa Ângela de Foligno': SantoCompleto(
    arroba: '@angela.defoligno',
    bio: 'Esposa e mãe de Foligno, convertida aos 37 anos, terciária franciscana e mística. O seu Livro lhe valeu o título de mestra dos teólogos.',
    localAnos: 'Foligno, Úmbria, Itália · c. 1248-1309',
    destaques: [
      SantoDestaque('Confissão', [
        SantoTelaStory(
          'Tudo, sem esconder nada',
          'Depois de uma confissão escondendo o pior, invoquei São Francisco e, em 1285, fiz a confissão geral da minha vida com um frade em São Feliciano.',
          quando: 'Foligno · 1285',
        ),
      ]),
      SantoDestaque('Desapego', [
        SantoTelaStory(
          'Vendi tudo',
          'Em poucos meses perdi a mãe, o marido e todos os filhos. Vendi os meus bens, dei aos pobres e entrei para a Ordem Terceira de São Francisco.',
          quando: 'Foligno · 1291',
        ),
      ]),
      SantoDestaque('O Livro', [
        SantoTelaStory(
          'Ditando ao frei Arnaldo',
          'Não sei escrever teologia: conto o que Deus faz em mim, no meu dialeto, e o meu confessor, frei Arnaldo, escreve em latim.',
          quando: 'Foligno · c. 1292-1296',
        ),
      ]),
      SantoDestaque('Pobres', [
        SantoTelaStory(
          'Junto aos doentes',
          'A oração me manda para a rua: cuidar dos pobres e dos doentes de Foligno faz parte do mesmo caminho.',
          quando: 'Foligno',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'A crucifixão por mim',
        texto: '«Ainda não entendia qual era o maior bem: a minha libertação do pecado e do inferno pela conversão e pela penitência, ou a crucifixão dele por mim» (Livro, oitavo passo, citado por Bento XVI na catequese de 13 de outubro de 2010).',
        quando: 'Frase · o Livro',
      ),
      SantoPost(
        titulo: 'Livro aprovado',
        texto: 'O Memorial das suas visões, concluído por volta de 1298, foi submetido ao cardeal Tiago Colonna e a oito frades menores, que o aprovaram. Junto às 36 Instruções aos filhos espirituais, forma o Livro da Beata Ângela de Foligno.',
        quando: 'c. 1298',
      ),
      SantoPost(
        titulo: 'Mestra dos teólogos',
        texto: 'Sem formação escolar em teologia, ditou um dos cumes da mística medieval. A tradição lhe deu um título raro: Magistra Theologorum, mestra dos teólogos.',
        quando: 'Foligno',
      ),
      SantoPost(
        titulo: 'Canonização',
        texto: 'Morreu em Foligno em 4 de janeiro de 1309. O culto foi confirmado por Clemente XI em 1701 e, em 9 de outubro de 2013, o Papa Francisco a declarou santa por canonização equipolente, estendendo a veneração a toda a Igreja.',
        quando: '9 de outubro de 2013, Roma',
      ),
    ],
    historia: [
      'Ângela nasceu por volta de 1248 em Foligno, na Úmbria, a poucos quilômetros de Assis, numa família abastada. Casou-se por volta dos vinte anos, teve filhos e, pelo seu próprio relato posterior, viveu a primeira metade da vida entregue ao conforto, à vaidade e ao pecado, chegando a olhar com desprezo os religiosos de vida pobre. A crise veio por dentro: tomada pelo remorso, foi se confessar, mas por vergonha escondeu os pecados mais graves — e comungou assim mesmo. A angústia dessa comunhão sacrílega a quebrou.',
      'Invocou São Francisco, que lhe apareceu em visão, e em 1285 fez a confissão geral da vida com um frade na igreja de São Feliciano, em Foligno. Começava a conversão, que ela mesma descreveria como uma subida por degraus: conhecimento dos pecados, penitência, humildade e tribulação. Três anos depois, em poucos meses, morreram a mãe, o marido e todos os filhos. Ângela vendeu os bens, deu o dinheiro aos pobres e, em 1291, entrou para a Ordem Terceira de São Francisco, dedicando-se à oração, à penitência e ao cuidado dos pobres e doentes.',
      'O que fez dela uma das grandes místicas da Igreja foi o que ditou. O seu confessor e parente, o frade Arnaldo, passou a escrever em latim, traduzindo enquanto ela falava no dialeto úmbrio, o relato da conversão e das experiências interiores: é o Memorial, concluído por volta de 1296-1298 e aprovado pelo cardeal Tiago Colonna e por oito frades menores. A ele se juntaram 36 Instruções aos filhos e filhas espirituais que se reuniam em torno dela. Juntos formam o Livro da Beata Ângela, lido por teólogos durante séculos.',
      'Ângela morreu em Foligno em 4 de janeiro de 1309, deixando um último ensinamento sobre o amor. Venerada localmente por séculos, teve o culto confirmado em 1701 e foi declarada santa pelo Papa Francisco em 9 de outubro de 2013, por canonização equipolente. Bento XVI resumiu o seu caminho assim: olhos fixos no Crucificado e coração tomado pelo amor dele — da conversão à união, o caminho passa pela cruz.',
    ],
    oracao: '',
    atributos:
        'Hábito de terciária franciscana; o Livro ditado; o Crucificado.',
  ),

  'São João Nepomuceno Neumann': SantoCompleto(
    arroba: '@joao.nepomuceno.neumann',
    bio: 'Redentorista boêmio, bispo da Filadélfia e pai do sistema de escolas paroquiais dos Estados Unidos. Imigrante que cuidou de imigrantes.',
    localAnos: 'Prachatice, Boêmia · Filadélfia, Estados Unidos · 1811-1860',
    destaques: [
      SantoDestaque('Niágara', [
        SantoTelaStory(
          'Missionário a pé',
          'Perto das cataratas do Niágara, atendo umas 400 famílias alemãs espalhadas: missa, confissão, escola quatro horas por dia e remédios de ervas que eu mesmo preparo.',
          quando: 'Região de Buffalo · 1836-1840',
        ),
      ]),
      SantoDestaque('Visitas', [
        SantoTelaStory(
          'Visita pastoral',
          'Visito as paróquias grandes todo ano e as pequenas a cada dois, ficando vários dias: pregar, confessar, crismar, ungir os doentes. Uma vez andei 25 milhas ida e volta para crismar um só menino.',
          quando: 'Diocese da Filadélfia',
        ),
      ]),
      SantoDestaque('Quarenta Horas', [
        SantoTelaStory(
          'Adoração sem medo',
          'Apesar do clima anticatólico, introduzi a devoção das Quarenta Horas na diocese, começando pela paróquia de São Filipe Néri.',
          quando: '26 de maio de 1853, Filadélfia',
        ),
      ]),
      SantoDestaque('Línguas', [
        SantoTelaStory(
          'Aprendendo irlandês',
          'Já falo alemão, inglês e várias línguas eslavas; agora aprendo irlandês para atender os imigrantes da minha diocese na língua deles.',
          quando: 'Filadélfia',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Sem escola',
        texto: '«Não receberam instrução alguma. Falam mal o alemão, e o inglês igualmente mal. Logo terão de trabalhar, e não haverá tempo para a instrução religiosa» (diário do jovem missionário, sobre os filhos dos imigrantes alemães).',
        quando: 'Frase · diário',
      ),
      SantoPost(
        titulo: 'Escolas paroquiais',
        texto: 'Como bispo, organizou o primeiro sistema diocesano de escolas católicas dos Estados Unidos: as escolas da diocese passaram de duas para cerca de cem, e os alunos, de 500 para 9.000 em três anos.',
        quando: '1852-1860, Filadélfia',
      ),
      SantoPost(
        titulo: 'Primeiro redentorista',
        texto: 'Chegou a Nova York em 1836 quase sem nada e foi ordenado padre no mesmo ano. Em 16 de janeiro de 1842 fez os votos entre os redentoristas em Baltimore, o primeiro a professar na congregação nos Estados Unidos.',
        quando: '1836-1842',
      ),
      SantoPost(
        titulo: 'Canonização',
        texto: 'Morreu de repente na rua, na Filadélfia, em 5 de janeiro de 1860, aos 48 anos. Beatificado por Paulo VI em 13 de outubro de 1963, foi canonizado pelo mesmo papa em 19 de junho de 1977, o primeiro homem cidadão dos Estados Unidos elevado aos altares.',
        quando: '19 de junho de 1977, Roma',
      ),
    ],
    historia: [
      'João Nepomuceno Neumann nasceu em 28 de março de 1811 em Prachatice, na Boêmia, filho de Filipe Neumann e Inês Lebis, numa família de fala alemã. Estudou em Budweis e Praga, onde se destacou em teologia e ciências naturais, e aprendeu línguas com facilidade rara: além de latim, grego e hebraico, falava pelo menos oito línguas modernas. Sem vaga para ordenação na Boêmia e desejando ser missionário, embarcou para os Estados Unidos e chegou a Nova York em 1836, quase sem recursos; foi ordenado padre naquele mesmo ano.',
      'Enviado para atender os imigrantes alemães na região de Buffalo e das cataratas do Niágara, passou quatro anos percorrendo povoados dispersos, celebrando, confessando, ensinando escola e preparando remédios com ervas, que conhecia pela botânica. Vendo no diário que os filhos dos imigrantes cresciam sem instrução, nasceu nele a convicção que marcaria a vida inteira. Em busca de vida comunitária, entrou para os redentoristas, a congregação de Santo Afonso de Ligório dedicada aos pobres e abandonados, e professou em Baltimore em 16 de janeiro de 1842, o primeiro redentorista professo nos Estados Unidos. Foi superior em Pittsburgh e vice-provincial da congregação na América.',
      'Em 1852, Pio IX o nomeou quarto bispo da Filadélfia, diocese de imigrantes pobres, alemães e irlandeses, num ambiente marcado por hostilidade anticatólica. Em menos de oito anos de episcopado, construiu mais de oitenta igrejas, organizou o primeiro sistema diocesano de escolas paroquiais do país — de duas para cerca de cem escolas —, trouxe congregações religiosas de ensino da Europa, fundou as Irmãs Franciscanas da Filadélfia e o seminário menor, e introduziu a devoção das Quarenta Horas de adoração ao Santíssimo, em 1853, apesar do medo dos padres de profanações. Aprendeu até irlandês para atender os fiéis na língua deles.',
      'De estatura pequena e saúde frágil, Neumann caiu morto numa rua da Filadélfia em 5 de janeiro de 1860, aos 48 anos, enquanto fazia uma visita. O Martirológio Romano resume a sua obra em dois traços: a ajuda aos imigrantes pobres e o cuidado com a formação cristã das crianças. Beatificado em 1963, foi canonizado por Paulo VI em 19 de junho de 1977 e é padroeiro da educação católica.',
    ],
    oracao: '',
    atributos: 'Hábito redentorista com cruz peitoral; escola paroquial; ostensório das Quarenta Horas.',
  ),
  'São Raimundo de Penafort': SantoCompleto(
    arroba: '@raimundo.depenafort',
    bio: 'Dominicano catalão, canonista e padroeiro dos canonistas. Ordenou o direito da Igreja e teve misericórdia dos pecadores e dos cativos.',
    localAnos: 'Catalunha · Bolonha · Roma · Barcelona · c. 1175/1185-1275',
    destaques: [
      SantoDestaque('Bolonha', [
        SantoTelaStory(
          'Ensinando direito',
          'Estudei e ensinei direito canônico em Bolonha. Depois voltei a Barcelona e, em 1222, entrei para a Ordem dos Pregadores.',
          quando: 'Bolonha e Barcelona · 1218-1222',
        ),
      ]),
      SantoDestaque('Confessores', [
        SantoTelaStory(
          'Manual para confessar',
          'Escrevi a Summa de casos de penitência: um manual para os confessores discernirem, caso a caso, o caminho de volta do pecador.',
          quando: 'Summa de casibus poenitentiae',
        ),
      ]),
      SantoDestaque('Roma', [
        SantoTelaStory(
          'Chamado pelo papa',
          'Gregório IX me chamou a Roma como capelão e penitenciário e me encarregou de ordenar as decisões papais desde Graciano. Anos de trabalho, decretal por decretal.',
          quando: 'Roma · 1230-1234',
        ),
      ]),
      SantoDestaque('Barcelona', [
        SantoTelaStory(
          'Escolas de línguas',
          'Na velhice, em Barcelona, promovi escolas de árabe e hebraico para os missionários aprenderem a língua de quem iam anunciar.',
          quando: 'Barcelona · c. 1255',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Contemplai Jesus',
        texto: '«Contemplai o autor e sustentador da fé, Jesus, que, sendo inocente, padeceu por obra dos seus e foi contado entre os malfeitores. E vós, bebendo o excelso cálice de Jesus Cristo, dai graças ao Senhor, doador de todos os bens» (Carta às monjas de Santa Inês de Bolonha).',
        quando: 'Frase · carta',
      ),
      SantoPost(
        titulo: 'As Decretais',
        texto: 'Promulgadas por Gregório IX em 1234, as Decretais ordenadas por Raimundo — o Liber Extra — foram o coração do direito da Igreja latina até o Código de 1917: seleção e ordem de decisões de muitos papas, com autoridade da promulgação pontifícia.',
        quando: '1234 · Roma',
      ),
      SantoPost(
        titulo: 'Não ao arcebispado',
        texto: 'Concluído o trabalho, Gregório IX lhe ofereceu o arcebispado de Tarragona. Raimundo recusou e voltou para a Espanha: preferiu a cela de frade à mitra.',
        quando: '1236',
      ),
      SantoPost(
        titulo: 'Mestre-geral que renunciou',
        texto: 'Eleito mestre-geral dos dominicanos em 1238, terceiro depois de São Domingos e Jordão da Saxônia, revisou as Constituições da Ordem e renunciou dois anos depois, em 1240. Morreu em Barcelona em 6 de janeiro de 1275, em idade muito avançada, e foi canonizado em 1601.',
        quando: '1238-1240 · 6 de janeiro de 1275',
      ),
    ],
    historia: [
      'Raimundo nasceu na Catalunha, na região do Penedès, perto de Barcelona, no fim do século XII — as fontes oscilam entre 1175 e cerca de 1185, e é dessa incerteza que nasce a tradição de que morreu quase centenário. Formou-se em direito canônico e ensinou em Bolonha, a grande escola jurídica da Europa, entre 1218 e 1221. De volta a Barcelona, entrou em 1222 para a Ordem dos Pregadores, fundada poucos anos antes por São Domingos, e pôs a ciência do direito a serviço da salvação das almas: a sua Summa de casos de penitência tornou-se o manual dos confessores de toda a Idade Média tardia.',
      'Em 1230, o papa Gregório IX o chamou a Roma e lhe confiou uma tarefa imensa: reunir, selecionar e ordenar as decretais pontifícias posteriores ao Decreto de Graciano. O resultado, promulgado em 1234 como Decretales Gregorii IX, o Liber Extra, governou o direito da Igreja latina por quase setecentos anos, até o Código de 1917. Raimundo recusou o arcebispado de Tarragona que o papa lhe ofereceu e voltou à Espanha, onde a tradição o liga estreitamente a São Pedro Nolasco e aos mercedários, a ordem do resgate dos cristãos cativos — apoio espiritual e jurídico que a memória da Ordem das Mercês sempre lhe atribuiu.',
      'Em 1238 foi eleito mestre-geral dos dominicanos e deu às Constituições da Ordem uma redação ordenada que duraria séculos; dois anos depois, renunciou ao governo. Passou o resto da vida sobretudo em Barcelona, no convento de Santa Catarina, promovendo escolas de árabe e hebraico para os frades missionários e, segundo uma tradição antiga, pedindo a Santo Tomás de Aquino a obra que seria a Suma contra os gentios. A memória popular guardou ainda a lenda da capa estendida sobre o mar, navegando de Maiorca a Barcelona depois de repreender o rei Jaime I — episódio da tradição hagiográfica, que inspirou a sua iconografia de capa feita vela.',
      'Morreu em Barcelona em 6 de janeiro de 1275 e foi canonizado por Clemente VIII em 1601; a Igreja o celebra em 7 de janeiro e o invoca como padroeiro dos advogados, especialmente dos canonistas. A coleta da sua memória resume o seu retrato melhor que qualquer título: insigne misericórdia para com os pecadores e para com os cativos — o jurista que ordenou leis para libertar, não para prender.',
    ],
    oracao: 'Ó Deus, que ornastes o bem-aventurado presbítero Raimundo com a virtude de insigne misericórdia para com os pecadores e os cativos, concedei-nos, por sua intercessão, que, libertos da servidão do pecado, cumpramos com ânimo livre o que é do vosso agrado. Por nosso Senhor. (Coleta da memória de 7 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Hábito dominicano branco com capa preta; livro das Decretais; capa estendida sobre o mar como vela, segundo a tradição.',
  ),

  'São Severino': SantoCompleto(
    arroba: '@severino.donorico',
    bio: 'Monge e abade do Danúbio no século V, apóstolo da Nórica. Quando o Império caía, ele ficou: defendeu cidades, alimentou pobres e resgatou cativos.',
    localAnos: 'Nórica, junto ao Danúbio, atual Áustria · † 482',
    destaques: [
      SantoDestaque('Chegada', [
        SantoTelaStory(
          'Depois de Átila',
          'Vim do Oriente, onde vivi em solidão, para a Nórica ribeirinha, depois da morte de Átila. As cidades romanas do Danúbio estavam sem defesa.',
          quando: 'Danúbio · depois de 453',
        ),
      ]),
      SantoDestaque('Pobres', [
        SantoTelaStory(
          'Dízimo dos pobres',
          'Organizei a coleta de víveres e roupas para os pobres e fiz liberar o cereal escondido em tempo de fome. Quase todos os pobres das cidades eram alimentados graças a isso.',
          quando: 'Favianis e Lauriacum',
        ),
      ]),
      SantoDestaque('Cativos', [
        SantoTelaStory(
          'Negociando com reis',
          'Fui falar com os reis bárbaros, um por um, para libertar cativos e poupar as populações. Às vezes com dinheiro, às vezes só com a palavra.',
          quando: 'Nórica',
        ),
      ]),
      SantoDestaque('Mosteiro', [
        SantoTelaStory(
          'Perto de Favianis',
          'Fundei pequenos mosteiros ao longo do rio, o principal perto de Favianis. Ofereceram-me o episcopado; recusei: o meu lugar era entre os monges e os pobres.',
          quando: 'Favianis, hoje Mautern',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Embaixador de Cristo',
        texto: '«Venho como embaixador de Cristo, a fim de pedir misericórdia para os seus súbditos» — palavras de Severino ao príncipe dos rúgios, que queria deportar os habitantes das cidades, registradas pelo discípulo Eugípio na Vida de São Severino, capítulo 31.',
        quando: 'Frase · Vida, cap. 31',
      ),
      SantoPost(
        titulo: 'A Vida de Eugípio',
        texto: 'Quase tudo o que sabemos dele vem da Vida escrita em 511 pelo discípulo Eugípio, a partir de memórias próprias e de testemunhas. É uma das fontes históricas mais preciosas sobre o fim do domínio romano no Danúbio.',
        quando: '511 · Lucullanum, Nápoles',
      ),
      SantoPost(
        titulo: 'Morte cantando',
        texto: 'Morreu em 8 de janeiro de 482, depois de exortar os discípulos à penitência e à piedade e receber a comunhão. Segundo Eugípio, entoou ele mesmo o Salmo 150: «Todo ser que respira louve o Senhor».',
        quando: '8 de janeiro de 482 · Favianis',
      ),
      SantoPost(
        titulo: 'O corpo que viajou',
        texto: 'Em 488, quando a população romana da Nórica foi transferida para a Itália, os monges levaram o corpo de Severino consigo. Depositado perto de Nápoles, depois dentro da cidade e, em 1807, em Frattamaggiore, onde repousa até hoje.',
        quando: '488 · 1807',
      ),
    ],
    historia: [
      'De Severino não sabemos nem onde nasceu nem a sua família — ele próprio recusava revelá-las. Sabe-se que era um romano de fala culta, que viveu como eremita no Oriente e que, depois da morte de Átila em 453, apareceu na Nórica ribeirinha, a província romana ao longo do Danúbio, na atual Áustria. Era um mundo em desmoronamento: as legiões recuavam, as cidades ficavam sem defesa e povos como alamanos, rúgios, hérulos e godos atravessavam a fronteira em busca de terra e saque.',
      'Severino fez o que nenhuma autoridade conseguia mais fazer. Percorreu as cidades ameaçadas pregando penitência, jejum e oração; organizou a coleta de dízimos de víveres e roupas para os pobres; socorreu cidades famintas; e negociou pessoalmente com os reis bárbaros — inclusive Odoacro, o futuro senhor da Itália — a libertação de cativos e a poupança das populações. Fundou pequenos mosteiros ao longo do rio, o principal perto de Favianis, e recusou o episcopado que lhe ofereciam, preferindo servir como monge. João Paulo II o chamou, com Eugípio, homem plenamente latino, e o Martirológio Romano resume: defendeu as populações indefesas, aplacou os mais ferozes, converteu os infiéis, edificou mosteiros e instruiu os necessitados.',
      'Morreu em Favianis em 8 de janeiro de 482, exortando os discípulos e cantando o Salmo 150, segundo a Vida escrita pelo discípulo Eugípio em 511 — fonte de primeira ordem para conhecer o fim do Império Romano do Ocidente na fronteira do Danúbio. Seis anos depois, quando os romanos da Nórica foram evacuados para a Itália, os monges levaram o corpo do abade com eles, como quem leva o pai para casa. Repousou perto de Nápoles, depois na própria Nápoles e, desde 1807, em Frattamaggiore.',
      'A Igreja o celebra em 8 de janeiro, dia da sua morte, e ele é venerado como padroeiro da Áustria. A sua grandeza não foi governar um império, mas ficar quando o império ia embora: numa fronteira sem soldados, um monge descalço foi a última autoridade que os pobres e os reis ainda escutavam.',
    ],
    oracao: '',
    atributos: 'Hábito de monge e bastão de abade; as cidades do Danúbio; o pão dos pobres.',
  ),

  'Santo Adriano de Cantuária': SantoCompleto(
    arroba: '@adriano.decantuaria',
    bio: 'Monge africano, abade em Cantuária e mestre da Inglaterra anglo-saxã. Recusou ser arcebispo; formou gerações de monges e bispos.',
    localAnos: 'África · Nápoles · Cantuária, Inglaterra · † 709/710',
    destaques: [
      SantoDestaque('Nápoles', [
        SantoTelaStory(
          'Abade na Campânia',
          'Eu era abade de um mosteiro perto de Nápoles, versado na Escritura, na disciplina monástica e no grego e no latim, quando o papa me chamou a Roma.',
          quando: 'Perto de Nápoles · antes de 668',
        ),
      ]),
      SantoDestaque('Roma', [
        SantoTelaStory(
          'Não eu, Teodoro',
          'O papa Vitaliano queria me fazer arcebispo de Cantuária. Respondi que era indigno de tamanha dignidade e indiquei Teodoro de Tarso, monge instruído nas letras sagradas e profanas.',
          quando: 'Roma · 667-668',
        ),
      ]),
      SantoDestaque('Viagem', [
        SantoTelaStory(
          'Retido na Gália',
          'Partimos em maio de 668, por mar até Marselha e depois pela Gália. Teodoro chegou a Cantuária; eu fiquei retido por Ebroin, sob suspeita de missão do imperador, até ser liberado.',
          quando: 'Gália · 668-669',
        ),
      ]),
      SantoDestaque('Escola', [
        SantoTelaStory(
          'Grego e latim',
          'Na escola de Cantuária, ensinamos Escritura, poesia, astronomia e aritmética. Alguns alunos chegaram a falar grego e latim tão bem quanto a língua materna.',
          quando: 'Cantuária · segundo Beda',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Abade de Santo Agostinho',
        texto: 'Ao chegar à Inglaterra, Adriano recebeu de Teodoro o mosteiro dos Santos Pedro e Paulo em Cantuária, depois chamado Santo Agostinho, fundado pelo apóstolo da Inglaterra. Governou-o por cerca de quarenta anos.',
        quando: 'Cantuária · c. 670-710',
      ),
      SantoPost(
        titulo: 'Visitas com Teodoro',
        texto: 'Acompanhou o arcebispo Teodoro nas visitas por toda a Inglaterra, ensinando a reta regra de vida e o costume canônico de celebrar a Páscoa, unindo os costumes da Igreja anglo-saxã aos de Roma.',
        quando: 'Inglaterra · segundo Beda',
      ),
      SantoPost(
        titulo: 'Discípulos',
        texto: 'Entre os seus alunos contam-se Albino, que lhe sucedeu como abade, Tobias, depois bispo de Rochester, e Santo Aldhelmo, que em carta o chama pai venerável e mestre respeitado, apresentando-se como seu humilde aluno.',
        quando: 'Cantuária',
      ),
      SantoPost(
        titulo: 'Morte e memória',
        texto: 'Morreu em 9 de janeiro, em 709 ou 710 — tradicionalmente 710 —, após cerca de quarenta anos na Inglaterra, e foi sepultado na igreja da Mãe de Deus do seu mosteiro, em Cantuária. O Martirológio Romano o recorda neste dia.',
        quando: '9 de janeiro de 709/710',
      ),
    ],
    historia: [
      'Adriano era africano de nação, como escreve São Beda, o Venerável, a nossa principal fonte: versado na Sagrada Escritura, na disciplina monástica e eclesiástica e excelente conhecedor de grego e latim. Era abade de um mosteiro perto de Nápoles quando, morta a sé de Cantuária e morto em Roma o escolhido para sucedê-la, o papa São Vitaliano quis nomeá-lo arcebispo da Inglaterra. Adriano recusou, dizendo-se indigno de tamanha dignidade, indicou primeiro um monge vizinho, impedido por enfermidade, e por fim apresentou Teodoro de Tarso, monge grego de 66 anos que vivia em Roma.',
      'Vitaliano aceitou, com uma condição: Adriano conduziria Teodoro à Inglaterra — já atravessara a Gália duas vezes e conhecia o caminho —, colaboraria no ensino e vigiaria para que nada contrário à fé fosse introduzido. Partiram em 27 de maio de 668, por mar até Marselha e depois por terra. Teodoro chegou a Cantuária em maio de 669; Adriano foi retido na Gália por Ebroin, mordomo do palácio franco, que suspeitava de uma missão do imperador bizantino, e só depois de liberado seguiu viagem.',
      'Em Cantuária, recebeu o mosteiro dos Santos Pedro e Paulo, o futuro Santo Agostinho, e tornou-se, com Teodoro, o grande mestre da Igreja inglesa. Juntos percorreram o país em visitas pastorais, ensinando a regra de vida e o cômputo romano da Páscoa, e reuniram na escola de Cantuária uma multidão de discípulos: além da Escritura, ensinavam poesia, astronomia e aritmética, e Beda testemunha que alguns alunos dominavam grego e latim como a língua materna. Dessa escola saíram abades e bispos que moldaram a Inglaterra cristã, como Albino, Tobias de Rochester e Aldhelmo.',
      'Adriano morreu em 9 de janeiro de 709 ou 710, após cerca de quarenta anos de abaciado, e foi sepultado no seu mosteiro. Não se conserva nenhuma frase literal sua, e o perfil não inventa: fica o retrato de Beda e do Martirológio — o monge africano que atravessou a Europa, recusou uma mitra e, ensinando, instruiu muitos discípulos na ciência da salvação.',
    ],
    oracao: '',
    atributos: 'Hábito de abade com livro e alunos ao redor; o mosteiro de Santo Agostinho em Cantuária.',
  ),

  'São Gregório de Nissa': SantoCompleto(
    arroba: '@gregorio.denissa',
    bio: 'Bispo de Nissa, irmão de São Basílio Magno e um dos três Padres Capadócios. Teólogo da subida sem fim da alma para Deus.',
    localAnos: 'Cesareia da Capadócia · Nissa · c. 335-c. 394',
    destaques: [
      SantoDestaque('Família', [
        SantoTelaStory(
          'Formado em casa',
          'A minha formação cristã foi cuidada pelo meu irmão Basílio, a quem chamei pai e mestre, e pela minha irmã mais velha, Macrina.',
          quando: 'Cesareia da Capadócia',
        ),
      ]),
      SantoDestaque('Nissa', [
        SantoTelaStory(
          'Bispo de uma cidade pequena',
          'Basílio me consagrou bispo de Nissa, cidade pequena da Capadócia, na luta pela fé de Niceia contra os arianos.',
          quando: 'Nissa · 371/372',
        ),
      ]),
      SantoDestaque('Exílio', [
        SantoTelaStory(
          'Deposto e banido',
          'Acusado na campanha ariana do imperador Valente, fui deposto e banido, vagando de cidade em cidade. Morto Valente, voltei e a comunidade me recebeu com alegria.',
          quando: '376-378',
        ),
      ]),
      SantoDestaque('Macrina', [
        SantoTelaStory(
          'Junto ao leito da irmã',
          'Conversei com Macrina, no leito de morte, sobre a alma, a ressurreição e o fim último. Dessa conversa nasceu o meu diálogo Sobre a alma e a ressurreição.',
          quando: 'Capadócia · 379',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Ver Deus',
        texto: '«E isto é verdadeiramente ver Deus: nunca encontrar saciedade no desejo. Mas é preciso, sempre, vendo pelos meios pelos quais é possível ver, inflamar-se no desejo de ver mais» (Vida de Moisés, II, 239).',
        quando: 'Frase · Vida de Moisés',
      ),
      SantoPost(
        titulo: 'Constantinopla, 381',
        texto: 'No Concílio de Constantinopla, que confirmou Niceia e definiu a divindade do Espírito Santo, Gregório foi protagonista: pregou na entronização de Gregório Nazianzeno e fez a oração fúnebre por Melécio de Antioquia. Bento XVI o chamou coluna da ortodoxia.',
        quando: '381 · Constantinopla',
      ),
      SantoPost(
        titulo: 'Contra Eunômio',
        texto: 'Nos doze livros Contra Eunômio, defendeu o irmão Basílio e o Credo de Niceia contra o arianismo radical: obra de importância capital na história da controvérsia ariana.',
        quando: 'Depois de 379',
      ),
      SantoPost(
        titulo: 'Grande Catequese',
        texto: 'A Grande Catequese expõe a fé em quarenta capítulos, como referência para catequistas diante de judeus, pagãos e hereges. Participou ainda de um sínodo em Constantinopla em 394, último registro seguro da sua vida.',
        quando: '394 · Constantinopla',
      ),
    ],
    historia: [
      'Gregório nasceu por volta de 335 em Cesareia da Capadócia, numa família que daria à Igreja uma constelação de santos: a mãe Emélia, o irmão mais velho Basílio Magno, a irmã Macrina e o irmão Pedro de Sebaste. Formado sobretudo por Basílio — a quem chamou pai e mestre — e por Macrina, estudou filosofia e retórica e dedicou-se primeiro ao ensino. Com Basílio e Gregório Nazianzeno forma o trio dos Padres Capadócios, que deram à fé de Niceia a sua expressão definitiva sobre a Trindade.',
      'Consagrado bispo de Nissa por Basílio em 371 ou 372, no meio da disputa com os arianos, Gregório pagou o preço: acusado de má administração na campanha arianizante do imperador Valente, foi deposto por um sínodo em 376 e banido, vagando de cidade em cidade até a morte de Valente, em 378, quando voltou à sua sede recebido com alegria. O Martirológio Romano o resume assim: insigne pela vida e pela doutrina, expulso da sua cidade sob o imperador ariano por confessar a fé ortodoxa.',
      'O seu grande momento foi o Concílio de Constantinopla, em 381, que afirmou Niceia e definiu a divindade do Espírito Santo: Gregório pregou, escreveu e foi reconhecido por edito de Teodósio como referência de comunhão na região. A obra escrita é vasta: os doze livros Contra Eunômio, em defesa de Basílio e do Credo; a Grande Catequese, exposição sistemática da fé para os catequistas; o diálogo Sobre a alma e a ressurreição, conversa com Macrina no leito de morte; e a Vida de Moisés, em que a subida do Sinai se torna imagem da subida da alma para Deus.',
      'É dessa última obra a sua doutrina mais amada: a vida espiritual não é perfeição parada, mas progresso incessante — a epectase, o esticar-se sempre para o que está adiante, porque Deus é infinito e o desejo dele nunca se sacia. A data da morte é desconhecida; o último registro seguro é um sínodo em Constantinopla em 394. A Igreja o celebra em 10 de janeiro: o irmão mais novo de Basílio que se tornou, ele mesmo, mestre da vida que sobe sem fim.',
    ],
    oracao: '',
    atributos:
        'Vestes de bispo com livro; a subida do monte Sinai; a irmã Macrina.',
  ),

  'São Higino': SantoCompleto(
    arroba: '@higino.papa',
    bio: 'Bispo de Roma na primeira metade do século II, oitavo sucessor de São Pedro. Dele quase nada se sabe — e o perfil não inventa o que as fontes calam.',
    localAnos: 'Roma · pontificado c. 136/138-140/142',
    destaques: [
      SantoDestaque('Roma', [
        SantoTelaStory(
          'Na sucessão de Pedro',
          'Irineu de Lião, escrevendo poucas décadas depois, me coloca na lista dos bispos de Roma depois de Telésforo e antes de Pio.',
          quando: 'Roma · século II',
        ),
      ]),
      SantoDestaque('Gnósticos', [
        SantoTelaStory(
          'Mestres novos na cidade',
          'No meu tempo chegaram a Roma Valentim e Cerdão, mestres gnósticos, como conta Irineu. O que exatamente coube a mim fazer, as fontes não dizem.',
          quando: 'Roma · segundo Irineu',
        ),
      ]),
      SantoDestaque('Memória', [
        SantoTelaStory(
          'O que ficou',
          'Não se conserva nenhum escrito meu. As decretais que circularam em meu nome na Idade Média são falsificações de séculos depois, e não palavras minhas.',
          quando: 'Tradição posterior',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Oitavo sucessor',
        texto: 'O Martirológio Romano diz, em 11 de janeiro, apenas isto: «Em Roma, santo Higino, papa, que ocupou por oitavo a cátedra do apóstolo Pedro». Contando o próprio Pedro, é o nono papa.',
        quando: '11 de janeiro · Martirológio',
      ),
      SantoPost(
        titulo: 'Datas incertas',
        texto: 'As referências divergem: cerca de 136-140 na Britannica, cerca de 138-142 na Catholic Encyclopedia, e a Santa Sé mantém o fim em aberto, 142 ou 149. A cronologia dos primeiros bispos de Roma não se determina com exatidão.',
        quando: 'Século II',
      ),
      SantoPost(
        titulo: 'Mártir sem prova antiga',
        texto: 'A tradição posterior o honrou como mártir, mas as autoridades antigas nada dizem do seu martírio. Por isso, em 1969, a festa saiu do calendário geral — sem deixar de ser santo no Martirológio, onde é chamado apenas papa.',
        quando: '1969',
      ),
    ],
    historia: [
      'De São Higino sabe-se muito pouco, e dizê-lo com honestidade faz parte do seu perfil. O núcleo seguro é este: foi bispo de Roma na primeira metade do século II, entre Telésforo e Pio I, como registra Santo Irineu de Lião na lista dos bispos de Roma do Contra as Heresias, escrito por volta de 180. O Martirológio Romano o chama oitavo sucessor do apóstolo Pedro; contando Pedro, é o nono papa. As datas do pontificado divergem entre as referências — cerca de 136 a 140, cerca de 138 a 142, ou até 149 segundo uma das tradições antigas — porque a cronologia dos primeiros bispos de Roma não pode ser fixada com exatidão.',
      'O dado antigo mais concreto do seu tempo também vem de Irineu: foi no tempo de Higino que chegaram a Roma Valentim e Cerdão, os mestres gnósticos que ensinariam uma salvação por conhecimento secreto, estranha à fé recebida dos apóstolos. Cerdão frequentava a Igreja, confessava em público e ensinava em segredo, até ser separado da assembleia dos irmãos. Quanto disso aconteceu ainda sob Higino, e qual foi a ação pessoal dele, as fontes não dizem — não há registro de debate, carta ou decisão sua contra os dois.',
      'O resto é tradição tardia e deve ser lido como tal. O Liber Pontificalis, compilado séculos depois, diz que era grego, de Atenas, antes filósofo — admitindo não ter encontrado a sua genealogia —, que organizou o clero e que foi sepultado junto a São Pedro no Vaticano em 11 de janeiro. A tradição posterior atribuiu-lhe ainda a instituição dos padrinhos de batismo e o honrou como mártir; mas nenhuma autoridade antiga fala do seu martírio, e foi por isso, e pela data de morte desconhecida, que a reforma de 1969 retirou a sua festa do calendário geral, mantendo-o no Martirológio Romano em 11 de janeiro, chamado simplesmente papa.',
      'Não se conserva nenhum escrito autêntico de Higino; as decretais em seu nome são falsificações do século IX. Resta, mesmo assim, um retrato verdadeiro e suficiente: um pastor da Igreja de Roma ainda pequena e perseguida, guardando a sucessão de Pedro numa cidade onde começavam a soprar os ventos da gnose. A santidade dele não precisa de lendas: basta ter ocupado fielmente, no seu tempo, a cátedra que hoje o recorda.',
    ],
    oracao: '',
    atributos: 'Vestes pontificais nas representações posteriores; a cátedra de Pedro; nenhum retrato autêntico.',
  ),
  'São Bento Biscop': SantoCompleto(
    arroba: '@bento.biscop',
    bio: 'Nobre da Nortúmbria que se fez monge e fundou Wearmouth e Jarrow. Trouxe de Roma livros, canto, pedra e vidro para a Inglaterra.',
    localAnos: 'Nortúmbria, Inglaterra · Roma · c. 628-689/690',
    destaques: [
      SantoDestaque('Roma', [
        SantoTelaStory(
          'Deixei a corte',
          'Servia ao rei como nobre quando, aos vinte e cinco anos, deixei a vida secular e parti em peregrinação para Roma. Foi a primeira de muitas viagens.',
          quando: 'Nortúmbria e Roma · c. 653',
        ),
      ]),
      SantoDestaque('Lérins', [
        SantoTelaStory(
          'Monge na ilha',
          'Na ilha de Lérins, diante da costa da Gália, recebi a tonsura e fiz profissão de monge. Dois anos de disciplina antes de voltar a Roma.',
          quando: 'Lérins · c. 665-667',
        ),
      ]),
      SantoDestaque('Cantuária', [
        SantoTelaStory(
          'Abade por dois anos',
          'O papa Vitaliano me mandou acompanhar o arcebispo Teodoro à Inglaterra. Em Cantuária, governei o mosteiro dos Santos Pedro e Paulo até a chegada de Adriano.',
          quando: 'Cantuária · 669-671',
        ),
      ]),
      SantoDestaque('Vidro e pedra', [
        SantoTelaStory(
          'Artesãos da Gália',
          'Para erguer Wearmouth em pedra, mandei buscar pedreiros e vidraceiros na Gália: fazer vidro para janelas era arte desconhecida na Inglaterra, e eles a ensinaram aos ingleses.',
          quando: 'Wearmouth · depois de 674',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Wearmouth e Jarrow',
        texto: 'Em 674, em terras doadas pelo rei Ecgfrith na foz do rio Wear, Bento fundou o mosteiro de São Pedro de Wearmouth; em 682, o de São Paulo de Jarrow, com monges sob Ceolfrido. Duas casas, uma só comunidade, sob uma regra e um abade.',
        quando: '674 · 682',
      ),
      SantoPost(
        titulo: 'O arquicantor de Roma',
        texto: 'Na viagem de 678-679, com Ceolfrido, obteve do papa Agatão que João, arquicantor de São Pedro de Roma, viesse ensinar aos monges o canto romano e a ordem romana do ano litúrgico. Cantores de outros mosteiros vieram aprender com ele. Agatão concedeu ainda um privilégio que protegia a liberdade do mosteiro e a eleição do próprio abade.',
        quando: '678-679 · Roma',
      ),
      SantoPost(
        titulo: 'A biblioteca',
        texto: 'Viagem após viagem — seis a Roma, segundo Beda —, Bento reuniu livros de toda espécie, relíquias e pinturas. A biblioteca de Wearmouth-Jarrow tornou-se uma das grandes do Ocidente e fez possível a obra de São Beda, o Venerável, monge da casa e autor da sua vida.',
        quando: 'Século VII · Wearmouth-Jarrow',
      ),
      SantoPost(
        titulo: 'Morte e memória',
        texto: 'Paralítico e acamado nos últimos três anos, ouvia a Escritura lida junto ao leito e os monges cantando o ofício. Morreu em Wearmouth em 12 de janeiro, em 689 ou 690 — as fontes divergem no ano. Beda pregou para a sua festa: culto público quase imediato.',
        quando: '12 de janeiro de 689/690',
      ),
    ],
    historia: [
      'Bento Biscop nasceu por volta de 628 numa família nobre da Nortúmbria, o reino anglo-saxão do norte da Inglaterra, e serviu como nobre ao rei. Aos vinte e cinco anos, por volta de 653, abandonou a carreira secular e partiu em peregrinação para Roma, a princípio na companhia do jovem Vilfrido, de quem se separou em Lião. Começava o padrão de uma vida inteira: Beda, o Venerável, conta seis viagens a Roma, e de cada uma Bento voltou com algo para a Igreja inglesa — livros, relíquias, pinturas, artesãos, canto. A Britannica o chama pai do monaquismo beneditino na Inglaterra.',
      'Na segunda viagem, em meados dos anos 660, deteve-se na ilha de Lérins, um dos mosteiros mais antigos e respeitados do Ocidente, onde recebeu a tonsura, professou como monge e viveu dois anos sob a disciplina regular. Voltou a Roma e, em 668, o papa Vitaliano o encarregou de acompanhar à Inglaterra Teodoro de Tarso, o novo arcebispo de Cantuária, ao lado do abade Adriano. Em Cantuária, Bento governou por cerca de dois anos o mosteiro dos Santos Pedro e Paulo, até Adriano assumir, e depois retomou as viagens.',
      'Em 674, o rei Ecgfrith lhe deu terra na foz do rio Wear, e ali ele fundou o mosteiro de São Pedro de Wearmouth, introduzindo a Regra de São Bento e uma regra própria colhida dos costumes de dezessete mosteiros que visitara. Mandou vir da Gália pedreiros para construir em pedra à maneira romana e vidraceiros para as janelas, arte então desconhecida na Inglaterra. Em 682 fundou a casa irmã de São Paulo de Jarrow, enviando monges sob Ceolfrido: Wearmouth e Jarrow formavam uma só comunidade em dois lugares, unida pelos apóstolos Pedro e Paulo. Da viagem de 678-679 trouxe João, o arquicantor de São Pedro de Roma, para ensinar o canto romano, e um privilégio do papa Agatão que protegia a liberdade do mosteiro.',
      'Nos últimos três anos, paralítico e acamado, fez que lhe lessem a Escritura e cantassem o ofício junto ao leito, e morreu em Wearmouth em 12 de janeiro, em 689 ou 690. Não se conserva nenhum escrito nem frase literal sua, e o perfil não inventa: fica o retrato de Beda, que foi monge da sua casa e escreveu a vida dele nas Vidas dos Abades de Wearmouth e Jarrow. O legado é a biblioteca que ele reuniu viagem após viagem — sem ela, não haveria Beda. A Igreja o celebra em 12 de janeiro.',
    ],
    oracao: '',
    atributos: 'Hábito de abade beneditino com livro; os mosteiros gêmeos de Wearmouth e Jarrow; janela de vidro e pedra lavrada.',
  ),

  'Santo Hilário de Poitiers': SantoCompleto(
    arroba: '@hilario.depoitiers',
    bio: 'Bispo de Poitiers e Doutor da Igreja, o Atanásio do Ocidente. Exilado por defender a fé de Niceia, escreveu Sobre a Trindade.',
    localAnos: 'Poitiers, Gália · Frígia · c. 310/315-367',
    destaques: [
      SantoDestaque('Conversão', [
        SantoTelaStory(
          'Da filosofia à fé',
          'Nasci em Poitiers, em família pagã e próspera, e estudei filosofia. A busca de Deus me levou à Escritura e ao batismo, já adulto.',
          quando: 'Poitiers · batismo c. 345',
        ),
      ]),
      SantoDestaque('Bispo', [
        SantoTelaStory(
          'Eleito na minha cidade',
          'Eleito bispo da minha cidade natal, escrevi o Comentário ao Evangelho de Mateus, o mais antigo comentário latino desse Evangelho que chegou até nós.',
          quando: 'Poitiers · c. 353-354',
        ),
      ]),
      SantoDestaque('Exílio', [
        SantoTelaStory(
          'Banido para a Frígia',
          'No sínodo de Béziers, os bispos arianos pediram ao imperador Constâncio o meu exílio, por eu não condenar Atanásio nem a fé de Niceia. Fui obrigado a deixar a Gália.',
          quando: 'Béziers e Frígia · 356',
        ),
      ]),
      SantoDestaque('Volta', [
        SantoTelaStory(
          'De volta à Gália',
          'Expulso também do Oriente, pude regressar do exílio e retomar o cuidado pastoral da minha Igreja — e o magistério se espalhou muito além dela.',
          quando: 'Poitiers · 360/361',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'A heresia está no sentido',
        texto: '«A heresia está no sentido atribuído, não na palavra escrita; a culpa é do intérprete, não do texto» (Sobre a Trindade, II, 2, em tradução própria). Para Hilário, os arianos liam a Escritura torcendo o sentido: o Filho não é criatura, mas Deus como o Pai, que o gerou desde a eternidade.',
        quando: 'Frase · Sobre a Trindade',
      ),
      SantoPost(
        titulo: 'Sobre a Trindade',
        texto: 'Escritos sobretudo no exílio na Frígia, os doze livros Sobre a Trindade são a primeira grande obra latina sobre as controvérsias trinitárias: Hilário mostra, no Novo e no Antigo Testamento, a divindade do Filho e a sua igualdade com o Pai, partindo da fórmula do batismo.',
        quando: '359-360 · Frígia',
      ),
      SantoPost(
        titulo: 'Livro dos Sínodos',
        texto: 'Ainda no exílio, escreveu o Livro dos Sínodos, reproduzindo e comentando para os bispos da Gália as confissões de fé dos sínodos do Oriente, para restabelecer a unidade da Igreja sobre a reta fé de Niceia.',
        quando: '358 · exílio',
      ),
      SantoPost(
        titulo: 'Doutor da Igreja',
        texto: 'Morreu em Poitiers em 367. A memória litúrgica é em 13 de janeiro, e em 1851 o papa Pio IX o proclamou Doutor da Igreja. Bento XVI o apresentou como uma das grandes figuras de bispos do século IV.',
        quando: '367 · 1851',
      ),
    ],
    historia: [
      'Hilário nasceu em Poitiers, na Gália, provavelmente por volta de 310 — outras referências dizem cerca de 315 —, em família pagã e próspera. Formado na filosofia, chegou à fé cristã pela leitura da Escritura e foi batizado já adulto, por volta de 345. Eleito bispo da sua cidade natal por volta de 353-354, escreveu então o Comentário ao Evangelho de Mateus, o mais antigo comentário latino desse Evangelho que chegou até nós. Era o tempo em que o arianismo, que fazia do Filho de Deus uma criatura, ainda que excelente, dominava o Oriente e avançava no Ocidente com o favor do imperador Constâncio II.',
      'Em 356, no sínodo de Béziers, Hilário recusou condenar Santo Atanásio e a fé de Niceia; os bispos arianos pediram a Constâncio o seu exílio, e ele foi obrigado a deixar a Gália no verão daquele ano, banido para a Frígia, na atual Turquia. O exílio virou escola: em contato com um Oriente dominado pelo arianismo, Hilário trabalhou pelo restabelecimento da unidade da Igreja sobre a reta fé de Niceia e começou a sua obra maior, os doze livros Sobre a Trindade, primeira grande exposição latina do mistério trinitário, em que mostra pela Escritura — também nas páginas do Antigo Testamento, onde já aparece o mistério de Cristo — a divindade do Filho e a sua igualdade com o Pai. Escreveu ainda o Livro dos Sínodos, para informar os bispos da Gália sobre as confissões de fé orientais.',
      'Os apelos ao imperador não tiveram êxito, e Hilário acabou expulso também do Oriente; em 360 ou 361 pôde regressar à pátria e retomar a atividade pastoral em Poitiers, com um magistério que se espalhou muito além da sua diocese. Foi o primeiro escritor latino a trazer ao Ocidente, com precisão, a teologia grega da Trindade, e por isso a tradição o chama Atanásio do Ocidente: o bispo que, sozinho entre muitos que cediam à pressão imperial, guardou na Gália a fé de que o Filho é consubstancial ao Pai.',
      'Morreu em Poitiers em 367, e a Igreja celebra a sua memória em 13 de janeiro. Em 1851, o papa Pio IX o proclamou Doutor da Igreja. A coleta da sua memória resume o seu combate: que possamos entender retamente e professar verdadeiramente a divindade do Filho, que o bispo Santo Hilário afirmou com tanta constância.',
    ],
    oracao: 'Concedei, nós vos pedimos, Deus onipotente, que possamos entender retamente e professar verdadeiramente a divindade do vosso Filho, que o bem-aventurado bispo Hilário afirmou com constância. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta da memória de 13 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Vestes de bispo com livro; a pena contra o arianismo; serpente aos pés, nas representações tradicionais.',
  ),

  'São Félix de Nola': SantoCompleto(
    arroba: '@felix.denola',
    bio: 'Padre de Nola, confessor na perseguição de Décio. Sobreviveu aos tormentos, recusou o episcopado e viveu pobre, cultivando um pequeno campo.',
    localAnos: 'Nola, Campânia, Itália · século III',
    destaques: [
      SantoDestaque('Nola', [
        SantoTelaStory(
          'Padre do bispo Máximo',
          'Nasci em Nola, filho de Hermias, sírio estabelecido na Campânia. O bispo Máximo me ordenou leitor, exorcista e padre, e fui o seu apoio.',
          quando: 'Nola · século III',
        ),
      ]),
      SantoDestaque('Prisão', [
        SantoTelaStory(
          'Cadeias e cacos',
          'Na perseguição de Décio, o bispo se retirou para os montes e eu fui preso: açoitado, carregado de cadeias e deitado sobre cacos de cerâmica numa cela escura.',
          quando: 'Nola · 250',
        ),
      ]),
      SantoDestaque('Esconderijo', [
        SantoTelaStory(
          'Seis meses escondido',
          'Perseguido outra vez, escondi-me entre ruínas e passei meses oculto num poço seco, alimentado em segredo por uma mulher devota, sem que ela soubesse a quem servia.',
          quando: 'Segundo Paulino de Nola',
        ),
      ]),
      SantoDestaque('O campo', [
        SantoTelaStory(
          'Três jeiras arrendadas',
          'Confiscaram os meus bens na perseguição e não quis reavê-los. Arrendei um pequeno pedaço de terra, cultivei-o com as minhas mãos e reparti o fruto com os pobres.',
          quando: 'Nola · depois da perseguição',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'A teia de aranha',
        texto: 'Paulino de Nola conta que, fugindo dos perseguidores, Félix se enfiou por uma brecha de um muro em ruína e uma aranha teceu na hora a teia sobre a abertura; os soldados, vendo a passagem intacta, não procuraram ali. E Paulino versifica: onde Cristo está conosco, até uma teia vira muro; para quem Cristo está ausente, até um muro vira teia.',
        quando: 'Tradição · poemas de Paulino',
      ),
      SantoPost(
        titulo: 'Não quis ser bispo',
        texto: 'Morto o bispo Máximo, todos queriam Félix como sucessor. Ele persuadiu o povo a escolher Quinto, padre ordenado apenas sete dias antes dele — e Quinto, já bispo, o respeitou sempre como pai e seguiu os seus conselhos.',
        quando: 'Nola · século III',
      ),
      SantoPost(
        titulo: 'Confessor, não mártir',
        texto: 'Félix sofreu prisão e tormentos, mas morreu em paz, já velho, num 14 de janeiro de ano não registrado. Por isso a Igreja o honra como confessor — testemunha que sofreu por Cristo sem ser morto —, e não como mártir, como calendários antigos o chamavam.',
        quando: '14 de janeiro',
      ),
      SantoPost(
        titulo: 'Os poemas de Paulino',
        texto: 'Quase tudo o que sabemos de Félix vem de São Paulino de Nola, que se estabeleceu junto ao seu túmulo em Cimitile e, de 395 a 408, compôs catorze poemas para a festa de 14 de janeiro, os Natalicia, contando a sua vida e os milagres do santuário, que ele ampliou com uma basílica.',
        quando: '395-408 · Cimitile',
      ),
    ],
    historia: [
      'Félix era padre de Nola, cidade da Campânia perto de Nápoles, no século III. Segundo São Paulino de Nola, a nossa fonte principal, nasceu em Nola, filho de Hermias, um sírio estabelecido na região, e foi ordenado leitor, exorcista e padre pelo bispo Máximo, de quem se tornou o principal apoio. Em 250, o imperador Décio ordenou a todos os habitantes do Império oferecer sacrifício aos deuses, e a perseguição atingiu Nola: Máximo retirou-se para os montes e Félix foi preso, açoitado, carregado de cadeias e lançado numa cela sobre cacos de cerâmica.',
      'Paulino conta que um anjo o libertou da prisão e o mandou ao bispo: Félix encontrou Máximo numa encosta, sozinho, sem fala de frio e fome, reanimou-o com o suco de um cacho de uvas achado numa sarça e carregou-o nos ombros de volta para casa. Perseguido de novo, escondeu-se entre ruínas — onde, conta Paulino, uma aranha teceu a teia sobre a brecha por onde ele passara, despistando os soldados — e viveu meses oculto num poço seco, alimentado em segredo por uma mulher devota. São relatos de Paulino, escritos mais de um século depois a partir da memória da Igreja local: o perfil os apresenta como tradição, não como fato comprovado.',
      'Restabelecida a paz, Félix voltou à cidade. Morto Máximo, todos o queriam bispo, mas ele persuadiu o povo a eleger Quinto, ordenado padre sete dias antes dele. Os bens confiscados na perseguição, não quis reavê-los: arrendou um pequeno pedaço de terra, cultivou-o com as próprias mãos e repartia com os pobres o que passava da necessidade — se tinha duas túnicas, dava sempre a melhor, nota a tradição recolhida pela Catholic Encyclopedia. Morreu em paz, já velho, num 14 de janeiro de ano não registrado: confessor da fé, não mártir, como o Martirológio Romano atual o apresenta, depois de calendários antigos o chamarem mártir.',
      'O túmulo em Cimitile, fora de Nola, tornou-se um dos grandes centros de peregrinação do Ocidente latino graças a São Paulino, aristocrata romano que renunciou à fortuna, estabeleceu-se junto ao túmulo em 395 e, ano após ano, até 408, compôs os catorze Natalicia em honra de Félix, ampliando o santuário com uma basílica. Não se conserva nenhuma palavra de Félix, e o perfil não inventa frase sua: fica o padre que sofreu sem morrer, recusou a mitra e a herança, e cuja pobreza atraiu, um século depois, um senador convertido a morar junto ao seu túmulo. A Igreja o celebra em 14 de janeiro.',
    ],
    oracao: '',
    atributos: 'Vestes de padre com a teia de aranha sobre o muro; cacho de uvas da sarça; enxada do pequeno campo.',
  ),

  'São Paulo, eremita': SantoCompleto(
    arroba: '@paulo.eremita',
    bio: 'Egípcio da Tebaida, apresentado pela tradição como o primeiro eremita cristão. A sua vida, escrita por São Jerônimo, mistura história e edificação.',
    localAnos: 'Tebaida, Egito · deserto · século III-IV',
    destaques: [
      SantoDestaque('Fuga', [
        SantoTelaStory(
          'Para o deserto',
          'Órfão aos dezesseis anos, com uma rica herança e um cunhado que me queria denunciar, fugi da perseguição de Décio para os montes do deserto da Tebaida.',
          quando: 'Tebaida · c. 250, segundo Jerônimo',
        ),
      ]),
      SantoDestaque('Caverna', [
        SantoTelaStory(
          'Fonte e palmeira',
          'Achei uma caverna junto a uma fonte clara, à sombra de uma palmeira: as tâmaras me alimentavam e as folhas me vestiam. Decidi ficar.',
          quando: 'Deserto da Tebaida',
        ),
      ]),
      SantoDestaque('O corvo', [
        SantoTelaStory(
          'Meio pão por dia',
          'Durante anos, conta Jerônimo, um corvo me trazia cada dia meio pão. A solidão não era abandono: era providência cotidiana.',
          quando: 'Segundo a Vida de Jerônimo',
        ),
      ]),
      SantoDestaque('Antão', [
        SantoTelaStory(
          'A visita de Antão',
          'Já muito velho, recebi a visita de Antão, que me procurava pelo deserto. Conversamos um dia e uma noite, e naquele dia o corvo trouxe um pão inteiro, para nós dois.',
          quando: 'Segundo a Vida de Jerônimo',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O pão inteiro',
        texto: '«Vê: o Senhor, verdadeiramente amante, verdadeiramente misericordioso, enviou-nos a refeição. Há sessenta anos recebo sempre meio pão; com a tua vinda, Cristo dobrou a ração» — palavras que Jerônimo atribui a Paulo na visita de Antão, na Vida de Paulo, o primeiro eremita, capítulo 10. É frase da Vida, não registro independente.',
        quando: 'Frase · Vida de Jerônimo, cap. 10',
      ),
      SantoPost(
        titulo: 'O primeiro eremita?',
        texto: 'Jerônimo abre a Vida discutindo quem foi o primeiro monge eremita: uns apontavam Elias e João Batista, muitos creditavam Antão. Ele sustenta, citando discípulos do próprio Antão, que Paulo da Tebaida foi o precursor, embora não o primeiro a levar o nome.',
        quando: 'Vida de Jerônimo, cap. 1',
      ),
      SantoPost(
        titulo: 'A sepultura',
        texto: 'Na segunda visita, Antão o encontrou morto, de joelhos como em oração. Envolveu-o na túnica que Atanásio de Alexandria lhe dera e, segundo Jerônimo, dois leões cavaram a cova com as patas. Antão levou consigo a túnica de folhas de palmeira e usava-a na Páscoa e em Pentecostes.',
        quando: 'Segundo a Vida de Jerônimo',
      ),
      SantoPost(
        titulo: 'Fonte única',
        texto: 'Quase tudo o que se sabe de Paulo vem de uma só obra: a Vida escrita em latim por São Jerônimo por volta de 375-376, mais de três décadas depois da morte dele. O próprio Jerônimo admite não saber como foi a sua vida do meio: a obra é retrato edificante do eremita, não biografia documentada.',
        quando: 'c. 375-376 · Jerônimo',
      ),
    ],
    historia: [
      'Paulo era um egípcio da Tebaida, a região do sul do Egito, e a tradição o apresenta como o primeiro eremita cristão. Quase tudo o que dele se conta vem de uma única fonte: a Vida de Paulo, o primeiro eremita, escrita em latim por São Jerônimo por volta de 375-376, quando ele próprio vivia como asceta no deserto da Síria. Jerônimo abre a obra discutindo quem inaugurou a vida eremítica — Elias e João Batista, dizem uns; Antão, diz a opinião comum — e sustenta, apoiado em discípulos do próprio Antão, que Paulo foi o precursor, embora não o primeiro a levar o nome. É preciso ler a Vida como ela é: mistura de memória antiga e edificação, escrita para propor um modelo de solidão, não uma biografia com documentos.',
      'Segundo Jerônimo, Paulo ficou órfão por volta dos dezesseis anos, herdeiro de rica herança, instruído nas letras gregas e egípcias, durante a perseguição de Décio e Valeriano, por volta de 250. Para escapar ao cunhado, que o queria denunciar e ficar com os bens, fugiu para os montes do deserto e encontrou uma caverna junto a uma fonte, à sombra de uma palmeira, cujas tâmaras o alimentavam e cujas folhas lhe serviam de roupa. Ali ficou — na cronologia da Vida, por quase um século, até os cento e treze anos —, recebendo, conta Jerônimo, meio pão por dia trazido por um corvo, como Elias junto ao riacho de Querit. O que foi a sua vida do meio, o próprio Jerônimo confessa que ninguém descobriu.',
      'O episódio central é a visita de Santo Antão, já com cerca de noventa anos, que, avisado em sonho de que havia no deserto um monge mais perfeito que ele, partiu à sua procura e o encontrou. Os dois se saudaram pelo nome, conversaram um dia e uma noite — Paulo perguntando como ia o mundo, se ainda se adoravam ídolos, quem governava — e naquele dia o corvo trouxe um pão inteiro, que partiram entre si, cada um cedendo ao outro a honra de partir. Na visita seguinte, Antão o encontrou morto, de joelhos como em oração; envolveu-o na túnica recebida de Santo Atanásio e o sepultou, com dois leões cavando a cova, segundo o relato. Levou consigo a túnica de folhas de palmeira de Paulo, que vestia nas festas da Páscoa e de Pentecostes.',
      'A Igreja o recorda como São Paulo, eremita — neste app, em 15 de janeiro, data tradicional da sua festa; o Martirológio Romano atual o inscreve em 10 de janeiro. A incerteza histórica não apaga o que a figura significa: antes dos mosteiros e das regras, a memória cristã guardou um homem sozinho no deserto, sustentado dia após dia, a quem o próprio Antão reconheceu como mestre. O perfil apresenta os episódios como o que são — o relato de Jerônimo —, sem fingir certeza onde a fonte é única e edificante.',
    ],
    oracao: '',
    atributos: 'Palmeira e fonte junto à caverna; corvo com o pão; dois leões junto à sepultura; túnica de folhas de palmeira.',
  ),

  'São Marcelo I': SantoCompleto(
    arroba: '@marcelo.papa',
    bio: 'Papa depois da grande perseguição de Diocleciano. Reorganizou a Igreja de Roma e exigiu penitência dos caídos; exilado por Maxêncio.',
    localAnos: 'Roma · pontificado 308-309',
    destaques: [
      SantoDestaque('Roma', [
        SantoTelaStory(
          'Igreja em ruínas',
          'Eleito depois da grande perseguição, encontrei a Igreja de Roma em grande confusão: lugares de reunião e cemitérios confiscados, a vida comum interrompida.',
          quando: 'Roma · 308',
        ),
      ]),
      SantoDestaque('Reorganização', [
        SantoTelaStory(
          'Pôr a casa em ordem',
          'Reorganizei a administração da Igreja de Roma e preparei um novo cemitério na Via Salária, para os fiéis terem onde se reunir e sepultar os seus mortos.',
          quando: 'Roma · 308-309',
        ),
      ]),
      SantoDestaque('Os caídos', [
        SantoTelaStory(
          'Penitência antes da comunhão',
          'Muitos tinham caído na perseguição e queriam voltar à comunhão sem penitência. Exigi que chorassem os seus pecados: misericórdia sim, sem verdade, não.',
          quando: 'Roma · 308-309',
        ),
      ]),
      SantoDestaque('Exílio', [
        SantoTelaStory(
          'Expulso pelo tirano',
          'A discórdia virou sedição e sangue, e Maxêncio me prendeu e exilou. Morri pouco depois de deixar Roma, longe da minha Igreja.',
          quando: 'Exílio · fim de 308 ou início de 309',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O epitáfio de Dâmaso',
        texto: 'São Dâmaso I, papa décadas depois, compôs o epitáfio de Marcelo: o pastor veraz, por mandar os caídos chorar os seus crimes, tornou-se para todos os miseráveis um amargo inimigo; seguiram-se fúria, ódio, discórdia, sedição e matança, até o tirano o expulsar da pátria. Dâmaso diz ter verificado os fatos.',
        quando: 'Século IV · epitáfio de Dâmaso',
      ),
      SantoPost(
        titulo: 'Os lapsi',
        texto: 'Os lapsi eram os cristãos que, sob a perseguição, tinham sacrificado aos deuses ou obtido certificados falsos. Liderados por um apóstata, exigiam readmissão à comunhão sem penitência. Marcelo manteve a disciplina: retorno, sim, passando pela penitência prescrita.',
        quando: '308-309 · Roma',
      ),
      SantoPost(
        titulo: 'Pontificado breve',
        texto: 'Eleito em maio ou junho de 308, depois de longa vacância desde a morte de Marcelino, Marcelo governou cerca de um ano e meio. Exilado por Maxêncio no fim de 308 ou início de 309, morreu pouco depois de sair de Roma; o lugar do exílio é desconhecido.',
        quando: '308-309',
      ),
      SantoPost(
        titulo: 'A lenda das estrebarias',
        texto: 'A tradição posterior do Liber Pontificalis conta que Maxêncio o condenou a trabalhar como escravo no catabulum, estação do correio imperial, por recusar sacrificar. A Catholic Encyclopedia julga o relato provavelmente lendário: histórico é o exílio que Dâmaso registra.',
        quando: 'Tradição posterior',
      ),
    ],
    historia: [
      'Marcelo foi eleito papa em maio ou junho de 308 — algumas cronologias modernas recuam o início para 306 ou 307 —, depois de longa vacância da sé de Roma desde a morte de Marcelino, no rescaldo da grande perseguição de Diocleciano. Encontrou a Igreja romana em grande confusão: lugares de reunião e alguns cemitérios confiscados, a vida e a atividade ordinárias interrompidas e, dentro da própria comunidade, a discórdia causada pelos muitos que tinham caído durante a perseguição. A tradição antiga, recolhida pelo Liber Pontificalis, credita-lhe a reorganização da administração territorial da Igreja de Roma — dividida em distritos, os tituli, cada um confiado a um presbítero — e a abertura de um novo cemitério na Via Salária, diante das catacumbas de Santa Priscila. O número exato de distritos pode ser projeção posterior, mas a Catholic Encyclopedia reconhece uma tradição histórica clara: foi Marcelo quem reorganizou a Igreja de Roma depois da perseguição.',
      'O trabalho foi logo interrompido pela questão dos lapsi, os caídos: cristãos mais fracos que, sob a perseguição, tinham apostatado e agora, liderados por um apóstata que negara a fé já antes da perseguição, exigiam violentamente ser readmitidos à comunhão sem fazer penitência. Marcelo manteve a disciplina antiga: o retorno à comunhão passava pela penitência prescrita. A fonte mais antiga e confiável do conflito é o epitáfio que São Dâmaso I, papa décadas depois, compôs para o seu túmulo: o pastor amante da verdade, por mandar os caídos chorar os seus crimes, tornou-se para todos os miseráveis um amargo inimigo; daí fúria, ódio, discórdia, sedição e matança, até se romperem todos os laços da paz — e, pelo crime de outro, que negou Cristo em tempo de paz, a crueldade do tirano o expulsou da pátria. Dâmaso afirma ter verificado os fatos que refere.',
      'Maxêncio, o governante de Roma, mandou prender e exilar Marcelo no fim de 308 ou no início de 309. Ele morreu pouco depois de deixar Roma, venerado como santo; a festa de 16 de janeiro pode ser o dia da morte ou o da sepultura dos seus restos, trazidos de volta do lugar desconhecido do exílio e depositados nas catacumbas. A tradição posterior do Liber Pontificalis acrescentou o relato humilhante das estrebarias: condenado a servir como escravo no catabulum, a estação do correio público, por recusar depor a dignidade episcopal e sacrificar aos deuses. A Catholic Encyclopedia julga esse relato provavelmente lendário e considera muito mais digna de crédito a tradição dos versos de Dâmaso.',
      'Não se conserva nenhum escrito, carta ou decreto autêntico de Marcelo, e o perfil não inventa frase sua: quem fala por ele é Dâmaso, no epitáfio. O pontificado foi breve, cerca de um ano e meio, mas num momento decisivo: a Igreja de Roma saía da perseguição precisando ao mesmo tempo de ordem e de misericórdia verdadeira. Marcelo deu as duas — reorganizou a casa e recusou uma reconciliação sem conversão — e pagou com o exílio. A Igreja o celebra em 16 de janeiro.',
    ],
    oracao: '',
    atributos: 'Vestes pontificais nas representações posteriores; os tituli de Roma; o epitáfio de Dâmaso.',
  ),
  'Santo Antão, abade': SantoCompleto(
    arroba: '@antao.abade',
    bio: 'Egípcio que vendeu tudo o que tinha e se retirou para o deserto. Pai dos monges: a sua vida, escrita por Santo Atanásio, acendeu o monaquismo no Oriente e no Ocidente.',
    localAnos: 'Coma, Egito · deserto da Tebaida · c. 251-356',
    destaques: [
      SantoDestaque('O Evangelho', [
        SantoTelaStory(
          'Vende tudo',
          'Órfão aos dezoito ou vinte anos, ouvi na igreja as palavras ao jovem rico — se queres ser perfeito, vende o que tens e dá aos pobres — e tomei-as como ditas para mim. Distribuí as terras e confiei minha irmã a virgens fiéis.',
          quando: 'Coma, Egito · c. 270, segundo Atanásio',
        ),
      ]),
      SantoDestaque('Os túmulos', [
        SantoTelaStory(
          'Sozinho entre os mortos',
          'Comecei perto da aldeia, aprendendo com cada asceta a virtude em que ele se distinguia. Depois fechei-me num túmulo afastado, onde um amigo me trazia pão de tempos em tempos.',
          quando: 'Perto de Coma · segundo a Vida de Atanásio',
        ),
      ]),
      SantoDestaque('Pispir', [
        SantoTelaStory(
          'Vinte anos sem ver rosto humano',
          'Aos trinta e cinco anos atravessei o Nilo e encerrei-me num forte abandonado em Pispir. Vinte anos de solidão, com o pão lançado por cima do muro.',
          quando: 'Pispir · c. 285-305',
        ),
      ]),
      SantoDestaque('Alexandria', [
        SantoTelaStory(
          'Desci à cidade',
          'Na perseguição de Maximino desci a Alexandria para sustentar os confessores diante dos tribunais. Já muito velho, voltei para pregar contra os arianos ao lado de Atanásio.',
          quando: 'Alexandria · 311 e c. 350',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O peixe e a cela',
        texto: '«Assim como os peixes morrem se ficam muito tempo fora da água, os monges que se demoram fora da cela ou perdem tempo com os homens do mundo perdem a intensidade da paz interior. Como o peixe que volta ao mar, devemos apressar-nos para a cela, para não perder a vigilância interior» — dito atribuído ao abade Antão nos Apotegmas dos Padres do Deserto, dito 10, em tradução própria a partir da coletânea alfabética.',
        quando: 'Frase · Apotegmas, dito 10',
      ),
      SantoPost(
        titulo: 'A saída do forte',
        texto: 'Por volta de 305, depois de vinte anos encerrado em Pispir, Antão saiu para instruir e organizar a multidão de monges que se reunira ao redor. Atanásio sublinha o espanto: não saiu emagrecido nem acabado, mas vigoroso de corpo e de espírito, como quando entrara.',
        quando: 'c. 305 · Pispir',
      ),
      SantoPost(
        titulo: 'A Vida de Atanásio',
        texto: 'Escrita pouco depois da morte de Antão, a Vida de Santo Antão, de Santo Atanásio de Alexandria, foi traduzida quase de imediato para o latim e correu o Império. Santo Agostinho conta nas Confissões que ouvi-la narrada em Milão foi um dos empurrões da sua conversão.',
        quando: 'Depois de 356 · Confissões VIII',
      ),
      SantoPost(
        titulo: 'Morte e sepultura escondida',
        texto: 'Antão morreu em 17 de janeiro de 356, com cerca de cento e cinco anos segundo a Vida, e pediu que o lugar da sepultura ficasse secreto, para o túmulo não virar objeto de superstição. Deixou as suas duas peles de carneiro a Atanásio e ao bispo Serapião.',
        quando: '17 de janeiro de 356',
      ),
    ],
    historia: [
      'Antão nasceu por volta de 251 em Coma, aldeia perto de Heracleópolis Magna, no Médio Egito, filho de pais cristãos e abastados. A fonte principal é a Vida escrita em grego por Santo Atanásio de Alexandria, que o conheceu pessoalmente, pouco depois da sua morte; a Catholic Encyclopedia a recebe como registro substancialmente histórico, e os ditos recolhidos sob o seu nome nos Apotegmas dos Padres do Deserto, que abrem a coletânea alfabética, completam o retrato. Órfão aos dezoito ou vinte anos, herdeiro de terras produtivas e responsável por uma irmã menor, Antão ouviu na igreja a palavra do Evangelho ao jovem rico e entendeu que era dita para ele: distribuiu os bens aos pobres, confiou a irmã a virgens fiéis e dedicou-se à vida ascética.',
      'Não havia ainda mosteiros no Egito como depois os conheceríamos: quem queria entregar-se a Deus praticava a disciplina em solidão perto da própria aldeia. Antão visitava os ascetas um a um, estudando em cada qual a virtude em que se distinguia, e depois se encerrou num túmulo afastado, onde a Vida narra os primeiros combates com os demônios em forma de feras. Aos trinta e cinco anos deu o passo decisivo: atravessou o Nilo e fechou-se num forte abandonado em Pispir, onde viveu vinte anos sem ver rosto humano, recebendo o pão lançado por cima do muro. Foi o primeiro a levar o movimento até o deserto profundo, e o exemplo, narrado por Atanásio, arrastou milhares de imitadores.',
      'Por volta de 305 saiu do forte para instruir e organizar os monges que se tinham reunido ao redor, e por cinco ou seis anos foi o pai e mestre dessa multidão de celas. Depois retirou-se de novo, para o deserto interior entre o Nilo e o mar Vermelho, onde hoje está o mosteiro que leva o seu nome, e ali passou os últimos quarenta e cinco anos, recebendo quem o procurava. Não ficou alheio à Igreja do seu tempo: em 311 desceu a Alexandria para fortalecer os confessores na perseguição de Maximino, e já muito velho, por volta de 350, voltou para sustentar Atanásio contra os arianos, que faziam do Filho de Deus uma criatura. Falava só copta e respondia aos filósofos por intérprete; dele se conservam sete cartas ditadas, hoje tidas por autênticas.',
      'Morreu em 17 de janeiro de 356, com cerca de cento e cinco anos segundo a Vida, pedindo que ninguém soubesse onde seria sepultado. A Igreja o celebra nesse dia como Santo Antão, abade — abade de abba, pai, não por governar um grande mosteiro, mas por ser o pai dos monges. O Martirológio Romano resume: órfão, tomou os preceitos do Evangelho como seus, deu os bens aos pobres, retirou-se ao deserto da Tebaida, sustentou os confessores na perseguição de Diocleciano e apoiou Atanásio contra os arianos, e foram tantos os discípulos que o chamaram pai dos monges.',
    ],
    oracao: 'Ó Deus, que concedestes ao abade Santo Antão servir-vos no deserto com um modo de vida admirável, concedei-nos, por sua intercessão, que, negando-nos a nós mesmos, vos amemos sempre acima de todas as coisas. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta da memória de 17 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Hábito de monge do deserto com cajado em tau; sino e porco nas representações medievais posteriores; o forte de Pispir e as feras das tentações.',
  ),

  'Santa Margarida da Hungria': SantoCompleto(
    arroba: '@margarida.dahungria',
    bio: 'Filha do rei Bela IV da Hungria, prometida a Deus pelos pais e monja dominicana desde criança. Recusou casamento real e viveu pobre e penitente na ilha do Danúbio.',
    localAnos: 'Klis e ilha do Danúbio, Hungria · 1242-1270',
    destaques: [
      SantoDestaque('Veszprém', [
        SantoTelaStory(
          'Entregue às dominicanas',
          'Meus pais me prometeram a Deus em ação de graças pela libertação da Hungria dos mongóis. Aos três anos fui entregue às monjas dominicanas de Veszprém e vesti o hábito ainda criança.',
          quando: 'Veszprém · 1245',
        ),
      ]),
      SantoDestaque('A ilha', [
        SantoTelaStory(
          'Convento no Danúbio',
          'Com uns dez anos passei ao convento da Bem-Aventurada Virgem que meus pais fundaram numa ilha do Danúbio perto de Buda. Ali vivi o resto da vida.',
          quando: 'Ilha do Danúbio · c. 1252',
        ),
      ]),
      SantoDestaque('Não ao casamento', [
        SantoTelaStory(
          'Não serei rainha',
          'Meu pai quis casar-me por aliança política, inclusive com o rei Otacar II da Boêmia. Recusei sempre: tinha sido dada a Cristo e não seria tomada de volta. Aos dezoito anos fiz os votos solenes.',
          quando: 'Segundo a Lenda e as atas do processo',
        ),
      ]),
      SantoDestaque('Trabalho humilde', [
        SantoTelaStory(
          'Os serviços mais baixos',
          'Filha de rei, eu procurava os trabalhos mais humildes da casa: cuidar das doentes, carregar, lavar, servir. A pobreza e a humilhação eram o meu caminho de imitar Cristo.',
          quando: 'Convento da ilha · século XIII',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Nascida na fuga',
        texto: 'Margarida nasceu em 27 de janeiro de 1242, provavelmente na fortaleza de Klis, na costa dálmata, para onde a família real fugira dos mongóis que tinham invadido a Hungria no ano anterior. Era filha do rei Bela IV e da rainha Maria Laskarina, de origem bizantina.',
        quando: '27 de janeiro de 1242 · Klis',
      ),
      SantoPost(
        titulo: 'Profissão e véu',
        texto: 'Segundo a página do Estado da Cidade do Vaticano, Margarida fez a profissão religiosa em 1254 e recebeu o véu dominicano em 1261, sob a direção espiritual do frade Marcelo, antigo provincial da Ordem na Hungria. Lia e escrevia, sem grande cultura, e ouvia assiduamente a Escritura e as vidas dos santos.',
        quando: '1254 · 1261',
      ),
      SantoPost(
        titulo: 'Morte aos vinte e sete anos',
        texto: 'Morreu em 18 de janeiro de 1270, no convento da ilha do Danúbio, hoje Ilha Margarida, em Budapeste, onde ainda se veem as ruínas. A Catholic Encyclopedia antiga dá o ano de 1271; as referências atuais seguem 1270.',
        quando: '18 de janeiro de 1270',
      ),
      SantoPost(
        titulo: 'Canonização tardia',
        texto: 'Venerada como santa logo depois da morte, teve o processo aberto já entre 1270 e 1276, com setenta e quatro milagres registrados nas atas, mas a canonização não se concluiu então nem nas tentativas de 1640 e 1770. Pio VI permitiu o culto em 1789 e Pio XII a canonizou em 19 de novembro de 1943, em plena Segunda Guerra Mundial.',
        quando: '1789 · 1943',
      ),
    ],
    historia: [
      'Margarida nasceu em 27 de janeiro de 1242, filha do rei Bela IV da Hungria e da rainha Maria Laskarina, provavelmente na fortaleza de Klis, na Dalmácia, para onde a corte fugira da invasão mongol que devastara a Hungria em 1241. Segundo a tradição recolhida pela Catholic Encyclopedia, os pais tinham feito voto de dedicar a Deus o filho que nascesse se o reino fosse libertado dos tártaros, e Margarida foi essa criança prometida antes de nascer. Aos três anos, em 1245, foi entregue às monjas dominicanas de Veszprém e vestiu o hábito ainda criança; com cerca de dez anos, transferiu-se para o convento da Bem-Aventurada Virgem que os pais fundaram numa ilha do Danúbio perto de Buda, então chamada Ilha dos Coelhos e hoje Ilha Margarida. Ali viveu o resto da vida, sem nunca viver como princesa.',
      'A decisão dos pais foi posta à prova mais de uma vez: Bela IV tentou casá-la por conveniência política, inclusive com o rei Otacar II da Boêmia, e Margarida recusou sempre. Fez a profissão religiosa em 1254 e, segundo as fontes, os votos solenes por volta dos dezoito anos, recebendo também a consagração das virgens, para fechar de vez a questão de uma dispensa papal para casamento. A sua formação era simples — sabia ler e escrever, sem estudos extensos —, alimentada pela escuta assídua da Escritura e das vidas dos santos, sob a direção do dominicano Marcelo. Grande parte dos detalhes vem da Lenda de Santa Margarida, provavelmente do século XIV, conservada no Códice Margarida copiado por volta de 1510 pela monja Lea Ráskay, e das atas do processo de canonização aberto logo depois da morte: é preciso distinguir o núcleo documentado dos traços edificantes da Lenda.',
      'A vida no convento foi de contemplação e penitência rigorosas: devoção particular à Paixão de Cristo e à Eucaristia, observância estrita da regra dominicana, amor radical à pobreza e à humilhação. A Lenda e a Catholic Encyclopedia descrevem cilício, cinto de ferro, sapatos com pregos e disciplinas frequentes, junto com os trabalhos mais humildes da casa e o cuidado das doentes. O perfil registra essas penitências como o que as fontes dizem, sem as propor como modelo a imitar literalmente: o que a Igreja venera é a entrega inteira de uma filha de rei que preferiu ser serva de Cristo a rainha de um reino terreno. Teve fama de santidade ainda em vida, e as fontes lhe atribuem experiências místicas.',
      'Morreu em 18 de janeiro de 1270, aos vinte e sete anos, no convento da ilha. O irmão, o rei Estêvão V, pediu logo a canonização, e as investigações de 1270 a 1276 registraram setenta e quatro milagres atribuídos à sua intercessão, mas o processo não se concluiu, nem nas retomadas de 1640 e 1770. O convento foi suprimido em 1782 por José II e as relíquias em grande parte destruídas em 1789, restando porções em Esztergom, Győr e Pannonhalma. Pio VI consentiu a veneração em 28 de julho de 1789 e Pio XII a canonizou em 19 de novembro de 1943. Não se conserva frase segura sua, e o perfil não inventa: fica a monja que disse não a uma coroa. A festa é em 18 de janeiro, dia da morte.',
    ],
    oracao: '',
    atributos: 'Hábito branco dominicano com lírio e livro; a coroa posta de lado; a ilha do Danúbio.',
  ),

  'São Canuto': SantoCompleto(
    arroba: '@canuto.rei',
    bio: 'Rei da Dinamarca de 1080 a 1086, generoso protetor da Igreja. Morto por rebeldes diante do altar em Odense e venerado como mártir, padroeiro da Dinamarca.',
    localAnos: 'Dinamarca · Odense · c. 1042-1086',
    destaques: [
      SantoDestaque('Rei', [
        SantoTelaStory(
          'Sucessor do irmão',
          'Filho do rei Sueno II, sucedi a meu irmão Haroldo no trono da Dinamarca. Quis fortalecer a monarquia e apoiar a fé cristã num reino ainda jovem nela.',
          quando: 'Dinamarca · 1080',
        ),
      ]),
      SantoDestaque('Igrejas', [
        SantoTelaStory(
          'Dons às igrejas',
          'Patrocinei igrejas em Dalby, Roskilde, Viborg e sobretudo Lund, e fundei em Odense uma abadia beneditina junto à igreja de Santo Albano.',
          quando: 'Dinamarca · 1080-1086',
        ),
      ]),
      SantoDestaque('A frota', [
        SantoTelaStory(
          'A expedição que não partiu',
          'Preparei uma expedição à Inglaterra e convoquei a frota do reino. A espera pesou sobre os homens, os tributos geraram revolta e o plano desabou.',
          quando: '1085-1086',
        ),
      ]),
      SantoDestaque('Odense', [
        SantoTelaStory(
          'Refúgio na igreja',
          'Perseguido pelos rebeldes, refugiei-me com os meus na igreja de Santo Albano, em Odense, que eu mesmo tinha fundado. Ali fui morto diante do altar, com meu irmão Bento e dezessete dos meus.',
          quando: 'Odense · 10 de julho de 1086',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Primeiro rei santo da Dinamarca',
        texto: 'Canuto foi o primeiro rei dinamarquês canonizado e é reconhecido como padroeiro da Dinamarca. A Britannica o resume como mártir, padroeiro e rei de 1080 a 1086, filho de Sueno II e sucessor do irmão Haroldo.',
        quando: '1080-1086',
      ),
      SantoPost(
        titulo: 'A vida escrita por Aelnoth',
        texto: 'Quase tudo o que se conta de Canuto vem de Aelnoth, monge inglês de Cantuária que viveu vinte e quatro anos na Dinamarca e escreveu a sua vida por volta de 1105, menos de vinte anos depois da morte. Butler e a Catholic Encyclopedia dependem dele: é hagiografia próxima dos fatos, mas escrita para promover o culto.',
        quando: 'c. 1105 · Aelnoth de Cantuária',
      ),
      SantoPost(
        titulo: 'Canonização em 1101',
        texto: 'Milagres foram relatados junto ao túmulo em Odense, e a pedido do rei Érico I, seu irmão, o papa Pascoal II canonizou Canuto em 19 de abril de 1101. Em 1300, os restos dele e do irmão Bento foram trasladados para a catedral de Odense, que leva o seu nome.',
        quando: '1101 · Odense',
      ),
      SantoPost(
        titulo: '19 de janeiro ou 10 de julho?',
        texto: 'Canuto morreu em 10 de julho de 1086, e é esse o dia da sua memória no Martirológio Romano atual. No calendário romano antigo ele era comemorado em 19 de janeiro, data que este app conserva; a Britannica registra as duas festas, 19 de janeiro e 10 de julho.',
        quando: 'Calendário · 19/1 e 10/7',
      ),
    ],
    historia: [
      'Canuto, em dinamarquês Knud, nasceu por volta de 1042, filho do rei Sueno II Estridsen da Dinamarca, e sucedeu em 1080 ao irmão Haroldo como rei. Não confundir com Canuto, o Grande, seu parente mais famoso, que um século antes governara Inglaterra, Dinamarca e Noruega. O reinado de Canuto IV foi curto e ambicioso: fortalecer a monarquia dinamarquesa, apoiar decididamente a Igreja Católica e preparar uma expedição para reclamar o trono da Inglaterra. A fonte principal é a vida escrita por volta de 1105 por Aelnoth, monge inglês de Cantuária estabelecido na Dinamarca, menos de vinte anos depois da morte do rei; as crônicas e a tradição posterior dependem em grande parte dela, e o perfil distingue o fato político do traço hagiográfico.',
      'Em matéria eclesiástica, Canuto foi generoso: patrocinou igrejas em Dalby, Odense, Roskilde e Viborg e sobretudo a catedral de Lund, então sede arquiepiscopal da Dinamarca, fundou uma abadia beneditina em Odense junto à igreja de Santo Albano e apoiou a pregação apostólica pelo reino. Ao mesmo tempo, a política fiscal e as exigências sobre os súditos geraram oposição entre aristocratas e camponeses. Em 1085, em acordo com o rei da Noruega e com o sogro flamengo, preparou o desembarque na Inglaterra e convocou a leva naval tradicional, a leding; a expedição atrasou, os homens esperaram, os encargos pesaram e em 1086 estourou a revolta, cuja causa exata as fontes discutem — multas pela leva de 1085, segundo a Crônica de Roskilde, ou a política vigorosa do dízimo.',
      'Perseguido pelos rebeldes, entre os quais estava o próprio irmão Olaf, Canuto fugiu primeiro para Schleswig e depois para Odense, refugiando-se com os seus na igreja de madeira de Santo Albano, que ele fundara e onde colocara relíquias de Santo Albano e Santo Osvaldo trazidas da Inglaterra. Em 10 de julho de 1086 os rebeldes invadiram a igreja e mataram o rei diante do altar, junto com o irmão Bento e dezessete homens da guarda; segundo Aelnoth, Canuto morreu de um golpe de lança no flanco, depois de se confessar e comungar, sabendo que ia morrer. A Igreja o honra como mártir: rei morto numa igreja, em oração, por rebeldes contra a sua política de apoio à fé, e logo venerado pelo povo.',
      'Sepultado em Santo Albano, o túmulo atraiu peregrinos e relatos de milagres, e o mosteiro beneditino de Odense tornou-se o centro do culto. A pedido do irmão Érico I, o papa Pascoal II canonizou Canuto em 19 de abril de 1101, o primeiro rei dinamarquês elevado aos altares e padroeiro da Dinamarca; em 1300 os restos foram trasladados para a catedral de Odense, construída em sua honra, onde ainda repousam na cripta. Não se conserva frase segura sua, e o perfil não inventa. A memória atual é em 10 de julho, dia da morte; neste app ele está em 19 de janeiro, data do calendário romano antigo, também registrada pela Britannica.',
    ],
    oracao: '',
    atributos: 'Coroa e manto de rei com lança ou flechas, emblemas dados pela Catholic Encyclopedia; a catedral de Odense.',
  ),

  'São Fabiano': SantoCompleto(
    arroba: '@fabiano.papa',
    bio: 'Papa de 236 a 250, eleito segundo Eusébio depois de uma pomba pousar sobre a sua cabeça. Organizou a Igreja de Roma e morreu mártir no início da perseguição de Décio.',
    localAnos: 'Roma · pontificado 236-250',
    destaques: [
      SantoDestaque('Eleição', [
        SantoTelaStory(
          'A pomba sobre a minha cabeça',
          'Eu era um leigo desconhecido, recém-chegado do campo, quando, reunido o povo para eleger o sucessor de Antero, uma pomba desceu e pousou sobre a minha cabeça. O povo aclamou-me bispo de Roma.',
          quando: 'Roma · 236, segundo Eusébio',
        ),
      ]),
      SantoDestaque('Organização', [
        SantoTelaStory(
          'Sete distritos',
          'Dividi Roma em sete distritos, cada um confiado a um diácono, com subdiáconos e notários para recolher as atas dos mártires e cuidar dos cemitérios.',
          quando: 'Roma · 236-250',
        ),
      ]),
      SantoDestaque('Pontiano', [
        SantoTelaStory(
          'Trazer o predecessor',
          'Mandei buscar na Sardenha o corpo do papa Pontiano, morto no exílio, e trasladei-o para a catacumba de São Calisto, em Roma.',
          quando: 'Roma · pontificado de Fabiano',
        ),
      ]),
      SantoDestaque('Décio', [
        SantoTelaStory(
          'Primeira vítima',
          'Décio ordenou a todos sacrificar aos deuses do Império. Como bispo de Roma, fui dos primeiros a morrer: mártir em 20 de janeiro de 250, no começo da perseguição.',
          quando: 'Roma · 20 de janeiro de 250',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O elogio de Cipriano',
        texto: 'São Cipriano de Cartago, escrevendo meses depois da morte de Fabiano, alegrou-se de que ao governo íntegro tivesse correspondido um fim honroso: a glória do martírio respondeu à pureza e santidade da vida. É testemunho contemporâneo, não lenda tardia.',
        quando: '250 · cartas de Cipriano',
      ),
      SantoPost(
        titulo: 'Autoridade além de Roma',
        texto: 'Cipriano menciona que Fabiano condenou por heresia Privato, bispo de Lambaesis, na África do Norte, e Eusébio conta que o próprio Orígenes lhe escreveu defendendo a ortodoxia do seu ensino. A sé de Roma já era referência para casos de outras Igrejas.',
        quando: '236-250 · África e Oriente',
      ),
      SantoPost(
        titulo: 'Bispo e mártir',
        texto: 'Fabiano foi sepultado na cripta dos papas da catacumba de São Calisto. Em 1850, De Rossi redescobriu ali o seu epitáfio em grego: Fabiano, bispo e mártir. As decretais que circulam sob o seu nome são apócrifas, obra do Pseudo-Isidoro.',
        quando: 'Catacumba de São Calisto · 1850',
      ),
      SantoPost(
        titulo: 'Mesmo dia, outro mártir',
        texto: 'Fabiano é celebrado em 20 de janeiro, dia da sua morte, o mesmo dia de São Sebastião, mártir romano de décadas depois. São dois perfis separados neste app: um papa do século III morto sob Décio, um soldado venerado desde o século IV.',
        quando: '20 de janeiro',
      ),
    ],
    historia: [
      'Fabiano foi bispo de Roma de 10 de janeiro de 236 até a morte em 20 de janeiro de 250, sucessor de Antero e predecessor de Cornélio, vigésimo papa na lista oficial da Santa Sé. As fontes são breves, mas mais sólidas que para muitos papas anteriores: Eusébio de Cesareia, na História Eclesiástica escrita cerca de oitenta anos depois, conta a eleição extraordinária; o Catálogo Liberiano, de 354, dá os marcos cronológicos e administrativos; a Depositio martyrum atesta a memória litúrgica; e São Cipriano de Cartago fala da sua morte em cartas dos próprios meses seguintes. Segundo Eusébio, morto Antero, o povo reuniu-se para eleger o sucessor pensando nos nomes ilustres, quando uma pomba desceu e pousou sobre a cabeça de Fabiano, leigo desconhecido recém-chegado do campo; o povo, vendo nisso um sinal do Espírito Santo, aclamou-o bispo por unanimidade. O relato é tradição antiga e não pode ser testado, mas diz o que Roma guardou dele: um desconhecido escolhido, não um ambicioso.',
      'O pontificado caiu num intervalo de paz entre perseguições, e Fabiano usou-o para organizar. O Liber Pontificalis e o Catálogo Liberiano lhe atribuem a divisão de Roma em sete distritos, cada um sob um diácono, com sete subdiáconos e notários encarregados de recolher as atas dos mártires, os registros dos processos, e obras consideráveis nos cemitérios cristãos. Mandou exumar na Sardenha o corpo do papa Pontiano, morto no exílio, e trasladá-lo para a catacumba de São Calisto. A autoridade romana alcançava longe: Cipriano menciona a condenação por Fabiano de Privato, bispo de Lambaesis, na África, por heresia, e Eusébio conta que Orígenes, o maior teólogo do tempo, não hesitou em defender diante de Fabiano a ortodoxia do seu ensino. Os relatos posteriores de que teria enviado sete bispos missionários à Gália, entre eles São Dionísio de Paris, a Catholic Encyclopedia os julga menos seguros.',
      'Em 249, Décio tornou-se imperador e pôs fim à tolerância: no fim daquele ano ordenou que todos os habitantes do Império, exceto os judeus, oferecessem sacrifício aos deuses diante de comissários e obtivessem um certificado, o libellus. Para os cristãos era apostasia direta, e Fabiano, como chefe da Igreja de Roma, foi das primeiras vítimas: morreu mártir em 20 de janeiro de 250, provavelmente na prisão, mais do que por execução formal, segundo a leitura moderna das fontes. Eusébio diz simplesmente que naquela perseguição Fabiano sofreu o martírio em Roma. Cipriano, ao saber, alegrou-se de que a um governo íntegro tivesse correspondido uma consumação honrosa, e Novaciano o chamou de memória nobilíssima.',
      'Foi sepultado na cripta dos papas da catacumba de São Calisto, onde em 1850 De Rossi encontrou o epitáfio grego: Fabiano, bispo e mártir. Os restos foram depois trasladados para São Sebastião fora dos muros. Não se conserva nenhum escrito seu — as decretais sob o seu nome são apócrifas — e o perfil não inventa frase dele: quem fala é Cipriano sobre ele. A Igreja o celebra em 20 de janeiro, o mesmo dia de São Sebastião, com perfil próprio e separado neste app. A coleta antiga desse dia pede a intercessão gloriosa dos dois mártires, Fabiano e Sebastião, e é ela a oração registrada nos dois perfis.',
    ],
    oracao: 'Olhai para a nossa fraqueza, Deus onipotente, e, já que o peso das nossas próprias ações nos oprime, que a intercessão gloriosa dos vossos bem-aventurados mártires Fabiano e Sebastião nos proteja. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta antiga de 20 de janeiro, conjunta de São Fabiano e São Sebastião, tradução de trabalho do Missale Romanum)',
    atributos: 'Vestes pontificais com a pomba da eleição sobre a cabeça; palma do martírio; a catacumba de São Calisto.',
  ),

  'São Sebastião': SantoCompleto(
    arroba: '@sebastiao.martir',
    bio: 'Mártir romano venerado desde o século IV junto à Via Ápia. A imagem do jovem atravessado por flechas vem de uma paixão do século V, mais de um século depois da morte.',
    localAnos: 'Milão e Roma · século III-IV',
    destaques: [
      SantoDestaque('Milão e Roma', [
        SantoTelaStory(
          'De Milão a Roma',
          'Santo Ambrósio diz que eu era de Milão, onde já era venerado no seu tempo, e que vim para Roma, onde a perseguição era feroz, e ali morri mártir.',
          quando: 'Segundo Ambrósio · século IV',
        ),
      ]),
      SantoDestaque('A guarda', [
        SantoTelaStory(
          'Oficial da guarda imperial',
          'As Atas contam que eu era oficial da guarda do imperador e ajudava em segredo os irmãos na fé, fortalecendo os condenados a caminho do martírio.',
          quando: 'Segundo as Atas do século V',
        ),
      ]),
      SantoDestaque('As flechas', [
        SantoTelaStory(
          'Atravessado e dado por morto',
          'Descoberto cristão, fui entregue aos arqueiros da Mauritânia, que me atravessaram de flechas e me deixaram por morto. A viúva Irene veio sepultar-me, achou-me vivo e cuidou de mim até eu sarar.',
          quando: 'Segundo as Atas do século V',
        ),
      ]),
      SantoDestaque('O confronto', [
        SantoTelaStory(
          'Diante do imperador outra vez',
          'Curado, pus-me onde o imperador passaria e reprovei-lhe as crueldades contra os cristãos. Espantado de ver vivo quem julgava morto, mandou matar-me a pauladas.',
          quando: 'Segundo as Atas do século V',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O que se pode provar',
        texto: 'A Catholic Encyclopedia abre o verbete com franqueza: de São Sebastião pouco mais se pode provar além do fato do martírio. O registro mais antigo é a Depositio martyrum, calendário romano de 354, que o inscreve em 20 de janeiro sepultado na Via Ápia.',
        quando: '354 · Depositio martyrum',
      ),
      SantoPost(
        titulo: 'As Atas tardias',
        texto: 'A história conhecida — oficial da guarda, flechas dos arqueiros mauritanos, cura pela viúva Irene, morte a pauladas, corpo lançado no esgoto e sepultado pela matrona Lucina — vem da Paixão de São Sebastião, escrita no século V, mais de um século depois, e atribuída erroneamente a Santo Ambrósio. A Catholic Encyclopedia julga esses relatos não históricos.',
        quando: 'Século V · Paixão de Sebastião',
      ),
      SantoPost(
        titulo: 'Protetor contra a peste',
        texto: 'Sebastião é invocado como protetor contra a peste: respostas célebres à sua intercessão são relatadas em Roma em 680, Milão em 1575 e Lisboa em 1599. É também padroeiro de arqueiros, soldados e atletas, pelas flechas da tradição.',
        quando: '680 · 1575 · 1599',
      ),
      SantoPost(
        titulo: 'A imagem que mudou',
        texto: 'O mosaico mais antigo de Sebastião, provavelmente de 682, mostra um homem adulto e barbudo, em traje de corte, sem nenhuma flecha. Foi a arte do Renascimento que o fixou como jovem atravessado por flechas, a imagem hoje universal.',
        quando: '682 · Renascimento',
      ),
    ],
    historia: [
      'Sebastião é um dos mártires mais conhecidos da Igreja antiga e, ao mesmo tempo, um dos mais difíceis de alcançar pela história. O que se pode afirmar com segurança é pouco e precioso: foi um mártir romano, sepultado no cemitério in catacumbas, junto à Via Ápia, onde hoje está a basílica de São Sebastião fora dos muros, e já era venerado no século IV. A Depositio martyrum, lista dos mártires romanos incluída no calendário de 354, inscreve-o em 20 de janeiro com sepultura na Via Ápia: é o testemunho seguro mais antigo. Poucas décadas depois, Santo Ambrósio de Milão, comentando o Salmo 118, apresenta Sebastião como natural de Milão, já venerado na sua cidade no tempo de Ambrósio, que deixou Milão, onde a perseguição era branda ou inexistente, e foi para Roma, onde era feroz, e ali morreu mártir na perseguição de Diocleciano. A data exata é incerta: a tradição oscila entre cerca de 288 e 303 ou 304, e as referências modernas colocam a morte entre o fim do século III e o início do IV.',
      'Tudo o resto, a história que todos conhecem, vem da Paixão de São Sebastião, as chamadas Atas, escritas no século V — a Catholic Encyclopedia as data do início desse século —, mais de cem anos depois da morte, e atribuídas erroneamente a Santo Ambrósio. Nesse relato, Sebastião é oficial da guarda imperial, tão estimado por Diocleciano e Maximiano que recebe o comando da primeira coorte, cristão em segredo que socorre os irmãos presos, fortalece os gêmeos Marco e Marceliano tentados a apostatar e converte muitos, inclusive o prefeito Cromácio. Descoberto em 286, é entregue aos arqueiros da Mauritânia, que o atravessam de flechas e o deixam por morto; a viúva Irene vem sepultá-lo, encontra-o vivo e o cura; recuperado, Sebastião apresenta-se diante do imperador e lhe reprova as crueldades, e Diocleciano, espantado, manda matá-lo a pauladas e lançar o corpo no esgoto comum; a matrona Lucina, avisada em visão, recolhe o corpo e o sepulta in catacumbas, junto aos vestígios dos apóstolos. A Catholic Encyclopedia é direta: esses relatos não são históricos e não merecem crédito como fato. O perfil os apresenta como o que são, a tradição que a Igreja contou sobre ele, não o registro que ela pode provar.',
      'A veneração, essa sim, é antiga e contínua. Em 367 foi construída sobre o túmulo uma basílica, uma das sete igrejas principais de Roma; a atual foi concluída em 1611. Parte das relíquias foi levada em 826 para São Medardo de Soissons, na França. Sebastião tornou-se protetor contra a peste, com respostas célebres relatadas em Roma em 680, Milão em 1575 e Lisboa em 1599, e padroeiro de arqueiros, soldados e atletas. A iconografia conta a mesma história de camadas: o mosaico mais antigo, provavelmente de 682, mostra um homem adulto e barbudo em traje de corte, sem flecha alguma; foi o Renascimento que criou o jovem atravessado por flechas que hoje todos reconhecem. Nem a origem escapa à divergência: Milão, segundo Ambrósio, a fonte mais antiga; Narbona, na Gália, de pais milaneses, segundo as Atas.',
      'Não se conserva nenhuma palavra de Sebastião, e o perfil não inventa frase sua, nem põe na sua boca os discursos que as Atas tardias lhe atribuem. O que fica é um mártir de verdade, de nome, túmulo e festa antigos, cuja biografia se perdeu e foi refeita pela devoção de um século depois. A Igreja o celebra em 20 de janeiro, o mesmo dia de São Fabiano, papa mártir de 250, cada um com perfil próprio e separado neste app. A coleta antiga desse dia pede a intercessão gloriosa dos dois mártires, Fabiano e Sebastião, e é ela a oração registrada nos dois perfis.',
    ],
    oracao: 'Olhai para a nossa fraqueza, Deus onipotente, e, já que o peso das nossas próprias ações nos oprime, que a intercessão gloriosa dos vossos bem-aventurados mártires Fabiano e Sebastião nos proteja. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta antiga de 20 de janeiro, conjunta de São Fabiano e São Sebastião, tradução de trabalho do Missale Romanum)',
    atributos: 'Flechas e tronco nas representações do Renascimento em diante; palma do martírio; a basílica da Via Ápia. O mosaico de 682 o mostra adulto, barbudo e sem flechas.',
  ),
  'Santa Inês': SantoCompleto(
    arroba: '@ines.virgememartir',
    bio: 'Menina romana de doze ou treze anos, mártir no início do século IV. Uma das virgens mais honradas da Igreja antiga e uma das santas nomeadas no Cânon Romano.',
    localAnos: 'Roma · Via Nomentana · início do século IV',
    destaques: [
      SantoDestaque('Já prometida', [
        SantoTelaStory(
          'Não aceito outro esposo',
          'Santo Ambrósio conta que, pressionada a casar e a sacrificar, respondi que já tinha um Esposo e não aceitaria outro. A idade não me protegeu: tinha doze anos, diz ele; treze, diz Santo Agostinho.',
          quando: 'Roma · segundo Ambrósio, De Virginibus I, 2',
        ),
      ]),
      SantoDestaque('A ameaça', [
        SantoTelaStory(
          'Duplo martírio',
          'O poeta Prudêncio conta que o juiz ameaçou a minha pureza para me fazer ceder, e que Deus me guardou. Ambrósio resume: em uma só vítima, duplo martírio, o da pureza e o da religião.',
          quando: 'Segundo Prudêncio, Peristephanon XIV',
        ),
      ]),
      SantoDestaque('A espada', [
        SantoTelaStory(
          'Ajoelhei-me e inclinei a cabeça',
          'Ambrósio descreve as correntes largas demais para os meus pulsos, o carrasco mais temeroso que eu, e a morte pela espada. Não renunciei a Cristo.',
          quando: 'Roma · segundo Ambrósio',
        ),
      ]),
      SantoDestaque('Via Nomentana', [
        SantoTelaStory(
          'Meu túmulo junto à estrada',
          'Fui sepultada junto à Via Nomentana, fora dos muros de Roma. O calendário romano de 354 já inscreve a minha festa em 21 de janeiro nesse lugar.',
          quando: 'Via Nomentana · Depositio Martyrum, 354',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Festa já em 354',
        texto: 'O Depositio Martyrum, calendário dos mártires de Roma incluído na coleção de Fúrio Dionísio Filócalo, de 354, já assinala a festa de Inês em 21 de janeiro e indica o lugar do túmulo, junto à Via Nomentana. É o testemunho seguro mais antigo do culto.',
        quando: '354 · Depositio Martyrum',
      ),
      SantoPost(
        titulo: 'Três testemunhas antigas',
        texto: 'Menos de um século depois da morte, três vozes de primeiro plano falam de Inês: Santo Ambrósio, no De Virginibus (c. 377); o papa São Dâmaso, no epitáfio em mármore gravado junto ao túmulo; e o poeta Prudêncio, no hino XIV do Peristephanon. As Atas completas que circulam depois são tardias, do século V em diante, e este perfil não as trata como registro.',
        quando: 'Século IV · Ambrósio, Dâmaso, Prudêncio',
      ),
      SantoPost(
        titulo: 'Duas igrejas em Roma',
        texto: 'Sobre o túmulo da Via Nomentana ergueu-se uma basílica já no século IV, associada a Constantina, filha de Constantino, hoje Santa Inês fora dos muros. Roma guarda outra igreja com o seu nome, Santa Inês em Agone, na Praça Navona, sobre o lugar onde a tradição situa o martírio.',
        quando: 'Roma · Via Nomentana e Praça Navona',
      ),
      SantoPost(
        titulo: 'Os cordeiros e o pálio',
        texto: 'O nome Inês, Agnes em latim, soa como agnus, cordeiro, e o cordeiro tornou-se o seu atributo. Cada ano, em 21 de janeiro, dois cordeiros são abençoados em Roma; a lã deles tece os pálios que o papa entrega aos arcebispos metropolitanos. Inês é também uma das sete santas nomeadas no Cânon Romano da Missa.',
        quando: '21 de janeiro · bênção dos cordeiros',
      ),
    ],
    historia: [
      'Inês foi uma menina cristã de Roma, martirizada no início do século IV, provavelmente na perseguição de Diocleciano, por volta de 304. De todas as virgens mártires de Roma, nenhuma foi tão honrada pela Igreja primitiva desde o século IV, como abre a Catholic Encyclopedia. O testemunho mais antigo é o Depositio Martyrum, o calendário romano dos mártires de 354, que já fixa a festa em 21 de janeiro e o túmulo junto à Via Nomentana. Sobre a idade, as fontes antigas concordam no essencial e divergem no número: Santo Ambrósio diz que ela sofreu o martírio aos doze anos; Santo Agostinho, aos treze; Prudêncio escreve que mal tinha idade para o casamento. Era uma criança diante do tribunal, e é isso que a Igreja venera nela.',
      'As três testemunhas antigas são Ambrósio, o papa Dâmaso e Prudêncio, todos do fim do século IV. Ambrósio, no primeiro livro do De Virginibus, conta em tom retórico que Inês recusou o casamento e o sacrifício, declarando-se já prometida a Cristo, e que morreu pela espada, ajoelhada e de cabeça inclinada, com o carrasco mais assustado que ela. Prudêncio, no hino XIV do Peristephanon, acrescenta o episódio da ameaça à sua pureza: o juiz, não conseguindo fazê-la ceder, expôs a menina à vergonha pública, e Deus a guardou; Ambrósio já conhecia esse traço e o resume numa frase célebre, em tradução própria: numa só vítima, duplo martírio, o da pureza e o da religião — permaneceu virgem e obteve o martírio. Dâmaso fez gravar em mármore, junto ao túmulo, um epitáfio em versos que ainda se pode ver na basílica da Via Nomentana.',
      'As Atas do martírio de Santa Inês que chegaram até nós, em recenções gregas e latina, são posteriores, do século V em diante, e acrescentam cenas que as testemunhas antigas não conhecem, como a fogueira que não a queimava antes da espada. A Catholic Encyclopedia as trata como literatura tardia: podem guardar ecos da devoção popular, mas não são o registro do processo. Este perfil segue as testemunhas do século IV e apresenta o restante como tradição. Também o ano exato da morte não é certo: a data tradicional, cerca de 304, encaixa na perseguição de Diocleciano, mas nenhuma fonte antiga a fixa.',
      'O culto, esse, é antiquíssimo e contínuo. Sobre o túmulo da Via Nomentana levantou-se uma basílica já no século IV, ligada a Constantina, filha de Constantino, hoje Santa Inês fora dos muros; outra igreja, Santa Inês em Agone, marca na Praça Navona o lugar onde a tradição coloca o martírio. O nome Agnes, próximo do latim agnus, cordeiro, e do grego hagnos, pura, deu-lhe o atributo do cordeirinho e a bênção anual dos cordeiros em 21 de janeiro, cuja lã tece os pálios dos arcebispos. Inês entrou para o Cânon Romano, entre as sete santas ali nomeadas, e é padroeira da pureza e das jovens. Não se conserva palavra segura sua, e o perfil não inventa frase: quem fala por ela são Ambrósio, Dâmaso e Prudêncio.',
    ],
    oracao: 'Deus onipotente e eterno, que escolheis o que é fraco no mundo para confundir os fortes, concedei benigno que nós, que celebramos o nascimento para o céu da vossa mártir Santa Inês, sigamos a sua constância na fé. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta da memória de 21 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Cordeiro branco ao colo ou aos pés; palma do martírio e espada; a basílica da Via Nomentana.',
  ),

  'São Vicente': SantoCompleto(
    arroba: '@vicente.diaconodesaragoca',
    bio: 'Diácono de Saragoça e voz do bispo Valério, martirizado em Valência em 304. O mártir mais renomado da Hispânia, padroeiro de Lisboa, Valência e Saragoça.',
    localAnos: 'Saragoça e Valência, Hispânia · m. 304',
    destaques: [
      SantoDestaque('A voz do bispo', [
        SantoTelaStory(
          'Pregava pelo meu bispo',
          'O bispo Valério tinha impedimento de fala e encarregou-me, seu diácono, de pregar por ele na diocese de Saragoça. A voz era minha; o ministério, dele.',
          quando: 'Saragoça · antes de 304',
        ),
      ]),
      SantoDestaque('Em correntes', [
        SantoTelaStory(
          'De Saragoça a Valência',
          'Na perseguição de Diocleciano, o governador Daciano mandou arrastar-nos em correntes, o bispo e eu, até Valência, e ali ficamos presos por muito tempo.',
          quando: 'Valência · 303-304',
        ),
      ]),
      SantoDestaque('Não sacrifico', [
        SantoTelaStory(
          'Valério exilado, eu fiquei',
          'Diante do governador, falei com firmeza e recusei sacrificar. Valério, já velho, foi exilado; sobre mim caíram os tormentos: o cavalete, os ganchos de ferro, a grelha sobre o fogo.',
          quando: 'Valência · segundo Prudêncio e as Atas',
        ),
      ]),
      SantoDestaque('Morte em paz', [
        SantoTelaStory(
          'Entre os irmãos',
          'Depois dos tormentos, deixaram que os cristãos cuidassem de mim. Morri em 22 de janeiro de 304, não sob a tortura, mas cercado pelos irmãos, em paz.',
          quando: 'Valência · 22 de janeiro de 304',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Agostinho lia as Atas',
        texto: 'O culto de Vicente espalhou-se cedo: Santo Agostinho pregou sobre a sua festa no norte da África no fim do século IV e, num sermão, diz aos fiéis que as Atas do martírio de Vicente eram lidas em voz alta na igreja. Essas Atas antigas perderam-se; as que hoje circulam são posteriores, dos séculos VIII ou IX, embora concordem em substância com Prudêncio.',
        quando: 'Fim do século IV · sermões de Agostinho',
      ),
      SantoPost(
        titulo: 'O hino de Prudêncio',
        texto: 'Por volta do ano 400, o poeta hispânico Prudêncio dedicou a Vicente o quinto hino do Peristephanon, as Coroas dos Mártires: a recusa do sacrifício, os tormentos, a prisão escura, a morte, o corvo que guardou o corpo e o corpo lançado ao mar que voltou à praia. É o relato antigo mais completo, poesia de um século depois, não ata do processo.',
        quando: 'c. 400 · Peristephanon V',
      ),
      SantoPost(
        titulo: 'Padroeiro de Lisboa',
        texto: 'Vicente é padroeiro de Lisboa, de Valência e de Saragoça, e figura na Ladainha dos Santos. A tradição lisboeta conta que as relíquias chegaram de barco no século XII, guardadas por corvos, imagem que ficou no brasão da cidade: o barco com dois corvos.',
        quando: 'Lisboa · tradição do século XII',
      ),
      SantoPost(
        titulo: 'Diácono mártir',
        texto: 'A Catholic Encyclopedia o chama o mártir mais renomado da Espanha e o representa com a dalmática de diácono, tendo por emblemas a cruz, o corvo, a grelha e a pira. É invocado por vinhateiros, oleiros e marinheiros, e a sua memória facultativa é em 22 de janeiro.',
        quando: '22 de janeiro',
      ),
    ],
    historia: [
      'Vicente foi diácono da Igreja de Saragoça, na Hispânia romana, e morreu mártir em Valência em 22 de janeiro de 304, na perseguição de Diocleciano. A Catholic Encyclopedia o apresenta como o mártir mais renomado da Espanha. Sobre o nascimento, as tradições divergem: a enciclopédia diz que nasceu em Saragoça, filho de Eutíquio e de Enola, natural de Osca, a atual Huesca, que também o reclama; outras referências o dão como natural de Huesca. O que a tradição conserva com constância é o seu ministério: formado sob o bispo Valério de Saragoça, foi ordenado diácono e, como o bispo tinha impedimento de fala, recebeu o encargo de pregar por ele em toda a diocese. Vicente era, na prática, a voz do seu bispo.',
      'Quando Diocleciano desencadeou a grande perseguição, o governador Daciano mandou prender Valério e Vicente e arrastá-los em correntes de Saragoça a Valência, onde ficaram presos por muito tempo. Diante do tribunal, segundo o relato antigo, foi o diácono quem falou, com uma firmeza que irritou o governador: Valério, velho, foi exilado, e Vicente ficou para os tormentos. Prudêncio, no hino V do Peristephanon, e as Atas posteriores descrevem a sequência: estendido no cavalete e rasgado com ganchos de ferro, deitado sobre uma grelha incandescente, lançado numa prisão escura sobre cacos de cerâmica. São relatos de um século ou mais depois dos fatos — o hino de Prudêncio é de cerca de 400, as Atas conservadas, dos séculos VIII ou IX — e este perfil os apresenta como a tradição antiga, não como transcrição do processo. O núcleo é firme: diácono de Saragoça, preso com o bispo, morto em Valência por recusar o sacrifício.',
      'O desfecho que Prudêncio e as Atas guardam tem uma ironia que a Igreja sempre sublinhou: vencido pela constância do mártir, Daciano mudou de tática e permitiu que os cristãos tratassem das feridas, esperando fazê-lo ceder pela brandura. Vicente morreu então em paz, sobre um leito macio, cercado pelos irmãos, em 22 de janeiro de 304. A tradição acrescenta que o corpo foi exposto e guardado por um corvo, lançado ao mar com uma pedra de moinho e devolvido pelas águas à praia, onde uma viúva piedosa o sepultou; restabelecida a paz, ergueu-se uma capela sobre os restos fora dos muros de Valência. O corvo, a pedra e o barco são o tecido da devoção posterior, e o perfil os registra como tradição.',
      'A veneração foi imediata e larga. Santo Agostinho pregou sobre Vicente na África no fim do século IV, com as Atas lidas na assembleia; Prudêncio cantou-o na Hispânia; o culto espalhou-se pela Gália e por todo o Ocidente, e Vicente entrou para a Ladainha dos Santos. É padroeiro de Valência, de Saragoça e de Lisboa, para onde a tradição conta que as relíquias foram trazidas de barco no século XII, acompanhadas por corvos, imagem perpetuada no brasão lisboeta. Não se conserva palavra segura sua — os diálogos diante de Daciano são obra de Prudêncio e das Atas tardias — e o perfil não inventa frase. A memória facultativa é em 22 de janeiro, dia da morte.',
    ],
    oracao: 'Deus onipotente e eterno, infundi benigno em nós o vosso Espírito, para que os nossos corações sejam possuídos por aquele amor forte com o qual o santo mártir Vicente venceu todos os tormentos do corpo. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta da memória facultativa de 22 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Dalmática de diácono com palma do martírio; corvo, grelha e pedra de moinho da tradição; o barco de Lisboa.',
  ),

  'Santo Ildefonso': SantoCompleto(
    arroba: '@ildefonso.detoledo',
    bio: 'Monge e arcebispo de Toledo na Espanha visigótica, defensor da virgindade perpétua de Maria. A tradição conta que Nossa Senhora lhe entregou uma casula em visão.',
    localAnos: 'Toledo, Espanha visigótica · c. 607-667',
    destaques: [
      SantoDestaque('Agali', [
        SantoTelaStory(
          'Monge junto a Toledo',
          'De família visigótica importante, fiz-me monge no mosteiro de Agali, perto de Toledo, contra a vontade dos meus. Ali me formei nas Escrituras e nos Padres.',
          quando: 'Agali, Toledo · século VII',
        ),
      ]),
      SantoDestaque('Arcebispo', [
        SantoTelaStory(
          'Sucessor do meu tio',
          'Em 657, morto meu tio, o arcebispo Santo Eugênio, sucedi-lhe na sé de Toledo, a cidade real dos visigodos. Governei a Igreja toledana por dez anos.',
          quando: 'Toledo · 657',
        ),
      ]),
      SantoDestaque('Defensor de Maria', [
        SantoTelaStory(
          'Escrevi pela virgindade de Maria',
          'Escrevi o livro Da virgindade perpétua de Santa Maria contra os que a negavam, respondendo a Joviniano, a Helvídio e a um terceiro adversário sem nome.',
          quando: 'Toledo · De virginitate perpetua',
        ),
      ]),
      SantoDestaque('A casula', [
        SantoTelaStory(
          'A veste da Senhora',
          'A tradição, escrita mais de um século depois, conta que na vigília de 18 de dezembro de 665 Nossa Senhora me apareceu na igreja e me entregou uma casula do tesouro do seu Filho, em recompensa pela defesa da sua virgindade.',
          quando: 'Toledo · 18 de dezembro de 665, segundo a tradição',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O que se sabe com certeza',
        texto: 'Os fatos seguros de Ildefonso vêm de duas fontes próximas: os escritos dele próprio e o breve Elogio que lhe dedicou Santo Juliano de Toledo, seu sucessor, na continuação do Dos homens ilustres. Tudo o mais — inclusive o discipulado junto a Santo Isidoro e os prodígios — foi acrescentado depois.',
        quando: 'Século VII · Juliano de Toledo',
      ),
      SantoPost(
        titulo: 'Escritor de Toledo',
        texto: 'Juliano dividiu as obras de Ildefonso em quatro grupos. Sobrevivem, entre outras, Da virgindade perpétua de Santa Maria, a obra mais conhecida, e o Dos homens ilustres, continuação em treze capítulos da obra de mesmo nome de Santo Isidoro, fonte importante para a Toledo dos séculos VI e VII.',
        quando: 'Toledo · obras conservadas',
      ),
      SantoPost(
        titulo: 'A tradição da casula',
        texto: 'No fim do século VIII, mais de cem anos depois da morte, o arcebispo Cixila escreveu uma vida mais ampla e nela entrou a história da casula: Maria desce, senta-se na cátedra episcopal e veste Ildefonso. O Martirológio Romano antigo guardou o relato; a catedral de Toledo ainda assinala o lugar na capela da Descensão. É tradição venerável, não fato examinado.',
        quando: 'Século VIII · vida de Cixila',
      ),
      SantoPost(
        titulo: 'Morte e relíquias',
        texto: 'Ildefonso morreu em 23 de janeiro de 667 e foi sepultado na basílica de Santa Leocádia, em Toledo. No século XIII o corpo foi encontrado na igreja de São Pedro de Zamora, para onde as relíquias tinham sido levadas, e Zamora o venera com Toledo, de que é padroeiro.',
        quando: '23 de janeiro de 667 · Toledo e Zamora',
      ),
    ],
    historia: [
      'Ildefonso nasceu em Toledo por volta de 607, de família visigótica importante, no tempo em que Toledo era a capital do reino visigodo da Hispânia. Jovem, fez-se monge no mosteiro de Agali, nos arredores da cidade, e ali se formou. A tradição posterior o fez discípulo de Santo Isidoro de Sevilha, e a entrada deste app o registra assim, mas as fontes próximas não o confirmam: o que se sabe com certeza vem dos escritos do próprio Ildefonso e do breve Elogio que Santo Juliano de Toledo, seu sucessor na sé, incluiu na continuação do Dos homens ilustres. Em 657, com a morte do tio, o arcebispo Santo Eugênio III, Ildefonso sucedeu-lhe como arcebispo metropolitano de Toledo e governou a Igreja toledana por dez anos, até a morte.',
      'Ildefonso é lembrado primeiro pela pena. Juliano dividiu as suas obras em quatro grupos, dos quais parte se perdeu. A mais conhecida é Da virgindade perpétua de Santa Maria contra três infiéis, defesa cerrada da virgindade perpétua de Maria contra Joviniano e Helvídio, autores do século IV que a negavam, e contra um terceiro adversário que ele não nomeia. A Catholic Encyclopedia acha o estilo empolado, mas reconhece nela o testemunho de um grande devoto da Mãe de Deus. Escreveu também o Dos homens ilustres, continuação em treze capítulos da obra de Santo Isidoro, que se tornou fonte importante para conhecer a Igreja de Toledo nos séculos VI e VII, além de obras sobre o batismo e a vida espiritual. Foi um bispo escritor, no centro de uma corte e de uma Igreja que se pensavam em latim.',
      'A fama que atravessou os séculos, porém, veio de dois prodígios que só aparecem na vida escrita no fim do século VIII pelo arcebispo Cixila, mais de cem anos depois da morte. Nela, Santa Leocádia, mártir de Toledo, levanta-se do túmulo para agradecer a Ildefonso a devoção à Mãe de Deus; e na vigília de 18 de dezembro de 665, festa da Expectação da Virgem, Maria aparece-lhe na igreja, senta-se na cátedra episcopal e entrega-lhe uma casula brilhante do tesouro do Filho, para usar nas festas marianas, chamando-o seu capelão e notário fiel. O Martirológio Romano antigo incorporou o relato à entrada de 23 de janeiro, a catedral de Toledo guarda a capela da Descensão no lugar da aparição, e pintores como El Greco e Velázquez fixaram a cena. Este perfil a apresenta como o que é: tradição venerável e tardia, nunca examinada formalmente, que diz em imagem o que os escritos atestam em fato, a devoção de Ildefonso a Maria.',
      'Ildefonso morreu em 23 de janeiro de 667 e foi sepultado na basílica de Santa Leocádia, em Toledo. Com as invasões dos séculos seguintes, as relíquias foram levadas para o norte e, no século XIII, o corpo foi encontrado na igreja de São Pedro de Zamora, onde permanece venerado; os relicários foram abertos diante de reis em 1427, 1522, 1554 e 1602, segundo a Catholic Encyclopedia. É padroeiro de Toledo e de Zamora, e a festa guarda-se em 23 de janeiro, dia da morte, no Martirológio, fora do calendário geral romano — por isso este perfil não traz coleta da memória. Não se conserva frase segura sua fora das obras, e o perfil não inventa: fica o arcebispo que escreveu pela virgindade de Maria e a quem a Espanha atribuiu a casula descida do céu.',
    ],
    oracao: '',
    atributos: 'Vestes de arcebispo recebendo a casula das mãos de Maria, na tradição; livro da defesa da virgindade de Maria; a catedral de Toledo.',
  ),

  'São Francisco de Sales': SantoCompleto(
    arroba: '@francisco.desales',
    bio: 'Bispo de Genebra e Doutor da Igreja, mestre da santidade para quem vive no mundo. Autor da Introdução à Vida Devota e cofundador da Visitação com Santa Joana de Chantal.',
    localAnos: 'Sabóia · Annecy e Genebra · 1567-1622',
    destaques: [
      SantoDestaque('Padua', [
        SantoTelaStory(
          'Doutor em leis, padre por vocação',
          'Estudei em Paris e Padua e doutorei-me em direito civil e canônico em 1592. Recusei o casamento arranjado e o lugar no Senado: em 18 de dezembro de 1593 fui ordenado padre em Annecy.',
          quando: 'Padua e Annecy · 1592-1593',
        ),
      ]),
      SantoDestaque('Chablais', [
        SantoTelaStory(
          'Folhas debaixo das portas',
          'Voluntário para o Chablais calvinista, preguei quase sem ouvintes no começo. Passei a escrever folhas soltas com a doutrina e a fazê-las chegar às casas. Em poucos anos, a região voltou em grande parte à fé católica.',
          quando: 'Chablais · 1594-1598',
        ),
      ]),
      SantoDestaque('Bispo em Annecy', [
        SantoTelaStory(
          'Bispo de Genebra, morando em Annecy',
          'Consagrado bispo de Genebra em 1602, fixei residência em Annecy, porque Genebra era protestante. Visitei paróquias, catequizei crianças e adultos e dirigi almas por carta, sem conta.',
          quando: 'Annecy · 1602-1622',
        ),
      ]),
      SantoDestaque('Visitação', [
        SantoTelaStory(
          'Com Joana de Chantal',
          'Conheci a baronesa viúva Joana Francisca de Chantal pregando a Quaresma em Dijon, em 1604. Em 6 de junho de 1610 fundamos em Annecy a Visitação de Santa Maria.',
          quando: 'Dijon e Annecy · 1604 e 1610',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Tudo pelo amor',
        texto: '«É preciso fazer tudo pelo amor e nada pela força» — frase de Francisco de Sales em carta a Santa Joana Francisca de Chantal, de 14 de outubro de 1604, sobre a tentação e a liberdade espiritual, em tradução própria. A forma curta que corre por aí, «nada pela força, tudo pelo amor», resume essa carta.',
        quando: 'Frase · carta de 14 de outubro de 1604',
      ),
      SantoPost(
        titulo: 'Introdução à Vida Devota',
        texto: 'Publicada em 1609, a Introdução à Vida Devota, a Filoteia, nasceu de cartas de direção a uma leiga casada e ensinou o que então soava novo: a perfeição espiritual é possível para quem vive ocupado com os afazeres do mundo, e não só para quem se retira dele. A Britannica a chama clássico da devoção.',
        quando: '1609 · Filoteia',
      ),
      SantoPost(
        titulo: 'Tratado do Amor de Deus',
        texto: 'Em 1616 saiu o Tratado do Amor de Deus, a sua obra maior de teologia espiritual, escrita para as irmãs da Visitação e para as almas avançadas. No mesmo ano, a Visitação tornou-se ordem de clausura sob a Regra de Santo Agostinho, por insistência do arcebispo de Lião.',
        quando: '1616 · Tratado e Visitação',
      ),
      SantoPost(
        titulo: 'Doutor e padroeiro dos jornalistas',
        texto: 'Francisco morreu em Lião em 28 de dezembro de 1622 e foi sepultado em Annecy. Canonizado em 1665, foi declarado Doutor da Igreja em 1877, o primeiro escritor em francês a receber o título, e Pio XI o fez padroeiro dos escritores e jornalistas em 1923, ele que evangelizara o Chablais com folhas impressas.',
        quando: '1665 · 1877 · 1923',
      ),
    ],
    historia: [
      'Francisco de Sales nasceu em 21 de agosto de 1567 no castelo de Sales, perto de Thorens, na Sabóia, filho mais velho de família nobre. Estudou em Paris e na Universidade de Padua, onde se doutorou em direito civil e canônico em 1592. O pai destinava-lhe uma carreira no Senado e um casamento vantajoso; Francisco recusou os dois e foi ordenado padre em Annecy em 18 de dezembro de 1593. A vocação tinha sido provada cedo por uma crise espiritual profunda nos anos de estudo, da qual saiu com uma confiança serena na misericórdia de Deus, marca de toda a sua direção de almas.',
      'Em 1594, voluntariou-se para a missão do Chablais, região ao sul do lago de Genebra que se tornara calvinista sob ocupação de Berna e acabava de voltar ao duque católico da Sabóia. Acompanhado apenas por um primo padre e morando na fortaleza de Allinges, descia a Thonon para pregar e, por muito tempo, quase ninguém vinha. Mudou de método: passou a escrever folhas soltas refutando os erros e expondo a doutrina, fazendo-as chegar às casas, os textos depois reunidos como Controvérsias. Por volta de 1598, a maior parte do Chablais tinha voltado à Igreja Católica. Em 8 de dezembro de 1602 foi consagrado bispo de Genebra, mas, sendo Genebra protestante, residiu em Annecy e governou a diocese por vinte anos, com visitas pastorais, catequese de crianças e adultos e uma direção espiritual por cartas que alcançava meia Europa.',
      'Pregando a Quaresma de 1604 em Dijon, conheceu Joana Francisca Frémyot, baronesa viúva de Chantal, e tornou-se seu diretor espiritual; a correspondência dos dois é um clássico da direção de almas. Juntos fundaram em Annecy, em 6 de junho de 1610, a Ordem da Visitação de Santa Maria, pensada primeiro para obras de caridade nas casas e hospitais e depois, a partir de 1616, ordem de clausura sob a Regra de Santo Agostinho. Os livros fizeram o resto: a Introdução à Vida Devota, de 1609, nascida de cartas a uma leiga casada, ensinou que a santidade cabe em todos os estados de vida, no casamento, na corte e no quartel, e não só no mosteiro; o Tratado do Amor de Deus, de 1616, expôs a teologia desse caminho. A sua espiritualidade é a da mansidão: fazer tudo pelo amor e nada pela força, como escreveu a Joana de Chantal em 1604.',
      'Francisco morreu em Lião em 28 de dezembro de 1622, acompanhando o duque da Sabóia, e foi sepultado em Annecy, na igreja da Visitação. A memória guarda-se em 24 de janeiro, ligada à trasladação do corpo para Annecy; no calendário antigo era em 29 de janeiro. Beatificado em 1661 e canonizado em 1665, foi declarado Doutor da Igreja por Pio IX em 1877, o primeiro escritor em língua francesa a receber o título, segundo a Britannica, e Pio XI o constituiu padroeiro dos escritores e jornalistas em 1923, justo reconhecimento ao missionário das folhas soltas. A coleta da sua memória resume o programa: Deus quis que ele se fizesse tudo para todos para a salvação das almas.',
    ],
    oracao: 'Ó Deus, que para a salvação das almas quisestes que o bispo São Francisco se fizesse tudo para todos, concedei benigno que, a seu exemplo, mostremos sempre a mansidão da vossa caridade no serviço dos irmãos. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta da memória de 24 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Vestes de bispo com livro aberto, a Filoteia; coração inflamado coroado de espinhos na iconografia salesiana; a pena de escritor.',
  ),

  'Conversão de São Paulo': SantoCompleto(
    arroba: '@paulo.apostolo',
    bio: 'Saulo de Tarso, fariseu e perseguidor dos cristãos, derrubado pela luz no caminho de Damasco. Tornou-se o Apóstolo dos gentios e autor de cartas do Novo Testamento.',
    localAnos: 'Tarso · Damasco · Mediterrâneo · Roma · século I',
    destaques: [
      SantoDestaque('Perseguidor', [
        SantoTelaStory(
          'Guardava as capas',
          'Fariseu zeloso, eu perseguia a Igreja: estava presente no apedrejamento de Estêvão, guardando as capas dos que o matavam, e assolava os discípulos em Jerusalém.',
          quando: 'Jerusalém · At 7-8',
        ),
      ]),
      SantoDestaque('Damasco', [
        SantoTelaStory(
          'Saulo, Saulo, por que me persegues?',
          'A caminho de Damasco com cartas para prender os cristãos, uma luz do céu me envolveu ao meio-dia e caí por terra. Ouvi a voz: «Eu sou Jesus, a quem tu persegues». Levantei-me cego.',
          quando: 'Caminho de Damasco · At 9',
        ),
      ]),
      SantoDestaque('Ananias', [
        SantoTelaStory(
          'Três dias cego',
          'Levaram-me pela mão a Damasco. Três dias sem ver, sem comer nem beber, até Ananias impor-me as mãos e chamar-me irmão. Caíram-me como escamas dos olhos e fui batizado.',
          quando: 'Damasco · At 9,10-19',
        ),
      ]),
      SantoDestaque('O cesto', [
        SantoTelaStory(
          'Descido pela muralha',
          'Comecei a pregar nas sinagogas que Jesus é o Filho de Deus, e logo quiseram matar-me. Os discípulos desceram-me de noite num cesto pela muralha de Damasco.',
          quando: 'Damasco · At 9,23-25',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Já não sou eu que vivo',
        texto: '«Já não sou eu que vivo, é Cristo que vive em mim» — São Paulo, na Carta aos Gálatas, 2,20, falando da própria conversão: crucificado com Cristo, a vida que agora vive na carne vive-a na fé do Filho de Deus. É a frase que este app já guarda para ele, tirada das suas próprias cartas.',
        quando: 'Frase · Gl 2,20',
      ),
      SantoPost(
        titulo: 'Três anos depois',
        texto: 'Paulo conta ele mesmo, na Carta aos Gálatas, que depois da revelação do Filho retirou-se para a Arábia, voltou a Damasco e só três anos depois subiu a Jerusalém para conhecer Pedro. As cartas são a fonte mais antiga da sua vida, anteriores aos Atos dos Apóstolos.',
        quando: 'Gl 1,15-18',
      ),
      SantoPost(
        titulo: 'Apóstolo dos gentios',
        texto: 'De Antioquia, Paulo partiu em viagens missionárias por Chipre, Ásia Menor e Grécia, fundando comunidades e escrevendo-lhes cartas. No concílio de Jerusalém, defendeu com Barnabé que os gentios convertidos não deviam ser obrigados à circuncisão. Apedrejado em Listra e dado por morto, levantou-se e continuou.',
        quando: 'At 13-15 · Listra',
      ),
      SantoPost(
        titulo: 'Roma e o martírio',
        texto: 'Preso em Jerusalém e detido em Cesareia, Paulo, cidadão romano, apelou para César e foi levado a Roma, com naufrágio em Malta pelo caminho. Os Atos terminam com ele pregando em Roma sem impedimento. A tradição antiga, recolhida por Eusébio, diz que foi decapitado em Roma sob Nero, nos anos sessenta do século I; a basílica de São Paulo fora dos muros guarda o seu túmulo.',
        quando: 'At 27-28 · Roma, anos 60',
      ),
    ],
    historia: [
      'Paulo nasceu Saulo, em Tarso da Cilícia, judeu da tribo de Benjamim e cidadão romano, formado como fariseu. Zeloso da Lei, tornou-se perseguidor da Igreja nascente: os Atos dos Apóstolos o colocam presente ao apedrejamento de Estêvão, guardando as capas dos executores, e assolando os discípulos em Jerusalém, arrastando homens e mulheres para a prisão. Ele mesmo o confessa nas cartas: perseguiu a Igreja de Deus e tentou destruí-la, adiantando-se no judaísmo a muitos da sua idade. É esse homem que a festa de 25 de janeiro celebra convertido, e o perfil centra-se aí, sem deixar de contar a vida inteira.',
      'A caminho de Damasco, com cartas do sumo sacerdote para prender os cristãos das sinagogas, Saulo foi envolvido por uma luz do céu, caiu por terra e ouviu a voz: «Saulo, Saulo, por que me persegues?» — «Eu sou Jesus, a quem tu persegues». Os Atos contam o episódio três vezes, nos capítulos 9, 22 e 26, com pequenas variações de detalhe e acordo total na substância; Paulo, nas cartas, fala dele com sobriedade: Deus revelou-lhe o Filho para que o anunciasse entre os gentios. Cego por três dias em Damasco, foi curado e batizado por Ananias, discípulo que a princípio objetou à missão, e começou logo a pregar nas sinagogas que Jesus é o Filho de Deus. A data exata é incerta: as referências colocam a conversão nos anos trinta do século I, a Catholic Encyclopedia propõe o ano 35. O dia 25 de janeiro não é a data histórica do fato: o Martirológio antigo já o assinalava, e a enciclopédia católica vê razões para crer que a data guardava originalmente uma trasladação das relíquias de Paulo em Roma. Hoje a festa fecha a Semana de Oração pela Unidade dos Cristãos.',
      'Convertido, Paulo não subiu logo a Jerusalém: retirou-se para a Arábia, voltou a Damasco, escapou descido num cesto pela muralha e só três anos depois conheceu Pedro, como conta na Carta aos Gálatas. Barnabé foi buscá-lo a Tarso e levou-o para Antioquia, de onde partiu nas viagens missionárias que os Atos narram: Chipre e a Ásia Menor, depois a Grécia, fundando comunidades de judeus e gentios e escrevendo-lhes as cartas que são os escritos cristãos mais antigos conservados. No chamado concílio de Jerusalém, defendeu que os gentios não fossem obrigados à circuncisão, e o seu apostolado entre as nações deu-lhe o título de Apóstolo dos gentios. Apedrejado em Listra, açoitado, preso várias vezes, ele próprio fez o catálogo dos trabalhos e perigos na Segunda Carta aos Coríntios.',
      'Preso em Jerusalém, detido dois anos em Cesareia, Paulo apelou para César como cidadão romano e foi enviado a Roma, sobrevivendo ao naufrágio em Malta. Os Atos terminam com ele em Roma, em prisão domiciliar, pregando o Reino sem impedimento, e calam o fim. A Primeira Carta de Clemente, do fim do século I, diz que ele ensinou a justiça ao mundo inteiro, chegou aos confins do Ocidente e sofreu o martírio; Eusébio, no século IV, recolhe a tradição de que foi decapitado em Roma sob Nero, como Pedro foi crucificado, nos anos sessenta, entre 64 e 67 segundo as cronologias. O túmulo junto à Via Ostiense é guardado pela basílica de São Paulo fora dos muros. A Igreja celebra-o com Pedro em 29 de junho e, em 25 de janeiro, celebra a conversão: o perseguidor derrubado pela luz, que depois escreveu: «Já não sou eu que vivo, é Cristo que vive em mim».',
    ],
    oracao: 'Ó Deus, que ensinastes o mundo inteiro pela pregação do bem-aventurado Paulo apóstolo, concedei-nos, nós vos pedimos, que nós, que hoje celebramos a sua conversão, caminhando segundo os seus exemplos, sejamos no mundo testemunhas da vossa verdade. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta da festa de 25 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Espada e livro das cartas; a luz do caminho de Damasco; a basílica fora dos muros, em Roma.',
  ),
  'São Timóteo': SantoCompleto(
    arroba: '@timoteo.deefeso',
    bio: 'Filho de mãe judia e pai grego, discípulo e colaborador mais próximo de São Paulo, destinatário de duas cartas pastorais. A tradição o faz primeiro bispo de Éfeso e mártir.',
    localAnos: 'Listra · Éfeso · século I',
    destaques: [
      SantoDestaque('Listra', [
        SantoTelaStory(
          'A fé da minha avó e da minha mãe',
          'Nasci em Listra, na Licaônia, de mãe judia, Eunice, e pai grego. Paulo lembra a fé sincera que habitou primeiro na minha avó Loide e na minha mãe, e que desde criança conheço as Sagradas Escrituras.',
          quando: 'Listra · At 16,1; 2Tm 1,5; 3,15',
        ),
      ]),
      SantoDestaque('Com Paulo', [
        SantoTelaStory(
          'Circuncidado para a missão',
          'Quando Paulo voltou a Listra, os irmãos davam bom testemunho de mim. Ele quis levar-me consigo e circuncidou-me por causa dos judeus da região, que sabiam que meu pai era grego.',
          quando: 'Listra · At 16,1-3',
        ),
      ]),
      SantoDestaque('Enviado', [
        SantoTelaStory(
          'Fiquei em Bereia, fui a Tessalônica',
          'Acompanhei Paulo pela Macedônia e pela Grécia. Fiquei com Silas em Bereia quando ele partiu para Atenas, e depois fui enviado a Tessalônica para confirmar os irmãos na tribulação.',
          quando: 'Bereia e Tessalônica · At 17; 1Ts 3,1-6',
        ),
      ]),
      SantoDestaque('Éfeso', [
        SantoTelaStory(
          'Fiquei em Éfeso',
          'Paulo pediu-me que permanecesse em Éfeso para ordenar a alguns que não ensinassem doutrina diferente. A imposição das mãos, com a profecia dos presbíteros, marcou o meu ministério.',
          quando: 'Éfeso · 1Tm 1,3; 4,14',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Palavra de Paulo a Timóteo',
        texto: '«Ninguém despreze a tua juventude; sê, ao contrário, modelo dos fiéis na palavra, no comportamento, na caridade, na fé, na pureza» — é São Paulo quem escreve a Timóteo, na Primeira Carta, 4,12, em tradução própria. Não é frase de Timóteo: é a exortação que ele recebeu e que a Igreja guarda com o nome dele.',
        quando: 'Frase de Paulo · 1Tm 4,12',
      ),
      SantoPost(
        titulo: 'Coautor das cartas',
        texto: 'O nome de Timóteo aparece ao lado do de Paulo na abertura de seis cartas: as duas aos Tessalonicenses, a Segunda aos Coríntios, as aos Filipenses e aos Colossenses e o bilhete a Filemon. Era o colaborador que Paulo enviava adiante, como a Corinto, ou deixava para confirmar uma comunidade nova.',
        quando: 'Século I · aberturas das cartas paulinas',
      ),
      SantoPost(
        titulo: 'Solto da prisão',
        texto: 'A Carta aos Hebreus, no fecho, avisa: «Sabei que o nosso irmão Timóteo foi posto em liberdade; se ele vier depressa, irei ver-vos com ele» (Hb 13,23). É a última notícia bíblica dele: esteve preso por causa do Evangelho e foi solto. Onde e quando, o texto não diz.',
        quando: 'Hb 13,23',
      ),
      SantoPost(
        titulo: 'Primeiro bispo de Éfeso',
        texto: 'Eusébio de Cesareia, na História Eclesiástica (III, 4), recolhe a tradição de que Timóteo foi o primeiro a receber o episcopado da comunidade de Éfeso. A Paixão grega tardia, atribuída a um sucessor e conservada séculos depois, conta que, já velho, foi espancado até a morte ao opor-se a uma procissão pagã em Éfeso, em 22 de janeiro, por volta do ano 97. É tradição venerável, não registro contemporâneo.',
        quando: 'Éfeso · Eusébio, HE III, 4; Paixão tardia',
      ),
    ],
    historia: [
      'Timóteo nasceu em Listra, na Licaônia, na Ásia Menor, filho de mãe judia, Eunice, e de pai grego. A fé chegou-lhe por casa: Paulo escreve-lhe lembrando a fé sincera que habitou primeiro na avó Loide e na mãe Eunice, e que desde a infância ele conhecia as Sagradas Escrituras. Quando Paulo passou por Listra na primeira viagem, a família já cria; quando voltou, por volta do ano 50, Timóteo era bem falado pelos irmãos de Listra e de Icônio, e o Apóstolo quis levá-lo consigo. Para não fechar as portas das sinagogas, circuncidou-o, porque todos sabiam que o pai era grego. É um gesto que resume o lugar dele na missão: ponte entre o mundo judeu da mãe e o mundo grego do pai.',
      'Daí em diante, Timóteo é a sombra fiel de Paulo. Acompanhou-o pela Macedônia e pela Grécia, ficou com Silas em Bereia quando Paulo fugiu para Atenas, foi enviado de volta a Tessalônica para confirmar os novos cristãos perseguidos e trouxe a Paulo, em Corinto, as boas notícias daquela comunidade, que estão na origem da Primeira Carta aos Tessalonicenses. Paulo enviou-o adiante para a Macedônia com Erasto, chamou-o de filho amado e fiel no Senhor ao mandá-lo a Corinto, e o seu nome abre, ao lado do de Paulo, seis cartas do Novo Testamento. Nenhum colaborador aparece tanto, e nenhum foi tão enviado: Timóteo era o homem que Paulo mandava quando não podia ir, e deixava quando precisava partir.',
      'As duas cartas que levam o nome dele como destinatário, a Primeira e a Segunda a Timóteo, são as chamadas cartas pastorais, com a Carta a Tito. Nelas, Paulo deixa Timóteo em Éfeso para conter os falsos mestres, dá-lhe critérios para presbíteros e diáconos, viúvas e ricos, e exorta-o a reavivar o dom recebido pela imposição das mãos. A Segunda Carta é a mais pessoal: Paulo, preso e prevendo o fim, pede-lhe que venha depressa, que traga a capa deixada em Trôade, os livros e sobretudo os pergaminhos, e confessa que só Lucas está com ele. A Carta aos Hebreus acrescenta a última notícia: Timóteo foi posto em liberdade. Depois disso, a Escritura cala.',
      'O que se sabe depois vem da tradição da Igreja. Eusébio de Cesareia registra que Timóteo foi o primeiro bispo de Éfeso, a grande cidade de Ártemis onde Paulo pregara por anos. Uma Paixão grega tardia, atribuída a Polícrates, bispo de Éfeso do fim do século II, mas conservada em forma muito posterior, conta que João evangelista viveu com Timóteo em Éfeso, que Timóteo governou a Igreja até passar dos oitenta anos e que, ao tentar deter uma procissão pagã com máscaras e ídolos, foi espancado pela multidão e morreu em 22 de janeiro, por volta do ano 97, sob Nerva ou no fim de Domiciano. A Catholic Encyclopedia recolhe o relato com cautela, e este perfil o apresenta como tradição. As relíquias foram levadas para Constantinopla em 356, sob Constâncio. A Igreja celebra Timóteo com Tito em 26 de janeiro, memória comum dos dois filhos espirituais de Paulo, cada um com o seu perfil neste app.',
    ],
    oracao: 'Ó Deus, que ornastes os bem-aventurados Timóteo e Tito com virtudes apostólicas, concedei, pela intercessão de ambos, que, vivendo justa e piedosamente neste mundo, mereçamos chegar à pátria celeste. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta conjunta da memória de 26 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Vestes de bispo com as cartas de Paulo; a pedra ou a clava do martírio na tradição de Éfeso; a cidade de Éfeso ao fundo.',
  ),

  'São Tito': SantoCompleto(
    arroba: '@tito.decreta',
    bio: 'Grego convertido por São Paulo, seu colaborador de confiança em Corinto e organizador das Igrejas de Creta. Destinatário de uma das cartas pastorais.',
    localAnos: 'Creta · Corinto · Dalmácia · século I',
    destaques: [
      SantoDestaque('Jerusalém', [
        SantoTelaStory(
          'Grego, e não fui circuncidado',
          'Paulo levou-me consigo a Jerusalém quando se discutia a liberdade dos gentios. Eu era grego, e ninguém me obrigou a circuncidar-me: a minha presença era a prova viva do Evangelho da graça.',
          quando: 'Jerusalém · Gl 2,1-3',
        ),
      ]),
      SantoDestaque('Corinto', [
        SantoTelaStory(
          'A carta das lágrimas',
          'Paulo enviou-me a Corinto no meio da crise, com uma carta severa, e esperou-me ansioso em Trôade e na Macedônia. Voltei com a notícia de que os coríntios se tinham arrependido, e isso consolou-o.',
          quando: 'Corinto e Macedônia · 2Cor 2,12-13; 7,5-16',
        ),
      ]),
      SantoDestaque('A coleta', [
        SantoTelaStory(
          'Comecei a coleta, voltei para acabá-la',
          'Em Corinto, comecei a coleta para os pobres de Jerusalém. Paulo pediu-me que voltasse e a levasse a termo, como obra de graça, com a mesma diligência com que eu tinha começado.',
          quando: 'Corinto · 2Cor 8,6.16-17',
        ),
      ]),
      SantoDestaque('Creta', [
        SantoTelaStory(
          'Deixado em Creta',
          'Paulo deixou-me em Creta para pôr em ordem o que faltava e estabelecer presbíteros em cada cidade. Depois chamou-me a Nicópolis, para passar o inverno com ele.',
          quando: 'Creta e Nicópolis · Tt 1,5; 3,12',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Palavra de Paulo a Tito',
        texto: '«A Tito, meu verdadeiro filho na fé comum: graça e paz da parte de Deus Pai e de Cristo Jesus, nosso Salvador» — é assim que São Paulo abre a carta que lhe escreveu (Tt 1,4), em tradução própria. Não é frase de Tito: é o nome que Paulo lhe dá, filho na fé, como também chamava Timóteo.',
        quando: 'Frase de Paulo · Tt 1,4',
      ),
      SantoPost(
        titulo: 'O homem das missões difíceis',
        texto: 'Tito nunca é nomeado nos Atos dos Apóstolos, mas as cartas de Paulo o mostram nas missões mais delicadas: Jerusalém, para a questão da circuncisão; Corinto, duas vezes, na crise e na coleta para os pobres. Paulo chama-o seu companheiro e colaborador junto dos coríntios (2Cor 8,23).',
        quando: 'Século I · Gl 2; 2Cor 7-8',
      ),
      SantoPost(
        titulo: 'Para a Dalmácia',
        texto: 'A última notícia bíblica de Tito está na Segunda Carta a Timóteo: «Tito partiu para a Dalmácia» (2Tm 4,10), na costa do Adriático, enquanto Paulo, preso, via os colaboradores partirem um a um. A carta a Tito já o tinha chamado a Nicópolis, no Epiro, para o inverno.',
        quando: '2Tm 4,10 · Tt 3,12',
      ),
      SantoPost(
        titulo: 'Primeiro bispo de Creta',
        texto: 'Eusébio de Cesareia, na História Eclesiástica (III, 4), recolhe a tradição de que Tito recebeu o episcopado das Igrejas de Creta, como Timóteo o de Éfeso. A tradição antiga, recolhida pela Catholic Encyclopedia, diz que ele permaneceu em Creta depois da morte de Paulo e ali morreu com mais de noventa anos. A basílica de São Tito em Gortina, antiga capital da ilha, data dos séculos IV-V.',
        quando: 'Creta · Eusébio, HE III, 4; Gortina',
      ),
    ],
    historia: [
      'Tito era grego, nascido gentio, e foi convertido por Paulo, que o chama meu verdadeiro filho na fé comum. Não se conhece a cidade onde nasceu nem a família: tudo o que se sabe dele vem das cartas de Paulo, porque os Atos dos Apóstolos, curiosamente, nunca o nomeiam. Ele entra na história no momento mais tenso da Igreja nascente: Paulo levou-o consigo a Jerusalém, com Barnabé, quando se decidiu se os gentios convertidos deviam ser circuncidados e guardar a Lei de Moisés. Tito, grego e incircunciso, não foi obrigado a circuncidar-se. A presença dele na assembleia era um argumento de carne e osso: Deus tinha dado o Espírito também aos gentios, sem passar pela circuncisão.',
      'Anos depois, Tito tornou-se o homem de confiança de Paulo para Corinto, a comunidade mais difícil. Quando a relação entre Paulo e os coríntios azedou, foi Tito quem levou a carta severa, a carta escrita com muitas lágrimas, e quem trouxe de volta a notícia do arrependimento. Paulo conta que, não o encontrando em Trôade, partiu inquieto para a Macedônia, e que Deus o consolou com a chegada de Tito e com a consolação que Tito recebera dos coríntios. Foi também Tito quem começou em Corinto a coleta para os pobres de Jerusalém e quem Paulo enviou de novo, com dois irmãos, para a levar a termo sem que ninguém pudesse acusar a administração do dinheiro. Companheiro e colaborador, chama-lhe Paulo, com um zelo que Deus pôs no coração dele.',
      'A carta que leva o nome de Tito mostra a última missão que a Escritura lhe conhece no Mediterrâneo oriental: Paulo deixou-o em Creta para pôr em ordem o que faltava e estabelecer presbíteros em cada cidade, com critérios severos de conduta, numa ilha cuja fama os próprios poetas resumiam no dito que Paulo cita, cretenses sempre mentirosos. A carta é breve, três capítulos, e junta ordem da Igreja, refutação dos falsos mestres e um dos resumos mais luminosos da graça: manifestou-se a bondade de Deus, nosso Salvador, e o seu amor pelos homens. No fecho, Paulo chama Tito a Nicópolis, no Epiro, para passar o inverno, quando Ártemas ou Tíquico chegassem para o substituir. A Segunda Carta a Timóteo dá a notícia final: Tito partiu para a Dalmácia. Depois, silêncio bíblico.',
      'A tradição da Igreja completou o retrato. Eusébio de Cesareia registra que Tito recebeu o episcopado das Igrejas de Creta, o primeiro da ilha, com sede em Gortina, a capital romana, onde se levantou uma basílica com o nome dele já nos séculos IV ou V. A tradição recolhida pela Catholic Encyclopedia e por Butler diz que ele voltou a Creta depois da Dalmácia, ali firmou a fé na ilha e nas ilhas vizinhas e morreu em idade avançada, com mais de noventa anos, alguns dizem noventa e quatro, sem martírio: uma morte feliz depois de uma vida laboriosa. O corpo era venerado na catedral de Gortina; destruída a cidade pelos sarracenos no século IX, perderam-se as relíquias, e a cabeça, segundo a tradição, foi levada para Veneza, para a basílica de São Marcos. A Igreja celebra Tito com Timóteo em 26 de janeiro, os dois filhos espirituais de Paulo, cada um com o seu perfil neste app.',
    ],
    oracao: 'Ó Deus, que ornastes os bem-aventurados Timóteo e Tito com virtudes apostólicas, concedei, pela intercessão de ambos, que, vivendo justa e piedosamente neste mundo, mereçamos chegar à pátria celeste. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta conjunta da memória de 26 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Vestes de bispo com a carta de Paulo; a ilha de Creta e a basílica de Gortina; sem palma, pois a tradição o faz morrer em paz, já velho.',
  ),

  'Santa Ângela Mérici': SantoCompleto(
    arroba: '@angela.merici',
    bio: 'Terciária franciscana de Desenzano e Bréscia, fundadora da Companhia de Santa Úrsula em 1535, origem das Ursulinas. Consagrou mulheres sem clausura para educar as meninas.',
    localAnos: 'Desenzano e Bréscia, Itália · 1474-1540',
    destaques: [
      SantoDestaque('Desenzano', [
        SantoTelaStory(
          'Órfã aos dez anos',
          'Nasci em Desenzano, à beira do lago de Garda, e fiquei órfã aos dez anos. Fui viver com um tio em Salò, com a minha irmã mais velha, e fiz-me terciária de São Francisco.',
          quando: 'Desenzano e Salò · c. 1484',
        ),
      ]),
      SantoDestaque('Meninas', [
        SantoTelaStory(
          'Ensinava as meninas da vizinhança',
          'Em casa, reunia as meninas do lugar e ensinava-lhes os elementos da fé cristã. O fruto foi tanto que me chamaram a Bréscia para fazer o mesmo.',
          quando: 'Desenzano e Bréscia · desde 1516 em Bréscia',
        ),
      ]),
      SantoDestaque('Peregrina', [
        SantoTelaStory(
          'Cega em Creta, a caminho da Terra Santa',
          'Em 1524, em peregrinação à Terra Santa, fiquei cega de repente na ilha de Creta e segui viagem assim. Na volta, rezando diante de um crucifixo no mesmo lugar, recuperei a vista, contam as minhas biografias.',
          quando: 'Creta e Terra Santa · 1524',
        ),
      ]),
      SantoDestaque('Santa Afra', [
        SantoTelaStory(
          'Um quartinho junto a Santa Afra',
          'Nos últimos anos vivi num quartinho junto à igreja de Santa Afra, em Bréscia. Ali recebia as minhas filhas, ditei a Regra, os Conselhos e o Testamento, e ali morri.',
          quando: 'Bréscia · até 27 de janeiro de 1540',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'Com bondade e mansidão',
        texto: '«Conseguireis mais com bondade e mansidão do que com dureza e repreensões ásperas» — Santa Ângela Mérici, nos Conselhos às líderes da Companhia, segundo preceito, em tradução própria a partir da tradução inglesa das Ursulinas da União Romana, feita do manuscrito dos Arquivos Vaticanos. Ângela ditava; quem escrevia era o secretário, Gabriel Cozzano.',
        quando: 'Frase · Conselhos, segundo preceito',
      ),
      SantoPost(
        titulo: '25 de novembro de 1535',
        texto: 'Em 25 de novembro de 1535, festa de Santa Catarina, Ângela e as companheiras consagraram-se a Deus em Bréscia e nasceu a Companhia de Santa Úrsula. As fontes divergem no número: a Catholic Encyclopedia fala de doze virgens escolhidas; a Britannica e a tradição ursulina, de vinte e oito companheiras. A Regra foi aprovada pelo bispo de Bréscia em 1536 e Ângela, eleita superiora em 1537.',
        quando: 'Bréscia · 25 de novembro de 1535',
      ),
      SantoPost(
        titulo: 'Sem clausura, sem hábito',
        texto: 'A novidade da Companhia era radical para a época: as consagradas não faziam votos formais, não usavam hábito e não viviam atrás de muros. Cada uma ficava na própria casa, com a família, e servia no bairro, ensinando as meninas e cuidando dos pobres e doentes. Era uma consagração no meio do mundo, séculos antes de a Igreja a reconhecer como forma própria.',
        quando: '1535 · Companhia de Santa Úrsula',
      ),
      SantoPost(
        titulo: 'Canonizada em 1807',
        texto: 'Ângela morreu em Bréscia em 27 de janeiro de 1540 e foi sepultada na igreja de Santa Afra. Beatificada em 1768 por Clemente XIII, foi canonizada por Pio VII em 24 de maio de 1807. A memória facultativa guarda-se em 27 de janeiro, dia da morte; a Catholic Encyclopedia ainda a registrava em 31 de maio, data antiga depois transferida.',
        quando: '1540 · 1768 · 1807',
      ),
    ],
    historia: [
      'Ângela Mérici nasceu em 21 de março de 1474 em Desenzano, pequena cidade na margem sudoeste do lago de Garda, na Lombardia, então terra da República de Veneza. Ficou órfã aos dez anos e foi viver com a irmã mais velha em casa de um tio, em Salò, onde as duas levaram vida recolhida e piedosa. Jovem, Ângela fez-se terciária de São Francisco, leiga consagrada sem deixar o mundo, e em Desenzano começou a reunir as meninas da vizinhança para lhes ensinar os elementos da fé cristã. Os biógrafos contam que, em êxtase, teve a visão de uma escada entre o céu e a terra, com anjos e virgens subindo dois a dois, e que a irmã falecida lhe anunciou que fundaria uma companhia de virgens consagradas. É o relato da tradição biográfica, que lê a fundação de 1535, mais de quarenta anos depois, como cumprimento da visão.',
      'Em 1516, Ângela mudou-se para Bréscia, a princípio para consolar uma viúva que perdera a família, segundo algumas fontes, ou convidada pelo fruto da sua escola de Desenzano, segundo a Catholic Encyclopedia. Em Bréscia ganhou fama de santidade e de conselho sábio: gente de todas as condições procurava-a para direção espiritual, e em torno dela formou-se um círculo de mulheres, muitas filhas de famílias ricas, algumas órfãs como ela. Peregrinou à Terra Santa em 1524, e as biografias contam que ficou cega de repente em Creta, seguiu viagem até os lugares santos sem ver e recuperou a vista na volta, rezando diante de um crucifixo no mesmo lugar onde a perdera. No ano santo de 1525 foi a Roma ganhar as indulgências, e o papa Clemente VII, que ouvira falar da sua santidade e do seu sucesso como mestra das meninas, convidou-a a ficar em Roma. Ângela, que fugia da publicidade, voltou para Bréscia.',
      'A obra da vida nasceu tarde, quando ela já passava dos sessenta anos. Em 25 de novembro de 1535, junto à igreja de Santa Afra, em Bréscia, Ângela e as companheiras consagraram-se a Deus e fundaram a Companhia de Santa Úrsula, nome tomado da virgem mártir venerada como padroeira das jovens. As fontes divergem no número das fundadoras: a Catholic Encyclopedia fala de doze virgens escolhidas; a Britannica e a tradição das Ursulinas, de vinte e oito companheiras que assinaram o livro da Companhia. O desenho era sem precedente entre os institutos femininos aprovados: sem votos formais, sem hábito, sem clausura, cada consagrada permanecendo na própria casa e servindo no meio do povo, ensinando as meninas, sobretudo as pobres, e cuidando dos doentes. A Regra foi aprovada pelo bispo de Bréscia em 1536, e em 1537 as irmãs elegeram Ângela superiora, cargo que exerceu até a morte. A aprovação papal da Companhia veio em 1544, já depois dela, com a bula Regimini Universalis Ecclesiae de Paulo III.',
      'Nos últimos anos, Ângela ditou ao secretário Gabriel Cozzano os três escritos que a Igreja guarda como o seu testamento espiritual: a Regra da Companhia, os Conselhos às líderes, as colonelle, e o Testamento, ou Legados, às senhoras governadoras. Quem os lê ouve a voz falada, com repetições para insistir e listas que terminam em sobretudo. O coração é o governo pela caridade: ter cada filha gravada na mente e no coração, não só o nome, mas a situação e o caráter; conseguir mais com bondade e mansidão do que com dureza; não querer nada pela força, porque Deus, diz ela, dispôs todas as coisas com suavidade e a ninguém força, só propõe, convida e aconselha. Ângela morreu em Bréscia em 27 de janeiro de 1540 e foi sepultada em Santa Afra. Beatificada em 1768 e canonizada em 1807, é a mãe das Ursulinas, que se tornaram a ordem feminina de ensino mais antiga da Igreja e espalharam escolas de meninas pelo mundo. A coleta da sua memória pede que ela não cesse de nos recomendar à compaixão de Deus.',
    ],
    oracao: 'Não cesse, Senhor, nós vos pedimos, a bem-aventurada virgem Ângela de nos recomendar à vossa compaixão, para que, seguindo os ensinamentos da sua caridade e prudência, possamos guardar a vossa doutrina e professá-la com a vida. Por nosso Senhor Jesus Cristo, vosso Filho, que convosco vive e reina na unidade do Espírito Santo, Deus, por todos os séculos dos séculos. (Coleta da memória facultativa de 27 de janeiro, tradução de trabalho do Missale Romanum)',
    atributos: 'Véu de terciária franciscana com livro e meninas ao redor, mestra; a escada da visão com virgens e anjos; a igreja de Santa Afra, em Bréscia.',
  ),

  'São Valério': SantoCompleto(
    arroba: '@valerio.detreveris',
    bio: 'Segundo bispo de Tréveris, a grande cidade romana do Mosela, sucessor de Santo Euchário e antecessor de São Materno. A história dele chega por tradição tardia, aqui apresentada como tradição.',
    localAnos: 'Tréveris, no Mosela · séculos III-IV, segundo as listas',
    destaques: [
      SantoDestaque('Os três enviados', [
        SantoTelaStory(
          'Enviado com Euchário e Materno',
          'A tradição tardia conta que São Pedro nos enviou à Gália: Euchário como bispo, eu como diácono e Materno como subdiácono, para pregar o Evangelho. É o relato que Tréveris guardou dos seus fundadores.',
          quando: 'Segundo a lenda antiga de Tréveris',
        ),
      ]),
      SantoDestaque('O bordão', [
        SantoTelaStory(
          'Materno morreu no caminho',
          'A lenda conta que Materno morreu em Ehl, na Alsácia, e que voltamos a Pedro, que nos deu o seu bordão pastoral. Tocado com ele, Materno, já há quarenta dias no túmulo, voltou à vida.',
          quando: 'Ehl, Alsácia · segundo a lenda',
        ),
      ]),
      SantoDestaque('Tréveris', [
        SantoTelaStory(
          'Sucessor de Euchário',
          'Chegados a Tréveris, a evangelização avançou e Euchário fez da cidade a sua sede. A tradição diz que um anjo lhe anunciou a morte e me apontou como sucessor. Fui bispo por quinze anos.',
          quando: 'Tréveris · segundo a tradição',
        ),
      ]),
      SantoDestaque('São Matias', [
        SantoTelaStory(
          'Meu túmulo junto a Euchário',
          'Fui sepultado fora dos muros, onde hoje fica a abadia de São Matias de Tréveris, ao lado de Euchário. Ali os peregrinos veneram os dois primeiros bispos da cidade.',
          quando: 'Tréveris · abadia de São Matias',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O que dizem as listas',
        texto: 'As listas episcopais de Tréveris colocam Valério logo depois de Euchário, o primeiro bispo, e antes de Materno, o terceiro, que a tradição liga também a Colônia e a Tongeren. As datas variam muito: há quem o ponha por volta de 250 e quem ponha a morte por volta de 320. A Catholic Encyclopedia situa Euchário na segunda metade do século III.',
        quando: 'Séculos III-IV · listas de Tréveris',
      ),
      SantoPost(
        titulo: 'A crónica de Tréveris',
        texto: 'O relato completo dos três enviados de Pedro vem da Gesta Treverorum, a crónica de Tréveris escrita no mosteiro de São Matias, com uma ampliação atribuída ao monge Goldscher, por volta de 1130, quase mil anos depois dos fatos. A Catholic Encyclopedia a descreve como mistura curiosa de verdade e erro, escrita quando os relatos antigos já se tinham perdido.',
        quando: 'Século XII · Gesta Treverorum',
      ),
      SantoPost(
        titulo: 'Missionários depois de 250',
        texto: 'A crítica histórica, recolhida pela Catholic Encyclopedia, conclui que os primeiros missionários cristãos chegaram à Gália, à qual Tréveris pertencia, não antes de cerca de 250. Por isso, a maioria dos historiadores situa Euchário, Valério e Materno depois dessa data, e não no século I, como a lenda do envio por Pedro afirmava.',
        quando: 'Crítica histórica · Gália, depois de 250',
      ),
      SantoPost(
        titulo: 'No Martirológio em 29 de janeiro',
        texto: 'Valério aparece nos martirológios antigos, inclusive no calendário de São Vilibrordo, entre os santos de janeiro, e o Martirológio Romano o inscreve em 29 de janeiro como bispo de Tréveris, discípulo de São Pedro segundo a fórmula antiga. O culto é antigo e contínuo, mesmo que a biografia seja lendária nos detalhes.',
        quando: '29 de janeiro · Martirológio Romano',
      ),
    ],
    historia: [
      'Valério é venerado como o segundo bispo de Tréveris, a grande cidade romana às margens do Mosela, hoje na Alemanha, então na Gália Bélgica. Nas listas episcopais da cidade, ele vem depois de Santo Euchário, o primeiro bispo, e antes de São Materno, o terceiro. Sobre as datas, as fontes divergem largamente: a Catholic Encyclopedia situa Euchário na segunda metade do século III; há listas que fazem Valério suceder-lhe por volta de 250 e outras que põem a morte dele por volta de 320. O que a Igreja guarda com segurança é o nome, a ordem na sucessão e o culto antigo: Valério já aparece nos martirológios mais antigos, inclusive no calendário de São Vilibrordo, e o Martirológio Romano o celebra em 29 de janeiro. Este perfil apresenta a biografia como o que ela é, tradição tardia, sem fingir certeza onde não há.',
      'A história que Tréveris contou dos seus fundadores é a lenda dos três enviados de São Pedro. Segundo ela, Pedro enviou à Gália Euchário como bispo, Valério como diácono e Materno como subdiácono. No caminho, em Ehl, na Alsácia, Materno morreu; os dois companheiros voltaram a Roma e pediram a Pedro que o ressuscitasse, e Pedro entregou-lhes o seu bordão pastoral, com o qual, tocado o corpo já há quarenta dias no túmulo, Materno voltou à vida. Os gentios converteram-se em grande número, os três fundaram muitas igrejas e chegaram a Tréveris, onde a evangelização avançou tão depressa que Euchário fez da cidade a sua sede episcopal. Um anjo anunciou-lhe a morte próxima e apontou Valério como sucessor. Euchário morreu em 8 de dezembro, depois de vinte e cinco anos de episcopado; Valério foi bispo por quinze anos e foi sucedido por Materno, que entretanto fundara as dioceses de Colônia e de Tongeren e foi bispo ao todo por quarenta anos. O bordão de Pedro, dizia-se, guardou-se em Colônia até o fim do século X, quando a metade superior foi dada a Tréveris e depois levada para Praga pelo imperador Carlos IV.',
      'Essa narrativa, porém, foi escrita muito depois. Na Idade Média, como explica a Catholic Encyclopedia, era costume recuar a fundação de uma diocese o mais possível, para aumentar o prestígio e talvez os direitos dela; e com as devastações dos normandos, os relatos antigos mais fiáveis perderam-se. Quando as vidas dos fundadores foram reescritas, as lacunas foram preenchidas com combinações e lendas engenhosas. Foi assim que nasceu, no mosteiro de São Matias, junto a Tréveris, a Gesta Treverorum, a crónica da cidade, mistura curiosa de verdade e erro, com uma ampliação das vidas dos três santos atribuída ao monge Goldscher, por volta de 1130. A crítica posterior detetou contradições e inexatidões, e hoje é quase universalmente aceito que os primeiros missionários cristãos chegaram à Gália não antes de cerca de 250, mais de um século depois de Pedro. Os bolandistas e a maioria dos historiadores situam, por isso, Euchário, Valério e Materno depois de 250, ainda que nem todos considerem a data plenamente estabelecida.',
      'Nada disso apaga o que a lenda queria dizer e o culto conservou. Tréveris, que foi capital imperial romana e uma das cidades mais importantes do Ocidente, guardou a memória de que a sua fé vinha de Roma e de Pedro, e venerou os três primeiros bispos como pais da Igreja local. Os túmulos de Euchário e de Valério ficam na cripta da abadia de São Matias, fora dos antigos muros, destino de peregrinação até hoje, e a festa de Valério guarda-se em 29 de janeiro, entre a de Euchário, em 8 de dezembro, e a de Materno, em 14 de setembro. Não se conserva palavra nenhuma dele, nem coleta própria no calendário geral, e o perfil não inventa frase nem oração. Fica o bispo silencioso da sucessão de Tréveris: o companheiro fiel que recebeu a Igreja do primeiro bispo e a passou ao terceiro, evangelizando a região do Mosela nos séculos em que a fé criava raízes na Gália.',
    ],
    oracao: '',
    atributos: 'Vestes de bispo com báculo, ao lado de Euchário e Materno, os três fundadores de Tréveris; a abadia de São Matias e o rio Mosela.',
  ),

  'Santa Martina': SantoCompleto(
    arroba: '@martina.deroma',
    bio: 'Virgem e mártir romana do século III, segundo a tradição, padroeira de Roma com a igreja de São Lucas e Santa Martina junto ao Fórum. As Atas são tardias e aqui vão apresentadas como tradição.',
    localAnos: 'Roma · século III, segundo a tradição',
    destaques: [
      SantoDestaque('Filha de cônsul', [
        SantoTelaStory(
          'Órfã, dei os bens aos pobres',
          'A tradição conta que eu era filha de um cônsul romano, de família patrícia, e que, órfã ainda jovem, distribuí a herança aos pobres e cuidei de órfãos e viúvas.',
          quando: 'Roma · segundo as Atas tardias',
        ),
      ]),
      SantoDestaque('Não sacrifico', [
        SantoTelaStory(
          'Recusei o incenso aos ídolos',
          'Presa e levada diante do juiz, ordenaram-me sacrificar aos deuses. Recusei. As Atas contam que o templo de Apolo tremeu e a estátua caiu, e que vários carrascos se converteram.',
          quando: 'Roma · segundo as Atas tardias',
        ),
      ]),
      SantoDestaque('As feras e o fogo', [
        SantoTelaStory(
          'Os leões deitaram-se aos meus pés',
          'As Atas contam que fui rasgada com ganchos de ferro, lançada às feras, que não me tocaram, e posta sobre a fogueira, que me poupou. São os prodígios que a devoção posterior me atribuiu.',
          quando: 'Roma · segundo as Atas tardias',
        ),
      ]),
      SantoDestaque('A espada', [
        SantoTelaStory(
          'Decapitada por Cristo',
          'Por fim, segundo a tradição, fui decapitada, por volta do ano 228, sob o imperador Alexandre Severo. O Martirológio antigo resume: submetida a vários tormentos, enfim decapitada pelo nome de Cristo.',
          quando: 'Roma · c. 228, segundo a tradição',
        ),
      ]),
    ],
    posts: [
      SantoPost(
        titulo: 'O culto é o fato antigo',
        texto: 'A evidência histórica mais antiga de Martina não é uma biografia, é um culto: no século VII, o papa Honório I ergueu uma igreja em honra dela junto ao Fórum Romano, e a festa já se celebrava no século VIII. O Martirológio Romano atual a lembra em palavras breves: em Roma, comemoração de Santa Martina, virgem e mártir.',
        quando: 'Século VII · igreja junto ao Fórum',
      ),
      SantoPost(
        titulo: 'Atas tardias e enfeitadas',
        texto: 'Os relatos do martírio de Martina são tardios e cheios de maravilhas: ganchos de ferro, leões mansos, fogueira que poupa, carrascos convertidos, leite em vez de sangue. Historiadores como o cardeal Barónio já os julgaram sem valor histórico nos acréscimos. Este perfil os apresenta como tradição devocional, não como registro do processo.',
        quando: 'Atas tardias · crítica de Barónio',
      ),
      SantoPost(
        titulo: '25 de outubro de 1634',
        texto: 'Em 25 de outubro de 1634, na restauração da cripta da antiga igreja junto ao Fórum, perto da prisão Mamertina, foram encontrados restos atribuídos a Martina, com os mártires Concordio e Epifânio. O papa Urbano VIII, devoto dela, fez restaurar a igreja de São Lucas e Santa Martina por Pietro da Cortona, reviveu a devoção e compôs hinos em honra dela.',
        quando: 'Roma · 25 de outubro de 1634',
      ),
      SantoPost(
        titulo: 'Padroeira de Roma',
        texto: 'Martina é contada entre as padroeiras de Roma, ao lado de Pedro e Paulo na devoção popular, e a sua igreja, São Lucas e Santa Martina, ergue-se entre o Fórum Romano e o Fórum de César, junto ao arco de Septímio Severo. Em 1730, fragmentos das relíquias foram levados para Martina Franca, na Puglia, que a tomou por copadroeira.',
        quando: 'Roma e Martina Franca · 1730',
      ),
    ],
    historia: [
      'Martina é venerada em Roma como virgem e mártir do século III, e a sua festa guarda-se em 30 de janeiro. Sobre a vida dela, é preciso dizer com honestidade o que as fontes permitem: não há relato contemporâneo, e as Atas do martírio que circulam são tardias e enfeitadas de maravilhas. O fato historicamente sólido é o culto antigo e contínuo no coração de Roma. A evidência mais antiga data do século VII, quando o papa Honório I ergueu uma igreja em honra dela junto ao Fórum Romano; a festa já se celebrava no século VIII. O Martirológio Romano atual, com a sobriedade que a reforma lhe deu, lembra-a em poucas palavras: em Roma, comemoração de Santa Martina, virgem e mártir. Este perfil conta a tradição como tradição e o culto como fato.',
      'A tradição, recolhida nas Atas tardias e no Martirológio antigo, faz de Martina filha de um cônsul romano, de família patrícia, órfã ainda jovem, que distribuiu a herança aos pobres e se dedicou a órfãos e viúvas. Presa por professar abertamente a fé, foi levada diante do juiz Ulpio, sob o imperador Alexandre Severo, e ordenada a sacrificar aos ídolos. Recusou, e seguiram-se os tormentos que as Atas enumeram: açoites, ganchos de ferro rasgando a carne, as feras do anfiteatro que não a tocaram e se deitaram aos seus pés, a fogueira que a poupou e queimou os espectadores, carrascos que se converteram diante da constância dela e foram eles mesmos decapitados. Uma versão acrescenta o terremoto que derrubou o templo e a estátua de Apolo quando lhe exigiram o incenso; outra, que do pescoço cortado correu leite em vez de sangue, sinal de pureza que a hagiografia atribui a outras virgens mártires. Por fim, foi decapitada, por volta de 226 ou, mais provavelmente segundo as referências, de 228. Há ainda divergência sobre o lugar: uma tradição aponta o décimo marco da Via Ostiense, onde depois se ergueu uma igreja hoje desaparecida; outra, a cidade de Óstia, de onde o corpo teria sido trazido a Roma.',
      'Os historiadores tratam esses relatos com reserva antiga. O cardeal Barónio, nos Anais, já julgava os acréscimos das Atas sem valor histórico, e a data tradicional tem um problema conhecido: o reinado de Alexandre Severo foi relativamente tolerante com os cristãos, o que torna uma perseguição oficial em Roma, por volta de 228, difícil de encaixar. Houve até quem duvidasse da existência dela, notando que o nome Martina deriva de Marte. A Igreja, que não canoniza lendas, manteve o que podia manter com verdade: a comemoração de uma virgem e mártir romana, com culto antiquíssimo junto ao Fórum, e retirou do Martirológio os detalhes que não se sustentam. É essa a linha deste perfil: nem fingir certeza sobre os tormentos, nem apagar a memória que Roma guarda há mais de mil e trezentos anos.',
      'O culto teve um segundo nascimento no século XVII. A igreja de Santa Martina, restaurada no século XIII e entregue em 1588 à Academia de São Lucas, dos pintores, passou a chamar-se São Lucas e Santa Martina. Em 25 de outubro de 1634, durante a restauração da cripta dirigida por Pietro da Cortona, presidente da Academia, foram encontrados restos atribuídos a Martina e aos mártires Concordio e Epifânio. O papa Urbano VIII, que tinha devoção pessoal por ela, celebrou a descoberta, fez reconstruir a igreja, uma das joias do barroco romano entre o Fórum e o arco de Septímio Severo, compôs hinos para o ofício dela exaltando pureza, caridade e coragem, e fixou a festa em 30 de janeiro. Martina é contada entre as padroeiras de Roma e, desde 1730, quando o cardeal Tommaso Innico Caracciolo enviou fragmentos das relíquias à sua cidade natal, também copadroeira de Martina Franca, na Puglia. Não se conserva palavra dela, nem coleta própria no calendário geral, e o perfil não inventa frase nem oração.',
    ],
    oracao: '',
    atributos: 'Palma do martírio e espada da decapitação; leão deitado aos pés e ganchos de ferro das Atas; a igreja de São Lucas e Santa Martina junto ao Fórum Romano.',
  ),
};

/// Completo pelo nome exato da base; null enquanto a leva não chega.
SantoCompleto? santoCompletoPorNome(String nome) => santosCompletos[nome];
