/// Páginas completas de santos (leva martirológio 2026-12-22):
/// história em parágrafos próprios, oração tradicional, atributos
/// e pintura clássica real verificada (domínio público, sem marca
/// d'água; créditos em CREDITOS.md). A rotina diária vai completando
/// os demais; sem entrada aqui, a página mostra os fatos da base.
library;

/// Tela curta de um story do perfil do santo: situação real da
/// vida, contada em poucas linhas. Só fato verificado.
class SantoTelaStory {
  const SantoTelaStory(this.titulo, this.texto, {this.quando = ''});
  final String titulo;
  final String texto;
  final String quando; // ano/local, quando conhecido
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
};

/// Completo pelo nome exato da base; null enquanto a leva não chega.
SantoCompleto? santoCompletoPorNome(String nome) => santosCompletos[nome];
