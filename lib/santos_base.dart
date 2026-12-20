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
  });
  final String nome; // exato como no calendário do app/CNBB
  final String data; // 'mes-dia' ou 'movel'
  final String grau;
  final List<String> fatos; // 3-4, pt-BR, curtos
  final String frase, padroeiro, incerteza, fonte;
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
