import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shema/avatar.dart';
import 'package:shema/marca.dart';
import 'package:shema/biblia.dart';
import 'package:shema/models.dart';
import 'package:shema/oracoes.dart';
import 'package:shema/screens.dart';
import 'package:shema/store.dart';
import 'package:shema/theme.dart';
import 'package:shema/voz_leitura.dart';

class _VozFalsa implements VozLeitura {
  final falas = <({String texto, IdiomaOracao idioma, String perfil})>[];
  int paradas = 0;

  @override
  Future<List<VozDoAparelho>> vozes() async => const [
    VozDoAparelho(nome: 'pt-br-x-afs-local', idioma: 'pt-BR', qualidade: 400),
    VozDoAparelho(nome: 'it-it-x-itd-local', idioma: 'it-IT', qualidade: 300),
    VozDoAparelho(nome: 'en-us-x-sfg-local', idioma: 'en-US', qualidade: 500),
  ];

  @override
  Future<bool> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String vozAparelho = '',
    String? oracaoId,
  }) async {
    falas.add((texto: texto, idioma: idioma, perfil: perfil.id));
    return true;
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
          hasLength(54), // 3 iniciais + 50 + intenções do Papa
        );
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.paiNosso),
          hasLength(6), // abertura + 4 entre dezenas + Papa
        );
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.gloria),
          hasLength(7),
        );
        expect(
          passos.where((p) => p.tipo == TipoPassoTerco.ohMeuJesus),
          hasLength(5),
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
        // Depois do entremeio a dezena começa direto nas dez Ave
        // Marias: nenhum Pai Nosso antes da primeira Ave Maria de
        // cada dezena; ele fica só entre uma dezena e outra.
        for (var i = 0; i < passos.length; i++) {
          final passo = passos[i];
          if (passo.tipo == TipoPassoTerco.aveMaria &&
              passo.dezena != null &&
              passo.conta == 1) {
            expect(
              passos[i - 1].tipo,
              TipoPassoTerco.misterio,
              reason: 'dezena ${passo.dezena} sem Pai Nosso antes',
            );
          }
        }
        expect(passos, hasLength(84));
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
          // Todo passo tem texto para a voz: oração gravada ou TTS.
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
        if (d < 5) {
          final pai = conta(TipoPassoTerco.paiNosso, dezena: d);
          expect(pai.indice, base + 10);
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
        expect(perfil.tom, inInclusiveRange(0.85, 1.05), reason: perfil.id);
      }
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
        containsAll(['terco', 'vela', 'livro', 'estrela']),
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
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Ave Maria').first);
      await tester.pumpAndSettle();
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
      // Avançar lê a Ave Maria; voltar relê a reflexão do mistério.
      await tester.tap(find.text('Próxima conta'));
      await tester.pump();
      await tester.pump();
      expect(voz.falas.last.texto, contains('cheia de graça'));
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

    testWidgets('início do terço escolhe voz Serena ou Forte', (tester) async {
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
      expect(find.text('Serena'), findsOneWidget);
      expect(find.text('Forte'), findsOneWidget);
      await tester.tap(find.text('Forte'));
      await tester.pump();
      expect(store.perfil.vozPerfil, 'forte');
      expect(tester.takeException(), isNull);
    });

    testWidgets('vozes escolhe perfil e voz do aparelho', (tester) async {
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
      await tester.tap(find.text('Forte'));
      await tester.pump();
      expect(store.perfil.vozPerfil, 'forte');
      expect(find.text('Português 1'), findsOneWidget);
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
