FROM docker.io/n8nio/n8n:latest

# Respeita a porta dinamica do Render (PORT, padrao 10000), mantem tini como PID 1
# via /docker-entrypoint.sh e limita heap seguro em 512 MB RAM
ENV N8N_LISTEN_ADDRESS=0.0.0.0 \
    N8N_PORT=10000 \
    N8N_PROXY_HOPS=1 \
    N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=true \
    NODE_OPTIONS="--max-old-space-size=384" \
    GENERIC_TIMEZONE="America/Sao_Paulo" \
    TZ="America/Sao_Paulo" \
    EXECUTIONS_DATA_PRUNE=true \
    EXECUTIONS_DATA_MAX_AGE=72 \
    N8N_DIAGNOSTICS_ENABLED=false \
    N8N_METRICS=false

EXPOSE 10000

ENTRYPOINT ["tini", "--", "sh", "-c", "export N8N_PORT=${PORT:-10000}; exec /docker-entrypoint.sh"]
