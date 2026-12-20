/// Catálogo de cantos do Caminho: 242 cantos, só nomes e etapa (metadados
/// factuais), com títulos exatos do Ressuscitou no portal do Caminho no
/// Brasil (cn.org.br) e, no bloco litúrgico sem lista no portal, do índice
/// público Brasília 2017. Sem letras, partituras ou gravações. Créditos e
/// fontes na página de créditos. Conferência: cantos-conferencia.md.
library;

class CantoCaminho {
  const CantoCaminho({
    required this.nome,
    required this.etapa,
    required this.cor,
    this.momento = '',
  });
  final String nome;
  final String etapa;

  /// Cor do cartão do canto no Ressuscitou: Branco no
  /// Pré-catecumenato, Azul no Catecumenato, Verde na Eleição e
  /// Amarelo na Liturgia (portal cn.org.br e introdução do livro).
  final String cor;
  final String momento;
}

const catalogoCantosCaminho = <CantoCaminho>[
  CantoCaminho(
    nome: 'A cabana dos pastores',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'A ceifa das nações',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'A cordeira de Deus',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'A Espada', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'A marcha é dura',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'A ninguém demos ocasião de tropeço',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'A ti levanto meus olhos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'A Ti, Senhor, com minha voz gritando imploro',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'A Ti, Senhor levanto minha alma',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'A Ti, Senhor, se deve o louvor em Sião',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'À vítima pascal',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'A voz do meu amado',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Abba, Pai', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'Abraão', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Aclamai o Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Akedá', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Alçai ó portas',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Alegria, Nasceu O Salvador',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Aleluia! Bendizei o Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Aleluia! Já chegou o reino',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Aleluia! Louvai o Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Amo o Senhor', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'Ao despertar', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'As armas da luz',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Assim fala o amém',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Até quando?', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'Ave Maria I', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Ave Maria II (1984)',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Babilônia criminal',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Balaão', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Bendirei o Senhor em todo tempo',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Bendita és tu, Maria',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Bendito seja Deus',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Bendito sejas, Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Bendize, minha alma, a Iahweh',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Benedictus', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Canta a Iahweh, Jerusalém',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Cantai A Deus', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Cântico de Ana',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Cântico dos três jovens',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Canto de Moisés',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Caritas Christi urget nos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Carmen 63', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Chegue à tua presença meu clamor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Como a corça', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Como condenados a morte',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Como é maravilhoso',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Como ovelha que vê',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Como são amáveis tuas moradas',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Confessei a ti o meu pecado',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Consolai o meu povo',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Cristo É A Luz',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Dayenu', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'De profundis', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Dia de repouso',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Diante dos anjos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Diz o Senhor ao meu Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Dizei aos de coração cansado',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'É paciente', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Eis-me aqui que venho em breve',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Eis o meu servo',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Eli, Eli, lamá sabactani',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Em meio a multidão',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Em Tua luz, Senhor, vemos a luz',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Em uma noite escura',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Encontraram-se dois anjos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Esconde-me no oculto de tua tenda',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Escutai ilhas de longe',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Esperei, esperei no Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Estão rotas minhas ataduras',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Este é o dia que fez o Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Este é o meu mandamento',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Estendo minhas mãos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Estou chamando-Te',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Eu Te amo, Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Eu venho reunir',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Evenu Shalom alehem',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Exultai, justos, no Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Felicidade para o homem',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Feliz o homem', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Filhas de Jerusalém',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Foge, ó meu amado',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Graças a Iahweh',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Gritai jubilosos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Hino à caridade',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Hino a Cristo luz',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Hino a Kenosis',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Hino da Ascensão',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Hino da Páscoa',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Hino do Advento',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Iahweh, Tu és meu Deus',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Ide e anunciai a meus irmãos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Impropérios', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Já vem o meu Deus',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Jerusalém reconstruída',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Jesus percorria todas as cidades',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Leva-me ao céu',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Levanto os meus olhos para os montes',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Louvai o Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Louvai o Senhor nos céus',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Magnificat', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Maria, casa da benção',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Maria de Jasna Göra',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Maria, Mãe da Igreja',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Maria, Mãe do caminho ardente',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Maria, pequena Maria',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Maria, pomba incorrupta',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Misericórdia minha, misericórdia',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Mostrar-me-ás o caminho da vida',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Muito me perseguiram',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Não está aqui, ressuscitou',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Não há nele aparência',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Noli me tangere',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Ó céus, chovei do alto',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'O combate escatológico',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Ó Deus, pelo Teu nome, salva-me',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Ó Deus, Tu és meu Deus',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'O Espírito do Senhor está sobre mim',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Ó Jesus, meu amor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'O lagareiro', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'O Messias, leão para vencer',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Ó morte, onde está a tua vitória?',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'O néscio pensa que Deus não existe',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'O povo que caminhava nas trevas',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'O Senhor anuncia uma notícia',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'O Senhor é meu pastor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'O Senhor é minha luz e salvação',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'O Senhor me deu',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Ó Senhor, nosso Deus',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Olhai que estupendo',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Os meninos de Belém',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Para ti morada santa',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Pentecostes', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Por amor de meus amigos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Por que confabulam as nações?',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Por que esta noite é diferente',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Porque o meu jugo é suave',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Quando Israel saiu do Egito',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Quando o Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Que estupendo, que alegria',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Quem é esta que sobe do deserto',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Quem nos separará',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Quero andar', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'Quero cantar', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'Ressuscitou', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'Resurrexit', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'Salve Rainha', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Salve Rainha dos céus',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Se hoje escutardes a sua voz',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Se me refugiei no Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Se o Senhor não constrói a casa',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Se vós ressuscitastes com Cristo',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Seduziste-me Senhor',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Senhor, ajuda-me a não duvidar de Ti',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Senhor, não me corrijas na tua cólera',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Sequência De Corpus Christi',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Sermão da montanha',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Shlom-lej Mariam',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Sião, mãe de todos os povos',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Só a só', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Sobe Deus entre aclamações',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Stabat Mater dolorosa',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Tu cobriste de vergonha a morte',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Tu és digno de receber o livro',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Tu és formoso', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Tu que és fiel',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Um grande sinal',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Um rebento brota do tronco de Jessé',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Uri, uri, uri urá',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Vamos já, pastores',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Vem do Líbano', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Vem, Espírito Santo',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Vem, Filho do homem',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Vem o Senhor', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(nome: 'Veni Creator', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Virgem da maravilha',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Vivei alegres', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Vós sois a luz do mundo',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(
    nome: 'Vos tomarei dentre as nações',
    etapa: 'Pré-catecumenato',
    cor: 'Branco',
  ),
  CantoCaminho(nome: 'Zaqueu', etapa: 'Pré-catecumenato', cor: 'Branco'),
  CantoCaminho(
    nome: 'Como o impulso que sente a ira',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(nome: 'Débora', etapa: 'Catecumenato', cor: 'Azul'),
  CantoCaminho(
    nome: 'Eis que o nosso espelho é o Senhor',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(
    nome: 'Hino à cruz gloriosa',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(nome: 'Jacó', etapa: 'Catecumenato', cor: 'Azul'),
  CantoCaminho(
    nome: 'Não resistais ao mal',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(
    nome: 'Não sofras pelos malvados',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(
    nome: 'Ninguém pode servir a dois senhores',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(nome: 'O mesmo Deus', etapa: 'Catecumenato', cor: 'Azul'),
  CantoCaminho(nome: 'O semeador', etapa: 'Catecumenato', cor: 'Azul'),
  CantoCaminho(
    nome: 'Ó Senhor, meu coração não é pretensioso',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(nome: 'Quando dormia', etapa: 'Catecumenato', cor: 'Azul'),
  CantoCaminho(
    nome: 'Senhor, tu me escrutas e conheces',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(
    nome: 'Senta-te solitário e silencioso',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(nome: 'Shemá Israel', etapa: 'Catecumenato', cor: 'Azul'),
  CantoCaminho(
    nome: 'Tu és a minha esperança, Senhor',
    etapa: 'Catecumenato',
    cor: 'Azul',
  ),
  CantoCaminho(
    nome: 'Onde Te Escondeste, Amado',
    etapa: 'Eleição',
    cor: 'Verde',
  ),
  CantoCaminho(
    nome: 'Suba O Esposo Ao Lenho Do Seu Tálamo',
    etapa: 'Eleição',
    cor: 'Verde',
  ),
  CantoCaminho(
    nome: 'Como Lírio Entre Os Espinhos',
    etapa: 'Eleição',
    cor: 'Verde',
  ),
  CantoCaminho(nome: 'Roubaste o meu coração', etapa: 'Eleição', cor: 'Verde'),
  CantoCaminho(nome: 'Formosa és, amiga minha', etapa: 'Eleição', cor: 'Verde'),
  CantoCaminho(nome: 'Como escorre o mel', etapa: 'Eleição', cor: 'Verde'),
  CantoCaminho(nome: 'A pomba voou', etapa: 'Eleição', cor: 'Verde'),
  CantoCaminho(nome: 'À ceia do cordeiro', etapa: 'Eleição', cor: 'Verde'),
  CantoCaminho(
    nome: 'Salmodias Para As Laudes',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(nome: 'Salmodia Vi', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(
    nome: 'Salmodia Para O Rosário',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Salmodia Para O Evangelho',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Prefácio Para O Tempo Pascal',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Prefácio Para O Advento E Natal',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Celebração Penitencial',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(nome: 'Amém, amém, amém', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(
    nome: 'Aleluia interleccional (I)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Aleluia interleccional (II)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Aleluia interleccional (III)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(nome: 'Aleluia pascal', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Anáfora do sal', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(
    nome: 'Antífona - versículo antes do Evangelho (I)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Antífona - versículo antes do Evangelho (II)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(nome: 'Bênção da água', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Benção penitencial', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Cordeiro de Deus', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Credo', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(
    nome: 'Glória a Deus no alto do céu',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Hino das laudes de Pentecostes',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Ladainha penitencial I',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Ladainha penitencial II',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Oração Eucarística II (Prefácio)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Oração Eucarística II (Relato da instituição + Aclamação)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Oração Eucarística II (Doxologia quando o “Memorial e a oferenda” faz-se recitada)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Oração Eucarística II (Memorial, etc. até o final)',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(
    nome: 'Oração Eucarística IV',
    etapa: 'Liturgia',
    cor: 'Amarelo',
  ),
  CantoCaminho(nome: 'Orações Universais', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Pai nosso', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Pregão Pascal', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Santo 1982', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Santo 1988', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Santo Hebraico', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Santo Palestina 74', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Santo Palomeras 65', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Santo Roma 77', etapa: 'Liturgia', cor: 'Amarelo'),
  CantoCaminho(nome: 'Te Deum', etapa: 'Liturgia', cor: 'Amarelo'),
];

List<String> get etapasCantos {
  final etapas = <String>[];
  for (final canto in catalogoCantosCaminho) {
    if (!etapas.contains(canto.etapa)) etapas.add(canto.etapa);
  }
  return etapas;
}

List<CantoCaminho> cantosDaEtapa(String etapa) => [
  for (final canto in catalogoCantosCaminho)
    if (etapa.isEmpty || canto.etapa == etapa) canto,
];

CantoCaminho? cantoDoCatalogo(String nome) {
  for (final canto in catalogoCantosCaminho) {
    if (canto.nome == nome) return canto;
  }
  return null;
}

/// Página oficial do Ressuscitou no portal do Caminho no Brasil.
/// As letras são de direitos reservados e uso interno das
/// comunidades; o app abre o caminho oficial, sem copiar a letra.
String urlOficialCanto(CantoCaminho canto) => switch (canto.etapa) {
  'Pré-catecumenato' =>
    'https://cn.org.br/portal/ressuscitou-pre-catecumenato/',
  'Catecumenato' => 'https://cn.org.br/portal/ressuscitou-catecumenato/',
  'Eleição' => 'https://cn.org.br/portal/category/ressuscitou/eleicao/',
  'Liturgia' => 'https://cn.org.br/portal/category/ressuscitou/liturgia/',
  _ => 'https://cn.org.br/portal/category/ressuscitou/',
};

const urlAppRessuscitou =
    'https://play.google.com/store/apps/details?id=br.org.cn.ressuscitou';

/// Fundo do card na cor do canto, pastel para o texto escuro ler bem.
int corFundoCanto(String cor) => switch (cor) {
  'Branco' => 0xFFEDE6D6,
  'Azul' => 0xFFA9C6E8,
  'Verde' => 0xFFA8D5A2,
  'Amarelo' => 0xFFF2D98C,
  _ => 0xFF2A2E3D,
};
