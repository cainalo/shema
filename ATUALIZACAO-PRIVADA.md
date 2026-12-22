# Atualização com o repositório privado — rota e transição

Decisão do Cainã (2026-12-22): as fichas embutidas vão no código,
o repositório `cainalo/shema` fica **privado** e o APK vai só para a
família e poucas pessoas. Sem token no APK: qualquer segredo
embutido no app é extraível por quem baixar.

## O que quebra ao privatizar (sem esta rota)

Só `lib/update.dart` dependia do GitHub público:

1. `api.github.com/repos/cainalo/shema/releases/latest` → 404 sem auth.
2. `browser_download_url` do `Shema.apk` → exige auth.
3. `raw.githubusercontent.com/.../NOVIDADES.md` e
   `.../assets/novidades_b64/*.b64` (print da prévia) → 404.

CI/release dentro do repo privado continuam funcionando com o
`GITHUB_TOKEN` do Actions (minutos de Actions passam a contar na
cota da conta; conferir o plano antes).

## A rota privada

O backend que já existe (Shemá IA no Lovable,
`shema-song-sheet-scribe.lovable.app`) vira o intermediário:

```
Dabar ──sessão Supabase (login único)──▶ backend ──token GitHub (segredo do servidor)──▶ repo privado
```

- **Nenhum token no APK.** O app manda só a sessão da pessoa
  (`Authorization: Bearer <jwt>`), como já faz na reconstrução.
  A chave publishable do Supabase é pública por desenho.
- O token do GitHub mora **só** como segredo do backend:
  fine-grained, só o repo `cainalo/shema`, só leitura
  (Contents: read-only + Metadata). Nada de escrita.
- Quem tem conta no Dabar (família) baixa atualização; quem não
  tem, não. Primeira instalação continua sendo o APK entregue
  pelo Cainã; depois do login único, as próximas vêm sozinhas.

### Endpoints no backend (a publicar no shem-ia)

Todos exigem sessão válida: validar o JWT em
`GET {SUPABASE_URL}/auth/v1/user` com `apikey` publishable +
`Authorization: Bearer <jwt>`; sem usuário → 401.

1. `GET /api/public/atualizacao`
   - Busca `GET /repos/cainalo/shema/releases/latest` com o token.
   - Se o corpo não tiver `Shema-Novidades:`, busca `NOVIDADES.md`
     pela API de contents e junta (o raw público morre ao privatizar).
   - Responde `{ "versao": "2.27.0+53", "corpo": "<corpo da release>" }`
     (versão extraída de `Shema-Version:`; sem marcador → 502).
   - Cache de ~5 min no servidor para não bater na API a cada abertura.
2. `GET /api/public/atualizacao/apk`
   - Acha o asset `Shema.apk` da release mais recente e pede
     `GET /repos/cainalo/shema/releases/assets/{id}` com
     `Accept: application/octet-stream` e redirect manual.
   - Responde **302** para a URL assinada de curta duração que o
     GitHub devolve — o APK de ~170 MB não passa pelo backend,
     e o app já segue redirect com progresso.
3. `GET /api/public/atualizacao/print?nome=<arquivo>.b64`
   - Valida `nome` (só `[a-z0-9._-]+\.b64`, sem caminho) e devolve
     `assets/novidades_b64/<nome>` pela API de contents (raw).
   - É só o print da prévia na versão antiga; a nova já embute.

O lado do app já está pronto e testado (`lib/update.dart`,
`lib/ficha_ia.dart`, `test/atualizacao_privada_test.dart`):
rota privada primeiro, reserva pública depois; a sessão só é
mandada para a origem do backend, nunca para URL pública.

## Ordem da transição (não inverter)

1. Criar o token fine-grained read-only e guardar **só** como
   segredo do backend Shemá IA no Lovable.
2. Publicar os 3 endpoints no backend, repo ainda público.
   Testar manifesto, download (302 → APK) e print com uma sessão real.
3. Enviar a versão do Dabar com esta rota (privada primeiro,
   reserva pública) **ainda com o repo público** e atualizar
   Cainã + família para ela. A rota privada já responde aqui:
   é a prova de que funciona antes de fechar a porta.
4. Só então privatizar `cainalo/shema`.
5. Conferir: abertura do app acha a release pela rota privada,
   baixa e instala; tour/novidades aparecem.
6. Versões anteriores à transição perdem a atualização automática
   (a reserva pública dá 404) — quem ficar nelas recebe o APK
   manualmente uma vez. A reserva pública pode sair do código
   numa versão futura; mantê-la não vaza nada.

## Ressalvas honestas

- Sem sessão salva (primeira instalação ou sessão recusada), a
  rota privada não responde e, depois de privatizar, não há
  reserva: a pessoa entra uma vez (login único) e a próxima
  abertura já confere. A checagem nunca trava a abertura.
- Quem tem o APK continua podendo extrair as fichas embutidas —
  privatizar o repo fecha o código e a distribuição, não o
  conteúdo do binário entregue. É o combinado: família e poucas
  pessoas, como emprestar a ficha física.
- O backend vira ponto único da atualização: se o Lovable cair,
  o app abre normal e confere de novo na próxima abertura.
