# n8n-MCP na Nuvem (`czlonkowski/n8n-mcp`) + Templates para 3 IDEs

Guia complementar para conectar o servidor open-source **n8n-MCP** (`https://github.com/czlonkowski/n8n-mcp`, licença MIT) à sua instância **n8n** hospedada no Render Free + Neon Postgres, mantendo custo R$ 0,00 e sem rodar servidores pesados locais.

> **Importante**: o `render.yaml` da raiz continua exclusivo da instância **n8n**. O template do **n8n-MCP** fica separado em `render.n8n-mcp.yaml` para nunca quebrar o Blueprint principal.

## 1. Pré-requisitos na Instância n8n (Após o Deploy no Render)

1. Acesse a URL pública da sua instância n8n (ex.: `https://n8n-cerebro-cloud.onrender.com`) e conclua o cadastro do administrador.
2. Gere a chave da Public API em **Settings > API > Create API Key** e guarde o valor em local seguro (`N8N_API_KEY`).
3. *(Opcional, para recursos extras em n8n 2.12+ / 3.x)*: em **Settings > Instance-level MCP**, habilite o MCP nativo e copie o token (`N8N_MCP_ACCESS_TOKEN`) para liberar `n8n_manage_agents`, `n8n_explore_node_resources` e testes com dados fixados (`pinned`).

## 2. Como Subir o `n8n-mcp` 100% na Nuvem (Modo HTTP)

### Opção A (Recomendada, sob demanda): Render Free com Imagem Oficial

1. No painel do Render, clique em **New > Web Service > Deploy an existing image from a registry**.
2. Informe a imagem oficial: `ghcr.io/czlonkowski/n8n-mcp:latest`.
3. Escolha o plano **Free**, região **Oregon** e **Health Check Path**: `/health`.
4. Configure as variáveis exatamente como em `render.n8n-mcp.yaml`:
   - `MCP_MODE=http`
   - `HOST=0.0.0.0`
   - `TRUST_PROXY=1`
   - `NODE_ENV=production`
   - `LOG_LEVEL=info`
   - `NODE_OPTIONS=--max-old-space-size=384`
   - `AUTH_TOKEN=<token-aleatorio-32-bytes-base64>` (no Blueprint é gerado com `generateValue: true`)
   - `WEBHOOK_SECURITY_MODE=strict`
   - `AUTH_RATE_LIMIT_WINDOW=900000`
   - `AUTH_RATE_LIMIT_MAX=20`
   - `N8N_MCP_TELEMETRY_DISABLED=true`
   - `N8N_API_URL=https://<sua-instancia-n8n>.onrender.com`
   - `N8N_API_KEY=<sua-chave-api-do-n8n>`
   - `N8N_MCP_ACCESS_TOKEN=<opcional-token-mcp-nativo-do-n8n>`
5. Após o deploy ficar verde, valide o endpoint de saúde e o endpoint MCP:
   - Saúde: `GET https://<seu-n8n-mcp>.onrender.com/health`
   - MCP Streamable HTTP: `https://<seu-n8n-mcp>.onrender.com/mcp` (header `Authorization: Bearer <AUTH_TOKEN>`)

> O Render injeta a variável `PORT` automaticamente (padrão `10000`) e o container oficial `ghcr.io/czlonkowski/n8n-mcp:latest` respeita `PORT` nativamente.

### Opção B (Zero Infra): Serviço Hospedado Oficial

Se preferir economizar horas do Render Free, o autor mantém o plano gratuito em `https://dashboard.n8n-mcp.com` (100 chamadas de ferramenta/dia, múltiplas instâncias, chave n8n armazenada criptografada).

## 3. Templates Prontos para os 3 IDEs (Sem Segredos no Git)

Substitua `<SEU_N8N_MCP_URL>` (ex.: `https://n8n-mcp-cerebro-cloud.onrender.com/mcp`) e `<SEU_AUTH_TOKEN>` apenas nos arquivos locais do seu computador. Nunca versione tokens reais.

### 3.1 Antigravity (`C:\Users\<USUARIO>\.gemini\antigravity\mcp_config.json`)

**Modo Remoto HTTP (100% nuvem, via `mcp-remote`):**

```json
{
  "mcpServers": {
    "n8n-mcp": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-remote",
        "https://<SEU_N8N_MCP_URL>/mcp",
        "--header",
        "Authorization: Bearer <SEU_AUTH_TOKEN>"
      ]
    }
  }
}
```

**Alternativa HTTP nativa (quando o cliente suportar `serverUrl` direto):**

```json
{
  "mcpServers": {
    "n8n-mcp": {
      "serverUrl": "https://<SEU_N8N_MCP_URL>/mcp",
      "headers": {
        "Authorization": "Bearer <SEU_AUTH_TOKEN>"
      }
    }
  }
}
```

### 3.2 Claude Code CLI

**Conexão remota HTTP (recomendada, sem processo local permanente):**

```powershell
claude mcp add --transport http n8n-mcp https://<SEU_N8N_MCP_URL>/mcp `
  --header "Authorization: Bearer <SEU_AUTH_TOKEN>"
```

**Alternativa por projeto (`.mcp.json`, nunca commitar o token):**

```json
{
  "mcpServers": {
    "n8n-mcp": {
      "type": "http",
      "url": "https://<SEU_N8N_MCP_URL>/mcp",
      "headers": {
        "Authorization": "Bearer <SEU_AUTH_TOKEN>"
      }
    }
  }
}
```

### 3.3 Cursor IDE (`.cursor/mcp.json`)

```json
{
  "mcpServers": {
    "n8n-mcp": {
      "url": "https://<SEU_N8N_MCP_URL>/mcp",
      "headers": {
        "Authorization": "Bearer <SEU_AUTH_TOKEN>"
      }
    }
  }
}
```

## 4. Modo Somente Leitura (Governança em Produção)

Para auditoria segura sem risco de modificar workflows críticos, adicione estas variáveis no serviço `n8n-mcp` junto com uma API Key read-only no n8n:

```env
DISABLED_TOOLS=n8n_create_workflow,n8n_update_full_workflow,n8n_update_partial_workflow,n8n_delete_workflow,n8n_autofix_workflow,n8n_deploy_template,n8n_test_workflow,n8n_manage_credentials,n8n_manage_datatable
DISABLED_TOOL_OPERATIONS=n8n_executions:delete;n8n_test_workflow:auto,trigger,pinned,direct,expose;n8n_evaluations:run,cancel;n8n_manage_folders:create,rename,move,delete;n8n_manage_variables:create,update,delete;n8n_workflow_versions:delete,rollback,prune,expose;n8n_manage_agents:create,mutate,call,publish,unpublish,revert,delete,archive,update_integration;n8n_manage_datatable:createTable,updateTable,deleteTable,insertRows,updateRows,upsertRows,deleteRows,addColumn,deleteColumn,renameColumn
```

## 5. Ferramentas Disponíveis (29 no Total)

- **7 Core (base embutida de 4.104 nodes e 2.352 templates)**: `tools_documentation`, `search_nodes`, `get_node`, `validate_node`, `validate_workflow`, `search_templates`, `get_template`.
- **22 de Gestão (com `N8N_API_URL` + `N8N_API_KEY`)**: `n8n_create_workflow`, `n8n_get_workflow`, `n8n_update_full_workflow`, `n8n_update_partial_workflow`, `n8n_delete_workflow`, `n8n_list_workflows`, `n8n_validate_workflow`, `n8n_autofix_workflow`, `n8n_workflow_versions`, `n8n_deploy_template`, `n8n_explore_node_resources`, `n8n_test_workflow`, `n8n_executions`, `n8n_evaluations`, `n8n_manage_folders`, `n8n_manage_variables`, `n8n_manage_datatable`, `n8n_manage_credentials`, `n8n_audit_instance`, `n8n_manage_agents`, `n8n_health_check`, `n8n_list_catalog`.
