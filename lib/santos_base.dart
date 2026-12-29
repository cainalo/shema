// Base verificável de santos: calendário CNBB, Martirológio Romano e
// Vatican News. Fatos curtos; incerteza explícita onde a tradição é
// tardia. Pesquisa em ~/workspace/shema-santos-base.md.

class SantoInfo {
  const SantoInfo(
    this.nome,
    this.data,
    this.grau,
    this.fatos, {
    this.frase = '',
    this.padroeiro = '',
    this.incerteza = '',
    this.fonte = '',
    this.tipo = '',
    this.historia = const [],
    this.oracao = '',
    this.atributos = '',
    this.imagem = '',
    this.imagemCredito = '',
  });
  final String nome; // exato como no calendário do app/CNBB
  final String data; // 'mes-dia' ou 'movel'
  final String grau;
  final List<String> fatos; // 3-4, pt-BR, curtos
  final String frase, padroeiro, incerteza, fonte;

  /// Martirológio: mártir, confessor, virgem, doutor, abade etc.
  final String tipo;

  /// História completa em parágrafos próprios (quando já escrita);
  /// vazia = a página mostra os fatos enquanto a leva não chega.
  final List<String> historia;

  /// Oração tradicional segura (texto antigo/domínio público).
  final String oracao;

  /// Atributos iconográficos verificados (ex.: lírio, livro, palma).
  final String atributos;

  /// Pintura clássica real verificada em assets/santos_b64/ (sem marca
  /// d'água, domínio público); crédito em [imagemCredito]/Créditos.
  final String imagem;
  final String imagemCredito;
}

const _cnbb =
    'https://www.cnbb.org.br/missal-romano-calendario-proprio-dos-santos-brasil/';
// fonte vazia = conferir ficha do dia no Vatican News Santo do Dia / Martirológio Romano

const santosBase = <SantoInfo>[
  SantoInfo(
    'Santa Maria, Mãe de Deus',
    '1-1',
    'Solenidade',
    [
      'Maria, mãe de Jesus, venerada com o título Theotókos (Mãe de Deus), definido no Concílio de Éfeso (431).',
      'Os Evangelhos a mostram no nascimento de Jesus, em Caná e junto à cruz (Lc 1-2; Jo 2; Jo 19).',
      'A solenidade abre o ano civil e está na Oitava do Natal.',
    ],
    frase: '«Eis a serva do Senhor; faça-se em mim segundo a tua palavra» (Lc 1,38).',
  ),
  SantoInfo('Conversão de São Paulo', '1-25', 'Festa', [
    'Saulo de Tarso perseguia os cristãos e converteu-se no caminho de Damasco (At 9).',
    'Tornou-se o Apóstolo dos gentios, com viagens missionárias pelo Mediterrâneo.',
    'Autor de cartas do Novo Testamento; martirizado em Roma, segundo a tradição, sob Nero (c. 64-67).',
  ], frase: '«Já não sou eu que vivo, é Cristo que vive em mim» (Gl 2,20).'),
  SantoInfo('Apresentação do Senhor', '2-2', 'Festa', [
    'Maria e José levam o menino Jesus ao Templo de Jerusalém, 40 dias após o nascimento (Lc 2,22-40).',
    'O ancião Simeão reconhece Jesus como «luz para iluminar as nações».',
    'É a festa das velas (Candelária), símbolo de Cristo luz.',
  ], frase: '«Agora, Senhor, podes deixar o teu servo ir em paz» (Lc 2,29).'),
  SantoInfo('Cátedra de São Pedro', '2-22', 'Festa', [
    'Celebra a missão de Pedro como primeiro entre os apóstolos (Mt 16,18-19).',
    'Pedro, pescador da Galileia, pregou em Jerusalém e, segundo a tradição, morreu mártir em Roma.',
    'A «cátedra» simboliza o magistério do bispo de Roma, sucessor de Pedro.',
  ]),
  SantoInfo('São José, esposo de Maria', '3-19', 'Solenidade', [
    'Carpinteiro de Nazaré, esposo de Maria e pai adotivo/legal de Jesus (Mt 1-2; Lc 2).',
    'Protegeu a família na fuga para o Egito; os Evangelhos não registram nenhuma palavra sua.',
    'Pio IX o proclamou padroeiro da Igreja universal (1870).',
  ], padroeiro: 'Igreja universal; trabalhadores e famílias (tradição).'),
  SantoInfo('Anunciação do Senhor', '3-25', 'Solenidade', [
    'O anjo Gabriel anuncia a Maria que conceberá Jesus pelo Espírito Santo (Lc 1,26-38).',
    'Festa celebrada 9 meses antes do Natal.',
    'Marca o «sim» de Maria, centro da devoção mariana.',
  ]),
  SantoInfo(
    'São Marcos, evangelista',
    '4-25',
    'Festa',
    [
      'Autor do Evangelho mais breve e, segundo a tradição, discípulo/intérprete de Pedro em Roma.',
      'Acompanhou Paulo e Barnabé em missão (At 12-13).',
      'A tradição o liga à fundação da Igreja de Alexandria, no Egito.',
    ],
    padroeiro: 'Veneza; notários (tradição).',
    incerteza: 'Detalhes da vida/martírio vêm de tradição posterior; o Evangelho é o dado central.',
  ),
  SantoInfo('São José Operário', '5-1', 'Memória facultativa', [
    'Mesmo São José de 19/3, celebrado como trabalhador por Pio XII em 1955.',
    'Data escolhida junto ao Dia do Trabalhador.',
    'Recorda a dignidade do trabalho manual.',
  ], padroeiro: 'Trabalhadores.'),
  SantoInfo(
    'São Filipe e São Tiago',
    '5-3',
    'Festa',
    [
      'Filipe, de Betsaida, apresentou Natanael a Jesus (Jo 1) e pediu «mostra-nos o Pai» (Jo 14).',
      'Tiago, «o Menor», parente do Senhor, liderou a Igreja de Jerusalém (At 15).',
      'A tradição atribui a Tiago a carta que leva seu nome.',
    ],
    incerteza:
        'Locais/modos de martírio são tradição, sem fonte contemporânea.',
  ),
  SantoInfo('São Matias, apóstolo', '5-14', 'Festa', [
    'Escolhido por sorteio para substituir Judas entre os Doze (At 1,15-26).',
    'Testemunha da vida de Jesus «desde o batismo de João até à Ascensão».',
    'Nada mais se sabe dele com segurança no Novo Testamento.',
  ], incerteza: 'Missões e martírio posteriores são tradição incerta.'),
  SantoInfo('Visitação de Maria', '5-31', 'Festa', [
    'Maria visita Isabel, grávida de João Batista, na região montanhosa da Judeia (Lc 1,39-56).',
    'Isabel a saúda como «mãe do meu Senhor».',
    'Maria canta o Magnificat, hino de louvor pelos pobres.',
  ], frase: '«A minha alma engrandece o Senhor» (Lc 1,46).'),
  SantoInfo(
    'São José de Anchieta',
    '6-9',
    'Memória (Próprio do Brasil)',
    [
      'Jesuíta nascido em Tenerife (1534), chegou ao Brasil em 1553; cofundador de São Paulo (1554).',
      'Aprendeu tupi e escreveu a primeira gramática dessa língua (1595); poeta e dramaturgo.',
      'Chamado «Apóstolo do Brasil»; canonizado por Francisco em 2014; co-padroeiro do Brasil (CNBB, 2015). Morreu em Reritiba/ES em 9/6/1597.',
    ],
    padroeiro: 'Co-padroeiro do Brasil; catequistas.',
    fonte: 'https://diocesecg.org/noticia/1956/09-de-junho-sao-jose-de-anchieta-co-padroeiro-do-brasil',
  ),
  SantoInfo('São Barnabé', '6-11', 'Memória', [
    'Levita de Chipre, vendeu um campo e deu o dinheiro aos apóstolos (At 4,36-37).',
    'Apresentou Paulo convertido à comunidade e missionou com ele (At 9; 13).',
    'Primo de Marcos; a tradição o faz mártir em Salamina, Chipre.',
  ], incerteza: 'Martírio é tradição; Atos é a fonte segura.'),
  SantoInfo(
    'Santo Antônio de Pádua',
    '6-13',
    'Memória',
    [
      'Nasceu Fernando em Lisboa (c. 1195), fez-se franciscano e pregou na Itália e França.',
      'Morreu perto de Pádua em 13/6/1231; canonizado em 1232 e Doutor da Igreja em 1946 (Doctor Evangelicus).',
      'Grande devoção no Brasil: festas juninas e padroeiro de muitos municípios.',
    ],
    padroeiro: 'Coisas perdidas e casamentos (devoção popular).',
    fonte: 'https://www.vatican.va/roman_curia/secretariat_state/card-casaroli/1981/documents/rc_seg-st_19810906_santo-antonio_po.html',
  ),
  SantoInfo('Natividade de São João Batista', '6-24', 'Solenidade', [
    'Filho de Zacarias e Isabel, parente de Jesus; seu nascimento é narrado em Lc 1.',
    'Pregou a conversão e batizou no Jordão; batizou Jesus.',
    'Decapitado por ordem de Herodes Antipas (Mc 6). Uma das poucas natividades celebradas, com Maria e Jesus.',
  ], frase: '«Eis o Cordeiro de Deus, que tira o pecado do mundo» (Jo 1,29).'),
  SantoInfo(
    'São Pedro e São Paulo, apóstolos',
    'movel',
    'Solenidade (domingo no Brasil)',
    [
      'Pedro: pescador, primeiro a confessar Jesus como Cristo; negou-o e foi reabilitado (Jo 21).',
      'Paulo: de perseguidor a Apóstolo dos gentios, autor de cartas fundamentais.',
      'Ambos martirizados em Roma sob Nero, segundo a tradição antiga; padroeiros de Roma.',
    ],
  ),
  SantoInfo(
    'São Tomé, apóstolo',
    '7-3',
    'Festa',
    [
      'Apóstolo que duvidou da Ressurreição até ver as chagas (Jo 20,24-29).',
      'A tradição o leva a evangelizar a Pérsia e a Índia, onde teria morrido mártir.',
      'Cristãos de tradição antiga na Índia se dizem «cristãos de São Tomé».',
    ],
    frase: '«Meu Senhor e meu Deus!» (Jo 20,28).',
    incerteza:
        'Missão na Índia é tradição antiga, sem documento contemporâneo.',
  ),
  SantoInfo(
    'Santa Paulina do Coração Agonizante de Jesus',
    '7-9',
    'Memória (Próprio do Brasil)',
    [
      'Amábile Lúcia Visintainer, nascida na Itália (1865), emigrou criança para Nova Trento/SC (1875).',
      'Fundou em 1890 a Congregação das Irmãzinhas da Imaculada Conceição, cuidando de doentes e pobres.',
      'Morreu em São Paulo em 9/7/1942; canonizada em 2002 por João Paulo II, primeira santa do Brasil (não nascida aqui).',
    ],
    fonte: 'https://www.diocesesaocarlos.org.br/congregacao-de-santa-paulina-celebra-ano-jubilar-de-sua-canonizacao/',
  ),
  SantoInfo(
    'São Bento',
    '7-11',
    'Memória',
    [
      'Monge italiano (c. 480-c. 547), pai do monaquismo ocidental; fundou Monte Cassino (c. 529).',
      'Escreveu a Regra de São Bento (73 capítulos), equilíbrio de oração, trabalho e leitura.',
      'Proclamado padroeiro da Europa por Paulo VI em 1964.',
    ],
    frase: '«Escuta, ó filho, os preceitos do mestre» (Regra, Prólogo). «Ora et labora» resume a Regra, mas não é frase literal dela.',
    padroeiro: 'Europa; monges.',
  ),
  SantoInfo(
    'Nossa Senhora do Carmo',
    '7-16',
    'Festa (atualizado, CNBB)',
    [
      'Título mariano ligado ao Monte Carmelo e à Ordem Carmelita.',
      'A devoção do escapulário se espalhou a partir do século XIII.',
      'No Brasil, padroeira de muitas paróquias e cidades.',
    ],
    incerteza: 'A aparição a São Simão Stock (1251) é tradição carmelita, sem prova contemporânea.',
  ),
  SantoInfo(
    'Bem-aventurado Inácio de Azevedo e companheiros mártires',
    '7-17',
    'Memória (Próprio do Brasil)',
    [
      'Jesuíta português martirizado em 1570 com 39 companheiros em viagem missionária ao Brasil.',
      'Atacados por corsários calvinistas perto das Canárias.',
      'Beatificados por Pio IX em 1854.',
    ],
    fonte: _cnbb,
  ),
  SantoInfo(
    'Santa Maria Madalena',
    '7-22',
    'Festa',
    [
      'Discípula de Jesus, curada por ele; esteve junto à cruz (Lc 8; Jo 19).',
      'Primeira testemunha da Ressurreição no Evangelho de João (Jo 20).',
      'Francisco elevou sua memória a festa em 2016, «apóstola dos apóstolos».',
    ],
    frase: '«Rabbuni!» — «Mestre!» (Jo 20,16).',
    incerteza: 'Não confundir com a pecadora anônima de Lc 7: a identificação é tradição posterior, hoje não sustentada.',
  ),
  SantoInfo(
    'São Tiago, apóstolo',
    '7-25',
    'Festa',
    [
      'Filho de Zebedeu, irmão de João; um dos três mais próximos de Jesus.',
      'Primeiro apóstolo martirizado, morto por Herodes Agripa (At 12,2, c. 44).',
      'A tradição liga seu túmulo a Santiago de Compostela, meta de peregrinação.',
    ],
    padroeiro: 'Espanha; peregrinos (tradição).',
    incerteza:
        'Pregação na Espanha e túmulo em Compostela são tradição medieval.',
  ),
  SantoInfo(
    'São Joaquim e Sant’Ana',
    '7-26',
    'Memória',
    [
      'Pais de Maria, avós de Jesus, segundo a tradição.',
      'Ana é muito invocada no Brasil como padroeira de avós e gestantes (devoção popular).',
      'Não são nomeados nos Evangelhos canônicos.',
    ],
    incerteza: 'Nomes e história vêm de evangelhos apócrifos (séc. II); tratar como tradição, não fato bíblico.',
  ),
  SantoInfo(
    'Santa Marta, Maria e Lázaro',
    '7-29',
    'Memória',
    [
      'Irmãos de Betânia, amigos de Jesus (Lc 10; Jo 11-12).',
      'Marta servia e confessou a fé na ressurreição; Maria ouvia aos pés de Jesus.',
      'Lázaro foi ressuscitado por Jesus segundo Jo 11.',
    ],
    frase: '«Eu creio que tu és o Cristo, o Filho de Deus» (Jo 11,27, Marta).',
  ),
  SantoInfo('Transfiguração do Senhor', '8-6', 'Festa', [
    'Jesus se transfigura diante de Pedro, Tiago e João no monte (Mt 17; Mc 9; Lc 9).',
    'Moisés e Elias aparecem conversando com ele.',
    'A voz do Pai o proclama Filho amado: «Escutai-o».',
  ]),
  SantoInfo(
    'São Lourenço',
    '8-10',
    'Festa',
    [
      'Diácono de Roma, martirizado em 258 na perseguição de Valeriano.',
      'A tradição diz que apresentou os pobres como «tesouro da Igreja».',
      'Um dos mártires romanos mais venerados; basílica de São Lourenço fora dos Muros.',
    ],
    padroeiro: 'Diáconos; cozinheiros (tradição).',
    incerteza: 'O martírio na grelha é relato tradicional posterior.',
  ),
  SantoInfo(
    'Santa Dulce Lopes Pontes',
    '8-13',
    'Memória (Próprio do Brasil)',
    [
      'Maria Rita Lopes Pontes, nascida em Salvador em 26/5/1914; Irmã Dulce, «Anjo Bom da Bahia».',
      'Dedicou a vida aos pobres e doentes; suas Obras Sociais seguem em Salvador.',
      'Morreu em 13/3/1992 (festa em 13/8, dia do hábito); canonizada em 2019, primeira santa nascida no Brasil.',
    ],
    fonte: 'https://www.cnbb.org.br/igreja-no-brasil-celebra-a-canonizacao-de-santa-dulce-dos-pobres-no-proximo-domingo-13/',
  ),
  SantoInfo('Assunção de Maria', 'movel', 'Solenidade (domingo no Brasil)', [
    'Dogma definido por Pio XII em 1950: Maria foi elevada de corpo e alma à glória celeste.',
    'Celebrada em 15/8 no calendário universal; no Brasil, no domingo próximo.',
    'É a maior festa mariana do ano.',
  ]),
  SantoInfo(
    'São Bartolomeu, apóstolo',
    '8-24',
    'Festa',
    [
      'Apóstolo identificado pela tradição com Natanael, de Caná (Jo 1,45-51).',
      'Jesus o chama «verdadeiro israelita, sem falsidade».',
      'A tradição o faz missionário e mártir no Oriente.',
    ],
    incerteza: 'Identificação com Natanael e martírio são tradição, não texto bíblico.',
  ),
  SantoInfo(
    'Santo Agostinho',
    '8-28',
    'Memória',
    [
      'Nasceu em Tagaste, norte da África (354); filho de Santa Mônica.',
      'Convertido em Milão (386) e batizado por Santo Ambrósio (387); bispo de Hipona por décadas.',
      'Autor de Confissões e A Cidade de Deus; Doutor da Igreja. Morreu em 28/8/430.',
    ],
    frase: '«Fizeste-nos para ti, e o nosso coração está inquieto enquanto não repousa em ti» (Confissões I,1).',
  ),
  SantoInfo(
    'Natividade de Maria',
    '9-8',
    'Festa',
    [
      'Nascimento de Maria, celebrado 9 meses após a Imaculada Conceição (8/12).',
      'Os Evangelhos não narram seu nascimento; a festa é antiga, de origem oriental.',
      'No Brasil, ligada a títulos como Nossa Senhora da Penha e da Luz em várias cidades.',
    ],
    incerteza:
        'Sem relato bíblico; data é litúrgica, não histórica comprovada.',
  ),
  SantoInfo(
    'Exaltação da Santa Cruz',
    '9-14',
    'Festa',
    [
      'Celebra a cruz como sinal de vitória e amor, não só de sofrimento.',
      'Ligada à dedicação das basílicas do Santo Sepulcro em Jerusalém (335).',
      'A tradição a associa ao achado da cruz por Santa Helena (séc. IV).',
    ],
    incerteza: 'O achado da Vera Cruz por Helena é tradição antiga, discutida historicamente.',
  ),
  SantoInfo('São Mateus, evangelista', '9-21', 'Festa', [
    'Cobrador de impostos chamado por Jesus: «Segue-me» (Mt 9,9).',
    'A tradição lhe atribui o primeiro Evangelho.',
    'Apóstolo; símbolo tradicional: o homem/anjo.',
  ], padroeiro: 'Contadores e fiscais (tradição).'),
  SantoInfo(
    'São Miguel, São Gabriel e São Rafael',
    '9-29',
    'Festa',
    [
      'Arcanjos nomeados na Bíblia: Miguel, defensor do povo de Deus (Dn 12; Ap 12).',
      'Gabriel anunciou a Zacarias e a Maria (Lc 1).',
      'Rafael acompanhou Tobias na viagem (Tb).',
    ],
    padroeiro: 'Miguel: Igreja e forças de segurança (tradição); Gabriel: mensageiros; Rafael: viajantes e doentes.',
  ),
  SantoInfo(
    'Santa Teresinha do Menino Jesus',
    '10-1',
    'Memória',
    [
      'Teresa de Lisieux (1873-1897), carmelita francesa, morreu aos 24 anos de tuberculose.',
      'Escreveu História de uma Alma e o caminho da «pequena via» da confiança.',
      'Canonizada em 1925, padroeira das missões e Doutora da Igreja (1997).',
    ],
    frase: '«No coração da Igreja, minha Mãe, eu serei o amor» (manuscrito B).',
    padroeiro: 'Missões.',
  ),
  SantoInfo('Santos Anjos da Guarda', '10-2', 'Memória', [
    'A Igreja crê que Deus confia cada pessoa à guarda de um anjo (cf. Mt 18,10; Sl 91).',
    'Festa difundida no século XVII.',
    'Muito presente na piedade infantil brasileira.',
  ]),
  SantoInfo(
    'Santos André de Soveral, Ambrósio Francisco Ferro, presbíteros, Mateus Moreira, leigo, e companheiros mártires',
    '10-3',
    'Memória (Próprio do Brasil)',
    [
      '30 mártires mortos em Cunhaú (16/7/1645) e Uruaçu (3/10/1645), no atual RN, durante a invasão holandesa.',
      'Protomártires do Brasil; beatificados em 2000 e canonizados por Francisco em 2017.',
      'Mateus Moreira, leigo, é patrono dos Ministros Extraordinários da Comunhão (CNBB).',
    ],
    frase: '«Louvado seja o Santíssimo Sacramento» (Mateus Moreira, segundo a tradição do martírio).',
    fonte: 'https://www.cnbb.org.br/protomartires-do-brasil-serao-canonizados/',
  ),
  SantoInfo('São Francisco de Assis', '10-4', 'Memória', [
    'Nasceu em Assis (1181/82), filho de mercador rico; renunciou aos bens para seguir Cristo pobre.',
    'Fundou a Ordem Franciscana; fez o primeiro presépio em Greccio (1223) e compôs o Cântico das Criaturas.',
    'Morreu em 3/10/1226; padroeiro da Itália e, desde 1979, dos que cuidam da ecologia.',
  ], padroeiro: 'Itália; ecologia; animais (devoção popular).'),
  SantoInfo(
    'São Benedito, o Negro',
    '10-5',
    'Memória (Próprio do Brasil)',
    [
      'Frade franciscano negro da Sicília (1526-1589), filho de africanos escravizados; irmão leigo e cozinheiro em Palermo.',
      'Mesmo analfabeto, foi mestre de noviços e guardião do convento; canonizado em 1807.',
      'No Brasil celebra-se em 5/10 (no mundo, 4/4); devoção forte nas irmandades negras, congadas e reinados.',
    ],
    padroeiro:
        'Cozinheiros e profissionais de nutrição; afrodescendentes (tradição).',
    fonte: 'https://diocesedeosasco.com.br/santo-do-dia-sao-benedito/',
  ),
  SantoInfo('Nossa Senhora do Rosário', '10-7', 'Memória', [
    'Festa ligada à oração do rosário, difundida pelos dominicanos.',
    'Instituída após a batalha de Lepanto (1571), atribuída à intercessão de Maria.',
    'No Brasil, forte devoção afro-católica (congadas, irmandades do Rosário).',
  ]),
  SantoInfo(
    'Nossa Senhora Aparecida, padroeira do Brasil',
    '10-12',
    'Solenidade',
    [
      'Imagem de Nossa Senhora da Conceição achada por três pescadores no rio Paraíba do Sul em outubro de 1717.',
      'Proclamada Padroeira do Brasil por Pio XI em 1930; Santuário Nacional em Aparecida/SP.',
      '12 de outubro é feriado nacional desde 1980.',
    ],
    padroeiro: 'Brasil.',
    fonte:
        'https://www.cnbb.org.br/nossa-senhora-aparecida-padroeira-do-brasil/',
  ),
  SantoInfo('São Lucas, evangelista', '10-18', 'Festa', [
    'Médico e companheiro de Paulo (Cl 4,14), autor do terceiro Evangelho e dos Atos.',
    'Seu Evangelho destaca a misericórdia, os pobres e Maria.',
    'Símbolo tradicional: o boi.',
  ], padroeiro: 'Médicos e artistas (tradição).'),
  SantoInfo('São Pedro de Alcântara', '10-19', 'Festa (Próprio do Brasil)', [
    'Franciscano espanhol (1499-1562), reformador e mestre de Santa Teresa de Ávila.',
    'Padroeiro secundário do Brasil desde o período imperial.',
    'Por isso no Brasil tem grau de festa, acima do calendário universal.',
  ], fonte: _cnbb),
  SantoInfo(
    'Santo Antônio de Sant’Ana Galvão',
    '10-25',
    'Memória (Próprio do Brasil)',
    [
      'Frei Galvão, nascido em Guaratinguetá/SP em 10/5/1739; primeiro santo nascido no Brasil.',
      'Franciscano, fundou o Recolhimento/Mosteiro da Luz em São Paulo (1774).',
      'Canonizado por Bento XVI em São Paulo em 2007; morreu em 23/12/1822.',
    ],
    padroeiro: 'Arquitetos, engenheiros e construtores (CNBB).',
    fonte: 'https://www.cnbb.org.br/santo-antonio-de-santana-galvao/',
  ),
  SantoInfo('São Simão e São Judas', '10-28', 'Festa', [
    'Simão, o Zelote, e Judas Tadeu, apóstolos de quem pouco se sabe nos Evangelhos.',
    'Judas Tadeu é muito invocado no Brasil nas causas difíceis (devoção popular).',
    'A tradição os faz missionários e mártires juntos na Pérsia.',
  ], incerteza: 'Missões/martírio são tradição posterior.'),
  SantoInfo('Todos os Santos', '11-1', 'Solenidade', [
    'Celebra todos os santos, conhecidos e desconhecidos, já na glória de Deus.',
    'No Brasil, quando cai em dia de semana, costuma ser transferida ao domingo seguinte.',
    'Lembra a vocação universal à santidade.',
  ]),
  SantoInfo('Comemoração dos Fiéis Defuntos', '11-2', 'Comemoração', [
    'Dia de rezar pelos mortos (Finados), feriado no Brasil.',
    'A Igreja reza para que os fiéis defuntos cheguem à visão de Deus.',
    'Costume de visitar cemitérios e rezar pelas almas.',
  ]),
  SantoInfo('Dedicação da Basílica do Latrão', '11-9', 'Festa', [
    'Catedral do bispo de Roma, «mãe de todas as igrejas» da cidade e do mundo.',
    'Dedicada no século IV, após a liberdade dada por Constantino.',
    'Celebra a unidade da Igreja em torno do sucessor de Pedro.',
  ]),
  SantoInfo(
    'São Roque González, Santo Afonso Rodríguez e São João del Castillo',
    '11-19',
    'Memória (Próprio do Brasil)',
    [
      'Jesuítas missionários nas reduções guaranis, martirizados em 1628 no atual RS.',
      'Roque González nasceu em Assunção (1576) e evangelizou povos guaranis.',
      'Canonizados por João Paulo II em 1988.',
    ],
    fonte: _cnbb,
  ),
  SantoInfo(
    'Apresentação de Maria',
    '11-21',
    'Memória',
    [
      'Recorda a entrega de Maria criança a Deus no Templo, segundo a tradição.',
      'Festa antiga, de origem oriental, ligada à dedicação de igreja em Jerusalém (543).',
      'Convida a oferecer a própria vida a Deus.',
    ],
    incerteza:
        'Não há relato nos Evangelhos canônicos; vem de apócrifos/tradição.',
  ),
  SantoInfo(
    'Santo André, apóstolo',
    '11-30',
    'Festa',
    [
      'Irmão de Pedro, pescador; um dos primeiros discípulos chamados (Jo 1; Mt 4).',
      'Apresentou pessoas a Jesus, como o menino dos pães (Jo 6).',
      'A tradição o faz mártir em Patras, na Grécia, em cruz em forma de X.',
    ],
    padroeiro: 'Escócia, Grécia e Rússia (tradição).',
    incerteza: 'Forma da cruz é tradição medieval.',
  ),
  SantoInfo('São Francisco Xavier', '12-3', 'Memória', [
    'Jesuíta navarro (1506-1552), cofundador da Companhia de Jesus com Inácio de Loyola.',
    'Missionário na Índia, Japão e rumo à China, onde morreu.',
    'Padroeiro das missões, com Santa Teresinha.',
  ], padroeiro: 'Missões.'),
  SantoInfo(
    'São Nicolau',
    '12-6',
    'Memória facultativa',
    [
      'Bispo de Mira, na atual Turquia (séc. IV), lembrado pela generosidade com os pobres.',
      'Sua devoção deu origem, séculos depois, à figura popular do Papai Noel.',
      'Padroeiro tradicional de crianças e marinheiros.',
    ],
    incerteza: 'Quase tudo da biografia é lenda medieval; o núcleo é bispo venerado desde cedo.',
  ),
  SantoInfo('Santo Ambrósio', '12-7', 'Memória', [
    'Bispo de Milão (c. 339-397), pregador e defensor da fé nicena.',
    'Batizou Santo Agostinho na Páscoa de 387.',
    'Doutor da Igreja; ligado ao canto ambrosiano.',
  ]),
  SantoInfo('Imaculada Conceição de Maria', '12-8', 'Solenidade', [
    'Dogma definido por Pio IX em 1854: Maria foi preservada do pecado original desde a concepção.',
    'Não confundir com a concepção de Jesus (Anunciação, 25/3).',
    'Padroeira de muitas cidades brasileiras; a imagem de Aparecida é da Imaculada Conceição.',
  ]),
  SantoInfo(
    'Nossa Senhora de Guadalupe',
    '12-12',
    'Festa',
    [
      'Título mariano do México, ligado às aparições a São Juan Diego em 1531, segundo a tradição.',
      'Padroeira da América Latina.',
      'A imagem é venerada na basílica de Guadalupe, Cidade do México.',
    ],
    incerteza: 'Relato das aparições é tradição do séc. XVI; a devoção é fato histórico amplo.',
  ),
  SantoInfo(
    'Santa Luzia',
    '12-13',
    'Memória',
    [
      'Jovem cristã de Siracusa, Sicília, martirizada por volta de 304, sob Diocleciano.',
      'Seu nome lembra «luz» (lux); é invocada nas doenças dos olhos.',
      'Nomeada no Cânon Romano; devoção forte no Brasil, com bênção dos olhos.',
    ],
    padroeiro: 'Olhos e visão (tradição).',
    incerteza: 'A história dos olhos arrancados/no prato é lenda medieval tardia, não relato antigo.',
  ),
  SantoInfo(
    'São João da Cruz',
    '12-14',
    'Memória',
    [
      'Carmelita espanhol (1542-1591), reformador com Santa Teresa de Ávila.',
      'Poeta místico: Cântico Espiritual e Noite Escura.',
      'Doutor da Igreja.',
    ],
    frase: '«Ao entardecer da vida, seremos examinados no amor» (atribuída, Ditos de luz e amor).',
  ),
  SantoInfo('Beato Urbano V', '12-19', 'Memória facultativa', [
    'Guilherme de Grimoard, monge beneditino francês, papa de 1362 a 1370 em Avinhão.',
    'Tentou devolver a sede papal a Roma (1367), mas retornou a Avinhão e morreu em 19/12/1370.',
    'Culto aprovado por Pio IX em 1870; é beato, não santo canonizado.',
  ]),
  SantoInfo('Santo Estêvão, primeiro mártir', '12-26', 'Festa', [
    'Um dos sete diáconos; primeiro mártir cristão, apedrejado em Jerusalém (At 6-7).',
    'Morreu perdoando os perseguidores, como Jesus.',
    'Paulo, ainda Saulo, assistiu à sua morte.',
  ], frase: '«Senhor, não lhes imputes este pecado» (At 7,60).'),
  SantoInfo('São João, evangelista', '12-27', 'Festa', [
    'Apóstolo, irmão de Tiago; a tradição lhe atribui o quarto Evangelho, cartas e Apocalipse.',
    '«Discípulo amado», presente junto à cruz, acolheu Maria (Jo 19).',
    'Segundo a tradição, morreu idoso em Éfeso, sem martírio.',
  ], frase: '«Deus é amor» (1Jo 4,8).'),
  SantoInfo(
    'Santos Inocentes',
    '12-28',
    'Festa',
    [
      'Crianças de Belém mortas por ordem de Herodes, segundo Mt 2,16-18.',
      'Venerados como mártires por terem morrido por causa de Cristo.',
      'A Igreja os celebra dentro da Oitava do Natal.',
    ],
    incerteza: 'Relato só em Mateus; número de vítimas desconhecido — não afirmar cifras populares.',
  ),
  SantoInfo(
    'São Silvestre I',
    '12-31',
    'Memória facultativa',
    [
      'Papa de 314 a 335, no tempo em que Constantino deu liberdade à Igreja.',
      'Em seu pontificado ocorreu o Concílio de Niceia (325), ao qual enviou legados.',
      'Morreu em 31/12/335; a data virou sinônimo de fim de ano no Brasil.',
    ],
    incerteza: 'Lendas posteriores ligam Silvestre ao batismo/cura de Constantino, sem base histórica segura.',
  ),
  // Memórias principais acrescentadas em 2026-12-21, a pedido do
  // Cainã: mais santos com história no dia certo. Fatos curtos e
  // verificáveis; tradição tardia marcada como incerteza.
  SantoInfo('Santo Antão, abade', '1-17', 'Memória', [
    'Eremita egípcio (c. 251-356), pai do monaquismo: vendeu os bens e retirou-se ao deserto.',
    'Sua vida, escrita por Santo Atanásio, inspirou gerações de monges no Oriente e no Ocidente.',
    'Morreu com mais de cem anos, segundo a tradição, depois de aconselhar multidões no deserto.',
  ]),
  SantoInfo(
    'São Sebastião',
    '1-20',
    'Memória facultativa',
    [
      'Mártir romano dos primeiros séculos, venerado como protetor contra a peste.',
      'A tradição o apresenta como soldado da guarda imperial executado por ser cristão.',
      'É padroeiro da cidade do Rio de Janeiro, fundada em seu dia em 1565.',
    ],
    incerteza: 'Os detalhes do martírio vêm de atas tardias; o culto antigo é o dado seguro.',
  ),
  SantoInfo('Santa Inês', '1-21', 'Memória', [
    'Jovem mártir romana, morta por volta do ano 304, na perseguição de Diocleciano.',
    'Seu nome, ligado a «cordeiro» em latim (agnus), deu origem à bênção dos cordeiros em sua festa.',
    'É uma das santas nomeadas no Cânon Romano da Missa.',
  ]),
  SantoInfo('São Francisco de Sales', '1-24', 'Memória', [
    'Bispo de Genebra (1567-1622), mestre da vida espiritual para leigos.',
    'Escreveu a Introdução à Vida Devota (Filoteia), clássico da espiritualidade.',
    'Doutor da Igreja e padroeiro dos jornalistas e escritores.',
  ], frase: '«Nada pela força, tudo pelo amor» (atribuída).'),
  SantoInfo('São Timóteo', '1-26', 'Memória', [
    'Discípulo e colaborador de São Paulo, destinatário de duas cartas pastorais.',
    'Foi bispo de Éfeso, segundo a tradição.',
    'Acompanhou Paulo em viagens missionárias e na fundação de comunidades.',
  ]),
  SantoInfo('São Tito', '1-26', 'Memória', [
    'Discípulo e colaborador de São Paulo, destinatário de uma carta pastoral.',
    'Foi bispo de Creta, segundo a tradição.',
    'Acompanhou Paulo em viagens missionárias e na fundação de comunidades.',
  ]),
  SantoInfo('Santo Tomás de Aquino', '1-28', 'Memória', [
    'Dominicano italiano (1225-1274), maior teólogo da escolástica medieval.',
    'Sua Suma Teológica uniu fé e razão com rigor ainda estudado hoje.',
    'Doutor da Igreja, chamado Doutor Angélico; padroeiro das universidades católicas.',
  ]),
  SantoInfo('São João Bosco', '1-31', 'Memória', [
    'Sacerdote italiano (1815-1888), fundador dos Salesianos e das Filhas de Maria Auxiliadora.',
    'Dedicou a vida aos jovens pobres de Turim, com o método preventivo: razão, religião e amor.',
    'Padroeiro dos jovens e dos aprendizes.',
  ], frase: '«Basta que sejais jovens para eu vos amar» (atribuída).'),
  SantoInfo('Santa Águeda', '2-5', 'Memória', [
    'Mártir de Catânia, na Sicília, morta por volta de 251, na perseguição de Décio.',
    'É uma das santas nomeadas no Cânon Romano.',
    'Venerada como protetora contra incêndios e erupções do Etna.',
  ]),
  SantoInfo('Santa Josefina Bakhita', '2-8', 'Memória facultativa', [
    'Nascida no Sudão (c. 1869), raptada e escravizada ainda criança.',
    'Liberta na Itália, fez-se religiosa canossiana e viveu perdoando os que a escravizaram.',
    'Canonizada em 2000; padroeira das vítimas de tráfico humano.',
  ]),
  SantoInfo('Santa Escolástica', '2-10', 'Memória', [
    'Irmã gêmea de São Bento (c. 480-543), fundadora do ramo feminino beneditino.',
    'A tradição conta que sua oração fez cair uma tempestade para prolongar a última conversa com o irmão.',
    'Morreu poucos dias depois desse encontro, em 543.',
  ]),
  SantoInfo('Nossa Senhora de Lourdes', '2-11', 'Memória facultativa', [
    'Em 1858, a jovem Bernadette Soubirous relatou aparições de Maria na gruta de Massabielle, em Lourdes, França.',
    'Maria se apresentou como a Imaculada Conceição, dogma definido quatro anos antes.',
    'Lourdes tornou-se um dos maiores santuários marianos, ligado aos doentes.',
  ]),
  SantoInfo('São Cirilo e São Metódio', '2-14', 'Memória', [
    'Irmãos de Tessalônica (século IX), apóstolos dos eslavos.',
    'Criaram um alfabeto para traduzir a Bíblia e a liturgia para a língua eslava.',
    'Co-padroeiros da Europa, proclamados por João Paulo II em 1980.',
  ]),
  SantoInfo('São Policarpo', '2-23', 'Memória', [
    'Bispo de Esmirna (c. 69-155), discípulo do apóstolo João segundo a tradição.',
    'Morreu mártir idoso, recusando-se a renegar Cristo: «Oitenta e seis anos o sirvo».',
    'Sua carta aos Filipenses é um dos textos cristãos mais antigos fora do Novo Testamento.',
  ]),
  SantoInfo('Santas Perpétua e Felicidade', '3-7', 'Memória', [
    'Mártires de Cartago, mortas em 203 na perseguição de Sétimo Severo.',
    'Perpétua, jovem mãe, deixou um diário da prisão, dos textos cristãos mais antigos escritos por uma mulher.',
    'Felicidade, escravizada e grávida, deu à luz na prisão dias antes do martírio.',
  ]),
  SantoInfo('São Patrício', '3-17', 'Memória facultativa', [
    'Missionário britânico (século V) que evangelizou a Irlanda.',
    'Escravizado na juventude, fugiu, formou-se e voltou como bispo missionário.',
    'Padroeiro da Irlanda; o trevo ligado ao seu nome é tradição posterior.',
  ]),
  SantoInfo(
    'São Jorge',
    '4-23',
    'Memória facultativa',
    [
      'Mártir venerado desde os primeiros séculos, provavelmente morto em Lida, na Palestina.',
      'A lenda do dragão é medieval e simboliza a vitória do bem sobre o mal.',
      'Padroeiro de muitos lugares; no Brasil, devoção forte no Rio de Janeiro e na Bahia.',
    ],
    incerteza: 'Quase nada se sabe com segurança de sua vida; o culto antigo é o dado firme.',
  ),
  SantoInfo('Santa Catarina de Sena', '4-29', 'Memória', [
    'Dominicana italiana (1347-1380), mística e conselheira de papas.',
    'Trabalhou pelo retorno do papado de Avinhão a Roma.',
    'Doutora da Igreja e co-padroeira da Europa; suas cartas e O Diálogo são clássicos espirituais.',
  ]),
  SantoInfo('Santo Atanásio', '5-2', 'Memória', [
    'Bispo de Alexandria (c. 296-373), grande defensor da divindade de Cristo contra o arianismo.',
    'Foi exilado várias vezes por sustentar a fé do Concílio de Niceia.',
    'Doutor da Igreja; escreveu a Vida de Santo Antão.',
  ]),
  SantoInfo('Nossa Senhora de Fátima', '5-13', 'Memória facultativa', [
    'Em 1917, três pastorinhos relataram aparições de Maria na Cova da Iria, em Fátima, Portugal.',
    'A mensagem pede oração, especialmente o terço, e conversão.',
    'Fátima é um dos santuários marianos mais visitados do mundo.',
  ]),
  SantoInfo('Santa Rita de Cássia', '5-22', 'Memória facultativa', [
    'Agostiniana italiana (1381-1457), casada, viúva e depois religiosa.',
    'Conhecida pela paciência no sofrimento e pela devoção à Paixão de Cristo.',
    'Invocada nas causas impossíveis e desesperadas.',
  ]),
  SantoInfo('São Filipe Néri', '5-26', 'Memória', [
    'Sacerdote romano (1515-1595), fundador do Oratório.',
    'Apostolado marcado pela alegria, pelo humor e pelo cuidado com os jovens de Roma.',
    'Chamado «apóstolo de Roma» e padroeiro da alegria cristã.',
  ]),
  SantoInfo('São Justino', '6-1', 'Memória', [
    'Filósofo e mártir (c. 100-165), primeiro grande apologista cristão.',
    'Escreveu as Apologias e o Diálogo com Trifão, defendendo a fé diante do Império.',
    'Morreu mártir em Roma, sob Marco Aurélio.',
  ]),
  SantoInfo('São Carlos Lwanga e companheiros', '6-3', 'Memória', [
    'Mártires de Uganda, mortos entre 1885 e 1887 por se recusarem a renegar a fé.',
    'Eram jovens da corte do rei Mwanga, vários deles catequistas.',
    'Canonizados em 1964; santuário de Namugongo é centro de peregrinação africana.',
  ]),
  SantoInfo('São Bonifácio', '6-5', 'Memória', [
    'Monge inglês (c. 675-754), apóstolo da Alemanha.',
    'Organizou a Igreja entre os povos germânicos e fundou mosteiros como Fulda.',
    'Morreu mártir na Frísia, já idoso, em missão.',
  ]),
  SantoInfo('São Luís Gonzaga', '6-21', 'Memória', [
    'Jovem jesuíta italiano (1568-1591), morreu cuidando de doentes na peste de Roma.',
    'Renunciou à herança nobre para entrar na Companhia de Jesus.',
    'Padroeiro da juventude e dos estudantes.',
  ]),
  SantoInfo('Santo Ireneu', '6-28', 'Memória', [
    'Bispo de Lião (c. 130-202), teólogo contra as heresias gnósticas.',
    'Escreveu Contra as Heresias, defendendo a tradição apostólica.',
    'Declarado Doutor da Igreja pelo papa Francisco em 2022.',
  ]),
  SantoInfo('Santa Maria Goretti', '7-6', 'Memória facultativa', [
    'Jovem italiana (1890-1902), morta aos 11 anos resistindo a uma tentativa de estupro.',
    'Perdoou o agressor antes de morrer; ele se converteu na prisão.',
    'Canonizada em 1950, padroeira da pureza e das vítimas de violência.',
  ]),
  SantoInfo('São Camilo de Lellis', '7-14', 'Memória facultativa', [
    'Italiano (1550-1614), fundador dos Camilianos, dedicados aos doentes.',
    'Ex-soldado e jogador, converteu-se e passou a servir os enfermos como ao próprio Cristo.',
    'Padroeiro dos doentes, hospitais e profissionais de saúde.',
  ]),
  SantoInfo('São Boaventura', '7-15', 'Memória', [
    'Franciscano italiano (c. 1217-1274), teólogo e ministro geral da Ordem.',
    'Chamado Doutor Seráfico; escreveu a vida oficial de São Francisco.',
    'Morreu durante o Concílio de Lião, do qual participava como cardeal.',
  ]),
  SantoInfo('Santa Brígida', '7-23', 'Memória', [
    'Mística sueca (c. 1303-1373), mãe de oito filhos e fundadora de ordem religiosa.',
    'Suas Revelações influenciaram a espiritualidade do fim da Idade Média.',
    'Co-padroeira da Europa.',
  ]),
  SantoInfo('Santo Inácio de Loyola', '7-31', 'Memória', [
    'Espanhol (1491-1556), fundador da Companhia de Jesus.',
    'Ferido em batalha, converteu-se lendo a vida de Cristo e dos santos.',
    'Autor dos Exercícios Espirituais, caminho de discernimento usado até hoje.',
  ], frase: '«Em tudo amar e servir» (Exercícios Espirituais).'),
  SantoInfo('Santo Afonso Maria de Ligório', '8-1', 'Memória', [
    'Napolitano (1696-1787), fundador dos Redentoristas.',
    'Mestre da teologia moral e da devoção popular, autor de As Glórias de Maria.',
    'Doutor da Igreja e padroeiro dos confessores e moralistas.',
  ]),
  SantoInfo('São João Maria Vianney', '8-4', 'Memória', [
    'Pároco de Ars, na França (1786-1859), conhecido como Cura d’Ars.',
    'Passava horas no confessionário; multidões vinham de longe para se confessar com ele.',
    'Padroeiro dos párocos e sacerdotes.',
  ]),
  SantoInfo('São Domingos de Gusmão', '8-8', 'Memória', [
    'Espanhol (1170-1221), fundador da Ordem dos Pregadores, os dominicanos.',
    'Pregou contra a heresia cátara com estudo, pobreza e palavra.',
    'A devoção do rosário é tradicionalmente ligada à sua ordem.',
  ]),
  SantoInfo('Santa Clara de Assis', '8-11', 'Memória', [
    'Discípula de São Francisco (1194-1253), fundadora das Clarissas.',
    'Defendeu o privilégio da pobreza para sua ordem até a morte.',
    'Padroeira da televisão, por ter visto a Missa à distância segundo o relato de sua canonização.',
  ]),
  SantoInfo('São Maximiliano Maria Kolbe', '8-14', 'Memória', [
    'Franciscano polonês (1894-1941), morto no campo de Auschwitz.',
    'Ofereceu-se para morrer no lugar de um pai de família condenado.',
    'Fundador da Milícia da Imaculada e de uma grande editora católica.',
  ]),
  SantoInfo('São Bernardo de Claraval', '8-20', 'Memória', [
    'Monge cisterciense francês (1090-1153), pregador e mestre espiritual.',
    'Fundou Claraval e influenciou papas e reis de seu tempo.',
    'Doutor da Igreja, chamado Doutor Melífluo pela doçura da escrita.',
  ]),
  SantoInfo('Santa Rosa de Lima', '8-23', 'Memória', [
    'Primeira santa canonizada das Américas (1586-1617), dominicana peruana.',
    'Viveu em oração e penitência numa cela no jardim de casa, em Lima.',
    'Padroeira do Peru e da América Latina.',
  ]),
  SantoInfo('Santa Mônica', '8-27', 'Memória', [
    'Mãe de Santo Agostinho (331-387), rezou anos pela conversão do filho.',
    'Morreu em Óstia, a caminho de volta à África, depois de vê-lo batizado.',
    'Padroeira das mães e dos casamentos difíceis.',
  ]),
  SantoInfo('São Gregório Magno', '9-3', 'Memória', [
    'Papa de 590 a 604, monge beneditino e grande organizador da Igreja.',
    'Enviou missionários à Inglaterra e cuidou dos pobres de Roma em tempo de peste e fome.',
    'Doutor da Igreja; o canto gregoriano leva seu nome por tradição.',
  ]),
  SantoInfo('Santa Teresa de Calcutá', '9-5', 'Memória facultativa', [
    'Religiosa albanesa (1910-1997), fundadora das Missionárias da Caridade.',
    'Serviu os mais pobres de Calcutá, na Índia, por quase cinquenta anos.',
    'Prêmio Nobel da Paz em 1979; canonizada em 2016.',
  ], frase: '«O fruto do silêncio é a oração» (atribuída).'),
  SantoInfo('Nossa Senhora das Dores', '9-15', 'Memória', [
    'Memória das dores de Maria junto à cruz de Jesus (Jo 19,25-27).',
    'Celebrada no dia seguinte à Exaltação da Santa Cruz.',
    'Devoção forte no Brasil, com procissões e o Ofício das Dores na Semana Santa.',
  ]),
  SantoInfo('São Pio de Pietrelcina', '9-23', 'Memória', [
    'Capuchinho italiano (1887-1968), conhecido como Padre Pio.',
    'Confessor incansável em San Giovanni Rotondo; recebeu os estigmas em 1918.',
    'Fundou um hospital, a Casa Alívio do Sofrimento.',
  ], frase: '«Reza, espera e não te preocupes» (atribuída).'),
  SantoInfo('São Vicente de Paulo', '9-27', 'Memória', [
    'Sacerdote francês (1581-1660), organizador da caridade moderna.',
    'Fundou os Lazaristas e, com Santa Luísa de Marillac, as Filhas da Caridade.',
    'Padroeiro das obras de caridade; sua espiritualidade inspira os vicentinos.',
  ]),
  SantoInfo('São Jerônimo', '9-30', 'Memória', [
    'Tradutor da Bíblia para o latim, a Vulgata (c. 347-420).',
    'Viveu anos em Belém, estudando as Escrituras nas línguas originais.',
    'Doutor da Igreja e padroeiro dos biblistas e tradutores.',
  ], frase: '«Ignorar as Escrituras é ignorar Cristo» (comentário a Isaías).'),
  SantoInfo('Santa Teresa de Jesus', '10-15', 'Memória', [
    'Carmelita espanhola (1515-1582), reformadora do Carmelo com São João da Cruz.',
    'Autora de O Castelo Interior e do Livro da Vida, clássicos da mística.',
    'Primeira mulher declarada Doutora da Igreja, em 1970.',
  ], frase: '«Só Deus basta» (poema Nada te perturbe).'),
  SantoInfo('Santo Inácio de Antioquia', '10-17', 'Memória', [
    'Bispo de Antioquia, mártir em Roma por volta de 107.',
    'No caminho do martírio escreveu sete cartas às igrejas, tesouro da Igreja antiga.',
    'Chamou a Igreja de «católica» pela primeira vez num texto que chegou até nós.',
  ]),
  SantoInfo(
    'São João Paulo II',
    '10-22',
    'Memória facultativa',
    [
      'Karol Wojtyła, papa de 1978 a 2005, o primeiro polonês e um dos pontificados mais longos.',
      'Viajou o mundo inteiro, criou as Jornadas Mundiais da Juventude e pediu perdão pelos erros históricos da Igreja.',
      'Canonizado em 2014; sua festa é no dia em que iniciou o pontificado.',
    ],
    frase: '«Não tenhais medo! Abri as portas a Cristo» (início do pontificado, 1978).',
  ),
  SantoInfo('São Martinho de Tours', '11-11', 'Memória', [
    'Soldado romano convertido (c. 316-397), bispo de Tours, na França.',
    'A tradição conta que partilhou o manto com um pobre e depois viu Cristo vestido com ele.',
    'Um dos santos mais populares da Idade Média europeia.',
  ]),
  SantoInfo('Santa Cecília', '11-22', 'Memória', [
    'Mártir romana dos primeiros séculos, venerada como padroeira da música sacra.',
    'A tradição a apresenta cantando a Deus no coração no dia do casamento.',
    'Seu culto em Roma é muito antigo, com basílica em seu nome.',
  ], incerteza: 'Os detalhes de sua vida vêm de atas tardias.'),
  SantoInfo('Santos André Dung-Lac e companheiros', '11-24', 'Memória', [
    'Mártires do Vietnã, mortos entre os séculos XVII e XIX nas perseguições.',
    'São 117 canonizados juntos em 1988: bispos, padres e leigos vietnamitas e missionários.',
    'André Dung-Lac era padre vietnamita, executado em 1839.',
  ]),
  SantoInfo('São Pedro Canísio', '12-21', 'Memória facultativa', [
    'Jesuíta holandês (1521-1597), grande catequista da Reforma Católica.',
    'Seu catecismo formou gerações na Alemanha e em toda a Europa.',
    'Doutor da Igreja.',
  ]),
  SantoInfo('São Tomás Becket', '12-29', 'Memória facultativa', [
    'Arcebispo de Cantuária, assassinado na catedral em 1170 por defender a liberdade da Igreja.',
    'Fora chanceler do rei Henrique II antes de se tornar arcebispo.',
    'Seu túmulo virou um dos maiores centros de peregrinação da Inglaterra medieval.',
  ]),
  // Leva martirológio 2026-12-22: próximos dias e dias vazios
  // (dezembro a fevereiro), fatos próprios a partir de fontes
  // confiáveis (calendário CNBB, Vatican News, Martirológio Romano
  // como referência de data/nome — texto não copiado).
  SantoInfo(
    'São João Câncio',
    '12-23',
    'Memória facultativa',
    [
      'Padre e professor polonês (1390-1473), da Universidade de Cracóvia.',
      'Conhecido pela caridade com os pobres e pela vida austera.',
      'Padroeiro da Polônia e dos estudantes.',
    ],
    tipo: 'Confessor',
    padroeiro: 'Polônia e Lituânia; professores, estudantes e seminaristas.',
    frase: '«Combatei todas as opiniões falsas, mas vossas armas sejam a paciência, a doçura e o amor» (frase atribuída a São João Câncio).',
  ),
  SantoInfo('Natal do Senhor', '12-25', 'Solenidade', [
    'Nascimento de Jesus em Belém, anunciado aos pastores (Lc 2,1-20).',
    'O Verbo se fez carne e habitou entre nós (Jo 1,14).',
    'Solenidade central do tempo do Natal, com oitava até 1º de janeiro.',
  ], frase: '«Hoje vos nasceu um Salvador, que é Cristo Senhor» (Lc 2,11).'),
  SantoInfo('Sagrada Família de Jesus, Maria e José', 'movel', 'Festa', [
    'Jesus, Maria e José em Nazaré: vida escondida de trabalho, oração e obediência (Lc 2,39-52).',
    'Celebrada no domingo dentro da oitava do Natal.',
    'Modelo das famílias cristãs.',
  ]),
  SantoInfo(
    'São Félix I',
    '12-30',
    'Martirológio',
    [
      'Papa de 269 a 274, no tempo das perseguições romanas.',
      'Defendeu a unidade de Cristo contra heresias da época.',
      'Sepultado nas catacumbas de São Calisto, em Roma.',
    ],
    tipo: 'Papa',
    incerteza: 'Martírio é tradição tardia; calendários antigos o listam entre os bispos.',
  ),
  SantoInfo(
    'São Basílio Magno',
    '1-2',
    'Memória',
    [
      'Bispo de Cesareia da Capadócia e doutor da Igreja (c. 329-379), amigo de São Gregório Nazianzeno desde os estudos em Atenas.',
      'Organizou a vida monástica comum no Oriente, com as Regras que os monges orientais ainda seguem.',
      'Na fome de 368 alimentou os famintos e construiu a Basiliade, complexo de hospital e acolhida dos pobres fora de Cesareia.',
      'Defendeu a fé de Niceia contra o arianismo do imperador Valente, sem ceder às ameaças.',
    ],
    frase: '«O pão que guardas pertence ao faminto; o manto que jaz no teu armário pertence ao nu» (Homilia sobre Lc 12,18).',
    tipo: 'Bispo e doutor',
    fonte: 'http://www.newadvent.org/cathen/02330b.htm',
  ),
  SantoInfo(
    'São Gregório Nazianzeno',
    '1-2',
    'Memória',
    [
      'Bispo e doutor da Igreja (c. 329-390), amigo de São Basílio Magno desde os estudos em Atenas, chamado o Teólogo.',
      'Grande pregador da Trindade: os cinco Discursos teológicos, pregados em Constantinopla em 380, expõem a divindade do Filho e do Espírito Santo.',
      'Presidiu o Concílio de Constantinopla em 381 e renunciou ao cargo pelo bem da paz da Igreja.',
      'Poeta e orador, deixou discursos, cartas e um poema autobiográfico, fonte principal da sua vida.',
    ],
    frase: '«Luz repetida três vezes, mas uma só Luz e um só Deus» (Discurso teológico 31).',
    tipo: 'Bispo e doutor',
    incerteza: 'Ano exato do nascimento e da morte oscila nas fontes (c. 329-330; 389 ou 390, em 25 de janeiro).',
    fonte: 'https://www.ewtn.com/learn/saints/gregory-nazianzen',
  ),
  SantoInfo('Santíssimo Nome de Jesus', '1-3', 'Memória facultativa', [
    'Venera o nome de Jesus, dado pelo anjo antes da concepção (Lc 1,31).',
    'São Bernardino de Sena difundiu a devoção no século XV.',
    '«Não há debaixo do céu outro nome dado aos homens pelo qual devamos ser salvos» (At 4,12).',
  ]),
  SantoInfo('Santa Ângela de Foligno', '1-4', 'Martirológio', [
    'Mística franciscana italiana (1248-1309), viúva convertida.',
    'Suas visões e ensinamentos foram ditados a um frade confessor.',
    'Chamada «mestra dos teólogos» pela profundidade espiritual.',
  ], tipo: 'Viúva e mística'),
  SantoInfo('São João Nepomuceno Neumann', '1-5', 'Martirológio', [
    'Redentorista boêmio (1811-1860), bispo da Filadélfia, nos Estados Unidos.',
    'Organizou escolas paroquiais para imigrantes pobres.',
    'Primeiro homem cidadão dos Estados Unidos canonizado (1977).',
  ], tipo: 'Bispo'),
  SantoInfo('Epifania do Senhor', '1-6', 'Solenidade', [
    'Manifestação de Jesus às nações, representada pelos magos do Oriente (Mt 2,1-12).',
    'No Brasil é celebrada no domingo entre 2 e 8 de janeiro.',
    'Os dons — ouro, incenso e mirra — reconhecem Cristo rei, Deus e homem sofredor.',
  ], frase: '«Vimos a sua estrela no Oriente e viemos adorá-lo» (Mt 2,2).'),
  SantoInfo(
    'São Raimundo de Penafort',
    '1-7',
    'Memória facultativa',
    [
      'Dominicano catalão (c. 1175-1275), grande canonista.',
      'Organizou as Decretais a pedido do papa Gregório IX.',
      'Ajudou a fundar a ordem dos mercedários para resgatar cativos.',
    ],
    tipo: 'Confessor',
    padroeiro: 'Canonistas.',
  ),
  SantoInfo('São Severino', '1-8', 'Martirológio', [
    'Monge e apóstolo da Nórica, região do Danúbio, no século V.',
    'Protegeu cidades e pobres na queda do Império Romano do Ocidente.',
    'Morreu em 482; sua vida foi escrita por um discípulo.',
  ], tipo: 'Abade'),
  SantoInfo('Santo Adriano de Cantuária', '1-9', 'Martirológio', [
    'Monge africano (c. 635-710), abade em Cantuária, na Inglaterra.',
    'Com o arcebispo Teodoro, renovou o ensino e a Igreja inglesa.',
    'Formou gerações de monges e bispos.',
  ], tipo: 'Abade'),
  SantoInfo('São Gregório de Nissa', '1-10', 'Martirológio', [
    'Bispo e teólogo do século IV, irmão de São Basílio Magno.',
    'Um dos grandes defensores da divindade do Espírito Santo.',
    'Escreveu sobre a vida espiritual como subida contínua para Deus.',
  ], tipo: 'Bispo e doutor'),
  SantoInfo(
    'São Higino',
    '1-11',
    'Martirológio',
    [
      'Papa por volta de 136 a 140, grego de nascimento.',
      'Combateu os primeiros mestres gnósticos em Roma.',
      'A tradição o conta entre os mártires.',
    ],
    tipo: 'Papa',
    incerteza: 'Pouco se sabe com segurança de seu pontificado.',
  ),
  SantoInfo('São Bento Biscop', '1-12', 'Martirológio', [
    'Nobre inglês (c. 628-690) que se fez monge e peregrinou a Roma.',
    'Fundou os mosteiros de Wearmouth e Jarrow, centros de cultura.',
    'Trouxe livros, cantores e artesãos romanos para a Inglaterra.',
  ], tipo: 'Abade'),
  SantoInfo('Santo Hilário de Poitiers', '1-13', 'Memória facultativa', [
    'Bispo de Poitiers (c. 315-367), exilado por defender a fé de Niceia.',
    'Escreveu o grande tratado «Sobre a Trindade».',
    'Doutor da Igreja, chamado «Atanásio do Ocidente».',
  ], tipo: 'Bispo e doutor'),
  SantoInfo('São Félix de Nola', '1-14', 'Martirológio', [
    'Padre de Nola, na Itália, perseguido no século III.',
    'Sobreviveu às torturas e viveu pobre, cultivando um pequeno campo.',
    'Seu túmulo virou centro de peregrinação antigo.',
  ], tipo: 'Confessor'),
  SantoInfo(
    'São Paulo, eremita',
    '1-15',
    'Martirológio',
    [
      'Egípcio que fugiu da perseguição de Décio para o deserto, no século III.',
      'A tradição o apresenta como o primeiro eremita cristão.',
      'Santo Antão o visitou já muito idoso, segundo a vida escrita por São Jerônimo.',
    ],
    tipo: 'Eremita',
    incerteza: 'A vida narrada por Jerônimo mistura história e edificação.',
  ),
  SantoInfo('São Marcelo I', '1-16', 'Martirológio', [
    'Papa de 308 a 309, depois da grande perseguição de Diocleciano.',
    'Reorganizou a Igreja de Roma e a reconciliação dos que tinham caído.',
    'Exilado pelo imperador, morreu longe de Roma.',
  ], tipo: 'Papa'),
  SantoInfo('Santa Margarida da Hungria', '1-18', 'Martirológio', [
    'Princesa húngara (1242-1270), dominicana desde criança.',
    'Recusou casamentos reais para viver pobre e servir os doentes.',
    'Filha do rei Bela IV, oferecida a Deus pela libertação do país dos tártaros.',
  ], tipo: 'Virgem'),
  SantoInfo('São Canuto', '1-19', 'Martirológio', [
    'Rei da Dinamarca (c. 1043-1086), defensor da Igreja e dos pobres.',
    'Morto por revoltosos dentro de uma igreja, em Odense.',
    'Primeiro santo dinamarquês canonizado.',
  ], tipo: 'Rei e mártir'),
  SantoInfo('São Fabiano', '1-20', 'Memória facultativa', [
    'Papa de 236 a 250, eleito segundo a tradição quando uma pomba pousou sobre ele.',
    'Organizou a Igreja de Roma em distritos de caridade.',
    'Morreu mártir na perseguição de Décio.',
  ], tipo: 'Papa e mártir'),
  SantoInfo(
    'São Vicente',
    '1-22',
    'Memória facultativa',
    [
      'Diácono de Saragoça, martirizado em Valência em 304.',
      'Suportou torturas sem renegar a fé, segundo as atas antigas.',
      'Um dos mártires mais venerados da Hispânia.',
    ],
    tipo: 'Diácono e mártir',
    padroeiro: 'Lisboa (tradição).',
  ),
  SantoInfo('Santo Ildefonso', '1-23', 'Martirológio', [
    'Arcebispo de Toledo (c. 607-667), discípulo de Santo Isidoro.',
    'Grande defensor da virgindade perpétua de Maria.',
    'A tradição conta que Maria lhe entregou uma casula em visão.',
  ], tipo: 'Bispo'),
  SantoInfo(
    'Santa Ângela Mérici',
    '1-27',
    'Memória facultativa',
    [
      'Italiana (1474-1540), fundadora das Ursulinas, primeira ordem feminina de ensino.',
      'Dedicou-se à educação cristã das meninas pobres de Bréscia.',
      'Sua companhia nasceu em 1535, sem clausura no início.',
    ],
    tipo: 'Virgem e fundadora',
    padroeiro: 'Educadoras.',
  ),
  SantoInfo(
    'São Valério',
    '1-29',
    'Martirológio',
    [
      'Segundo bispo de Tréveris, na Alemanha, no século III.',
      'Discípulo, segundo a tradição, de São Pedro.',
      'Evangelizou a região do Mosela.',
    ],
    tipo: 'Bispo',
    incerteza: 'Datas e detalhes são tradição tardia.',
  ),
  SantoInfo(
    'Santa Martina',
    '1-30',
    'Martirológio',
    [
      'Jovem romana martirizada no século III, segundo a tradição.',
      'Recusou sacrificar aos ídolos diante do imperador.',
      'Padroeira de Roma.',
    ],
    tipo: 'Virgem e mártir',
    incerteza: 'Atas tardias; culto antigo em Roma.',
  ),
  SantoInfo(
    'Santa Brígida da Irlanda',
    '2-1',
    'Martirológio',
    [
      'Abadessa irlandesa (c. 451-525), fundadora do mosteiro de Kildare.',
      'Com São Patrício e São Columba, é padroeira da Irlanda.',
      'Famosa pela caridade com os pobres e os viajantes.',
    ],
    tipo: 'Abadessa',
    padroeiro: 'Irlanda.',
  ),
  SantoInfo(
    'São Brás',
    '2-3',
    'Memória facultativa',
    [
      'Bispo de Sebaste, na Armênia, mártir no século IV.',
      'A tradição conta que curou uma criança engasgada com uma espinha.',
      'No seu dia abençoam-se as gargantas com duas velas cruzadas.',
    ],
    tipo: 'Bispo e mártir',
    padroeiro: 'Doenças da garganta.',
  ),
  SantoInfo('São João de Brito', '2-4', 'Martirológio', [
    'Jesuíta português (1647-1693), missionário na Índia.',
    'Adotou costumes locais para anunciar o Evangelho aos pobres.',
    'Martirizado em Oriur, depois de longa prisão e torturas.',
  ], tipo: 'Mártir'),
  SantoInfo('São Paulo Miki e companheiros', '2-6', 'Memória', [
    'Vinte e seis mártires crucificados em Nagasaki, Japão, em 1597.',
    'Paulo Miki, jesuíta japonês, pregou da cruz aos que assistiam.',
    'Entre eles havia franciscanos, jesuítas e leigos, inclusive crianças.',
  ], tipo: 'Mártires'),
  SantoInfo(
    'São Ricardo',
    '2-7',
    'Martirológio',
    [
      'Rei inglês do século VIII, pai de santos missionários.',
      'Morreu em peregrinação a Roma, em Lucca, na Itália.',
      'Pai de São Vilibaldo, Santa Valburga e São Vunibaldo.',
    ],
    tipo: 'Confessor',
    incerteza: 'Detalhes vêm de vidas posteriores dos filhos.',
  ),
  SantoInfo('São Miguel Febres Cordero', '2-9', 'Martirológio', [
    'Irmão lassalista equatoriano (1854-1910), educador e escritor.',
    'Nasceu com os pés deformados e dedicou-se aos livros e aos alunos.',
    'Primeiro santo nascido no Equador.',
  ], tipo: 'Confessor'),
  SantoInfo(
    'Santa Eulália',
    '2-12',
    'Martirológio',
    [
      'Jovem mártir de Barcelona, na perseguição de Diocleciano (c. 303).',
      'A tradição a apresenta confessando Cristo diante do juiz.',
      'Padroeira de Barcelona.',
    ],
    tipo: 'Virgem e mártir',
    incerteza: 'Atas tardias e semelhança com Eulália de Mérida.',
  ),
  SantoInfo('Santa Catarina de Ricci', '2-13', 'Martirológio', [
    'Dominicana florentina (1522-1590), mística e priora.',
    'Correspondia-se com santos e príncipes, aconselhando reformas.',
    'Recebeu os estigmas, segundo testemunhas do mosteiro.',
  ], tipo: 'Virgem'),
  SantoInfo('São Cláudio La Colombière', '2-15', 'Martirológio', [
    'Jesuíta francês (1641-1682), diretor espiritual de Santa Margarida Maria.',
    'Ajudou a difundir a devoção ao Sagrado Coração de Jesus.',
    'Preso na Inglaterra por ser padre católico.',
  ], tipo: 'Confessor'),
  SantoInfo(
    'Sete Santos Fundadores dos Servitas',
    '2-17',
    'Memória facultativa',
    [
      'Sete mercadores de Florença que, em 1233, retiraram-se para servir Maria.',
      'Fundaram a Ordem dos Servos de Maria (servitas).',
      'Canonizados juntos em 1888.',
    ],
    tipo: 'Confessores',
  ),
  SantoInfo('São Conrado de Piacenza', '2-19', 'Martirológio', [
    'Nobre italiano (1290-1351) que, após um incêndio causado por ele, fez-se eremita.',
    'Viveu em grutas da Sicília, em oração e penitência.',
    'Venerado como protetor contra hérnias, por tradição popular.',
  ], tipo: 'Eremita'),
  SantoInfo('Santos Francisco e Jacinta Marto', '2-20', 'Memória facultativa', [
    'Pastorinhos de Fátima (1908-1919 e 1910-1920), videntes das aparições de 1917.',
    'Ofereceram sacrifícios e orações pela conversão dos pecadores.',
    'Canonizados em Fátima em 2017, as crianças não mártires mais jovens canonizadas.',
  ], tipo: 'Confessores'),
  SantoInfo('São Pedro Damião', '2-21', 'Memória facultativa', [
    'Monge e cardeal italiano (1007-1072), reformador da Igreja.',
    'Combateu a simonia e a corrupção do clero com escritos fortes.',
    'Doutor da Igreja.',
  ], tipo: 'Bispo e doutor'),
  SantoInfo('Santa Valburga', '2-25', 'Martirológio', [
    'Abadessa inglesa (c. 710-779), missionária na Alemanha.',
    'Irmã de São Vilibaldo, governou mosteiro duplo de monges e monjas.',
    'Seu túmulo em Eichstätt é centro antigo de peregrinação.',
  ], tipo: 'Abadessa'),
  SantoInfo('São Alexandre de Alexandria', '2-26', 'Martirológio', [
    'Bispo de Alexandria (m. 328) que condenou Ário e defendeu a divindade de Cristo.',
    'Levou ao Concílio de Niceia (325) o jovem diácono Atanásio.',
    'Preparou a sucessão de Atanásio como bispo.',
  ], tipo: 'Bispo'),
  SantoInfo(
    'São Gabriel de Nossa Senhora das Dores',
    '2-27',
    'Martirológio',
    [
      'Jovem passionista italiano (1838-1862), de nome Francisco Possenti.',
      'Deixou a vida mundana após uma procissão e entrou no noviciado.',
      'Morreu de tuberculose aos 23 anos, modelo dos jovens.',
    ],
    tipo: 'Confessor',
    padroeiro: 'Jovens; seminaristas.',
  ),
  SantoInfo('São Romão', '2-28', 'Martirológio', [
    'Eremita do Jura, na França (c. 390-460), fundador de mosteiros.',
    'Com o irmão Lupicino, evangelizou a região das montanhas.',
    'Acolheu leprosos e pobres em sua solidão.',
  ], tipo: 'Abade'),
  // Leva martirológio 2026-12-23: 6 dias vazios.
  SantoInfo(
    'Santa Paula Isabel Cerioli',
    '12-24',
    'Martirológio',
    [
      'Nasceu Costanza Cerioli em Soncino, na Itália, em 28 de janeiro de 1816, em família nobre e rica.',
      'Viúva e tendo perdido os filhos ainda pequenos, abriu sua casa de Comonte, perto de Bérgamo, a meninas pobres e órfãs do campo.',
      'Em 8 de dezembro de 1857 fundou, com seis companheiras, o Instituto das Irmãs da Sagrada Família, tomando o nome de Paula Isabel.',
      'Em 4 de novembro de 1863 fundou também os Irmãos da Sagrada Família, para o socorro material e a educação moral e religiosa dos camponeses.',
      'Morreu em Comonte em 24 de dezembro de 1865, véspera do Natal; foi canonizada por São João Paulo II em 16 de maio de 2004.',
    ],
    tipo: 'Fundadora',
    fonte: 'https://nossossantoscatolicos.com.br/santos/santa-paula-isabel-cerioli/',
  ),

  SantoInfo(
    'São José Allamano',
    '2-16',
    'Martirológio',
    [
      'Nasceu em Castelnuovo, no norte da Itália, em 21 de janeiro de 1851, e foi sacerdote diocesano de Turim.',
      'Em outubro de 1880, aos 29 anos, tornou-se reitor do Santuário da Consolata, em Turim.',
      'Em 29 de janeiro de 1901 fundou o Instituto Missões Consolata; os primeiros missionários chegaram ao Quênia em 1902.',
      'Em 29 de janeiro de 1910 fundou as Irmãs Missionárias da Consolata, sem nunca ter sido missionário fora de sua terra.',
      'Morreu em Turim em 16 de fevereiro de 1926; foi canonizado pelo Papa Francisco em 20 de outubro de 2024.',
    ],
    tipo: 'Sacerdote e fundador',
    padroeiro: 'Missionários e Irmãs Missionárias da Consolata',
    frase: 'Primeiro santos, depois missionários.',
    fonte: 'https://osaopaulo.org.br/sao-paulo/padre-allamano-fundador-dos-missionarios-e-missionarias-da-consolata-e-canonizado/',
  ),

  SantoInfo(
    'Santa Gertrudes Comensoli',
    '2-18',
    'Martirológio',
    [
      'Nasceu Caterina Comensoli em Bienno, perto de Bréscia, na Itália, em 18 de janeiro de 1847, em família pobre e profundamente religiosa.',
      'Em 1880, em Roma, falou com o Papa Leão XIII do projeto de um instituto dedicado à adoração do Santíssimo Sacramento.',
      'Em 15 de dezembro de 1882, com duas companheiras e o apoio do bispo de Bérgamo e do padre Francisco Spinelli, começou as Irmãs Sacramentinas de Bérgamo, com a primeira hora de adoração.',
      'Em 15 de dezembro de 1884 tomou o nome de Irmã Gertrudes do Santíssimo Sacramento; o instituto recebeu reconhecimento canônico em 8 de setembro de 1891.',
      'Morreu em Bérgamo em 18 de fevereiro de 1903; foi canonizada por Bento XVI em 26 de abril de 2009.',
    ],
    tipo: 'Virgem e fundadora',
    fonte: 'https://www.vatican.va/news_services/liturgy/saints/2009/ns_lit_doc_20090426_comensoli_en.html',
  ),

  SantoInfo(
    'Santo Etelberto de Kent',
    '2-24',
    'Martirológio',
    [
      'Rei de Kent, na Inglaterra, casou-se com Berta, princesa cristã filha de Cariberto, rei dos francos, e permitiu que ela praticasse sua fé na antiga igreja de São Martinho, em Cantuária.',
      'Em 597 acolheu Santo Agostinho de Cantuária e os missionários enviados pelo Papa São Gregório Magno, permitindo que pregassem livremente na capital.',
      'Convertido ao cristianismo, foi batizado e apoiou a missão, sem obrigar seus súditos pagãos a receber o batismo.',
      'Favoreceu a fundação da catedral e do mosteiro de São Pedro e São Paulo em Cantuária e da catedral de Rochester.',
      'Morreu em 24 de fevereiro de 616, após um reinado descrito por São Beda como de 56 anos, e foi sepultado em Cantuária.',
    ],
    tipo: 'Rei',
    incerteza: 'A data exata do batismo não é registrada por Beda nem por Gregório; a tradição posterior a situa em 597, e é certo que em 601 ele já era cristão.',
    fonte: 'https://www.newadvent.org/cathen/05553b.htm',
  ),

  SantoInfo(
    'Santo Osvaldo de Worcester',
    '2-29',
    'Martirológio',
    [
      'Monge beneditino inglês do século X, formado na abadia de Fleury, na França, sobrinho de Santo Odo, arcebispo de Cantuária.',
      'São Dunstan o consagrou bispo de Worcester por volta de 961-962; em 972 tornou-se também arcebispo de York, conservando a sé de Worcester com sanção do Papa.',
      'Com São Dunstan e Santo Etelvoldo, liderou a renovação da vida beneditina na Inglaterra, introduzindo a Regra de São Bento em muitos mosteiros, como Ramsey, Westbury, Pershore e Winchcombe.',
      'Na Quaresma, lavava todos os dias os pés de doze pobres e os servia à mesa.',
      'Morreu em Worcester em 29 de fevereiro de 992, ao fim desse serviço aos pobres; nos anos não bissextos, sua memória é lida em 28 de fevereiro.',
    ],
    tipo: 'Bispo e monge',
    fonte:
        'https://www.catholic.com/encyclopedia/oswald-saint-archbishop-of-york',
  ),

  SantoInfo(
    'São Davi de Gales',
    '3-1',
    'Martirológio',
    [
      'Monge e bispo galês do século VI, conhecido em galês como Dewi Sant, padroeiro do País de Gales.',
      'Fundou um mosteiro austero em Mynyw, em latim Menevia, na ponta ocidental de Pembrokeshire, onde hoje fica a cidade de St Davids e sua catedral.',
      'O Martirológio Romano o inscreve em 1º de março como bispo de Menevia, que governou seu mosteiro seguindo o exemplo dos Padres do Oriente, e dele partiram monges para evangelizar o País de Gales e regiões vizinhas.',
      'Seu santuário em St Davids tornou-se grande lugar de peregrinação na Idade Média.',
      'A tradição situa sua morte em 1º de março, por volta de 589; o dia é também o dia nacional do País de Gales.',
    ],
    tipo: 'Bispo e abade',
    padroeiro: 'País de Gales',
    incerteza: 'As fontes sobre sua vida são tardias, séculos depois de sua morte; datas de nascimento e morte são aproximadas, e muitos episódios pertencem à tradição.',
    fonte: 'https://www.britannica.com/biography/Saint-David',
  ),
];

/// Procura pelo nome do calendário; sem ficha, devolve null e a tela
/// diz só o que se sabe.
SantoInfo? santoInfoPorNome(String nome) {
  String normalizar(String t) =>
      t.toLowerCase().replaceAll(RegExp(r'[^a-zà-ÿ0-9 ]'), '').trim();
  final alvo = normalizar(nome);
  for (final santo in santosBase) {
    final candidato = normalizar(santo.nome);
    if (candidato == alvo ||
        alvo.contains(candidato) ||
        candidato.contains(alvo)) {
      return santo;
    }
  }
  return null;
}

/// Ficha pelo dia do calendário ('mes-dia'), para a tela do santo
/// do dia achar a história mesmo quando o nome da celebração varia.
SantoInfo? santoInfoPorData(DateTime data) {
  final chave = '${data.month}-${data.day}';
  for (final santo in santosBase) {
    if (santo.data == chave) return santo;
  }
  return null;
}

/// Todos os santos do dia (o martirológio tem vários por dia).
List<SantoInfo> santosDoDia(DateTime data) {
  final chave = '${data.month}-${data.day}';
  return santosBase.where((s) => s.data == chave).toList();
}

/// Dias do ano (mes-dia) com pelo menos um santo na base.
int get diasDoAnoCobertos =>
    santosBase.map((s) => s.data).where((d) => d != 'movel').toSet().length;
