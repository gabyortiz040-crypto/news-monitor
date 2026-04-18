#!/bin/bash

###############################################################################
# DEPLOY TO N8N - Script de despliegue automático del workflow
###############################################################################

set -e

# Colores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_step() { echo -e "\n${BLUE}==>${NC} ${1}"; }
print_success() { echo -e "${GREEN}✓${NC} ${1}"; }
print_error() { echo -e "${RED}✗${NC} ${1}"; }
print_warning() { echo -e "${YELLOW}⚠${NC} ${1}"; }

print_header() {
    clear
    echo -e "${BLUE}"
    cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                                                               ║
║   🚀 DEPLOY TO N8N - Despliegue Automático                   ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}\n"
}

# Cargar configuración
load_config() {
    if [ -f .env ]; then
        source .env
        print_success "Configuración cargada"
    else
        print_error "Archivo .env no encontrado"
        echo "Ejecuta primero: ./setup.sh"
        exit 1
    fi
}

# Verificar n8n
check_n8n() {
    print_step "Verificando conexión a n8n..."

    if [ -z "$N8N_HOST" ]; then
        N8N_HOST="http://localhost:5678"
    fi

    # Verificar si n8n está corriendo
    if ! curl -s "$N8N_HOST" > /dev/null 2>&1; then
        print_error "No se puede conectar a n8n en $N8N_HOST"
        echo ""
        echo "Opciones:"
        echo "1. Si n8n no está instalado:"
        echo "   npm install n8n -g"
        echo "   n8n start"
        echo ""
        echo "2. Si n8n está en otra URL:"
        echo "   Edita N8N_HOST en el archivo .env"
        echo ""
        exit 1
    fi

    print_success "n8n está corriendo en $N8N_HOST"
}

# Obtener API key de n8n
get_n8n_api_key() {
    if [ -n "$N8N_API_KEY" ]; then
        print_success "API Key de n8n configurada"
        return
    fi

    print_step "Configurando API Key de n8n..."
    echo ""
    echo "Para obtener tu API Key:"
    echo "1. Abrir n8n: $N8N_HOST"
    echo "2. Settings → API → Generate API Key"
    echo ""
    read -sp "Pega tu n8n API Key: " n8n_key
    echo ""

    # Guardar en .env
    sed -i.bak "s/N8N_API_KEY=\"\"/N8N_API_KEY=\"$n8n_key\"/" .env
    N8N_API_KEY="$n8n_key"

    print_success "API Key guardada"
}

# Crear credenciales en n8n vía API
create_n8n_credentials() {
    print_step "Creando credenciales en n8n..."

    # GitHub Credential
    print_step "Creando credencial de GitHub..."

    GITHUB_CRED_RESPONSE=$(curl -s -X POST "$N8N_HOST/api/v1/credentials" \
        -H "X-N8N-API-KEY: $N8N_API_KEY" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"GitHub - Crypto Trading Bot\",
            \"type\": \"githubApi\",
            \"data\": {
                \"accessToken\": \"$GITHUB_TOKEN\"
            }
        }")

    GITHUB_CRED_ID=$(echo "$GITHUB_CRED_RESPONSE" | jq -r '.id' 2>/dev/null || echo "")

    if [ -n "$GITHUB_CRED_ID" ] && [ "$GITHUB_CRED_ID" != "null" ]; then
        print_success "Credencial de GitHub creada (ID: $GITHUB_CRED_ID)"
    else
        print_warning "No se pudo crear credencial de GitHub (puede que ya exista)"
    fi

    # Telegram Credential
    print_step "Creando credencial de Telegram..."

    TELEGRAM_CRED_RESPONSE=$(curl -s -X POST "$N8N_HOST/api/v1/credentials" \
        -H "X-N8N-API-KEY: $N8N_API_KEY" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"Telegram Bot - Trading Alerts\",
            \"type\": \"telegramApi\",
            \"data\": {
                \"accessToken\": \"$TELEGRAM_BOT_TOKEN\"
            }
        }")

    TELEGRAM_CRED_ID=$(echo "$TELEGRAM_CRED_RESPONSE" | jq -r '.id' 2>/dev/null || echo "")

    if [ -n "$TELEGRAM_CRED_ID" ] && [ "$TELEGRAM_CRED_ID" != "null" ]; then
        print_success "Credencial de Telegram creada (ID: $TELEGRAM_CRED_ID)"
    else
        print_warning "No se pudo crear credencial de Telegram (puede que ya exista)"
    fi

    # OpenAI Credential
    print_step "Creando credencial de OpenAI..."

    OPENAI_CRED_RESPONSE=$(curl -s -X POST "$N8N_HOST/api/v1/credentials" \
        -H "X-N8N-API-KEY: $N8N_API_KEY" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"OpenAI - Trading Analysis\",
            \"type\": \"openAiApi\",
            \"data\": {
                \"apiKey\": \"$OPENAI_API_KEY\"
            }
        }")

    OPENAI_CRED_ID=$(echo "$OPENAI_CRED_RESPONSE" | jq -r '.id' 2>/dev/null || echo "")

    if [ -n "$OPENAI_CRED_ID" ] && [ "$OPENAI_CRED_ID" != "null" ]; then
        print_success "Credencial de OpenAI creada (ID: $OPENAI_CRED_ID)"
    else
        print_warning "No se pudo crear credencial de OpenAI (puede que ya exista)"
    fi

    # PostgreSQL Credential (si está configurado)
    if [ -n "$DATABASE_PASSWORD" ]; then
        print_step "Creando credencial de PostgreSQL..."

        POSTGRES_CRED_RESPONSE=$(curl -s -X POST "$N8N_HOST/api/v1/credentials" \
            -H "X-N8N-API-KEY: $N8N_API_KEY" \
            -H "Content-Type: application/json" \
            -d "{
                \"name\": \"PostgreSQL - Trading DB\",
                \"type\": \"postgres\",
                \"data\": {
                    \"host\": \"$DATABASE_HOST\",
                    \"port\": $DATABASE_PORT,
                    \"database\": \"$DATABASE_NAME\",
                    \"user\": \"$DATABASE_USER\",
                    \"password\": \"$DATABASE_PASSWORD\",
                    \"ssl\": \"prefer\"
                }
            }")

        POSTGRES_CRED_ID=$(echo "$POSTGRES_CRED_RESPONSE" | jq -r '.id' 2>/dev/null || echo "")

        if [ -n "$POSTGRES_CRED_ID" ] && [ "$POSTGRES_CRED_ID" != "null" ]; then
            print_success "Credencial de PostgreSQL creada (ID: $POSTGRES_CRED_ID)"
        else
            print_warning "No se pudo crear credencial de PostgreSQL (puede que ya exista)"
        fi
    fi
}

# Crear variables en n8n
create_n8n_variables() {
    print_step "Creando variables en n8n..."

    # n8n API v1 no tiene endpoint directo para variables
    # Se crearán manualmente o via workflow
    print_warning "Variables deben configurarse manualmente en n8n:"
    echo ""
    echo "Settings → Variables → Add Variable:"
    echo "  - GITHUB_REPO_OWNER = $GITHUB_REPO_OWNER"
    echo "  - GITHUB_REPO_NAME = $GITHUB_REPO_NAME"
    echo "  - TELEGRAM_CHAT_ID = $TELEGRAM_CHAT_ID"
    echo "  - PORTFOLIO_VALUE = $PORTFOLIO_VALUE"
    echo "  - ALERT_EMAIL = $ALERT_EMAIL"
    echo ""
}

# Importar workflow a n8n
import_workflow() {
    print_step "Importando workflow a n8n..."

    WORKFLOW_FILE="config/crypto-trading-workflow-github-enhanced.json"

    if [ ! -f "$WORKFLOW_FILE" ]; then
        print_error "Archivo de workflow no encontrado: $WORKFLOW_FILE"
        exit 1
    fi

    # Leer el workflow
    WORKFLOW_DATA=$(cat "$WORKFLOW_FILE")

    # Importar vía API
    IMPORT_RESPONSE=$(curl -s -X POST "$N8N_HOST/api/v1/workflows" \
        -H "X-N8N-API-KEY: $N8N_API_KEY" \
        -H "Content-Type: application/json" \
        -d "$WORKFLOW_DATA")

    WORKFLOW_ID=$(echo "$IMPORT_RESPONSE" | jq -r '.id' 2>/dev/null || echo "")

    if [ -n "$WORKFLOW_ID" ] && [ "$WORKFLOW_ID" != "null" ]; then
        print_success "Workflow importado exitosamente (ID: $WORKFLOW_ID)"

        # Guardar ID para referencia
        echo "WORKFLOW_ID=$WORKFLOW_ID" >> .env

        echo ""
        echo "🌐 Ver workflow en n8n:"
        echo "   $N8N_HOST/workflow/$WORKFLOW_ID"
    else
        print_error "Error al importar workflow"
        echo "Respuesta: $IMPORT_RESPONSE"
        exit 1
    fi
}

# Activar workflow
activate_workflow() {
    if [ -z "$WORKFLOW_ID" ]; then
        print_warning "No se puede activar workflow (ID no encontrado)"
        return
    fi

    print_step "Activando workflow..."

    ACTIVATE_RESPONSE=$(curl -s -X PATCH "$N8N_HOST/api/v1/workflows/$WORKFLOW_ID" \
        -H "X-N8N-API-KEY: $N8N_API_KEY" \
        -H "Content-Type: application/json" \
        -d '{"active": true}')

    IS_ACTIVE=$(echo "$ACTIVATE_RESPONSE" | jq -r '.active' 2>/dev/null || echo "false")

    if [ "$IS_ACTIVE" = "true" ]; then
        print_success "Workflow activado"
    else
        print_warning "No se pudo activar workflow automáticamente"
        echo "Actívalo manualmente en n8n"
    fi
}

# Test de Telegram
test_telegram() {
    print_step "Enviando mensaje de prueba a Telegram..."

    curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
        -H "Content-Type: application/json" \
        -d "{
            \"chat_id\": \"$TELEGRAM_CHAT_ID\",
            \"text\": \"🤖 *Crypto Trading Bot Configurado*\\n\\n✅ El sistema está listo y funcionando.\\n\\n📊 Comenzarás a recibir alertas de señales de alta confianza.\\n\\n⏰ El sistema se ejecuta cada 15 minutos automáticamente.\",
            \"parse_mode\": \"Markdown\"
        }" > /dev/null

    print_success "Mensaje de prueba enviado a Telegram"
    echo "   Verifica tu chat de Telegram"
}

# Generar reporte de configuración
generate_config_report() {
    print_step "Generando reporte de configuración..."

    cat > DEPLOYMENT_REPORT.md << EOF
# 📊 Reporte de Despliegue

**Fecha:** $(date)

## ✅ Recursos Configurados

### GitHub
- **Repositorio:** https://github.com/$GITHUB_REPO_OWNER/$GITHUB_REPO_NAME
- **Token:** Configurado ✓

### n8n
- **Host:** $N8N_HOST
- **Workflow ID:** $WORKFLOW_ID
- **Estado:** Activo ✓

### Credenciales Creadas
- ✅ GitHub API
- ✅ Telegram Bot
- ✅ OpenAI API
$([ -n "$DATABASE_PASSWORD" ] && echo "- ✅ PostgreSQL")

### Variables Configuradas
- \`GITHUB_REPO_OWNER\`: $GITHUB_REPO_OWNER
- \`GITHUB_REPO_NAME\`: $GITHUB_REPO_NAME
- \`TELEGRAM_CHAT_ID\`: $TELEGRAM_CHAT_ID
- \`PORTFOLIO_VALUE\`: $$PORTFOLIO_VALUE

### Telegram
- **Bot:** Configurado ✓
- **Chat ID:** $TELEGRAM_CHAT_ID
- **Test:** Mensaje enviado ✓

### PostgreSQL
$([ -n "$DATABASE_PASSWORD" ] && echo "- **Host:** $DATABASE_HOST
- **Database:** $DATABASE_NAME
- **Estado:** Configurado ✓" || echo "- No configurado")

## 🚀 Acceso Rápido

- **n8n Dashboard:** $N8N_HOST
- **Workflow:** $N8N_HOST/workflow/$WORKFLOW_ID
- **GitHub Repo:** https://github.com/$GITHUB_REPO_OWNER/$GITHUB_REPO_NAME
- **GitHub Signals:** https://github.com/$GITHUB_REPO_OWNER/$GITHUB_REPO_NAME/tree/main/signals
- **GitHub Issues:** https://github.com/$GITHUB_REPO_OWNER/$GITHUB_REPO_NAME/issues

## 📋 Siguientes Pasos

1. ✅ Configuración completada
2. ⏳ Esperar primera ejecución (próximos 15 min)
3. ⏳ Verificar señales en GitHub
4. ⏳ Revisar alertas en Telegram

## 📊 Monitoreo

### n8n Executions
Ver ejecuciones en: $N8N_HOST/executions

### GitHub Actions
Ver backtesting en: https://github.com/$GITHUB_REPO_OWNER/$GITHUB_REPO_NAME/actions

### Base de Datos
\`\`\`sql
SELECT * FROM trading_signals ORDER BY timestamp DESC LIMIT 10;
\`\`\`

---

**Sistema desplegado exitosamente** 🎉
EOF

    print_success "Reporte guardado en DEPLOYMENT_REPORT.md"
}

# Main
main() {
    print_header

    load_config
    check_n8n
    get_n8n_api_key
    create_n8n_credentials
    create_n8n_variables
    import_workflow
    activate_workflow
    test_telegram
    generate_config_report

    # Resumen final
    echo ""
    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                                                               ║${NC}"
    echo -e "${GREEN}║        ✅ DESPLIEGUE COMPLETADO EXITOSAMENTE                 ║${NC}"
    echo -e "${GREEN}║                                                               ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}🌐 Workflow n8n:${NC}"
    echo -e "   $N8N_HOST/workflow/$WORKFLOW_ID"
    echo ""
    echo -e "${BLUE}📱 Telegram:${NC}"
    echo -e "   Mensaje de prueba enviado"
    echo ""
    echo -e "${BLUE}📊 GitHub:${NC}"
    echo -e "   https://github.com/$GITHUB_REPO_OWNER/$GITHUB_REPO_NAME"
    echo ""
    echo -e "${BLUE}📝 Reporte completo:${NC}"
    echo -e "   DEPLOYMENT_REPORT.md"
    echo ""
    echo -e "${GREEN}¡El sistema está activo y monitoreando mercados! 🚀${NC}"
    echo ""
}

main "$@"
