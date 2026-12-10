# Plano de Implementação — Consentimento estrito e exclusão de conta pelo próprio usuário

> **Status:** ⏸️ AGUARDANDO APROVAÇÃO. Nenhum código de backend foi alterado.
> **Branch alvo:** `feat/account-deletion-and-strict-consent` (a partir de `develop` atualizada, só após aprovação)
> **Escopo:** backend (IAM) + `frontend/mobile-app` + `frontend/web-app` (tela de exclusão) + docs.
> **Origem:** itens 1 e 3 da análise de conformidade (LGPD Art. 11 e exigências Apple/Google). O item 2 (app mobile enviar `termsAccepted`) já foi entregue.
> **Docs a ler antes de implementar:** PRD, DOMAIN_MODEL (§IAM, §Consumidor, §Pedidos), API_CONTRACTS (`/iam/register`, `/admin/users/:id`), DATABASE, ARCHITECTURE, FRONTEND_STRATEGY.

## 1. Objetivo

1. **Consentimento estrito (A):** o backend só cria conta se `termsAccepted === true`. Hoje só recusa `false`; ausente é aceito e o servidor presume o aceite.
2. **Exclusão de conta pelo próprio usuário (B):** o usuário autenticado exclui a própria conta dentro do app, sem depender de admin. É exigência da Apple (diretriz 5.1.1(v)) e do Google Play (exclusão no app + link web), além do direito de eliminação da LGPD (Art. 18, VI).

**Não-objetivos:** alterar o `AllergenEngine`; mudar emissão/expiração do JWT; renomear o papel `CELIACO` (plano separado, se desejado); exclusão de contas `PARCEIRO`/`ADMIN` pelo app (fora do escopo do mobile, que atende só consumidor).

## 2. Pontos que exigem aprovação explícita (AGENTS.md)

| # | Ponto | Por que é restrito | Proposta |
|:--|:--|:--|:--|
| 1 | Endurecer `/iam/register` (A) | Mecanismo de autenticação + contrato público | Rejeitar `400` quando `termsAccepted !== true` e documentar o campo |
| 2 | Novo endpoint `DELETE /iam/me` (B) | Autenticação/sessão + contrato público | Exige senha atual; revoga o JWT (reusa o fluxo de logout) |
| 3 | Migration nova (B) | Banco | Colunas de anonimização/auditoria, replicada em `connection.ts` com `executeSafeDdl` |
| 4 | Política de retenção de pedidos/pagamentos (B) | Regra de negócio + obrigação fiscal | Ver §4 — **decisão sua** |
| 5 | Impacto em clientes antigos (A) | Quebra de contrato | Ver §3.2 |

Nenhuma dependência nova.

## 3. Parte A — Consentimento estrito

### 3.1 Mudanças
- `RegisterUserController`: trocar a checagem por `termsAccepted !== true` → `400` com a mensagem já existente.
- `RegisterUserUseCase`: mesma regra no domínio/aplicação (a regra fica fora do controller). `termsAccepted?: boolean` no DTO vira obrigatório.
- Docs: `POST /iam/register` em `API_CONTRACTS.md` passa a listar `termsAccepted` (obrigatório, `true`) e o erro `400`.
- Testes (TDD): ausente → 400; `false` → 400; `true` → 201 gravando `terms_accepted_at` e `terms_version`.

### 3.2 Risco: clientes que não enviam o campo
O app mobile (já corrigido) envia. **Verificar antes de ligar a regra:** web-app, seeds em `harness/scripts/`, testes de integração e smoke (`scripts/agent-verify.mjs`) que registram usuário sem o campo. Se houver, ajustá-los no mesmo PR. App mobile em produção com versão antiga **não envia** o campo e passaria a receber `400`: ligar a regra só depois de a versão nova do app estar publicada, ou aceitar o corte.

### 3.3 Versão dos termos
Hoje `terms_version` é fixo em `'1.0'` no use case. Fora de escopo mudar isso agora; fica registrado como melhoria (aceitar versão enviada pelo cliente e validar contra a versão vigente).

## 4. Parte B — Exclusão da própria conta

### 4.1 Achado que muda o desenho
`DELETE /admin/users/:id` faz exclusão física e depende de `ON DELETE CASCADE`. Mas `orders.consumer_id` (migration 025) e as contas/pagamentos do consumidor (026) referenciam `users(id)` **sem** `ON DELETE`. Para quem já fez pedido, o delete físico **falha por violação de FK** (e, se forçado, destruiria registro financeiro que costuma ter retenção legal).

### 4.2 Proposta (a confirmar): anonimizar quando houver histórico financeiro
| Situação do usuário | Comportamento |
|:--|:--|
| Sem pedidos/pagamentos | Exclusão física (cascata já existente) |
| Com pedidos/pagamentos | **Anonimização:** remove e-mail, nome, hash de senha, perfil alimentar, favoritos, avaliações e denúncias; mantém só o vínculo mínimo dos pedidos/pagamentos (sem PII) pelo prazo legal; conta marcada como excluída e e-mail liberado para novo cadastro |

**Decisão necessária (4):** confirmar a anonimização e o prazo de retenção de dados financeiros (a validar com quem cuida da conformidade/contábil). Alternativa: bloquear a exclusão enquanto houver pedido em andamento (`CREATED`…`PREPARING`) e orientar o usuário.

### 4.3 Backend
- `DeleteOwnAccountUseCase` (camada `application/iam`), regras de decisão no `domain` (ex.: `User.canBeHardDeleted(hasFinancialHistory)`); controller só orquestra.
- `DELETE /iam/me` 🔒 (usuário autenticado). Body: `{ "password": "..." }` (reautenticação). Respostas: `204`; `400` sem senha; `401` senha incorreta/sem token; `409` se houver pedido em andamento.
- Papéis: apenas `CELIACO` por este endpoint. `ADMIN` e `PARCEIRO` retornam `403` (admin único/parceiro com estabelecimento exigem fluxo próprio).
- Revogar o JWT atual (mesmo mecanismo do `LogoutUserUseCase`). Nunca vazar hash/JWT na resposta.
- Auditoria: registrar a exclusão sem PII (id anonimizado + timestamp).
- Migration `0NN_add_account_deletion_fields.sql` (idempotente, `IF NOT EXISTS`, sem `NOT NULL` sem `DEFAULT`) + replicação em `connection.ts` com `executeSafeDdl` + registro no `docker-compose.yml`. Documentar em `DATABASE.md`.
- Testes: unit (use case: sem histórico, com histórico, pedido em andamento, senha errada, papel não permitido) e integração (rota, token revogado depois).

### 4.4 Mobile (`frontend/mobile-app`)
- Em `features/profile` (ou `account`): item "Excluir minha conta" na área de conta.
- Tela de confirmação com: o que será apagado, o que é mantido por obrigação legal (se aplicável), campo de senha e botão destrutivo com confirmação extra.
- Sucesso → limpa a sessão local e volta ao login com aviso. Erros inline (padrão do login/cadastro), incluindo 503 com a mensagem padrão.
- Testes de widget para o fluxo e para cada erro.

### 4.5 Web (`frontend/web-app`)
- Mesmo fluxo na área do consumidor. **Também necessário para o Google Play:** URL pública na web para solicitar a exclusão (pode ser a própria página após login, mais instruções públicas por e-mail/formulário). Definir com você qual caminho.

## 5. Fora do código (checklist de loja, para o responsável pelo produto)
- App Store Connect: URL da política de privacidade e respostas de "App Privacy" (dados de saúde).
- Google Play Console: formulário "Data safety", política de privacidade e URL de exclusão de conta.
- Revisão jurídica do texto de consentimento e da política (menores de idade, base legal, retenção).

## 6. Entregáveis de documentação
- `API_CONTRACTS.md`: `termsAccepted` em `/iam/register`; novo `DELETE /iam/me`.
- `DOMAIN_MODEL.md`: regra de exclusão/anonimização e retenção (o "porquê").
- `DATABASE.md`: colunas novas.
- `docs/features/`: feature de conta/exclusão (modelo `food-profile.md`); link na tabela do `README.md`; entrada no `CHANGELOG.md`.
- `walkthrough.md` atualizado.

## 7. Ordem de execução (TDD, pequenos passos)
1. Aprovação deste plano e das decisões 1–5.
2. Branch `feat/account-deletion-and-strict-consent` a partir de `develop`.
3. **A:** testes → ajuste backend → corrigir clientes/seeds/smoke que não enviam o campo → docs.
4. **B backend:** testes de domínio → use case → controller/rota → migration + `connection.ts` → docs.
5. **B clientes:** mobile (testes → tela) e web.
6. `node scripts/agent-verify.mjs` 100% verde; teste de navegação no web; você testa o mobile (conforme combinado).
7. PR para `develop`; revisão humana antes do aceite.

## 8. Riscos
| Risco | Mitigação |
|:--|:--|
| App antigo sem `termsAccepted` quebra no cadastro | Ligar a regra A após publicar o app novo, ou aceitar o corte conscientemente |
| Exclusão apaga dados com retenção legal | Anonimização + prazo validado (decisão 4) |
| Exclusão acidental | Reautenticação por senha + confirmação em duas etapas |
| Boot da VPS quebrar por migration | Replicar em `connection.ts` com `executeSafeDdl`, sem `NOT NULL` sem `DEFAULT`; manter `/health` |
