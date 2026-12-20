/// Telas do Shemá: home, capas, áreas, sala, ranking e álbum.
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
import 'avisos.dart';
import 'biblia.dart';
import 'biblia_marcacoes.dart';
import 'cantos_caminho.dart';
import 'escolha_leitura.dart';
import 'ficha_canto.dart';
import 'liturgia.dart';
import 'media.dart';
import 'models.dart';
import 'preparacao_data.dart';
import 'screens_preparacao_data.dart';
import 'room.dart';
import 'santos_base.dart';
import 'roteiro_arte.dart';
import 'sound.dart';
import 'store.dart';
import 'tempo_liturgico.dart';
import 'theme.dart';

part 'screens_areas.dart';
part 'screens_preparacao.dart';
part 'screens_biblia.dart';
part 'screens_liturgia.dart';
part 'screens_sala.dart';
part 'screens_progressao.dart';

class AreaInfo {
  const AreaInfo({
    required this.id,
    required this.nome,
    required this.cor,
    required this.pastel,
    required this.icone,
    this.imagemCapa,
  });

  /// Ilustração da capa: estilo sereno dourado aprovado pelo Cainã
  /// (referência "Ó Raiz de Jessé"), símbolo central por área.
  String get imagem => imagemCapa ?? 'assets/capas/$id.webp';
  final String? imagemCapa;

  final String id;
  final String nome;
  final Color cor;
  final Color pastel;
  final IconData icone;
}

const areas = <AreaInfo>[
  AreaInfo(
    id: 'liturgia',
    nome: 'LITURGIA',
    cor: ShemaColors.ceu,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.menu_book_rounded,
    imagemCapa: 'assets/capas/album.webp',
  ),
  AreaInfo(
    id: 'mural',
    nome: 'MURAL',
    cor: ShemaColors.tijolo,
    pastel: ShemaColors.pastelTijolo,
    icone: Icons.photo_library_rounded,
  ),
  AreaInfo(
    id: 'preparacao',
    nome: 'PREPARAÇÃO',
    cor: ShemaColors.oliva,
    pastel: ShemaColors.pastelOliva,
    icone: Icons.checklist_rounded,
  ),
  AreaInfo(
    id: 'cantos',
    nome: 'CANTOS',
    cor: ShemaColors.azul,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.library_music_rounded,
  ),
  AreaInfo(
    id: 'festival',
    nome: 'FESTIVAL',
    cor: ShemaColors.vinho,
    pastel: ShemaColors.pastelVinho,
    icone: Icons.emoji_events_rounded,
  ),
  AreaInfo(
    id: 'desafio',
    nome: 'DESAFIO',
    cor: ShemaColors.terracota,
    pastel: ShemaColors.pastelTerracota,
    icone: Icons.camera_alt_rounded,
  ),
  AreaInfo(
    id: 'album',
    nome: 'ÁLBUM',
    cor: ShemaColors.dourado,
    pastel: ShemaColors.pastelDourado,
    icone: Icons.auto_stories_rounded,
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
                SizedBox(height: deitado ? 12 : 20),
                Align(
                  alignment: deitado ? Alignment.centerLeft : Alignment.center,
                  child: const Selo(
                    texto: 'Entrar',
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
/// Compatibilidade: o conteúdo vem de [decoracaoDoDia].
class TempoLiturgico {
  const TempoLiturgico({required this.nome, required this.imagem});

  final String nome;
  final String imagem;
}

/// O tempo de hoje. Sempre há um: no Tempo Comum, verde de crescimento.
TempoLiturgico tempoLiturgico([DateTime? agora]) {
  final d = decoracaoDoDia(agora);
  return TempoLiturgico(
    nome:
        d.liturgia.grau == 'Solenidade' ||
            d.liturgia.grau == 'Festa' ||
            d.liturgia.grau == 'Comemoração' ||
            d.liturgia.titulo.contains('Natal do Senhor') ||
            d.liturgia.titulo.contains('Páscoa') ||
            d.liturgia.titulo.contains('Pentecostes') ||
            d.liturgia.titulo.contains('Epifania')
        ? d.liturgia.titulo
        : d.nomeTempo,
    imagem: d.imagem,
  );
}

/// Ilustração da abertura e do tempo, em tela inteira.
String capaDoTempo([DateTime? agora]) => decoracaoDoDia(agora).imagem;

void _abrirAcaoTempo(
  BuildContext context,
  ShemaStore? store,
  DecoracaoTempo d,
) {
  if (store == null) {
    Navigator.of(context).maybePop();
    return;
  }
  final areaId = switch (d.acao) {
    AcaoTempo.foto => 'mural',
    AcaoTempo.preparacao => 'preparacao',
    AcaoTempo.canto => 'cantos',
    AcaoTempo.intencao => 'liturgia',
    AcaoTempo.silencio => null,
  };
  if (areaId == null) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => TelaSilencio(decoracao: d)));
    return;
  }
  abrirArea(context, store, areaPorId(areaId));
}

String _rotuloAcao(AcaoTempo acao) => switch (acao) {
  AcaoTempo.intencao => 'Partilhar intenção',
  AcaoTempo.foto => 'Partilhar foto',
  AcaoTempo.preparacao => 'Preparar',
  AcaoTempo.canto => 'Cantos',
  AcaoTempo.silencio => 'Silêncio',
};

IconData _iconeAcao(AcaoTempo acao) => switch (acao) {
  AcaoTempo.intencao => Icons.favorite_rounded,
  AcaoTempo.foto => Icons.photo_camera_rounded,
  AcaoTempo.preparacao => Icons.checklist_rounded,
  AcaoTempo.canto => Icons.library_music_rounded,
  AcaoTempo.silencio => Icons.nightlight_round,
};

/// Abertura do app em tela inteira: ilustração do tempo, cor do dia,
/// título curto e frase. Ao entrar, já se sabe a cor do tempo.
class AberturaShema extends StatelessWidget {
  const AberturaShema({super.key, required this.aoEntrar, this.agora});

  final VoidCallback aoEntrar;

  /// Só para teste e print; no app vale o relógio.
  final DateTime? agora;

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia(agora);
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: GestureDetector(
          onTap: () {
            ShemaSom.instancia.tocar('abrir_area');
            ShemaSom.instancia.vibrarLeve();
            aoEntrar();
          },
          child: IlustracaoTelaInteira(
            caminho: d.imagem,
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 16, 24, deitado ? 14 : 30),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Selo(
                      texto: '${d.nomeTempo} · ${d.nomeCor}',
                      cor: d.paleta.acento,
                      icone: Icons.palette_rounded,
                    ),
                  ),
                  const Spacer(),
                  SimboloShema(
                    tamanho: deitado ? 72 : 104,
                    corSol: d.paleta.acentoClaro,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'SHEMÁ',
                    style: estiloTitulo(
                      deitado ? 40 : 52,
                      cor: d.paleta.acentoClaro,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    d.tituloCurto,
                    textAlign: TextAlign.center,
                    style: estiloTitulo(deitado ? 24 : 30),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    d.frase,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: ShemaColors.marfim,
                      shadows: [
                        Shadow(color: Color(0xB3000000), blurRadius: 6),
                      ],
                    ),
                  ),
                  SizedBox(height: deitado ? 12 : 22),
                  Selo(
                    texto: 'Entrar',
                    cor: d.paleta.acento,
                    icone: Icons.touch_app_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tela inteira do tempo/festa: ilustração, título, frase e uma ação.
class TempoScreen extends StatelessWidget {
  const TempoScreen({super.key, this.tempo, this.store, this.agora});

  final TempoLiturgico? tempo;
  final ShemaStore? store;
  final DateTime? agora;

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia(agora);
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: IlustracaoTelaInteira(
          caminho: d.imagem,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, deitado ? 14 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, size: 30),
                      color: d.paleta.acentoClaro,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    Selo(
                      texto: '${d.nomeTempo} · ${d.nomeCor}',
                      cor: d.paleta.acento,
                      icone: Icons.palette_rounded,
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  d.ehFesta ? d.liturgia.titulo : d.tituloCurto,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(
                    deitado ? 32 : 42,
                    cor: d.paleta.acentoClaro,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  d.frase,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: ShemaColors.marfim,
                    shadows: [Shadow(color: Color(0xB3000000), blurRadius: 6)],
                  ),
                ),
                if (d.temSanto && d.liturgia.santo != d.liturgia.titulo) ...[
                  const SizedBox(height: 14),
                  Align(
                    child: GestureDetector(
                      onTap: store == null
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    SantoScreen(store: store!, decoracao: d),
                              ),
                            ),
                      child: Selo(
                        texto: d.liturgia.santo,
                        cor: d.paleta.acento,
                        icone: Icons.auto_awesome_rounded,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: deitado ? 14 : 24),
                BotaoPrincipal(
                  texto: _rotuloAcao(d.acao),
                  icone: _iconeAcao(d.acao),
                  cor: d.paleta.acento,
                  onPressed: () => _abrirAcaoTempo(context, store, d),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dia de santo: ilustração inteira, nome, frase e partilha.
class SantoScreen extends StatelessWidget {
  const SantoScreen({super.key, required this.store, required this.decoracao});

  final ShemaStore store;
  final DecoracaoTempo decoracao;

  @override
  Widget build(BuildContext context) {
    final d = decoracao;
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: IlustracaoTelaInteira(
          caminho: d.imagem,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, deitado ? 14 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 30),
                    color: d.paleta.acentoClaro,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.auto_awesome_rounded,
                  size: deitado ? 40 : 56,
                  color: d.paleta.acentoClaro,
                ),
                const SizedBox(height: 12),
                Text(
                  d.liturgia.santo,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(
                    deitado ? 30 : 40,
                    cor: d.paleta.acentoClaro,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  fraseDoSanto(d.liturgia),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: ShemaColors.marfim,
                    shadows: [Shadow(color: Color(0xB3000000), blurRadius: 6)],
                  ),
                ),
                SizedBox(height: deitado ? 14 : 24),
                BotaoPrincipal(
                  texto: 'História do santo',
                  icone: Icons.auto_stories_rounded,
                  altura: 58,
                  cor: d.paleta.acento,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HistoriaSantoScreen(decoracao: d),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Partilhar intenção',
                        icone: Icons.favorite_rounded,
                        cor: ShemaColors.azul,
                        onPressed: () =>
                            abrirArea(context, store, areaPorId('liturgia')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Partilhar foto',
                        icone: Icons.photo_camera_rounded,
                        cor: ShemaColors.oliva,
                        onPressed: () =>
                            abrirArea(context, store, areaPorId('mural')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Silêncio do tempo: ilustração inteira e nada mais.
class TelaSilencio extends StatelessWidget {
  const TelaSilencio({super.key, required this.decoracao});

  final DecoracaoTempo decoracao;

  @override
  Widget build(BuildContext context) {
    final d = decoracao;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: IlustracaoTelaInteira(
            caminho: d.imagem,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
              child: Column(
                children: [
                  const Spacer(),
                  Text(
                    d.tituloCurto,
                    textAlign: TextAlign.center,
                    style: estiloTitulo(36, cor: d.paleta.acentoClaro),
                  ),
                  const SizedBox(height: 24),
                  Selo(
                    texto: 'Voltar',
                    cor: d.paleta.acento,
                    icone: Icons.touch_app_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Abre uma área: capa em tela inteira, tocou entrou. Sem guia.
void abrirArea(
  BuildContext context,
  ShemaStore store,
  AreaInfo area, {
  SalaSessao? sessao,
}) {
  final navegador = Navigator.of(context);
  navegador.push(
    MaterialPageRoute<void>(
      builder: (_) => CapaArea(
        area: area,
        aoEntrar: () {
          store.perfil.areasVisitadas = {
            ...store.perfil.areasVisitadas,
            area.id,
          };
          store.atualizar();
          navegador.pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => telaDaArea(store, area, sessao: sessao),
            ),
          );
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
  const HomeScreen({super.key, required this.store, this.agora});
  final ShemaStore store;

  /// Só para teste e print; no app vale o relógio.
  final DateTime? agora;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final perfil = store.perfil;
        final deitado = MediaQuery.sizeOf(context).height < 520;
        final decoracao = decoracaoDoDia(agora);
        return TemaLiturgicoScope(
          paleta: decoracao.paleta,
          child: Scaffold(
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
                            ],
                          ),
                        ),
                        // Deitado a contagem vira selo no cabeçalho:
                        // card a mais cortaria a grade de áreas.
                        if (proximoMarco(store.preparacoes) case final marco?
                            when deitado)
                          GestureDetector(
                            onTap: () => abrirArea(
                              context,
                              store,
                              areaPorId('preparacao'),
                            ),
                            child: Selo(
                              texto: contagemCurta(marco.dataHora),
                              cor: ShemaColors.pastelOliva,
                              icone: Icons.event_rounded,
                            ),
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
                              SimboloShema(
                                tamanho: 50,
                                corSol: decoracao.paleta.acentoClaro,
                              ),
                              const SizedBox(width: 14),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SHEMÁ',
                                      style: estiloTitulo(
                                        31,
                                        cor: decoracao.paleta.acentoClaro,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // Tempo e cor do dia: selo; a ilustração abre
                          // em tela inteira ao tocar, nunca no card.
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        TempoScreen(store: store, agora: agora),
                                  ),
                                ),
                                child: Selo(
                                  texto:
                                      '${decoracao.nomeTempo} · ${decoracao.nomeCor}',
                                  cor: decoracao.paleta.acento,
                                  icone: Icons.palette_rounded,
                                ),
                              ),
                              if (decoracao.temSanto &&
                                  decoracao.liturgia.santo !=
                                      decoracao.liturgia.titulo)
                                GestureDetector(
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => SantoScreen(
                                        store: store,
                                        decoracao: decoracao,
                                      ),
                                    ),
                                  ),
                                  child: Selo(
                                    texto: decoracao.liturgia.santo,
                                    cor: ShemaColors.superficieAlta,
                                    icone: Icons.auto_awesome_rounded,
                                  ),
                                ),
                            ],
                          ),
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
                            const SizedBox(height: 12),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: BotaoPrincipal(
                                  texto: 'Criar sala',
                                  altura: 56,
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
                                  altura: 56,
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
                    // Próximo marco chegando: só título e toque.
                    if (proximoMarco(store.preparacoes) case final marco?
                        when !deitado) ...[
                      const SizedBox(height: 10),
                      ShemaCard(
                        cor: ShemaColors.pastelOliva,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        onTap: () =>
                            abrirArea(context, store, areaPorId('preparacao')),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.event_rounded,
                              color: ShemaColors.douradoClaro,
                              size: 28,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${contagemCurta(marco.dataHora)}'
                                ' · ${marco.ehEncontro ? 'Encontro' : marco.preparacao.nome}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    BotaoPrincipal(
                      texto: 'Bíblia completa',
                      icone: Icons.auto_stories_rounded,
                      altura: deitado ? 36 : 46,
                      cor: ShemaColors.azul,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const BibliaScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, limites) {
                          // Grade calculada pela altura real: 4 fileiras em pé
                          // (Álbum inteiro embaixo), 3 deitado. Nada cortado,
                          // sem rolagem, em qualquer aparelho.
                          final fileiras = deitado
                              ? <List<AreaInfo>>[
                                  areas.sublist(0, 3),
                                  areas.sublist(3, 6),
                                  areas.sublist(6),
                                ]
                              : <List<AreaInfo>>[
                                  areas.sublist(0, 2),
                                  areas.sublist(2, 4),
                                  areas.sublist(4, 6),
                                  areas.sublist(6),
                                ];
                          return Column(
                            children: [
                              for (var f = 0; f < fileiras.length; f++) ...[
                                Expanded(
                                  child: Row(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < fileiras[f].length;
                                        i++
                                      ) ...[
                                        Expanded(
                                          child: _CardAreaHome(
                                            area: fileiras[f][i],
                                            compacto:
                                                deitado ||
                                                limites.maxHeight < 400,
                                            onTap: () => abrirArea(
                                              context,
                                              store,
                                              fileiras[f][i],
                                            ),
                                          ),
                                        ),
                                        if (i < fileiras[f].length - 1)
                                          const SizedBox(width: 10),
                                      ],
                                      if (deitado && fileiras[f].length == 1)
                                        const Spacer(flex: 2),
                                    ],
                                  ),
                                ),
                                if (f < fileiras.length - 1)
                                  const SizedBox(height: 8),
                              ],
                            ],
                          );
                        },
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
                          icone: Icons.auto_stories_rounded,
                          rotulo: 'Álbum',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AlbumScreen(store: store),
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
          ),
        );
      },
    );
  }
}

class _CardAreaHome extends StatelessWidget {
  const _CardAreaHome({
    required this.area,
    required this.compacto,
    required this.onTap,
  });
  final AreaInfo area;
  final bool compacto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ShemaCard(
      cor: area.pastel,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: compacto ? 4 : 6),
      onTap: onTap,
      child: Row(
        children: [
          MedallhaoArea(
            icone: area.icone,
            cor: area.cor,
            tamanho: compacto ? 26 : 36,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      area.nome,
                      maxLines: 1,
                      style: estiloTitulo(
                        compacto ? 14 : 16,
                        cor: ShemaColors.douradoClaro,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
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
                        texto: '${perfil.pontos} pontos',
                        cor: ShemaColors.pastelOliva,
                        icone: Icons.star_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('${perfil.sequenciaDias} dia(s) seguidos'),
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
                  const SizedBox(height: 12),
                  BotaoPrincipal(
                    texto: 'Créditos',
                    icone: Icons.info_rounded,
                    cor: ShemaColors.azul,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CreditosScreen(),
                      ),
                    ),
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

/// História do santo em páginas simples, sem rolagem: fatos verificáveis
/// da base, frase, padroeiro e o que não se sabe com certeza.
class HistoriaSantoScreen extends StatefulWidget {
  const HistoriaSantoScreen({super.key, required this.decoracao});
  final DecoracaoTempo decoracao;

  @override
  State<HistoriaSantoScreen> createState() => _HistoriaSantoScreenState();
}

class _HistoriaSantoScreenState extends State<HistoriaSantoScreen> {
  int _pagina = 0;

  @override
  Widget build(BuildContext context) {
    final d = widget.decoracao;
    final info = santoInfoPorNome(d.liturgia.santo);
    final paginas = <(String, List<String>)>[];
    if (info == null) {
      paginas.add((
        'O que se sabe',
        [
          'Hoje a Igreja celebra ${d.liturgia.santo}.',
          'A história completa ainda não entrou na base do Shemá.',
        ],
      ));
    } else {
      for (var i = 0; i < info.fatos.length; i += 2) {
        paginas.add((
          i == 0 ? 'Quem foi' : 'História',
          info.fatos.skip(i).take(2).toList(),
        ));
      }
      final extras = <String>[
        if (info.frase.isNotEmpty) info.frase,
        if (info.padroeiro.isNotEmpty) 'Padroeiro: ${info.padroeiro}',
        if (info.incerteza.isNotEmpty) info.incerteza,
      ];
      if (extras.isNotEmpty) paginas.add(('Para guardar', extras));
    }
    final pagina = _pagina.clamp(0, paginas.length - 1);
    final (tituloPagina, textos) = paginas[pagina];
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: IlustracaoTelaInteira(
          caminho: d.imagem,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, size: 30),
                      color: d.paleta.acentoClaro,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        d.liturgia.santo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: estiloTitulo(24, cor: d.paleta.acentoClaro),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  tituloPagina,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(30, cor: d.paleta.acentoClaro),
                ),
                const SizedBox(height: 16),
                ShemaCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final texto in textos)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            texto,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.45,
                              fontWeight: FontWeight.w600,
                              color: ShemaColors.marfim,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Anterior',
                        altura: 54,
                        cor: ShemaColors.azul,
                        onPressed: pagina == 0
                            ? null
                            : () => setState(() => _pagina = pagina - 1),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('${pagina + 1} de ${paginas.length}'),
                    ),
                    Expanded(
                      child: BotaoPrincipal(
                        texto: 'Próxima',
                        altura: 54,
                        cor: d.paleta.acento,
                        onPressed: pagina >= paginas.length - 1
                            ? null
                            : () => setState(() => _pagina = pagina + 1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
