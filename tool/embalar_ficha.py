#!/usr/bin/env python3
"""Grava uma ficha pronta no código do Dabar (embutida no APK).

Uso (Muse, depois de reconstruir/transcrever a ficha):

    python3 tool/embalar_ficha.py \
        --nome "A cordeira de Deus" \
        --escaneada ficha-tratada.jpg \
        --digital ficha.json \
        --transcrita ficha.txt

Escreve em assets/fichas_b64/:
  <slug>.jpg.b64  foto escaneada/tratada em base64
  <slug>.json     Digital (formato de FichaDigital.toJsonString)
  <slug>.txt      Transcrita (só os versos)
e atualiza manifest.json (ordenado por slug, sem duplicar).

Quem baixar o app recebe a ficha pronta: sem escanear, sem
internet e sem crédito de IA. Ver FICHAS_EMBUTIDAS.md.

Citação (Cainã, 2026-12-22): a `referencia` da Digital é
validada contra a Bíblia embutida e gravada no manifesto
(`referencia` + `citacao`); o app liga canto ↔ leitura nos dois
sentidos na abertura. Sem citação confirmável, só embala com
--sem-citacao-confirmado e o manifesto marca `citacaoRevisao`.
"""
import argparse
import base64
import json
import pathlib
import re
import sys
import unicodedata

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from citacao_ficha import conferir_citacao_da_digital  # noqa: E402
from elementos_ficha import validar_elementos_digital  # noqa: E402

RAIZ = pathlib.Path(__file__).resolve().parent.parent
PASTA = RAIZ / "assets" / "fichas_b64"


def slug_ficha(nome: str) -> str:
    """Mesmo slug de slugFicha() em lib/ficha_canto.dart."""
    sem_acento = "".join(
        c
        for c in unicodedata.normalize("NFKD", nome.lower())
        if not unicodedata.combining(c)
    )
    slug = re.sub(r"[^a-z0-9]+", "-", sem_acento).strip("-")
    return slug or "canto"


def validar_digital(caminho: pathlib.Path) -> dict:
    dados = json.loads(caminho.read_text(encoding="utf-8"))
    if not isinstance(dados, dict) or not isinstance(
        dados.get("colunas"), list
    ):
        raise SystemExit(f"Digital inválida (sem colunas): {caminho}")
    linhas = 0
    for coluna in dados["colunas"]:
        for bloco in coluna:
            linhas += len(bloco.get("linhas", []))
    if linhas == 0:
        raise SystemExit(f"Digital sem nenhum verso: {caminho}")
    # Mesmos tipos que o app grava: `pagina` como número (27)
    # já derrubou a leitura da Digital no app (2026-12-22).
    for campo in ("titulo", "referencia", "pagina"):
        valor = dados.get(campo)
        if isinstance(valor, (int, float)):
            dados[campo] = str(int(valor)) if float(valor).is_integer() \
                else str(valor)
        elif valor is not None and not isinstance(valor, str):
            raise SystemExit(f"Digital com {campo} inválido: {caminho}")
    try:
        validar_elementos_digital(dados)
    except ValueError as erro:
        raise SystemExit(f"Digital com elemento inválido: {erro}")
    return dados


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--nome", required=True, help="nome exato do canto")
    ap.add_argument("--escaneada", type=pathlib.Path, help="JPG tratado")
    ap.add_argument("--digital", type=pathlib.Path, help="JSON da Digital")
    ap.add_argument("--transcrita", type=pathlib.Path, help="TXT dos versos")
    ap.add_argument(
        "--sem-citacao-confirmado",
        action="store_true",
        help="a ficha não traz citação utilizável (confirmado "
        "olhando a imagem); embala marcando citacaoRevisao",
    )
    args = ap.parse_args()

    if not (args.escaneada or args.digital or args.transcrita):
        raise SystemExit("Informe ao menos uma das três versões.")

    slug = slug_ficha(args.nome)
    PASTA.mkdir(parents=True, exist_ok=True)

    if args.escaneada:
        bytes_foto = args.escaneada.read_bytes()
        if bytes_foto[:3] != b"\xff\xd8\xff":
            raise SystemExit(f"Escaneada não é JPG: {args.escaneada}")
        b64 = base64.encodebytes(bytes_foto).decode("ascii")
        (PASTA / f"{slug}.jpg.b64").write_text(b64, encoding="ascii")
    digital = None
    passagens, revisao = [], None
    if args.digital:
        digital = validar_digital(args.digital)
        passagens, revisao = conferir_citacao_da_digital(
            digital,
            sem_citacao_confirmado=args.sem_citacao_confirmado,
        )
        (PASTA / f"{slug}.json").write_text(
            json.dumps(digital, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
    if args.transcrita:
        texto = args.transcrita.read_text(encoding="utf-8").strip()
        if not texto:
            raise SystemExit(f"Transcrita vazia: {args.transcrita}")
        (PASTA / f"{slug}.txt").write_text(texto + "\n", encoding="utf-8")

    manifesto_caminho = PASTA / "manifest.json"
    manifesto = {"versao": 1, "fichas": []}
    if manifesto_caminho.exists():
        manifesto = json.loads(manifesto_caminho.read_text(encoding="utf-8"))
    fichas = {f["slug"]: f for f in manifesto.get("fichas", [])}
    anterior = fichas.get(slug, {})
    fichas[slug] = {
        "slug": slug,
        "nome": args.nome,
        "temEscaneada": (PASTA / f"{slug}.jpg.b64").exists(),
        "temDigital": (PASTA / f"{slug}.json").exists(),
        "temTranscrita": (PASTA / f"{slug}.txt").exists(),
        "referencia": (
            (digital or {}).get("referencia")
            if digital is not None
            else anterior.get("referencia")
        ),
        "citacao": passagens if digital is not None
        else anterior.get("citacao", []),
        "citacaoRevisao": bool(revisao) if digital is not None
        else anterior.get("citacaoRevisao", False),
    }
    manifesto["fichas"] = [fichas[s] for s in sorted(fichas)]
    manifesto_caminho.write_text(
        json.dumps(manifesto, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    info = fichas[slug]
    pronta = info["temDigital"] and info["temTranscrita"]
    print(
        f"{args.nome} ({slug}): escaneada={info['temEscaneada']} "
        f"digital={info['temDigital']} transcrita={info['temTranscrita']} "
        f"-> {'PRONTA no código' if pronta else 'ainda incompleta'}"
    )
    if digital is not None:
        if revisao:
            print(f"Citação EM REVISÃO (sem ligação): {revisao}")
        else:
            ligadas = ", ".join(p["referencia"] for p in passagens)
            print(f"Citação no manifesto, ligada nos dois sentidos: {ligadas}")
    print(f"Total embutidas: {len(manifesto['fichas'])}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
