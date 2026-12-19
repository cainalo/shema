/// Telas do Shemá: home, capas, áreas, sala, ranking, loja e álbum.
/// Regras da casa: uma decisão por tela, sem rolagem vertical, botão
/// principal embaixo, cards coloridos com borda e sombra dura.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:confetti/confetti.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'avatar.dart';
import 'liturgia.dart';
import 'media.dart';
import 'models.dart';
import 'room.dart';
import 'sound.dart';
import 'store.dart';
import 'theme.dart';

part 'screens_areas.dart';
part 'screens_liturgia.dart';
part 'screens_sala.dart';
part 'screens_progressao.dart';

class AreaInfo {
  const AreaInfo({
    required this.id,
    required this.nome,
    required this.subtitulo,
    required this.chamada,
    required this.cor,
    required this.pastel,
    required this.icone,
    required this.regras,
    this.imagemCapa,
  });

  /// Ilustração da capa: estilo sereno dourado aprovado pelo Cainã
  /// (referência "Ó Raiz de Jessé"), símbolo central por área.
  String get imagem => imagemCapa ?? 'assets/capas/$id.webp';
  final String? imagemCapa;

  final String id;
  final String nome;
  final String subtitulo;
  final String chamada;
  final Color cor;
  final Color pastel;
  final IconData icone;
  final List<String> regras;
}

const areas = <AreaInfo>[
  AreaInfo(
    id: 'liturgia',
    nome: 'LITURGIA',
    subtitulo: 'a Palavra de cada dia',
    chamada: 'Escutar hoje, viver hoje',
    cor: ShemaColors.ceu,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.menu_book_rounded,
    imagemCapa: 'assets/capas/album.webp',
    regras: [
      'Veja o tempo, a cor, as leituras e o salmo do dia.',
      'Navegue para ontem e amanhã e volte a hoje quando quiser.',
      'O texto completo fica na fonte oficial da CNBB; aqui vão referências, reflexão e propósito.',
    ],
  ),
  AreaInfo(
    id: 'mural',
    nome: 'MURAL',
    subtitulo: 'fotos e vídeos partilhados',
    chamada: 'A vida do Caminho, vista pelos irmãos',
    cor: ShemaColors.tijolo,
    pastel: ShemaColors.pastelTijolo,
    icone: Icons.photo_library_rounded,
    regras: [
      'Partilhe foto ou vídeo curto da celebração, preparação, convivência ou missão.',
      'Foto de pessoas só com a permissão de quem aparece.',
      'Você pode apagar o que partilhou, quando quiser.',
    ],
  ),
  AreaInfo(
    id: 'preparacao',
    nome: 'PREPARAÇÃO',
    subtitulo: 'montar a celebração juntos',
    chamada: 'Cada parte com responsável, sem papel perdido',
    cor: ShemaColors.oliva,
    pastel: ShemaColors.pastelOliva,
    icone: Icons.checklist_rounded,
    regras: [
      'Assuma uma parte: acolhida, leituras, salmo, preces, cantos, altar ou avisos.',
      'Grave o áudio de ensaio e marque quando estiver pronto.',
      'O checklist mostra o que falta e de quem é.',
    ],
  ),
  AreaInfo(
    id: 'cantos',
    nome: 'CANTOS',
    subtitulo: 'ouvir, gravar e partilhar',
    chamada: 'Sua voz, guardada para a turma ouvir',
    cor: ShemaColors.azul,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.library_music_rounded,
    regras: [
      'Grave a sua versão e partilhe com a turma.',
      'Ouça as versões dos irmãos e favorite as que tocaram você.',
      'Só gravação sua ou com permissão. Nada de gravação de terceiros.',
    ],
  ),
  AreaInfo(
    id: 'festival',
    nome: 'FESTIVAL',
    subtitulo: 'competição de cantos',
    chamada: 'Cante, a turma vota, o autor aparece no fim',
    cor: ShemaColors.vinho,
    pastel: ShemaColors.pastelVinho,
    icone: Icons.emoji_events_rounded,
    regras: [
      'Cada um grava o seu canto no tema da rodada. Enviar trava.',
      'A turma ouve sem saber quem cantou e vota. Ninguém vota em si.',
      'Pontos por voto, bônus de vitória, moedas e medalha no pódio.',
    ],
  ),
  AreaInfo(
    id: 'desafio',
    nome: 'DESAFIO',
    subtitulo: 'foto com votação da turma',
    chamada: 'O detalhe bonito que ninguém repara',
    cor: ShemaColors.terracota,
    pastel: ShemaColors.pastelTerracota,
    icone: Icons.camera_alt_rounded,
    regras: [
      'Um tema, uma foto, todo mundo ao mesmo tempo.',
      'Foto de pessoas só com permissão. Nada durante o recolhimento.',
      'A turma vota na foto que mais tocou.',
    ],
  ),
  AreaInfo(
    id: 'album',
    nome: 'ÁLBUM',
    subtitulo: 'a memória guardada',
    chamada: 'O que foi vivido, fica',
    cor: ShemaColors.dourado,
    pastel: ShemaColors.pastelDourado,
    icone: Icons.auto_stories_rounded,
    regras: [
      'Tudo que você partilhou e guardou, salvo no seu aparelho.',
      'Apague o que não quiser guardar.',
      'Um dia: exportar e partilhar álbuns inteiros.',
    ],
  ),
];

AreaInfo areaPorId(String id) => areas.firstWhere((a) => a.id == id);

/// Capa de área em tela inteira, como capa de jogo: a ilustração cobre
/// tudo, o nome vem embaixo sobre o véu da noite. Tocou, entrou.
class CapaArea extends StatelessWidget {
  const CapaArea({super.key, required this.area, required this.aoEntrar});

  final AreaInfo area;
  final VoidCallback aoEntrar;

  @override
  Widget build(BuildContext context) {
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          ShemaSom.instancia.tocar('abrir_area');
          ShemaSom.instancia.vibrarLeve();
          aoEntrar();
        },
        child: IlustracaoTelaInteira(
          caminho: area.imagem,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, deitado ? 16 : 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 30),
                    color: ShemaColors.douradoClaro,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: deitado ? Alignment.centerLeft : Alignment.center,
                  child: MedallhaoArea(
                    icone: area.icone,
                    cor: area.cor,
                    tamanho: deitado ? 48 : 60,
                  ),
                ),
                SizedBox(height: deitado ? 8 : 14),
                Text(
                  area.nome,
                  textAlign: deitado ? TextAlign.left : TextAlign.center,
                  style: estiloTitulo(
                    deitado ? 40 : 50,
                    cor: ShemaColors.douradoClaro,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  area.subtitulo,
                  textAlign: deitado ? TextAlign.left : TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: ShemaColors.marfim,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  area.chamada,
                  textAlign: deitado ? TextAlign.left : TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: ShemaColors.areia,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: deitado ? 12 : 20),
                Align(
                  alignment: deitado ? Alignment.centerLeft : Alignment.center,
                  child: const Selo(
                    texto: 'Toque para entrar',
                    icone: Icons.touch_app_rounded,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tempo ou data litúrgica com ilustração própria em tela inteira.
class TempoLiturgico {
  const TempoLiturgico({
    required this.nome,
    required this.chamada,
    required this.imagem,
  });

  final String nome;
  final String chamada;
  final String imagem;
}

/// Domingo de Páscoa pelo cômputo gregoriano, para Quaresma e Páscoa
/// caírem nas datas certas sem tabela manual.
DateTime _domingoDePascoa(int ano) {
  final a = ano % 19;
  final b = ano ~/ 100;
  final c = ano % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final mes = (h + l - 7 * m + 114) ~/ 31;
  final dia = ((h + l - 7 * m + 114) % 31) + 1;
  return DateTime(ano, mes, dia);
}

/// O tempo de hoje, ou null no tempo comum. As ilustrações são as serenas
/// douradas já aprovadas, sempre em tela inteira.
TempoLiturgico? tempoLiturgico([DateTime? agora]) {
  final d = agora ?? DateTime.now();
  final dia = DateTime(d.year, d.month, d.day);
  bool entre(DateTime inicio, DateTime fim) =>
      !dia.isBefore(inicio) && !dia.isAfter(fim);

  // Festas de data fixa primeiro.
  if (d.month == 12 && d.day == 25) {
    return const TempoLiturgico(
      nome: 'Natal do Senhor',
      chamada: 'Hoje nasceu para nós o Salvador',
      imagem: 'assets/capas/home.webp',
    );
  }
  if (d.month == 1 && d.day == 6) {
    return const TempoLiturgico(
      nome: 'Epifania',
      chamada: 'A estrela conduziu os magos até o Menino',
      imagem: 'assets/capas/desafio.webp',
    );
  }
  if (d.month == 8 && d.day == 15) {
    return const TempoLiturgico(
      nome: 'Assunção de Maria',
      chamada: 'Maria é elevada ao céu, sinal de esperança',
      imagem: 'assets/capas/mural.webp',
    );
  }
  if (d.month == 11 && d.day == 1) {
    return const TempoLiturgico(
      nome: 'Todos os Santos',
      chamada: 'A multidão dos que venceram pela fé',
      imagem: 'assets/capas/festival.webp',
    );
  }

  final pascoa = _domingoDePascoa(d.year);
  if (entre(pascoa, pascoa.add(const Duration(days: 49)))) {
    return const TempoLiturgico(
      nome: 'Tempo Pascal',
      chamada: 'Ressuscitou! A luz venceu a noite',
      imagem: 'assets/capas/home.webp',
    );
  }
  if (entre(
    pascoa.subtract(const Duration(days: 46)),
    pascoa.subtract(const Duration(days: 1)),
  )) {
    return const TempoLiturgico(
      nome: 'Quaresma',
      chamada: 'Tempo de conversão e escuta',
      imagem: 'assets/capas/preparacao.webp',
    );
  }
  // Advento: das quatro semanas antes do Natal até a véspera.
  if (entre(DateTime(d.year, 11, 27), DateTime(d.year, 12, 24))) {
    return const TempoLiturgico(
      nome: 'Advento',
      chamada: 'Ó Raiz de Jessé, vinde salvar-nos sem demora',
      imagem: 'assets/capas/advento.webp',
    );
  }
  if (entre(DateTime(d.year, 12, 25), DateTime(d.year, 12, 31)) ||
      entre(DateTime(d.year, 1, 1), DateTime(d.year, 1, 6))) {
    return const TempoLiturgico(
      nome: 'Tempo do Natal',
      chamada: 'O Verbo se fez carne e habitou entre nós',
      imagem: 'assets/capas/home.webp',
    );
  }
  return null;
}

/// Ilustração da abertura e do tempo: no tempo litúrgico, a dele;
/// no tempo comum, a identidade do Shemá.
String capaDoTempo([DateTime? agora]) =>
    tempoLiturgico(agora)?.imagem ?? 'assets/capas/home.webp';

/// Abertura do app em tela inteira: ilustração do tempo, símbolo, nome
/// e toque para entrar. É onde a imagem serena mora, não no card.
class AberturaShema extends StatelessWidget {
  const AberturaShema({super.key, required this.aoEntrar, this.agora});

  final VoidCallback aoEntrar;

  /// Só para teste e print; no app vale o relógio.
  final DateTime? agora;

  @override
  Widget build(BuildContext context) {
    final tempo = tempoLiturgico(agora);
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          ShemaSom.instancia.tocar('abrir_area');
          ShemaSom.instancia.vibrarLeve();
          aoEntrar();
        },
        child: IlustracaoTelaInteira(
          caminho: capaDoTempo(agora),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 16, 24, deitado ? 16 : 34),
            child: Column(
              children: [
                const Spacer(),
                const SimboloShema(tamanho: 110),
                const SizedBox(height: 10),
                Text(
                  'SHEMÁ',
                  style: estiloTitulo(54, cor: ShemaColors.douradoClaro),
                ),
                const SizedBox(height: 6),
                const Text(
                  'a vida do Caminho, partilhada',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ShemaColors.marfim,
                  ),
                ),
                if (tempo != null) ...[
                  const SizedBox(height: 14),
                  Selo(texto: tempo.nome, icone: Icons.wb_sunny_rounded),
                  const SizedBox(height: 8),
                  Text(
                    tempo.chamada,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ShemaColors.areia,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                SizedBox(height: deitado ? 14 : 26),
                const Selo(
                  texto: 'Toque para entrar',
                  icone: Icons.touch_app_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tela inteira do tempo litúrgico, aberta pelo selo de texto da home.
class TempoScreen extends StatelessWidget {
  const TempoScreen({super.key, required this.tempo});

  final TempoLiturgico tempo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () => Navigator.of(context).maybePop(),
        child: IlustracaoTelaInteira(
          caminho: tempo.imagem,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 34),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 30),
                    color: ShemaColors.douradoClaro,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const Spacer(),
                Text(
                  tempo.nome,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(42, cor: ShemaColors.douradoClaro),
                ),
                const SizedBox(height: 10),
                Text(
                  tempo.chamada,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: ShemaColors.marfim,
                  ),
                ),
                const SizedBox(height: 22),
                const Align(
                  child: Selo(
                    texto: 'Toque para voltar',
                    icone: Icons.touch_app_rounded,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Guia curto de primeira vez, paginado, com Pular visível.
class GuiaArea extends StatefulWidget {
  const GuiaArea({super.key, required this.area, required this.aoTerminar});
  final AreaInfo area;
  final VoidCallback aoTerminar;

  @override
  State<GuiaArea> createState() => _GuiaAreaState();
}

class _GuiaAreaState extends State<GuiaArea> {
  int _pagina = 0;

  @override
  Widget build(BuildContext context) {
    final ultima = _pagina == widget.area.regras.length - 1;
    return Scaffold(
      body: FundoShema(
        corCeu: widget.area.pastel,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            children: [
              Row(
                children: [
                  Text('Como funciona', style: estiloTitulo(24)),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.aoTerminar,
                    child: const Text('Pular'),
                  ),
                ],
              ),
              const Spacer(),
              Icon(widget.area.icone, size: 84, color: widget.area.cor),
              const SizedBox(height: 24),
              ShemaCard(
                cor: widget.area.pastel,
                child: Text(
                  widget.area.regras[_pagina],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.area.regras.length; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _pagina ? 24 : 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: i == _pagina
                            ? widget.area.cor
                            : ShemaColors.areia,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: ShemaColors.dourado,
                          width: 1.5,
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              BotaoPrincipal(
                texto: ultima ? 'Entrar' : 'Próximo',
                cor: widget.area.cor,
                onPressed: () {
                  if (ultima) {
                    widget.aoTerminar();
                  } else {
                    setState(() => _pagina++);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Abre uma área passando por capa e guia de primeira vez.
void abrirArea(
  BuildContext context,
  ShemaStore store,
  AreaInfo area, {
  SalaSessao? sessao,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => CapaArea(
        area: area,
        aoEntrar: () {
          final primeiraVez = !store.perfil.areasVisitadas.contains(area.id);
          void entrar() {
            store.perfil.areasVisitadas = {
              ...store.perfil.areasVisitadas,
              area.id,
            };
            store.atualizar();
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => telaDaArea(store, area, sessao: sessao),
              ),
            );
          }

          if (primeiraVez) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => GuiaArea(area: area, aoTerminar: entrar),
              ),
            );
          } else {
            entrar();
          }
        },
      ),
    ),
  );
}

Widget telaDaArea(ShemaStore store, AreaInfo area, {SalaSessao? sessao}) {
  return switch (area.id) {
    'liturgia' => LiturgiaScreen(store: store, sessao: sessao),
    'mural' => MuralScreen(store: store, sessao: sessao),
    'preparacao' => PreparacaoScreen(store: store, sessao: sessao),
    'cantos' => CantosScreen(store: store, sessao: sessao),
    'festival' => CompeticaoScreen(
      store: store,
      sessao: sessao,
      tipo: 'festival',
    ),
    'desafio' => CompeticaoScreen(
      store: store,
      sessao: sessao,
      tipo: 'desafio',
    ),
    _ => AlbumScreen(store: store),
  };
}

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final perfil = store.perfil;
        final deitado = MediaQuery.sizeOf(context).height < 520;
        return Scaffold(
          body: FundoShema(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PerfilScreen(store: store),
                          ),
                        ),
                        child: AvatarJogador(
                          estilo: perfil.estilo,
                          tamanho: 58,
                          animado: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              perfil.nome.isEmpty
                                  ? 'Paz, irmão!'
                                  : 'Paz, ${perfil.nome}!',
                              style: estiloTitulo(21),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${perfil.titulo} · ${perfil.sequenciaDias} dia(s)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: ShemaColors.areia,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Selo(
                        texto: '${perfil.moedas}',
                        icone: Icons.monetization_on_rounded,
                      ),
                      IconButton(
                        icon: Icon(
                          perfil.somLigado
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                        ),
                        onPressed: () {
                          perfil.somLigado = !perfil.somLigado;
                          ShemaSom.instancia.ligado = perfil.somLigado;
                          if (perfil.somLigado) {
                            ShemaSom.instancia.trilhaHome();
                          } else {
                            ShemaSom.instancia.pararTrilha();
                          }
                          store.atualizar();
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: deitado ? 2 : 8),
                  if (!deitado)
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SimboloShema(tamanho: 50),
                            const SizedBox(width: 14),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'SHEMÁ',
                                    style: estiloTitulo(
                                      31,
                                      cor: ShemaColors.douradoClaro,
                                    ),
                                  ),
                                  const Text(
                                    'a vida do Caminho, partilhada',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: ShemaColors.areia,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Tempo litúrgico: selo de texto; a ilustração
                        // abre em tela inteira ao tocar, nunca no card.
                        if (tempoLiturgico() != null) ...[
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    TempoScreen(tempo: tempoLiturgico()!),
                              ),
                            ),
                            child: Selo(
                              texto: tempoLiturgico()!.nome,
                              cor: ShemaColors.superficieAlta,
                              icone: Icons.wb_sunny_rounded,
                            ),
                          ),
                        ],
                      ],
                    ),
                  SizedBox(height: deitado ? 6 : 14),
                  ShemaCard(
                    cor: ShemaColors.pastelDourado,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        if (!deitado) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const MedallhaoArea(
                                icone: Icons.groups_rounded,
                                cor: ShemaColors.dourado,
                                tamanho: 42,
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  'Encontro com a turma',
                                  style: estiloTitulo(
                                    20,
                                    cor: ShemaColors.douradoClaro,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Crie a sala, a turma entra pelo QR e vocês decidem juntos o roteiro.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: BotaoPrincipal(
                                texto: 'Criar sala',
                                icone: Icons.qr_code_2_rounded,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        CriarSalaScreen(store: store),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: BotaoPrincipal(
                                texto: 'Entrar com QR',
                                icone: Icons.qr_code_scanner_rounded,
                                cor: ShemaColors.azul,
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        EntrarSalaScreen(store: store),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: deitado ? 3 : 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: deitado ? 8.2 : 2.2,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final area in areas)
                          ShemaCard(
                            cor: area.pastel,
                            padding: EdgeInsets.all(deitado ? 8 : 9),
                            onTap: () => abrirArea(context, store, area),
                            child: deitado
                                ? Row(
                                    children: [
                                      MedallhaoArea(
                                        icone: area.icone,
                                        cor: area.cor,
                                        tamanho: 28,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          area.nome,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: estiloTitulo(
                                            15,
                                            cor: ShemaColors.douradoClaro,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Row(
                                    children: [
                                      MedallhaoArea(
                                        icone: area.icone,
                                        cor: area.cor,
                                        tamanho: 40,
                                      ),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                area.nome,
                                                maxLines: 1,
                                                style: estiloTitulo(
                                                  17,
                                                  cor: ShemaColors.douradoClaro,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              area.subtitulo,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: ShemaColors.areia,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _BotaoRodape(
                        icone: Icons.leaderboard_rounded,
                        rotulo: 'Ranking',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => RankingScreen(store: store),
                          ),
                        ),
                      ),
                      _BotaoRodape(
                        icone: Icons.storefront_rounded,
                        rotulo: 'Loja',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LojaScreen(store: store),
                          ),
                        ),
                      ),
                      _BotaoRodape(
                        icone: Icons.collections_bookmark_rounded,
                        rotulo: 'Coleção',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ColecaoScreen(store: store),
                          ),
                        ),
                      ),
                      _BotaoRodape(
                        icone: Icons.person_rounded,
                        rotulo: 'Perfil',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PerfilScreen(store: store),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BotaoRodape extends StatelessWidget {
  const _BotaoRodape({
    required this.icone,
    required this.rotulo,
    required this.onTap,
  });
  final IconData icone;
  final String rotulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 28, color: ShemaColors.douradoClaro),
            Text(
              rotulo,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Perfil e editor de personagem
// ---------------------------------------------------------------------------

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final perfil = store.perfil;
        return Scaffold(
          body: FundoShema(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  const Cabecalho(titulo: 'Meu perfil'),
                  AvatarJogador(
                    estilo: perfil.estilo,
                    tamanho: 150,
                    animado: true,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    perfil.nome.isEmpty ? 'Sem nome ainda' : perfil.nome,
                    style: estiloTitulo(28),
                  ),
                  Text(
                    perfil.titulo,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Selo(
                        texto: '${perfil.moedas} moedas',
                        icone: Icons.monetization_on_rounded,
                      ),
                      const SizedBox(width: 10),
                      Selo(
                        texto: '${perfil.pontos} pontos',
                        cor: ShemaColors.pastelOliva,
                        icone: Icons.star_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${perfil.sequenciaDias} dia(s) seguidos · ${perfil.colecao.length} itens na coleção',
                  ),
                  const Spacer(),
                  BotaoPrincipal(
                    texto: 'Personalizar personagem',
                    icone: Icons.face_rounded,
                    cor: ShemaColors.azul,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EditorPersonagemScreen(store: store),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  BotaoPrincipal(
                    texto: 'Meu álbum',
                    icone: Icons.auto_stories_rounded,
                    cor: ShemaColors.dourado,
                    onPressed: () =>
                        abrirArea(context, store, areaPorId('album')),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class EditorPersonagemScreen extends StatefulWidget {
  const EditorPersonagemScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  State<EditorPersonagemScreen> createState() => _EditorPersonagemScreenState();
}

class _EditorPersonagemScreenState extends State<EditorPersonagemScreen> {
  late EstiloAvatar _estilo = widget.store.perfil.estilo;
  late final TextEditingController _nome = TextEditingController(
    text: widget.store.perfil.nome,
  );
  int _aba = 0;
  final List<EstiloAvatar> _historico = [];

  static const _abas = [
    'Personagem',
    'Cor',
    'Acessório',
    'Rosto',
    'Moldura',
    'Detalhes',
  ];

  void _mudar(EstiloAvatar novo) {
    setState(() {
      _historico.add(_estilo);
      if (_historico.length > 30) _historico.removeAt(0);
      _estilo = novo;
    });
    ShemaSom.instancia.tocar('confirmar');
  }

  void _aleatorizar() {
    final rnd = math.Random();
    _mudar(
      EstiloAvatar(
        personagem: personagensAvatar[rnd.nextInt(personagensAvatar.length)].$1,
        cor: rnd.nextInt(coresAvatar.length),
        acessorio: acessoriosAvatar[rnd.nextInt(acessoriosAvatar.length)].$1,
        expressao: expressoesAvatar[rnd.nextInt(expressoesAvatar.length)].$1,
        moldura: moldurasAvatar[rnd.nextInt(moldurasAvatar.length)].$1,
        pele: rnd.nextInt(tonsPele.length),
        cabelo: rnd.nextInt(coresCabelo.length),
        roupa: rnd.nextInt(coresRoupa.length),
      ),
    );
  }

  Widget _gradeOpcoes<T>(
    List<T> opcoes,
    bool Function(T) selecionado,
    void Function(T) aoTocar,
    Widget Function(T) conteudo,
  ) {
    return GridView.count(
      crossAxisCount: 4,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final opcao in opcoes)
          ShemaCard(
            cor: selecionado(opcao)
                ? ShemaColors.pastelDourado
                : ShemaColors.superficie,
            padding: const EdgeInsets.all(6),
            onTap: () => aoTocar(opcao),
            child: Center(child: conteudo(opcao)),
          ),
      ],
    );
  }

  Widget _conteudoAba() {
    switch (_aba) {
      case 0:
        return _gradeOpcoes(
          personagensAvatar,
          (p) => p.$1 == _estilo.personagem,
          (p) => _mudar(_estilo.copyWith(personagem: p.$1)),
          (p) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AvatarJogador(
                estilo: _estilo.copyWith(personagem: p.$1, acessorio: 'nenhum'),
                tamanho: 40,
              ),
              const SizedBox(height: 3),
              Text(
                p.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      case 1:
        return _gradeOpcoes(
          List.generate(coresAvatar.length, (i) => i),
          (i) => i == _estilo.cor,
          (i) => _mudar(_estilo.copyWith(cor: i)),
          (i) => AvatarJogador(estilo: _estilo.copyWith(cor: i), tamanho: 52),
        );
      case 2:
        return _gradeOpcoes(
          acessoriosAvatar,
          (a) => a.$1 == _estilo.acessorio,
          (a) => _mudar(_estilo.copyWith(acessorio: a.$1)),
          (a) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AvatarJogador(
                estilo: _estilo.copyWith(acessorio: a.$1),
                tamanho: 40,
              ),
              const SizedBox(height: 3),
              Text(
                a.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      case 3:
        return _gradeOpcoes(
          expressoesAvatar,
          (e) => e.$1 == _estilo.expressao,
          (e) => _mudar(_estilo.copyWith(expressao: e.$1)),
          (e) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AvatarJogador(
                estilo: _estilo.copyWith(expressao: e.$1),
                tamanho: 40,
              ),
              const SizedBox(height: 3),
              Text(
                e.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      case 4:
        return _gradeOpcoes(
          moldurasAvatar,
          (m) => m.$1 == _estilo.moldura,
          (m) => _mudar(_estilo.copyWith(moldura: m.$1)),
          (m) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AvatarJogador(
                estilo: _estilo.copyWith(moldura: m.$1),
                tamanho: 40,
              ),
              const SizedBox(height: 3),
              Text(
                m.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      default:
        return Column(
          children: [
            _linhaCores(
              'Pele',
              tonsPele,
              _estilo.pele,
              (i) => _mudar(_estilo.copyWith(pele: i)),
            ),
            const SizedBox(height: 12),
            _linhaCores(
              'Cabelo',
              coresCabelo,
              _estilo.cabelo,
              (i) => _mudar(_estilo.copyWith(cabelo: i)),
            ),
            const SizedBox(height: 12),
            _linhaCores(
              'Roupa',
              coresRoupa,
              _estilo.roupa,
              (i) => _mudar(_estilo.copyWith(roupa: i)),
            ),
          ],
        );
    }
  }

  Widget _linhaCores(
    String rotulo,
    List<Color> cores,
    int selecionada,
    void Function(int) aoTocar,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            rotulo,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < cores.length; i++)
                GestureDetector(
                  onTap: () => aoTocar(i),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cores[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == selecionada
                            ? ShemaColors.douradoClaro
                            : ShemaColors.dourado.withValues(alpha: 0.55),
                        width: i == selecionada ? 4 : 2,
                      ),
                    ),
                    child: i == selecionada
                        ? Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: corTextoSobre(cores[i]),
                          )
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          child: Column(
            children: [
              Cabecalho(
                titulo: 'Personagem',
                acao: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.undo_rounded),
                      tooltip: 'Desfazer',
                      onPressed: _historico.isEmpty
                          ? null
                          : () => setState(
                              () => _estilo = _historico.removeLast(),
                            ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.casino_rounded),
                      tooltip: 'Aleatorizar',
                      onPressed: _aleatorizar,
                    ),
                  ],
                ),
              ),
              AvatarJogador(estilo: _estilo, tamanho: 185, animado: true),
              const SizedBox(height: 10),
              TextField(
                controller: _nome,
                textAlign: TextAlign.center,
                maxLength: 24,
                decoration: InputDecoration(
                  hintText: 'Seu nome ou apelido',
                  hintStyle: const TextStyle(color: ShemaColors.areia),
                  counterText: '',
                  filled: true,
                  fillColor: ShemaColors.superficie,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: ShemaColors.dourado,
                      width: 2.2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: ShemaColors.dourado,
                      width: 2.2,
                    ),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _abas.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => ChoiceChip(
                    label: Text(_abas[i]),
                    selected: _aba == i,
                    selectedColor: ShemaColors.pastelDourado,
                    side: const BorderSide(
                      color: ShemaColors.dourado,
                      width: 1.8,
                    ),
                    labelStyle: const TextStyle(fontWeight: FontWeight.w900),
                    onSelected: (_) => setState(() => _aba = i),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: _conteudoAba()),
              const SizedBox(height: 12),
              BotaoPrincipal(
                texto: 'Salvar personagem',
                icone: Icons.check_rounded,
                cor: ShemaColors.oliva,
                onPressed: () {
                  widget.store.perfil.estilo = _estilo;
                  widget.store.perfil.nome = _nome.text.trim();
                  widget.store.atualizar();
                  ShemaSom.instancia.tocar('vitoria');
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
