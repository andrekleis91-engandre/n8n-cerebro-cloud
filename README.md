# n8n na Nuvem (Render Free + Neon Postgres + MCP Cérebro)

Deploy 100% gratuito e persistente do **n8n** na nuvem, sem rodar processos locais no computador e já preparado para se conectar autenticado ao **MCP do Cérebro** (`https://cerebro-mcp.andrekleis91.workers.dev/mcp`).

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/andrekleis91-engandre/n8n-cerebro-cloud)

## Por que esta arquitetura funciona no Free Tier

- **Render Free (512 MB RAM, 750h/mês)**: executa o container oficial `n8nio/n8n:latest` preservando `tini` como PID 1 via `/docker-entrypoint.sh`, com heap limitado (`NODE_OPTIONS=--max-old-space-size=384`), poda automática de execuções (`EXECUTIONS_DATA_PRUNE=true`, 72h), `N8N_PROXY_HOPS=1`, porta dinâmica (`${PORT:-10000}`) e health check nativo em `/healthz`.
- **Neon Postgres Always Free**: persiste usuários, credenciais criptografadas e workflows fora do disco efêmero do Render (nunca use o Postgres gratuito do Render, que expira). Use o **endpoint direto do Neon (sem `-pooler`)** e um database dedicado (`n8n`) para evitar colisões de tabela com `neondb` e garantir migrações TypeORM limpas sob TLS (`DB_POSTGRESDB_SSL_ENABLED=true`).
- **Segurança**: `N8N_ENCRYPTION_KEY` é gerada automaticamente pelo Render (`generateValue: true`). Nenhum segredo fica gravado neste repositório.

## Passo a Passo do Deploy em 1 Clique

1. No painel do **Neon**, crie um database dedicado chamado `n8n` (ou informe outro banco exclusivo) e copie o **host direto** (sem `-pooler`, ex.: `ep-seu-endpoint.sa-east-1.aws.neon.tech`).
2. Clique no botão **Deploy to Render** acima (ou acesse `https://render.com/deploy?repo=https://github.com/andrekleis91-engandre/n8n-cerebro-cloud`).
3. Na tela de variáveis do Blueprint no Render, preencha:
   - `DB_POSTGRESDB_HOST` (host direto do Neon)
   - `DB_POSTGRESDB_DATABASE` (`n8n`, padrão do Blueprint)
   - `DB_POSTGRESDB_USER` e `DB_POSTGRESDB_PASSWORD`
4. Após o primeiro deploy gerar a URL pública (`https://n8n-cerebro-cloud.onrender.com`), atualize no Render:
   - `WEBHOOK_URL=https://<sua-url>.onrender.com/`
   - `N8N_EDITOR_BASE_URL=https://<sua-url>.onrender.com/`
5. Abra a URL pública, crie sua conta de administrador do n8n e importe `workflows/cerebro-mcp-bridge.json`.
6. No nó **Chamar Cerebro MCP**, crie uma credencial **HTTP Header Auth** no cofre do n8n:
   - **Name**: `Authorization`
   - **Value**: `Bearer <SEU_CEREBRO_TOKEN>`
7. Clique em **Test workflow** (usa `Teste Manual (Resumo)` e termina de forma limpa sem erro no nó de webhook) ou envie um `POST` ao webhook `/webhook/cerebro-mcp` com `{"tool": "lembrar", "arguments": {"query": "psicologia", "limite": 3}}`.

## Estratégia contra Hibernação (15 minutos do Render Free)

O plano gratuito do Render hiberna serviços após 15 minutos sem tráfego HTTP.

1. **Camada 1 (GitHub Actions incluído)**: vá em **Settings > Secrets and variables > Actions > Variables** neste repositório e crie `N8N_HEALTH_URL` com valor `https://<sua-url>.onrender.com/healthz`. O workflow `.github/workflows/keep-alive.yml` faz ping periódico a cada 10 minutos.
2. **Camada 2 Recomendada (Ping exato sem jitter)**: como o cron do GitHub Actions pode atrasar em horários de pico, cadastre `https://<sua-url>.onrender.com/healthz` no **cron-job.org** ou **UptimeRobot Free** com intervalo de 5 a 10 minutos para manter webhooks sempre responsivos.

## Catálogo de Workflows Prontos

Consulte no Cérebro a fonte `fonte-catalogo-n8n-workflows-zie619` (15 categorias e 181 integrações do repositório `Zie619/n8n-workflows`) para importar apenas os fluxos JSON necessários sob demanda.

## Operação por Agentes IA com `czlonkowski/n8n-mcp`

Para permitir que Antigravity, Claude Code e Cursor criem, depurem, validem e testem workflows diretamente nesta instância n8n (4.104 nodes e 2.352 templates), consulte:
- Guia completo + templates MCP para os 3 IDEs: [`docs/n8n-mcp-cloud.md`](docs/n8n-mcp-cloud.md)
- Template Render Free complementar (imagem oficial `ghcr.io/czlonkowski/n8n-mcp:latest` em `MCP_MODE=http`, separado de `render.yaml`): [`render.n8n-mcp.yaml`](render.n8n-mcp.yaml)
