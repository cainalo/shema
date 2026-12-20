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
import 'icones_areas.dart';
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
    nome: 'Liturgia',
    cor: ShemaColors.ceu,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.menu_book,
    imagemCapa: 'assets/capas/album.webp',
  ),
  AreaInfo(
    id: 'mural',
    nome: 'Mural',
    cor: ShemaColors.tijolo,
    pastel: ShemaColors.pastelTijolo,
    icone: Icons.photo_library,
  ),
  AreaInfo(
    id: 'preparacao',
    nome: 'Preparação',
    cor: ShemaColors.oliva,
    pastel: ShemaColors.pastelOliva,
    icone: Icons.checklist,
  ),
  AreaInfo(
    id: 'cantos',
    nome: 'Cantos',
    cor: ShemaColors.azul,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.library_music,
  ),
  AreaInfo(
    id: 'festival',
    nome: 'Festival',
    cor: ShemaColors.vinho,
    pastel: ShemaColors.pastelVinho,
    icone: Icons.emoji_events,
  ),
  AreaInfo(
    id: 'desafio',
    nome: 'Desafio',
    cor: ShemaColors.terracota,
    pastel: ShemaColors.pastelTerracota,
    icone: Icons.camera_alt,
  ),
  AreaInfo(
    id: 'album',
    nome: 'Álbum',
    cor: ShemaColors.dourado,
    pastel: ShemaColors.pastelDourado,
    icone: Icons.auto_stories,
  ),
];

AreaInfo areaPorId(String id) => areas.firstWhere((a) => a.id == id);

/// Áreas fora por enquanto (decisão do Cainã, 2026-12-20): mural,
/// festival, desafio e álbum saem da navegação; o código fica para
/// voltarem quando ele pedir. Ranking saiu junto do rodapé.
const areasVisiveis = <AreaInfo>[
  AreaInfo(
    id: 'liturgia',
    nome: 'Liturgia',
    cor: ShemaColors.ceu,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.menu_book,
    imagemCapa: 'assets/capas/album.webp',
  ),
  AreaInfo(
    id: 'preparacao',
    nome: 'Preparação',
    cor: ShemaColors.oliva,
    pastel: ShemaColors.pastelOliva,
    icone: Icons.checklist,
  ),
  AreaInfo(
    id: 'cantos',
    nome: 'Cantos',
    cor: ShemaColors.vinho,
    pastel: ShemaColors.pastelVinho,
    icone: Icons.library_music,
  ),
];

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
                    icon: const Icon(Icons.arrow_back, size: 30),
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
                  child: const Selo(texto: 'Entrar', icone: Icons.touch_app),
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
  AcaoTempo.intencao => Icons.favorite,
  AcaoTempo.foto => Icons.photo_camera,
  AcaoTempo.preparacao => Icons.checklist,
  AcaoTempo.canto => Icons.library_music,
  AcaoTempo.silencio => Icons.nightlight,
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
                      icone: Icons.circle,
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
                    icone: Icons.touch_app,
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
                      icon: const Icon(Icons.arrow_back, size: 30),
                      color: d.paleta.acentoClaro,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    Selo(
                      texto: '${d.nomeTempo} · ${d.nomeCor}',
                      cor: d.paleta.acento,
                      icone: Icons.circle,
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
                        icone: Icons.wb_sunny,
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
                    icon: const Icon(Icons.arrow_back, size: 30),
                    color: d.paleta.acentoClaro,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.wb_sunny,
                  size: deitado ? 40 : 56,
                  color: d.paleta.acentoClaro,
                ),
                const SizedBox(height: 12),
                Text(
                  d.liturgia.santo,
                  textAlign: TextAlign.center,
                  style: estiloTitulo(deitado ? 30 : 40),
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
                  icone: Icons.auto_stories,
                  altura: 58,
                  cor: d.paleta.acento,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => HistoriaSantoScreen(decoracao: d),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                BotaoPrincipal(
                  texto: 'Partilhar intenção',
                  icone: Icons.favorite,
                  cor: ShemaColors.azul,
                  onPressed: () =>
                      abrirArea(context, store, areaPorId('liturgia')),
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
                    icone: Icons.touch_app,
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
        final paleta = decoracao.paleta;
        final marco = proximoMarco(store.preparacoes);
        return TemaLiturgicoScope(
          paleta: paleta,
          child: Scaffold(
            body: FundoShema(
              child: Padding(
                padding: EdgeInsets.fromLTRB(22, deitado ? 6 : 14, 22, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fólio: quem chegou, som, e o nome da casa grande.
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
                            tamanho: deitado ? 40 : 52,
                            animado: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            perfil.nome.isEmpty
                                ? 'Paz, irmão!'
                                : 'Paz, ${perfil.nome}!',
                            style: estiloTitulo(deitado ? 18 : 21),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            perfil.somLigado
                                ? Icons.volume_up
                                : Icons.volume_off,
                          ),
                          color: paleta.acentoClaro,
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
                    if (!deitado) ...[
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SimboloShema(tamanho: 54, corSol: paleta.acento),
                          const SizedBox(width: 14),
                          Text(
                            'SHEMÁ',
                            style: estiloTitulo(44, cor: paleta.acentoClaro),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Tempo, cor e santo como linha de fólio, não selo.
                      Wrap(
                        spacing: 18,
                        runSpacing: 4,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    TempoScreen(store: store, agora: agora),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  color: paleta.acento,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${decoracao.nomeTempo} · ${decoracao.nomeCor}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: paleta.acentoClaro,
                                  ),
                                ),
                              ],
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
                              child: Text(
                                decoracao.liturgia.santo,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: ShemaColors.marfim,
                                  decoration: TextDecoration.underline,
                                  decorationColor: ShemaColors.dourado,
                                  decorationThickness: 2,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    SizedBox(height: deitado ? 6 : 16),
                    Text(
                      'Encontro com a turma',
                      style: estiloTitulo(deitado ? 17 : 20),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: BotaoPrincipal(
                            texto: 'Criar sala',
                            altura: deitado ? 44 : 54,
                            cor: paleta.acento,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => CriarSalaScreen(store: store),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BotaoPrincipal(
                            texto: 'Entrar com QR',
                            altura: deitado ? 44 : 54,
                            cor: ShemaColors.azul,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => EntrarSalaScreen(store: store),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (marco != null) ...[
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () =>
                            abrirArea(context, store, areaPorId('preparacao')),
                        child: Text(
                          '${contagemCurta(marco.dataHora)} · '
                          '${marco.ehEncontro ? 'Encontro' : marco.preparacao.nome}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: ShemaColors.oliva,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    // Índice da casa: linhas com filete, ícone próprio em
                    // cor viva e nome serifado grande. Sem caixas.
                    Expanded(
                      child: deitado
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      for (final area in areasVisiveis)
                                        Expanded(
                                          child: _LinhaArea(
                                            area: area,
                                            onTap: () =>
                                                abrirArea(context, store, area),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 28),
                                Expanded(
                                  child: _LinhaBiblia(
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const BibliaScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                for (final area in areasVisiveis)
                                  Expanded(
                                    child: _LinhaArea(
                                      area: area,
                                      onTap: () =>
                                          abrirArea(context, store, area),
                                    ),
                                  ),
                                Expanded(
                                  child: _LinhaBiblia(
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const BibliaScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    Container(
                      height: 1,
                      color: ShemaColors.marfim.withValues(alpha: 0.18),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PerfilScreen(store: store),
                          ),
                        ),
                        child: const Text(
                          'Perfil',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: ShemaColors.douradoClaro,
                          ),
                        ),
                      ),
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

/// Linha do índice: filete em cima, ícone desenhado na cor viva da
/// área, nome grande. A cor aparece no desenho, não numa caixa.
class _LinhaArea extends StatelessWidget {
  const _LinhaArea({required this.area, required this.onTap});
  final AreaInfo area;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icone = iconeAreaPorId(area.id);
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: ShemaColors.marfim.withValues(alpha: 0.18)),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          children: [
            if (icone != null)
              IconeAreaDesenho(area: icone, cor: area.cor, tamanho: 44)
            else
              Icon(area.icone, size: 36, color: area.cor),
            const SizedBox(width: 18),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(area.nome, style: estiloTitulo(30)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinhaBiblia extends StatelessWidget {
  const _LinhaBiblia({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: ShemaColors.marfim.withValues(alpha: 0.18)),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          children: [
            const IconeAreaDesenho(
              area: IconeArea.album,
              cor: ShemaColors.dourado,
              tamanho: 44,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Bíblia completa',
                  style: estiloTitulo(30, cor: ShemaColors.douradoClaro),
                ),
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
                        texto: '${perfil.pontos} pontos',
                        cor: ShemaColors.pastelOliva,
                        icone: Icons.star,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('${perfil.sequenciaDias} dia(s) seguidos'),
                  const Spacer(),
                  BotaoPrincipal(
                    texto: 'Personalizar personagem',
                    icone: Icons.face,
                    cor: ShemaColors.azul,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EditorPersonagemScreen(store: store),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  BotaoPrincipal(
                    texto: 'Créditos',
                    icone: Icons.info,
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
                            Icons.check,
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
                      icon: const Icon(Icons.undo),
                      tooltip: 'Desfazer',
                      onPressed: _historico.isEmpty
                          ? null
                          : () => setState(
                              () => _estilo = _historico.removeLast(),
                            ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.casino),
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
                    borderRadius: BorderRadius.circular(4),
                    borderSide: const BorderSide(
                      color: ShemaColors.dourado,
                      width: 2.2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(4),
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
                icone: Icons.check,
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
                      icon: const Icon(Icons.arrow_back, size: 30),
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
