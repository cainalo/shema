# Martirológio do Dabar — controle

Pedido de Cainã (2026-12-22): martirológio completo, com
história completa e imagem de cada santo. O Martirológio
Romano tem milhares de santos/beatos; o caminho é por levas
na rotina diária das 07:00, sem copiar texto protegido:
fatos/histórias com palavras próprias, frase só com fonte,
imagem pintura clássica real verificada (domínio público,
sem marca d'água) ou gerada das características pesquisadas.

Estado: santos=161 dias_cobertos=157/366 moveis=3 frase=25 padroeiro=26 tipo=40 historia_completa=6 imagem=4

## Prioridade das próximas levas
1. Dias ainda vazios, na ordem do calendário a partir do dia
   seguinte (ninguém fica sem santo no seu dia).
2. Segundo/terceiro santo dos dias já cobertos (martirológio
   tem vários por dia; a página já troca entre eles).
3. Completar páginas: história, oração, atributos, imagem.

## Dias faltantes por mês
- janeiro: faltam nenhum
- fevereiro: faltam 16, 18, 24, 29
- março: faltam 1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 20, 21, 22, 23, 24, 26, 27, 28, 29, 30, 31
- abril: faltam 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 24, 26, 27, 28, 30
- maio: faltam 4, 5, 6, 7, 8, 9, 10, 11, 12, 15, 16, 17, 18, 19, 20, 21, 23, 24, 25, 27, 28, 29, 30
- junho: faltam 2, 4, 6, 7, 8, 10, 12, 14, 15, 16, 17, 18, 19, 20, 22, 23, 25, 26, 27, 29, 30
- julho: faltam 1, 2, 4, 5, 7, 8, 10, 12, 13, 18, 19, 20, 21, 24, 27, 28, 30
- agosto: faltam 2, 3, 5, 7, 9, 12, 15, 16, 17, 18, 19, 21, 22, 25, 26, 29, 30, 31
- setembro: faltam 1, 2, 4, 6, 7, 9, 10, 11, 12, 13, 16, 17, 18, 19, 20, 22, 24, 25, 26, 28
- outubro: faltam 6, 8, 9, 10, 11, 13, 14, 16, 20, 21, 23, 24, 26, 27, 29, 30, 31
- novembro: faltam 3, 4, 5, 6, 7, 8, 10, 12, 13, 14, 15, 16, 17, 18, 20, 23, 25, 26, 27, 28, 29
- dezembro: faltam 1, 2, 4, 5, 9, 10, 11, 15, 16, 17, 18, 20, 22, 24

Regenerar: `python3 tool/martirologio_controle.py --escrever`
depois de cada leva, junto da contagem no COLABORACAO.md.

## Perfil social — o que a rotina diária preenche por santo

Ao completar um santo, além de história/oração/atributos/
imagem, preencher em lib/santos_completos.dart: `arroba`
fictício e reverente (ex. @francisco.deassis), `bio` curta e
fiel (frase só com fonte), `localAnos`, `destaques` (stories
de situações reais, telas curtas com ano/local quando
conhecido) e `posts` (momentos datados do feed). Nada
inventado: sem fato/frase verificada, o destaque/post não
entra; sem pintura boa e segura, o perfil usa monograma.
