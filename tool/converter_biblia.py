#!/usr/bin/env python3
"""Converte a Bíblia Portuguesa Mundial (domínio público, eBible.org,
pacote porbrbsl_usfm.zip) para assets/biblia/bpm.json.gz com os 73 livros
do cânone católico (Ester e Daniel nas formas gregas ESG/DAG).

Uso: python3 tool/converter_biblia.py /caminho/para/pasta_usfm
"""
import gzip
import json
import pathlib
import re
import sys

# (código USFM, nome, abreviatura litúrgica) na ordem católica.
LIVROS = [
    ("GEN", "Gênesis", "Gn"), ("EXO", "Êxodo", "Ex"), ("LEV", "Levítico", "Lv"),
    ("NUM", "Números", "Nm"), ("DEU", "Deuteronômio", "Dt"), ("JOS", "Josué", "Js"),
    ("JDG", "Juízes", "Jz"), ("RUT", "Rute", "Rt"), ("1SA", "1 Samuel", "1Sm"),
    ("2SA", "2 Samuel", "2Sm"), ("1KI", "1 Reis", "1Rs"), ("2KI", "2 Reis", "2Rs"),
    ("1CH", "1 Crônicas", "1Cr"), ("2CH", "2 Crônicas", "2Cr"), ("EZR", "Esdras", "Esd"),
    ("NEH", "Neemias", "Ne"), ("TOB", "Tobias", "Tb"), ("JDT", "Judite", "Jt"),
    ("ESG", "Ester", "Est"), ("1MA", "1 Macabeus", "1Mc"), ("2MA", "2 Macabeus", "2Mc"),
    ("JOB", "Jó", "Jó"), ("PSA", "Salmos", "Sl"), ("PRO", "Provérbios", "Pr"),
    ("ECC", "Eclesiastes", "Ecl"), ("SNG", "Cântico dos Cânticos", "Ct"),
    ("WIS", "Sabedoria", "Sb"), ("SIR", "Eclesiástico", "Eclo"),
    ("ISA", "Isaías", "Is"), ("JER", "Jeremias", "Jr"), ("LAM", "Lamentações", "Lm"),
    ("BAR", "Baruc", "Br"), ("EZK", "Ezequiel", "Ez"), ("DAG", "Daniel", "Dn"),
    ("HOS", "Oseias", "Os"), ("JOL", "Joel", "Jl"), ("AMO", "Amós", "Am"),
    ("OBA", "Abdias", "Ab"), ("JON", "Jonas", "Jn"), ("MIC", "Miqueias", "Mq"),
    ("NAM", "Naum", "Na"), ("HAB", "Habacuc", "Hab"), ("ZEP", "Sofonias", "Sf"),
    ("HAG", "Ageu", "Ag"), ("ZEC", "Zacarias", "Zc"), ("MAL", "Malaquias", "Ml"),
    ("MAT", "Mateus", "Mt"), ("MRK", "Marcos", "Mc"), ("LUK", "Lucas", "Lc"),
    ("JHN", "João", "Jo"), ("ACT", "Atos dos Apóstolos", "At"), ("ROM", "Romanos", "Rm"),
    ("1CO", "1 Coríntios", "1Cor"), ("2CO", "2 Coríntios", "2Cor"),
    ("GAL", "Gálatas", "Gl"), ("EPH", "Efésios", "Ef"), ("PHP", "Filipenses", "Fl"),
    ("COL", "Colossenses", "Cl"), ("1TH", "1 Tessalonicenses", "1Ts"),
    ("2TH", "2 Tessalonicenses", "2Ts"), ("1TI", "1 Timóteo", "1Tm"),
    ("2TI", "2 Timóteo", "2Tm"), ("TIT", "Tito", "Tt"), ("PHM", "Filêmon", "Fm"),
    ("HEB", "Hebreus", "Hb"), ("JAS", "Tiago", "Tg"), ("1PE", "1 Pedro", "1Pd"),
    ("2PE", "2 Pedro", "2Pd"), ("1JN", "1 João", "1Jo"), ("2JN", "2 João", "2Jo"),
    ("3JN", "3 João", "3Jo"), ("JUD", "Judas", "Jd"), ("REV", "Apocalipse", "Ap"),
]
assert len(LIVROS) == 73


def limpar(texto: str) -> str:
    texto = re.sub(r"\\f\s.*?\\f\*", "", texto, flags=re.S)
    texto = re.sub(r"\\x\s.*?\\x\*", "", texto, flags=re.S)
    texto = re.sub(r"\\\+?w\s+([^|\\]+)(?:\|[^\\]*)?\\\+?w\*", r"\1", texto)
    texto = re.sub(r"\\[a-zA-Z0-9]+\*?", " ", texto)
    texto = texto.replace("¶", " ")
    return re.sub(r"\s+", " ", texto).strip()


def converter(pasta: pathlib.Path):
    livros = []
    for codigo, nome, abrev in LIVROS:
        arquivos = list(pasta.glob(f"*-{codigo}porbrbsl.usfm"))
        if not arquivos:
            raise SystemExit(f"Arquivo não encontrado: {codigo}")
        bruto = arquivos[0].read_text(encoding="utf-8-sig")
        capitulos: dict[int, dict[int, str]] = {}
        capitulo = 0
        # Quebra por marcadores de capítulo/versículo mantendo o texto.
        for trecho in re.split(r"(?=\\[cv]\s)", bruto):
            m = re.match(r"\\c\s+(\d+)", trecho)
            if m:
                capitulo = int(m.group(1))
                capitulos.setdefault(capitulo, {})
                continue
            m = re.match(r"\\v\s+(\d+)(?:-(\d+))?\s*(.*)", trecho, flags=re.S)
            if m and capitulo:
                inicio = int(m.group(1))
                texto = limpar(m.group(3))
                if texto:
                    capitulos[capitulo][inicio] = texto
        lista = []
        for numero in sorted(capitulos):
            versiculos = capitulos[numero]
            maior = max(versiculos, default=0)
            lista.append([versiculos.get(v, "") for v in range(1, maior + 1)])
        livros.append(
            {"codigo": codigo, "nome": nome, "abrev": abrev, "capitulos": lista}
        )
        print(codigo, nome, len(lista), "capítulos")
    return {
        "traducao": "Bíblia Portuguesa Mundial",
        "fonte": "eBible.org (porbrbsl), domínio público, rascunho em revisão",
        "livros": livros,
    }


if __name__ == "__main__":
    pasta = pathlib.Path(sys.argv[1])
    dados = converter(pasta)
    destino = pathlib.Path(__file__).parent.parent / "assets/biblia/bpm.json.gz"
    destino.parent.mkdir(parents=True, exist_ok=True)
    bruto = json.dumps(dados, ensure_ascii=False, separators=(",", ":")).encode()
    destino.write_bytes(gzip.compress(bruto, compresslevel=9))
    print(destino, len(bruto), "->", destino.stat().st_size)
