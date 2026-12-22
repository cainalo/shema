#!/usr/bin/env python3
"""Citação bíblica impressa na ficha → ligação canto ↔ leitura.

Espelho de `lib/citacao_ficha.dart` para o lado do Muse:
`tool/ponte_fichas.py entregar` e `tool/embalar_ficha.py`
validam a `referencia` da Digital contra a Bíblia embutida
(`assets/biblia/bpm.json.gz`) antes de entregar/embalar.

Nada inventado: citação ausente, ilegível ou ambígua (livro
desconhecido, faixa fora da Bíblia, "ss"/"ff" sem fim) volta
como revisão — quem chama para e sinaliza, ou só segue com a
confirmação explícita de que a ficha não traz citação
confirmável (`--sem-citacao-confirmado`).

Numeração: a da Bíblia do app (hebraica nos Salmos). Ficha no
padrão do livro "Salmo 123 (122)" traz o hebraico primeiro e a
LXX entre parênteses (conferido na ficha de "A ti levanto meus
olhos", 2026-12-22) — vale o primeiro número.
"""
import gzip
import json
import pathlib
import re
import unicodedata

RAIZ = pathlib.Path(__file__).resolve().parent.parent

_APELIDOS = {
    "salmo": "PSA", "salmos": "PSA",
    "cantico": "SNG", "cantares": "SNG",
    "cantico dos canticos": "SNG", "cant": "SNG",
    "eclesiastico": "SIR", "sir": "SIR",
    "atos": "ACT", "apocalipse de sao joao": "REV",
}


def _normalizar(texto: str) -> str:
    sem_acento = "".join(
        c for c in unicodedata.normalize("NFKD", texto.lower())
        if not unicodedata.combining(c)
    )
    limpo = re.sub(r"[^a-z0-9,;:()\-–—/ ]", " ", sem_acento)
    return re.sub(r"\s+", " ", limpo).strip()


def _livros() -> dict:
    dados = json.loads(
        gzip.open(RAIZ / "assets/biblia/bpm.json.gz", "rt").read()
    )
    livros = {}
    for livro in dados["livros"]:
        livros[livro["codigo"]] = {
            "abrev": livro["abrev"],
            "nome": _normalizar(livro["nome"]),
            "versiculos": [len(c) for c in livro["capitulos"]],
        }
    return livros


_LIVROS = _livros()
_ALIAS = dict(_APELIDOS)
for _codigo, _livro in _LIVROS.items():
    _ALIAS[_normalizar(_livro["abrev"])] = _codigo
    _ALIAS[_livro["nome"]] = _codigo
_ALIAS_ORDENADOS = sorted(_ALIAS.items(), key=lambda e: -len(e[0]))


def analisar_citacao(referencia):
    """(passagens, revisao): passagens validadas ou motivo.

    Cada passagem: {referencia, livro, capitulo, inicio, fim},
    com a referência já no formato que o app mostra.
    """
    bruta = (referencia or "").strip()
    if not bruta:
        return [], "ficha sem citação impressa"
    texto = _normalizar(bruta)
    texto = re.sub(r"^(referencia|citacao|passagem)\s*:?\s*", "", texto)
    texto = texto.rstrip(".")
    texto = re.sub(r"\s+e\s+(?=[a-z0-9])", ";", texto)
    partes = [p.strip() for p in re.split(r"[;/]", texto) if p.strip()]
    if not partes:
        return [], f'citação ilegível: "{bruta}"'

    passagens = []
    livro_anterior = None
    capitulo_anterior = None
    for parte in partes:
        codigo = None
        resto = parte
        for alias, cod in _ALIAS_ORDENADOS:
            if parte == alias or parte.startswith(alias + " "):
                codigo = cod
                resto = parte[len(alias):].strip()
                break
        herdou_livro = codigo is None
        codigo = codigo or livro_anterior
        if codigo is None:
            return [], f'livro não reconhecido na citação: "{bruta}"'
        livro = _LIVROS[codigo]
        m = re.fullmatch(
            r"(\d+)(?:\s*\((\d+)\))?"
            r"(?:\s*[,.:]\s*(\d+)\s*(?:[-–—]\s*(\d+))?\s*(ss|ff)?)?",
            resto,
        )
        if not m:
            return [], f'citação ilegível: "{bruta}"'
        if m.group(5):
            return [], (
                f'citação sem fim definido ("{m.group(5)}"): "{bruta}"'
            )
        # Salmo "123 (122)": hebraico primeiro, LXX entre parênteses.
        capitulo = int(m.group(1))
        inicio = int(m.group(3)) if m.group(3) else None
        fim = int(m.group(4)) if m.group(4) else inicio
        if herdou_livro and inicio is None and capitulo_anterior:
            inicio = fim = capitulo
            capitulo = capitulo_anterior
        if not 1 <= capitulo <= len(livro["versiculos"]):
            return [], (
                f"capítulo fora da Bíblia "
                f'({livro["abrev"]} {capitulo}): "{bruta}"'
            )
        total = livro["versiculos"][capitulo - 1]
        inicio = inicio or 1
        fim = fim or total
        if inicio < 1 or fim > total or inicio > fim:
            return [], (
                f"versículos fora da Bíblia "
                f'({livro["abrev"]} {capitulo},{inicio}-{fim}): "{bruta}"'
            )
        if inicio == 1 and fim == total:
            mostrada = f'{livro["abrev"]} {capitulo}'
        elif inicio == fim:
            mostrada = f'{livro["abrev"]} {capitulo},{inicio}'
        else:
            mostrada = f'{livro["abrev"]} {capitulo},{inicio}-{fim}'
        passagens.append({
            "referencia": mostrada,
            "livro": codigo,
            "capitulo": capitulo,
            "inicio": inicio,
            "fim": fim,
        })
        livro_anterior = codigo
        capitulo_anterior = capitulo
    return passagens, None


def conferir_citacao_da_digital(digital, sem_citacao_confirmado=False):
    """Valida a referência da Digital antes de entregar/embalar.

    Devolve (passagens, revisao). Sem citação confirmável e sem
    a confirmação explícita, levanta SystemExit: a reconstrução
    tem que olhar a ficha de novo e ou preencher a citação
    impressa, ou confirmar que ela não traz uma utilizável.
    """
    referencia = (digital or {}).get("referencia")
    passagens, revisao = analisar_citacao(referencia)
    if revisao and not sem_citacao_confirmado:
        raise SystemExit(
            f"Citação da ficha para revisão: {revisao}. "
            "Confira a citação impressa na ficha e preencha "
            "`referencia` na Digital (ex.: \"Ct 1,2-8\"); se a "
            "ficha não traz citação utilizável, repita com "
            "--sem-citacao-confirmado (fica registrado para "
            "revisão, sem ligação inventada)."
        )
    return passagens, revisao
