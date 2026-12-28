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
};

/// Completo pelo nome exato da base; null enquanto a leva não chega.
SantoCompleto? santoCompletoPorNome(String nome) => santosCompletos[nome];
