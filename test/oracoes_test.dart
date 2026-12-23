import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/avatar.dart';
import 'package:shema/marca.dart';
import 'package:shema/biblia.dart';
import 'package:shema/models.dart';
import 'package:shema/oracoes.dart';
import 'package:shema/screens.dart';
import 'package:shema/sound.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';
import 'package:shema/voz_leitura.dart';

class _VozFalsa implements VozLeitura {
  final falas =
      <
        ({String texto, IdiomaOracao idioma, String perfil, String? oracaoId})
      >[];
  int paradas = 0;

  @override
  Future<List<VozDoAparelho>> vozes() async => const [
    VozDoAparelho(nome: 'pt-br-x-afs-local', idioma: 'pt-BR', qualidade: 400),
    VozDoAparelho(nome: 'it-it-x-itd-local', idioma: 'it-IT', qualidade: 300),
    VozDoAparelho(nome: 'en-us-x-sfg-local', idioma: 'en-US', qualidade: 500),
  ];

  @override
  Future<ResultadoVoz> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String vozAparelho = '',
    String? oracaoId,
  }) async {
    falas.add((
      texto: texto,
      idioma: idioma,
      perfil: perfil.id,
      oracaoId: oracaoId,
    ));
    return ResultadoVoz.falando;
  }

  @override
  Future<void> parar() async => paradas++;
}

void main() {
  group('orações', () {
    test('catálogo tem português e latim em todas', () {
      expect(oracoesConhecidas.length, greaterThanOrEqualTo(12));
      for (final oracao in oracoesConhecidas) {
        expect(oracao.titulo, isNotEmpty);
        expect(oracao.tituloLatim, isNotEmpty);
        expect(oracao.portugues.length, greaterThan(30));
        expect(oracao.latim.length, greaterThan(30));
      }
      expect(oracaoPaiNosso.latim, startsWith('Pater noster'));
      expect(oracaoAveMaria.portugues, contains('cheia de graça'));
      expect(oracaoCredo.latim, contains('descendit ad inferos'));
    });

    test('oração longa divide em partes sem perder texto', () {
      final partes = dividirOracao(oracaoCredo.portugues);
      expect(partes.length, greaterThan(1));
      expect(partes.join(' '), oracaoCredo.portugues);
      expect(dividirOracao(oracaoAveMaria.portugues), [
        oracaoAveMaria.portugues,
      ]);
    });

    test('mistérios do dia seguem a distribuição da semana', () {
      expect(
        misteriosDoDia(DateTime(2026, 12, 21)),
        ConjuntoMisterios.gozosos,
      ); // segunda
      expect(
        misteriosDoDia(DateTime(2026, 12, 22)),
        ConjuntoMisterios.dolorosos,
      );
      expect(
        misteriosDoDia(DateTime(2026, 12, 23)),
        ConjuntoMisterios.gloriosos,
      );
      expect(
        misteriosDoDia(DateTime(2026, 12, 24)),
        ConjuntoMisterios.luminosos,
      );
      expect(
        misteriosDoDia(DateTime(2026, 12, 25)),
        ConjuntoMisterios.dolorosos,
      );
      expect(misteriosDoDia(DateTime(2026, 12, 26)), ConjuntoMisterios.gozosos);
      expect(
        misteriosDoDia(DateTime(2026, 12, 27)),
        ConjuntoMisterios.gloriosos,
      );
    });

    test('terço completo tem sequência e contagens certas', () {
      for (final conjunto in ConjuntoMisterios.values) {
        final passos = passosDoTerco(conjunto);
        expect(passos.first.tipo, TipoPassoTerco.sinalDaCruz);
        expect(passos.last.tipo, TipoPassoTerco.conclusao);
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.misterio),
          hasLength(5),
        );
        expect(
          passos.where(
            (p) => p.tipo == TipoPassoTerco.aveMaria && p.dezena != null,
          ),
          hasLength(50),
        );
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.aveMaria),
          hasLength(53), // 3 iniciais + 50
        );
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.paiNosso),
          hasLength(6), // abertura + uma por dezena
        );
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.gloria),
          hasLength(6), // abertura + uma por dezena
        );
        // Depois de cada Glória: Ó meu Jesus com o Abençoai Santo
        // Padre e a Imaculada — abertura + cinco dezenas.
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.ohMeuJesus),
          hasLength(6),
        );
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.imaculada),
          hasLength(6),
        );
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.providencia),
          hasLength(1),
        );
        for (var i = 0; i < passos.length; i++) {
          if (passos[i].tipo == TipoPassoTerco.gloria &&
              passos[i].titulo == 'Glória') {
            expect(passos[i + 1].tipo, TipoPassoTerco.ohMeuJesus);
            expect(
              passos[i + 1].texto,
              contains('Abençoai o Santo Padre o Papa'),
            );
            expect(passos[i + 1].texto, contains('todo o clero'));
            expect(passos[i + 1].texto, contains('dai-nos a paz'));
            expect(passos[i + 2].tipo, TipoPassoTerco.imaculada);
            expect(passos[i + 2].texto, contains('São Miguel Arcanjo'));
          }
        }
        // Fim: Infinitas graças, Salve Rainha, Papa, Providência.
        final tipos = [for (final p in passos) p.tipo];
        expect(
          tipos.indexOf(TipoPassoTerco.agradecimento),
          lessThan(tipos.indexOf(TipoPassoTerco.salveRainha)),
        );
        expect(
          tipos.indexOf(TipoPassoTerco.salveRainha),
          lessThan(tipos.indexOf(TipoPassoTerco.providencia)),
        );
        expect(tipos.indexOf(TipoPassoTerco.providencia), passos.length - 2);
        expect(
          passos[tipos.indexOf(TipoPassoTerco.providencia)].texto,
          contains('assim creio, assim espero'),
        );
        for (var dezena = 1; dezena <= 5; dezena++) {
          final contas = passos
              .where(
                (p) => p.dezena == dezena && p.tipo == TipoPassoTerco.aveMaria,
              )
              .map((p) => p.conta)
              .toList();
          expect(contas, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
        }
        // Ordem conferida no Rede Católica mais recente: cada
        // dezena é mistério, Pai Nosso, dez Ave Marias, Glória,
        // Ó meu Jesus e Imaculada.
        for (var i = 0; i < passos.length; i++) {
          final passo = passos[i];
          if (passo.tipo == TipoPassoTerco.aveMaria &&
              passo.dezena != null &&
              passo.conta == 1) {
            expect(
              passos[i - 1].tipo,
              TipoPassoTerco.paiNosso,
              reason: 'dezena ${passo.dezena} abre com Pai Nosso',
            );
            expect(passos[i - 2].tipo, TipoPassoTerco.misterio);
          }
        }
        // Invocações do Angelus nas três Ave Marias iniciais.
        final iniciais = passos
            .where((p) => p.tipo == TipoPassoTerco.aveMaria && p.dezena == null)
            .toList();
        expect(iniciais[0].texto, contains('O anjo anunciou a Maria'));
        expect(iniciais[1].texto, contains('Eis aqui a escrava do Senhor'));
        expect(iniciais[2].texto, contains('E o Verbo divino se fez carne'));
        expect(passos, hasLength(89));
      }
    });

    test(
      'mistérios têm reflexão e leitura completa, voz lê a reflexão',
      () async {
        final biblia = await Biblia.carregar();
        var total = 0;
        for (final conjunto in ConjuntoMisterios.values) {
          for (final misterio in misteriosDoTerco[conjunto]!) {
            total++;
            expect(
              misterio.leitura.length,
              greaterThan(20),
              reason: misterio.titulo,
            );
            expect(misterio.leituraLatim, isNotEmpty, reason: misterio.titulo);
            expect(
              misterio.explicacao.length,
              greaterThan(50),
              reason: misterio.titulo,
            );
            expect(
              misterio.explicacaoLatim,
              isNotEmpty,
              reason: misterio.titulo,
            );
            // Leitura é o texto da Bíblia embutida, versículo a versículo.
            final versiculos = biblia.resolver(misterio.leituraReferencia);
            expect(versiculos, isNotEmpty, reason: misterio.leituraReferencia);
            expect(
              misterio.leitura,
              versiculos.map((v) => v.texto).join(' '),
              reason: misterio.titulo,
            );
            // A referência completa resolve na passagem inteira,
            // para o modal de leitura do mistério.
            final passagem = biblia.resolver(misterio.referencia);
            expect(passagem, isNotEmpty, reason: misterio.referencia);
            expect(
              passagem.map((v) => v.texto).join(' '),
              contains(misterio.leitura.split(' ').take(4).join(' ')),
              reason: misterio.titulo,
            );
          }
          // Todo passo tem texto e gravação do narrador do perfil.
          // No mistério a voz lê título, reflexão e fruto — a
          // leitura não entra no terço, só no modal.
          for (final passo in passosDoTerco(conjunto)) {
            expect(passo.texto, isNotEmpty, reason: passo.titulo);
            expect(passo.textoLatim, isNotEmpty, reason: passo.titulo);
            if (passo.tipo == TipoPassoTerco.misterio) {
              expect(passo.texto, contains(passo.misterio!.explicacao));
              expect(passo.texto, contains(passo.misterio!.fruto));
              expect(passo.texto, isNot(contains(passo.misterio!.leitura)));
              expect(
                passo.textoLatim,
                contains(passo.misterio!.explicacaoLatim),
              );
              expect(
                passo.textoLatim,
                isNot(contains(passo.misterio!.leituraLatim)),
              );
            }
          }
        }
        expect(total, 20);
      },
    );

    test('intenções aparecem depois do primeiro mistério', () {
      final sem = passosDoTerco(ConjuntoMisterios.gozosos);
      expect(sem.where((p) => p.tipo == TipoPassoTerco.intencoes), isEmpty);
      final com = passosDoTerco(
        ConjuntoMisterios.gozosos,
        intencoes: ['Pela minha família', '  Pela saúde da vó  '],
      );
      final i = com.indexWhere((p) => p.tipo == TipoPassoTerco.intencoes);
      expect(i, greaterThan(0));
      expect(com[i - 1].tipo, TipoPassoTerco.misterio);
      expect(com[i - 1].dezena, 1);
      expect(com[i + 1].tipo, TipoPassoTerco.paiNosso);
      expect(com[i + 2].tipo, TipoPassoTerco.aveMaria);
      expect(com[i + 2].conta, 1);
      expect(com[i].texto, contains('Pela minha família'));
      expect(com[i].texto, contains('Pela saúde da vó'));
      expect(contaDoPassoTerco(com[i]).lugar, LugarContaTerco.medalha);
      expect(com, hasLength(90));
      // Marcada como já foi, sai do terço mas fica anotada.
      final perfil = Perfil(
        intencoesTerco: [
          IntencaoTerco(
            texto: 'Pela família',
            categoria: 'familia',
            imagem: 'paz-protecao',
            cor: 2,
          ),
          IntencaoTerco(texto: 'Já atendida', feita: true),
        ],
      );
      expect(perfil.intencoesAtivas, ['Pela família']);
      final lido = Perfil.fromJson(perfil.toJson());
      expect(lido.intencoesTerco, hasLength(2));
      expect(lido.intencoesAtivas, ['Pela família']);
      expect(lido.intencoesTerco.first.categoria, 'familia');
      expect(lido.intencoesTerco.first.imagem, 'paz-protecao');
      expect(lido.intencoesTerco.first.cor, 2);
      // Cartão antigo, sem categoria/imagem/cor, continua abrindo.
      final antigo = IntencaoTerco.fromJson({'texto': 'Antiga'});
      expect(antigo.categoria, 'familia');
      expect(antigo.imagem, 'familia');
      expect(antigo.cor, 0);
    });

    test('cada passo cai na sua conta do terço em volta da tela', () {
      final passos = passosDoTerco(ConjuntoMisterios.gozosos);
      ContaTerco conta(TipoPassoTerco tipo, {int? dezena, int? conta}) =>
          contaDoPassoTerco(
            passos.firstWhere(
              (p) =>
                  p.tipo == tipo &&
                  p.dezena == dezena &&
                  (conta == null || p.conta == conta),
            ),
          );
      // Abertura no pendente: cruz, conta grande, três Ave Marias, medalha.
      expect(conta(TipoPassoTerco.sinalDaCruz).lugar, LugarContaTerco.cruz);
      expect(conta(TipoPassoTerco.credo).lugar, LugarContaTerco.cruz);
      expect(
        conta(TipoPassoTerco.paiNosso).lugar,
        LugarContaTerco.pendenteGrande,
      );
      for (var i = 1; i <= 3; i++) {
        final c = conta(TipoPassoTerco.aveMaria, conta: i);
        expect(c.lugar, LugarContaTerco.pendente);
        expect(c.indice, i - 1);
      }
      expect(conta(TipoPassoTerco.gloria).lugar, LugarContaTerco.medalha);
      // Volta: dez Ave Marias de cada lado do entremeio e quatro
      // contas grandes de Pai Nosso entre as dezenas.
      for (var d = 1; d <= 5; d++) {
        final base = (d - 1) * 11;
        final misterio = conta(TipoPassoTerco.misterio, dezena: d);
        if (d == 1) {
          expect(misterio.lugar, LugarContaTerco.medalha);
        } else {
          expect(misterio.indice, base - 1);
          expect(misterio.grande, isTrue);
        }
        for (var i = 1; i <= 10; i++) {
          final c = conta(TipoPassoTerco.aveMaria, dezena: d, conta: i);
          expect(c.lugar, LugarContaTerco.volta);
          expect(c.indice, base + i - 1);
        }
        final pai = conta(TipoPassoTerco.paiNosso, dezena: d);
        if (d == 1) {
          expect(pai.lugar, LugarContaTerco.medalha);
        } else {
          expect(pai.indice, base - 1);
          expect(pai.grande, isTrue);
        }
      }
      expect(totalContasVoltaTerco, 54);
      // Glória da última dezena e encerramento voltam à medalha e à cruz.
      expect(
        conta(TipoPassoTerco.gloria, dezena: 5).lugar,
        LugarContaTerco.medalha,
      );
      expect(conta(TipoPassoTerco.salveRainha).lugar, LugarContaTerco.medalha);
      expect(conta(TipoPassoTerco.conclusao).lugar, LugarContaTerco.cruz);
    });

    test('geometria do terço sobe, quadrada e sem conta sobreposta', () {
      for (final tamanho in const [
        Size(390, 768),
        Size(360, 700),
        Size(796, 366),
        Size(740, 340),
      ]) {
        final geo = geometriaTerco(tamanho);
        final deitado = tamanho.height < 520;
        // Sem card no topo e com ela dentro da volta: a volta
        // ocupa o espaço superior da tela.
        expect(geo.topoVolta, deitado ? 12 : 14, reason: '$tamanho');
        // Bordas quadradas: conta do topo e da lateral encostam
        // nas bordas da volta, sem o arco desperdiçar os cantos.
        final topoConta = geo.centrosVolta
            .map((c) => c.dy)
            .reduce((a, b) => a < b ? a : b);
        final esquerdaConta = geo.centrosVolta
            .map((c) => c.dx)
            .reduce((a, b) => a < b ? a : b);
        expect(topoConta - geo.topoVolta, lessThan(14), reason: '$tamanho');
        expect(esquerdaConta, lessThan(24), reason: '$tamanho');

        void semSobrepor(
          Offset a,
          double raioA,
          Offset b,
          double raioB,
          String onde,
        ) {
          // Folga de verdade entre as bolinhas — o Cainã viu no
          // aparelho as do início ainda muito coladas. Além do
          // crescimento da conta atual (+.9), sobram pelo menos
          // 4 de respiro entre uma conta e a vizinha.
          expect(
            (a - b).distance,
            greaterThan(raioA + raioB + 4),
            reason: '$onde em $tamanho',
          );
        }

        // Volta inteira, com o entremeio como 55ª conta do laço.
        for (var i = 0; i < geo.centrosVolta.length - 1; i++) {
          semSobrepor(
            geo.centrosVolta[i],
            geo.raioDaVolta(i),
            geo.centrosVolta[i + 1],
            geo.raioDaVolta(i + 1),
            'volta $i',
          );
        }
        semSobrepor(
          geo.medalha,
          geo.raioMedalha,
          geo.centrosVolta.first,
          geo.raioDaVolta(0),
          'antes do entremeio, direita',
        );
        semSobrepor(
          geo.medalha,
          geo.raioMedalha,
          geo.centrosVolta.last,
          geo.raioDaVolta(geo.centrosVolta.length - 1),
          'antes do entremeio, esquerda',
        );
        // Pendente: medalha, três Ave Marias e Pai Nosso.
        final pendente = <(Offset, double)>[
          (geo.medalha, geo.raioMedalha),
          for (final c in geo.pendentes) (c, geo.raioPendentePequena),
          (geo.grandePendente, geo.raioPendenteGrande),
        ];
        for (var i = 0; i < pendente.length - 1; i++) {
          semSobrepor(
            pendente[i].$1,
            pendente[i].$2,
            pendente[i + 1].$1,
            pendente[i + 1].$2,
            'pendente $i',
          );
        }
        // Cruz separada da conta grande do pendente.
        expect(
          (geo.cruz - geo.grandePendente).distance,
          greaterThan(geo.raioPendenteGrande + (deitado ? 8 : 12.5) + 2),
          reason: 'cruz em $tamanho',
        );
      }
    });

    test('voz limpa marcas e prioriza pt/latim', () {
      expect(
        textoParaVoz('℣. Rogai por nós.\n℟. Amém.'),
        'Rogai por nós. Amém.',
      );
      final escolhidas = vozesParaEscolha(const [
        VozDoAparelho(nome: 'en', idioma: 'en-US'),
        VozDoAparelho(nome: 'it', idioma: 'it-IT'),
        VozDoAparelho(nome: 'pt', idioma: 'pt-BR'),
        VozDoAparelho(nome: 'la', idioma: 'la'),
      ]);
      expect(escolhidas.map((v) => v.nome), ['pt', 'la']);
      expect(perfisVoz.map((p) => p.id), ['serena', 'forte']);
      // Perfil antigo estranho cai na Serena, sem distorcer o tom.
      expect(perfilVozPorId('clara').id, 'serena');
      expect(perfilVozPorId('jovem').id, 'serena');
      for (final perfil in perfisVoz) {
        // Vozes profundas, sem distorcer.
        expect(perfil.tom, inInclusiveRange(0.78, 0.95), reason: perfil.id);
      }
    });

    test('música para na narração e volta depois', () async {
      final som = ShemaSom.instancia;
      final eventos = <bool>[];
      som.aoNarracaoTeste = eventos.add;
      addTearDown(() async {
        som.aoNarracaoTeste = null;
        await som.retomarMusicaAposNarracao();
      });
      await som.pararMusicaParaNarracao();
      expect(som.narrando, isTrue);
      // Pedir a trilha no meio da leitura não religa a música.
      await som.trilhaHome();
      expect(som.narrando, isTrue);
      await som.retomarMusicaAposNarracao();
      expect(som.narrando, isFalse);
      expect(eventos, [true, false]);
    });

    test('perfil guarda voz e progresso do terço', () {
      final perfil = Perfil(
        vozPerfil: 'forte',
        vozAparelho: 'pt-br-x-afs-local',
        vozAutomaticaTerco: true,
        tercoConjunto: 'luminosos',
        tercoPasso: 31,
        tercoIdioma: 'latim',
      );
      final lido = Perfil.fromJson(perfil.toJson());
      expect(lido.vozPerfil, 'forte');
      expect(lido.vozAparelho, 'pt-br-x-afs-local');
      expect(lido.vozAutomaticaTerco, isTrue);
      expect(lido.tercoConjunto, 'luminosos');
      expect(lido.tercoPasso, 31);
      expect(lido.tercoIdioma, 'latim');
    });

    test('novos personagens e acessórios codificam', () {
      expect(
        personagensAvatar.map((p) => p.$1),
        containsAll(['peregrina', 'nova-eva', 'profeta', 'guardiao']),
      );
      expect(
        acessoriosAvatar.map((a) => a.$1),
        containsAll(['terco', 'vela', 'livro', 'violao']),
      );
      const estilo = EstiloAvatar(
        personagem: 'peregrina',
        acessorio: 'terco',
        moldura: 'contas',
      );
      final lido = EstiloAvatar.decodificar(estilo.codificar());
      expect(lido.personagem, 'peregrina');
      expect(lido.acessorio, 'terco');
      expect(lido.moldura, 'contas');
    });
  });

  group('telas de orações', () {
    Future<void> aparelho(WidgetTester tester, Size tamanho) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('catálogo abre oração e alterna para latim', (tester) async {
      await aparelho(tester, const Size(390, 844));
      final store = ShemaStore();
      final voz = _VozFalsa();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: OracoesScreen(
            store: store,
            agora: DateTime(2026, 12, 21),
            voz: voz,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Orações'), findsOneWidget);
      expect(find.text('Terço guiado'), findsOneWidget);
      expect(find.text('Mistérios gozosos'), findsOneWidget);
      expect(find.text('Pai Nosso'), findsOneWidget);
      // Lista de orações: cards transparentes (Cainã).
      final cardsLista = tester
          .widgetList<ShemaCard>(find.byType(ShemaCard))
          .toList();
      expect(cardsLista, isNotEmpty);
      expect(cardsLista.every((c) => c.alpha == .26), isTrue);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Ave Maria').first);
      await tester.pumpAndSettle();
      // Dentro da oração: nenhum card atrás do texto (Cainã).
      expect(find.byType(ShemaCard), findsNothing);
      expect(find.textContaining('cheia de graça'), findsOneWidget);
      await tester.tap(find.text('Latim'));
      await tester.pump();
      expect(find.textContaining('gratia plena'), findsOneWidget);
      await tester.tap(find.text('Ouvir'));
      await tester.pump();
      expect(voz.falas.single.idioma, IdiomaOracao.latim);
      expect(tester.takeException(), isNull);
    });

    testWidgets('terço avança no toque, volta e guarda progresso', (
      tester,
    ) async {
      await aparelho(tester, const Size(390, 844));
      final store = ShemaStore();
      final voz = _VozFalsa();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: TercoScreen(
            store: store,
            conjunto: ConjuntoMisterios.gozosos,
            voz: voz,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Sinal da cruz'), findsOneWidget);
      expect(find.textContaining('Em nome do Pai'), findsOneWidget);
      // Sem card atrás dela: nada de cabeçalho nem de "Terço
      // guiado" escrito; a Aparecida fica dentro da volta,
      // centrada e sempre no meio da altura entre as contas do
      // topo (base delas em ~22) e o começo do texto, e a
      // oração na serifada dourada.
      expect(find.byType(Cabecalho), findsNothing);
      expect(find.text('Terço guiado'), findsNothing);
      expect(find.byType(IconeNossaSenhoraAparecida), findsOneWidget);
      expect(
        tester.getCenter(find.byType(IconeNossaSenhoraAparecida)).dx,
        closeTo(195, 2),
      );
      final topoTexto = tester.getTopLeft(find.text('Sinal da cruz')).dy;
      expect(
        tester.getCenter(find.byType(IconeNossaSenhoraAparecida)).dy,
        closeTo((22 + topoTexto) / 2, 8),
      );
      // Dourado vivo no traço dela, não o dourado claro fosco.
      expect(MarcaCores.douradoVivo, const Color(0xFFFFC21F));
      expect(
        tester.getSize(find.byType(IconeNossaSenhoraAparecida)).height,
        greaterThan(50),
      );
      final titulo = tester.widget<Text>(find.text('Sinal da cruz'));
      expect(titulo.style?.fontFamily, 'ShemaSerif');
      expect(titulo.style?.color, ShemaColors.douradoClaro);
      final corpo = tester.widget<Text>(find.textContaining('Em nome do Pai'));
      expect(corpo.style?.fontFamily, 'ShemaSerif');
      expect(corpo.textAlign, TextAlign.justify);
      // Oração larga dentro da volta e filtro de idioma embaixo,
      // junto dos outros botões (não mais no topo).
      expect(
        tester.getSize(find.textContaining('Em nome do Pai')).width,
        greaterThan(290),
      );
      expect(tester.getCenter(find.text('Português')).dy, greaterThan(650));
      expect(tester.getCenter(find.text('Latim')).dy, greaterThan(650));
      await tester.tap(find.text('Latim'));
      await tester.pump();
      expect(find.textContaining('In nomine Patris'), findsOneWidget);
      await tester.tap(find.text('Português'));
      await tester.pump();
      expect(find.textContaining('Em nome do Pai'), findsOneWidget);

      await tester.tap(find.text('Próxima conta'));
      await tester.pump();
      expect(find.text('Oferecimento'), findsOneWidget);
      expect(store.perfil.tercoPasso, 1);

      await tester.tap(find.byTooltip('Conta anterior'));
      await tester.pump();
      expect(find.text('Sinal da cruz'), findsOneWidget);
      expect(store.perfil.tercoPasso, 0);

      await tester.tap(find.text('Ouvir · Serena'));
      await tester.pump();
      expect(voz.falas.single.texto, contains('Em nome do Pai'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('mistério mostra reflexão sem leitura, botão abre modal', (
      tester,
    ) async {
      await aparelho(tester, const Size(390, 844));
      final store = ShemaStore();
      store.perfil.vozAutomaticaTerco = true;
      final voz = _VozFalsa();
      final passos = passosDoTerco(ConjuntoMisterios.gozosos);
      final indice = passos.indexWhere(
        (p) => p.tipo == TipoPassoTerco.misterio && p.dezena == 1,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: TercoScreen(
            store: store,
            conjunto: ConjuntoMisterios.gozosos,
            passoInicial: indice,
            voz: voz,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('A Anunciação do Anjo a Maria'), findsOneWidget);
      // No mistério também: ela no meio da altura entre as
      // contas do topo e o começo do texto.
      final topoMisterio = tester
          .getTopLeft(find.textContaining('1º mistério'))
          .dy;
      expect(
        tester.getCenter(find.byType(IconeNossaSenhoraAparecida)).dy,
        closeTo((22 + topoMisterio) / 2, 8),
      );
      // Reflexão e fruto na tela; a leitura não aparece no terço.
      expect(find.textContaining('Maria escuta, acredita'), findsOneWidget);
      expect(find.text('Fruto: Humildade'), findsOneWidget);
      expect(find.textContaining('Eis aqui a serva do Senhor'), findsNothing);
      expect(find.text('Lc 1,38'), findsNothing);
      expect(find.text('Ler a passagem · Lc 1,26-38'), findsOneWidget);
      // Voz automática leu título, reflexão e fruto, sem a leitura.
      expect(voz.falas, hasLength(1));
      expect(voz.falas.single.texto, contains('Maria escuta, acredita'));
      expect(voz.falas.single.texto, contains('Humildade'));
      expect(
        voz.falas.single.texto,
        isNot(contains('Eis aqui a serva do Senhor')),
      );
      // Botão abre o modal com a passagem completa, sem avançar.
      await tester.tap(find.text('Ler a passagem · Lc 1,26-38'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Lc 1,26-38'), findsOneWidget);
      expect(find.textContaining('Gabriel'), findsWidgets);
      expect(find.textContaining('Eis aqui a serva do Senhor'), findsWidgets);
      expect(find.text('Ouvir a leitura'), findsOneWidget);
      expect(store.perfil.tercoPasso, isNot(indice + 1));
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      expect(find.text('Ler a passagem · Lc 1,26-38'), findsOneWidget);
      // Avançar lê o Pai Nosso da dezena; voltar relê a reflexão.
      await tester.tap(find.text('Próxima conta'));
      await tester.pump();
      await tester.pump();
      expect(voz.falas.last.texto, contains('Pai nosso, que estais'));
      await tester.tap(find.byTooltip('Conta anterior'));
      await tester.pump();
      await tester.pump();
      expect(voz.falas.last.texto, contains('Maria escuta, acredita'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('terço deitado e oração lado a lado sem corte', (tester) async {
      await aparelho(tester, const Size(844, 390));
      final store = ShemaStore();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: OracaoScreen(
            store: store,
            oracao: oracaoCredo,
            voz: _VozFalsa(),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining('Creio em Deus Pai'), findsOneWidget);
      expect(find.textContaining('Credo in Deum Patrem'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: TercoScreen(
            store: store,
            conjunto: ConjuntoMisterios.luminosos,
            passoInicial: 20,
            voz: _VozFalsa(),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Próxima conta'), findsOneWidget);
      // Deitado o idioma também fica embaixo, com os botões.
      expect(tester.getCenter(find.text('Latim')).dy, greaterThan(300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('início do terço sem configurar voz, só no perfil', (
      tester,
    ) async {
      await aparelho(tester, const Size(390, 844));
      final store = ShemaStore();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: TercoInicioScreen(
            store: store,
            agora: DateTime(2026, 12, 21),
            voz: _VozFalsa(),
          ),
        ),
      );
      await tester.pump();
      // Início do terço também: só o ícone, sem card nem título.
      expect(find.byType(Cabecalho), findsNothing);
      expect(find.text('Terço guiado'), findsNothing);
      expect(find.byType(IconeNossaSenhoraAparecida), findsOneWidget);
      // Sem escolha de voz no terço: configurar é só no perfil.
      expect(find.text('Serena'), findsNothing);
      expect(find.text('Forte'), findsNothing);
      expect(find.byIcon(Icons.record_voice_over), findsNothing);
      expect(find.text('Recomeçar'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('feed de intenções personalizado entra no terço', (
      tester,
    ) async {
      await aparelho(tester, const Size(390, 844));
      final store = ShemaStore();
      final voz = _VozFalsa();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: OracoesScreen(
            store: store,
            agora: DateTime(2026, 12, 21),
            voz: voz,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Minhas intenções'), findsOneWidget);
      await tester.tap(find.text('Minhas intenções'));
      await tester.pumpAndSettle();
      expect(find.text('Nenhuma intenção aqui'), findsOneWidget);

      Future<void> criar(
        String texto, {
        required String categoria,
        required String imagem,
        required int cor,
      }) async {
        await tester.tap(find.byKey(const ValueKey('nova-intencao')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('campo-intencao')),
          texto,
        );
        await tester.ensureVisible(
          find.byKey(ValueKey('categoria-$categoria')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('categoria-$categoria')));
        await tester.pump();
        await tester.ensureVisible(find.byKey(ValueKey('imagem-$imagem')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('imagem-$imagem')));
        await tester.pump();
        await tester.ensureVisible(find.byKey(ValueKey('cor-intencao-$cor')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('cor-intencao-$cor')));
        await tester.pump();
        await tester.tap(find.text('Guardar intenção'));
        await tester.pumpAndSettle();
      }

      await criar(
        'Pela minha família',
        categoria: 'familia',
        imagem: 'paz-protecao',
        cor: 2,
      );
      expect(find.text('Pela minha família'), findsOneWidget);
      expect(find.text('Família'), findsWidgets);
      expect(store.perfil.intencoesAtivas, ['Pela minha família']);
      expect(store.perfil.intencoesTerco.first.imagem, 'paz-protecao');
      expect(store.perfil.intencoesTerco.first.cor, 2);

      await criar(
        'Já foi atendida',
        categoria: 'gratidao',
        imagem: 'gratidao',
        cor: 0,
      );
      expect(store.perfil.intencoesTerco, hasLength(2));
      // A mais nova abre o feed; marcar como já foi tira do terço,
      // sem apagar o cartão.
      await tester.tap(find.text('Já foi').first);
      await tester.pump();
      expect(store.perfil.intencoesAtivas, ['Pela minha família']);
      expect(find.text('Já foi atendida'), findsOneWidget);
      expect(find.text('Desmarcar'), findsOneWidget);
      // Excluir apaga de vez.
      await tester.tap(find.byTooltip('Excluir intenção').first);
      await tester.pump();
      expect(store.perfil.intencoesTerco, hasLength(1));
      expect(tester.takeException(), isNull);

      // Personalizar o cartão que ficou troca categoria e imagem.
      await tester.tap(find.text('Personalizar'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('categoria-fe')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('categoria-fe')));
      await tester.pump();
      await tester.tap(find.text('Guardar intenção'));
      await tester.pumpAndSettle();
      expect(store.perfil.intencoesTerco.first.categoria, 'fe');
      expect(store.perfil.intencoesTerco.first.imagem, 'fe');

      // No terço, depois do primeiro mistério, ela aparece e a
      // voz lê a intenção.
      final passos = passosDoTerco(
        ConjuntoMisterios.gozosos,
        intencoes: store.perfil.intencoesAtivas,
      );
      final indice = passos.indexWhere(
        (p) => p.tipo == TipoPassoTerco.intencoes,
      );
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: shemaTheme(),
          home: TercoScreen(
            store: store,
            conjunto: ConjuntoMisterios.gozosos,
            passoInicial: indice,
            voz: voz,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Intenções'), findsOneWidget);
      expect(find.text('Pela minha família'), findsOneWidget);
      await tester.tap(find.text('Ouvir · Serena'));
      await tester.pump();
      expect(voz.falas.last.texto, contains('Pela minha família'));
      expect(tester.takeException(), isNull);
    });

    test('conta tocada mapeia para o passo certo', () {
      final passos = passosDoTerco(ConjuntoMisterios.gozosos);
      PassoTerco em(ContaTerco c) => passos[passoDaContaTerco(passos, c)];
      expect(
        em(const ContaTerco(LugarContaTerco.volta, indice: 10, grande: true))
            .titulo,
        '2º mistério',
      );
      expect(
        em(const ContaTerco(LugarContaTerco.medalha, grande: true)).titulo,
        '1º mistério',
      );
      final ave = em(const ContaTerco(LugarContaTerco.volta, indice: 13));
      expect(ave.dezena, 2);
      expect(ave.conta, 3);
      expect(
        em(const ContaTerco(LugarContaTerco.pendente, indice: 1)).conta,
        2,
      );
      expect(
        em(const ContaTerco(LugarContaTerco.cruz)).tipo,
        TipoPassoTerco.sinalDaCruz,
      );
    });

    testWidgets('contas clicáveis, voltar embaixo e uma voz só', (
      tester,
    ) async {
      await aparelho(tester, const Size(390, 844));
      final store = ShemaStore();
      store.perfil.vozPerfil = 'forte';
      final voz = _VozFalsa();
      final passos = passosDoTerco(ConjuntoMisterios.gozosos);
      final ave1 = passos.indexWhere(
        (p) => p.tipo == TipoPassoTerco.aveMaria && p.dezena == 1,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TercoScreen(
                      store: store,
                      conjunto: ConjuntoMisterios.gozosos,
                      passoInicial: ave1,
                      voz: voz,
                    ),
                  ),
                ),
                child: const Text('abrir terço'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir terço'));
      await tester.pumpAndSettle();
      expect(find.text('Ave Maria · 1 de 10'), findsOneWidget);
      // Setinha embaixo, junto dos botões, não no topo.
      expect(
        tester.getCenter(find.byIcon(Icons.arrow_back)).dy,
        greaterThan(700),
      );
      // Tocar na conta grande do 2º mistério vai direto a ele.
      await tester.tap(
        find.byKey(const ValueKey('conta-terco-volta-10')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(find.textContaining('2º mistério'), findsOneWidget);
      // Voz do mistério e da Ave Maria: mesmo perfil profundo;
      // a Ave Maria sai na gravação boa do Forte.
      await tester.tap(find.text('Ouvir · Forte'));
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey('conta-terco-volta-0')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(find.text('Ave Maria · 1 de 10'), findsOneWidget);
      await tester.tap(find.text('Ouvir · Forte'));
      await tester.pump();
      expect(voz.falas, hasLength(2));
      expect(voz.falas.every((f) => f.perfil == 'forte'), isTrue);
      expect(voz.falas.first.oracaoId, 'misterio-gozosos-2');
      expect(voz.falas.last.oracaoId, 'ave-maria');
      // Voltar embaixo sai sem avançar a conta.
      final passoAntes = store.perfil.tercoPasso;
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('abrir terço'), findsOneWidget);
      expect(store.perfil.tercoPasso, passoAntes);
      expect(tester.takeException(), isNull);
    });

    testWidgets('vozes só Serena e Forte, sem lista do aparelho', (
      tester,
    ) async {
      await aparelho(tester, const Size(390, 844));
      final store = ShemaStore();
      final vozFalsa = _VozFalsa();
      await tester.pumpWidget(
        MaterialApp(
          theme: shemaTheme(),
          home: VozesScreen(store: store, voz: vozFalsa),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Serena'), findsOneWidget);
      expect(find.text('Forte'), findsOneWidget);
      expect(find.text('Feminina profunda'), findsOneWidget);
      expect(find.text('Masculina profunda'), findsOneWidget);
      await tester.tap(find.text('Forte'));
      await tester.pump();
      expect(store.perfil.vozPerfil, 'forte');
      expect(find.text('Português 1'), findsNothing);
      expect(find.text('Voz do aparelho'), findsNothing);
      expect(find.text('Clara'), findsNothing);
      expect(find.text('Jovem'), findsNothing);
      expect(find.text('Italiano 1'), findsNothing);
      // Ouvir e depois Parar chama parar de verdade.
      await tester.tap(find.text('Ouvir Ave Maria'));
      await tester.pump();
      expect(find.text('Parar'), findsOneWidget);
      final paradasAntes = vozFalsa.paradas;
      await tester.tap(find.text('Parar'));
      await tester.pump();
      expect(vozFalsa.paradas, paradasAntes + 1);
      expect(find.text('Ouvir Ave Maria'), findsOneWidget);
      // Trocar de perfil falando também para a voz anterior.
      await tester.tap(find.text('Ouvir Ave Maria'));
      await tester.pump();
      expect(find.text('Parar'), findsOneWidget);
      await tester.tap(find.text('Serena'));
      await tester.pump();
      expect(find.text('Ouvir Ave Maria'), findsOneWidget);
      expect(store.perfil.vozPerfil, 'serena');
      expect(tester.takeException(), isNull);
    });
  });
}
