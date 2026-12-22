#!/usr/bin/env python3
"""Controle do martirológio do Dabar: conta santos/dias cobertos
a partir de lib/santos_base.dart e lista os dias ainda vazios.
Uso: python3 tool/martirologio_controle.py [--escrever]
--escrever regenera MARTIROLOGIO.md."""
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
base = (RAIZ / "lib/santos_base.dart").read_text()
completos = (RAIZ / "lib/santos_completos.dart").read_text()

entradas = re.findall(r"SantoInfo\(\s*'([^']+)',\s*'([^']+)',\s*'([^']+)'", base)
datas = [d for _, d, _ in entradas if d != "movel"]
por_dia = defaultdict(list)
for nome, data, _ in entradas:
    if data != "movel":
        por_dia[data].append(nome)
dias_mes = {1: 31, 2: 29, 3: 31, 4: 30, 5: 31, 6: 30, 7: 31,
            8: 31, 9: 30, 10: 31, 11: 30, 12: 31}
faltantes = {
    m: [d for d in range(1, dias_mes[m] + 1) if f"{m}-{d}" not in por_dia]
    for m in range(1, 13)
}
com_historia = len(re.findall(r"historia: \[", completos))
com_imagem = len(re.findall(r"imagem: 'assets/santos/", completos))
resumo = (
    f"santos={len(entradas)} dias_cobertos={len(por_dia)}/366 "
    f"moveis={sum(1 for _, d, _ in entradas if d == 'movel')} "
    f"frase={base.count('frase:')} padroeiro={base.count('padroeiro:')} "
    f"tipo={base.count('tipo:')} historia_completa={com_historia} "
    f"imagem={com_imagem}"
)
print(resumo)
for m in range(1, 13):
    print(f"mes {m}: cobertos {dias_mes[m]-len(faltantes[m])}/{dias_mes[m]} "
          f"faltam {faltantes[m]}")

if "--escrever" in sys.argv:
    linhas = [
        "# Martirológio do Dabar — controle",
        "",
        "Pedido de Cainã (2026-12-22): martirológio completo, com",
        "história completa e imagem de cada santo. O Martirológio",
        "Romano tem milhares de santos/beatos; o caminho é por levas",
        "na rotina diária das 07:00, sem copiar texto protegido:",
        "fatos/histórias com palavras próprias, frase só com fonte,",
        "imagem pintura clássica real verificada (domínio público,",
        "sem marca d'água) ou gerada das características pesquisadas.",
        "",
        f"Estado: {resumo}",
        "",
        "## Prioridade das próximas levas",
        "1. Dias ainda vazios, na ordem do calendário a partir do dia",
        "   seguinte (ninguém fica sem santo no seu dia).",
        "2. Segundo/terceiro santo dos dias já cobertos (martirológio",
        "   tem vários por dia; a página já troca entre eles).",
        "3. Completar páginas: história, oração, atributos, imagem.",
        "",
        "## Dias faltantes por mês",
    ]
    nomes = ["", "janeiro", "fevereiro", "março", "abril", "maio",
             "junho", "julho", "agosto", "setembro", "outubro",
             "novembro", "dezembro"]
    for m in range(1, 13):
        faltam = ", ".join(str(d) for d in faltantes[m]) or "nenhum"
        linhas.append(f"- {nomes[m]}: faltam {faltam}")
    linhas += [
        "",
        "Regenerar: `python3 tool/martirologio_controle.py --escrever`",
        "depois de cada leva, junto da contagem no COLABORACAO.md.",
    ]
    (RAIZ / "MARTIROLOGIO.md").write_text("\n".join(linhas) + "\n")
    print("MARTIROLOGIO.md regenerado")
