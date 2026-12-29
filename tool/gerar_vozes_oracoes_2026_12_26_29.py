#!/usr/bin/env python3
"""Gera as 48 gravações que faltam das 12 orações de 26–29/12/2026.

Pipeline reconstruído do que já existe no app (nenhum script de geração
estava no repo; só tool/exportar_textos_voz_test.dart, que exporta o
manifest de textos para /tmp/dabar-voz-manifest.json):

  texto (portugues/latim dos pacotes dabar-rotina-2026-12-26..29)
    -> /opt/hatch/bin/tts speak (voz Serena ou Forte, em trechos)
    -> ffmpeg: Opus mono ~36k em assets/audio/oracoes/<nome>.ogg
    -> base64 em linha única, sem newline final, em
       assets/audio/oracoes_b64/<nome>.b64  (é este que o app embute;
       pubspec.yaml inclui assets/audio/oracoes_b64/, não oracoes/)

Convenção de nomes (lib/voz_leitura.dart, caminhoVozGravada):
  pt:    <serena|forte>-<id>.ogg/.b64
  latim: <serena|forte>-latim-<id>.ogg/.b64

IDs de voz: NÃO estão registrados no repo. Os padrões abaixo são os
únicos candidatos pt-BR "Deep + Warm" do catálogo tts, que batem com a
descrição registrada em COLABORACAO.md ("Serena feminina grave e
calorosa, Forte masculina grave e calorosa", Opus 36k mono). Antes da
leva inteira, gere UMA amostra (--somente/--voz/--idioma) e compare de
ouvido com uma gravação existente (ex.: serena-pai-nosso.ogg). Se não
for a mesma voz, passe --voz-serena/--voz-forte com o ID certo.

Latim: latim não está na lista de idiomas do tts. O padrão aqui lê o
texto latino com a mesma voz pt-BR (--idioma-latim pt_BR), que é a
pronúncia eclesiástica brasileira e o caminho plausível das 150
gravações latinas existentes; --idioma-latim it é a alternativa.
Confira a amostra latina contra serena-latim-pai-nosso.ogg.

Segurança: sem --gerar, só lista o plano (dry-run). Nunca sobrescreve
.ogg/.b64 existente sem --forcar. Para na primeira falha. Não toca em
lib/ nem pubspec.yaml — registrar os 12 ids em oracoesComVozGravada
(lib/voz_leitura.dart) e em oracoesConhecidas (lib/oracoes.dart) é
passo separado da integração.

Uso:
  python3 tool/gerar_vozes_oracoes_2026_12_26_29.py            # plano
  python3 tool/gerar_vozes_oracoes_2026_12_26_29.py --gerar \
      --somente o-salutaris-hostia --voz serena --idioma pt    # amostra
  python3 tool/gerar_vozes_oracoes_2026_12_26_29.py --gerar    # as 48
"""
import argparse
import base64
import json
import os
import re
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
WORKSPACE = RAIZ.parent
PACOTES = [
    WORKSPACE / f"dabar-rotina-2026-12-{d}" / f"oracoes-2026-12-{d}.dart.txt"
    for d in (26, 27, 28, 29)
]
IDS_ESPERADOS = [
    "o-salutaris-hostia", "ave-verum-corpus", "stabat-mater",
    "pange-lingua", "veni-sancte-spiritus", "alma-redemptoris-mater",
    "ave-regina-caelorum", "o-sacrum-convivium", "ave-maris-stella",
    "lauda-sion", "victimae-paschali-laudes", "crux-fidelis",
]
VOZES_PADRAO = {
    # Candidatos Deep+Warm pt-BR; confirmar por amostra (ver docstring).
    "serena": "avocado_v2:vdc_6534_pt_br_5851170f",
    "forte": "avocado_v2:vdc_2561_pt_br",
}
DIR_OGG = RAIZ / "assets/audio/oracoes"
DIR_B64 = RAIZ / "assets/audio/oracoes_b64"


def extrair_oracoes():
    oracoes = []
    for pacote in PACOTES:
        texto = pacote.read_text(encoding="utf-8")
        for bloco in re.split(r"\nconst oracao", texto):
            mid = re.search(r"id:\s*'([^']+)'", bloco)
            if not mid:
                continue
            campos = {}
            for campo in ("portugues", "latim"):
                m = re.search(campo + r":\s*'((?:[^'\\]|\\.)*)'", bloco, re.S)
                if not m:
                    sys.exit(f"campo {campo} não encontrado em {pacote} ({mid.group(1)})")
                campos[campo] = m.group(1).replace("\\n", "\n").replace("\\'", "'")
            oracoes.append({"id": mid.group(1), **campos, "pacote": str(pacote)})
    ids = [o["id"] for o in oracoes]
    if ids != IDS_ESPERADOS:
        sys.exit(f"ids divergem do esperado:\n  lidos:    {ids}\n  esperado: {IDS_ESPERADOS}")
    return oracoes


def texto_para_voz(texto, colchetes):
    # Mesmo espírito de textoParaVoz (lib/voz_leitura.dart): fora ℣./℟.
    texto = texto.replace("℣.", "").replace("℟.", "")
    if colchetes == "remover-rubricas":
        # Apaga linhas-rubrica inteiras entre colchetes ([Do Advento...],
        # [No tempo pascal], [Refrão — ...]). ATENÇÃO: também apagaria o
        # verso entre colchetes da Victimae paschali laudes.
        texto = re.sub(r"^\[[^\]]*\]\s*$", "", texto, flags=re.M)
    # "ler" (padrão): lê o conteúdo, só tira os símbolos [ ].
    texto = texto.replace("[", "").replace("]", "")
    return re.sub(r"\s+", " ", texto).strip()


def trechos(texto, limite=950):
    """Divide em trechos <= limite, cortando em fim de frase quando dá."""
    partes, atual = [], ""
    for frase in re.split(r"(?<=[.!?;:])\s+", texto):
        if atual and len(atual) + 1 + len(frase) > limite:
            partes.append(atual)
            atual = frase
        else:
            atual = f"{atual} {frase}".strip()
        while len(atual) > limite:  # frase gigante: corta no espaço
            corte = atual.rfind(" ", 0, limite)
            partes.append(atual[:corte])
            atual = atual[corte + 1:]
    if atual:
        partes.append(atual)
    return partes


def rodar(cmd, entrada=None):
    r = subprocess.run(cmd, input=entrada, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"falhou: {' '.join(cmd)}\n{r.stdout}\n{r.stderr}")
    return r.stdout


def gerar_um(nome, texto, voz_id, idioma_tts, velocidade, staging, trecho_max=950):
    mp3s = []
    for i, trecho in enumerate(trechos(texto, trecho_max)):
        mp3 = staging / f"{nome}-{i}.mp3"
        rodar(["/opt/hatch/bin/tts", "speak", "--voice", voz_id,
               "--language", idioma_tts, "--speed", str(velocidade),
               "--format", "mp3", "--output", str(mp3), "--text-stdin"],
              entrada=trecho)
        if not mp3.exists() or mp3.stat().st_size < 3000:
            sys.exit(f"tts não gerou áudio válido para {nome} trecho {i}")
        mp3s.append(mp3)
    lista = staging / f"{nome}.txt"
    lista.write_text("".join(f"file '{p}'\n" for p in mp3s), encoding="utf-8")
    ogg_tmp = staging / f"{nome}.ogg"
    rodar(["ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0",
           "-i", str(lista), "-ac", "1", "-ar", "48000",
           "-c:a", "libopus", "-b:a", "36k", str(ogg_tmp)])
    dur = float(rodar(["ffprobe", "-v", "error", "-show_entries",
                       "format=duration", "-of", "csv=p=0", str(ogg_tmp)]).strip())
    if dur <= 0 or ogg_tmp.stat().st_size < 3000:
        sys.exit(f"ogg inválido para {nome}: {dur}s")
    dados = ogg_tmp.read_bytes()
    # Escrita atômica nos dois destinos; b64 em linha única sem newline,
    # igual aos 300 existentes (decode(b64) == ogg, conferido).
    for destino, conteudo in ((DIR_OGG / f"{nome}.ogg", dados),
                              (DIR_B64 / f"{nome}.b64", base64.b64encode(dados))):
        tmp = destino.with_suffix(destino.suffix + ".tmp")
        tmp.write_bytes(conteudo)
        tmp.replace(destino)
    return {"nome": nome, "duracao_s": round(dur, 1), "bytes_ogg": len(dados)}


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--gerar", action="store_true",
                    help="gera de verdade (sem isto, só lista o plano)")
    ap.add_argument("--forcar", action="store_true",
                    help="sobrescreve .ogg/.b64 que já existam")
    ap.add_argument("--somente", choices=IDS_ESPERADOS,
                    help="só esta oração (amostra)")
    ap.add_argument("--voz", choices=["serena", "forte"], help="só esta voz")
    ap.add_argument("--idioma", choices=["pt", "latim"], help="só este idioma")
    ap.add_argument("--voz-serena", default=os.environ.get("SERENA_VOICE_ID", VOZES_PADRAO["serena"]))
    ap.add_argument("--voz-forte", default=os.environ.get("FORTE_VOICE_ID", VOZES_PADRAO["forte"]))
    ap.add_argument("--idioma-latim", default="pt_BR",
                    help="código tts para ler o latim (padrão pt_BR; alternativa it)")
    ap.add_argument("--velocidade", type=int, default=100)
    ap.add_argument("--colchetes", choices=["ler", "remover-rubricas"], default="ler")
    ap.add_argument("--staging", default="/tmp/dabar-vozes-2400")
    ap.add_argument("--trecho-max", type=int, default=950)
    args = ap.parse_args()

    vozes = {"serena": args.voz_serena, "forte": args.voz_forte}
    plano = []
    for oracao in extrair_oracoes():
        if args.somente and oracao["id"] != args.somente:
            continue
        for voz in ("serena", "forte"):
            if args.voz and voz != args.voz:
                continue
            for idioma, campo, codigo in (("pt", "portugues", "pt_BR"),
                                          ("latim", "latim", args.idioma_latim)):
                if args.idioma and idioma != args.idioma:
                    continue
                nome = f"{voz}-{'latim-' if idioma == 'latim' else ''}{oracao['id']}"
                texto = texto_para_voz(oracao[campo], args.colchetes)
                plano.append({"nome": nome, "voz": voz, "idioma": idioma,
                              "codigo_tts": codigo, "chars": len(texto),
                              "trechos": len(trechos(texto)), "texto": texto,
                              "existe": (DIR_OGG / f"{nome}.ogg").exists()
                              or (DIR_B64 / f"{nome}.b64").exists()})

    for item in plano:
        marca = "JÁ EXISTE" if item["existe"] else "falta"
        print(f"{marca:9} {item['nome']}.ogg/.b64  voz={vozes[item['voz']]} "
              f"idioma_tts={item['codigo_tts']} chars={item['chars']} "
              f"trechos={item['trechos']}")
    print(f"total no plano: {len(plano)} gravações "
          f"({sum(not i['existe'] for i in plano)} faltando)")

    if not args.gerar:
        print("dry-run: nada gerado. Use --gerar (amostra primeiro).")
        return
    staging = Path(args.staging)
    staging.mkdir(parents=True, exist_ok=True)
    feitos = []
    for item in plano:
        if item["existe"] and not args.forcar:
            print(f"pulando {item['nome']} (já existe; --forcar sobrescreve)")
            continue
        print(f"gerando {item['nome']} ...", flush=True)
        feitos.append(gerar_um(item["nome"], item["texto"], vozes[item["voz"]],
                               item["codigo_tts"], args.velocidade, staging,
                               args.trecho_max))
    (staging / "manifest.json").write_text(
        json.dumps(feitos, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"pronto: {len(feitos)} gravações; manifest em {staging}/manifest.json")


if __name__ == "__main__":
    main()
