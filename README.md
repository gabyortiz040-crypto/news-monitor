# 📰 News Monitor - Sistema de Monitoreo de Noticias con IA

Sistema automatizado de monitoreo y filtrado inteligente de noticias usando **n8n + AI**.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![n8n](https://img.shields.io/badge/n8n-automation-orange)](https://n8n.io)

---

## ⚡ Instalación Rápida

```bash
# 1. Ir al directorio del proyecto
cd /config/workspace/news-monitor

# 2. Copiar y configurar variables de entorno
cp .env.example .env
nano .env  # Edita con tus credenciales

# 3. Ejecutar setup
chmod +x scripts/setup.sh
./scripts/setup.sh

# 4. Desplegar en n8n
chmod +x scripts/deploy-to-n8n.sh
./scripts/deploy-to-n8n.sh
```

**⏱️ Tiempo total: ~5 minutos**

---

## 📁 Estructura del Proyecto

```
news-monitor/
├── workflows/
│   └── workflow-noticias-guerra.json   # Workflow de monitoreo
├── docs/
│   └── DOCUMENTACION-WORKFLOW-NOTICIAS.md  # Documentación técnica
├── scripts/
│   ├── setup.sh                        # Setup automático
│   └── deploy-to-n8n.sh               # Deployment a n8n
├── .env.example                        # Template de configuración
└── README.md                           # Este archivo
```

---

## ✨ Features

### 🔍 Monitoreo Inteligente
- **Ejecución Automática:** Cada hora, 24/7
- **Múltiples Fuentes:** NewsAPI con 50+ fuentes
- **Filtrado por IA:** OpenAI/Claude/Gemini filtran relevancia
- **Multiidioma:** Español e Inglés

### 🎯 Filtrado Avanzado
- **Palabras Clave:** guerra, conflict, Ukraine, Gaza, military
- **Análisis de Relevancia:** Solo noticias importantes
- **Deduplicación:** Evita noticias repetidas
- **Clasificación:** Por urgencia y impacto

### 📱 Notificaciones
- **Telegram:** Alertas instantáneas
- **Formato Rico:** Título, descripción, fuente, link
- **Personalizable:** Configura tus keywords

---

## 🏗️ Arquitectura

```
┌────────────────────────────────────────┐
│      NEWS MONITOR WORKFLOW             │
└────────────────────────────────────────┘

    ⏰ Schedule Trigger (Cada Hora)
           ↓
    🌐 NewsAPI Fetch (50 artículos)
           ↓
    🤖 AI Filter (OpenAI/Claude/Gemini)
           ↓
    📊 Relevance Score > 7
           ↓
    📱 Telegram Notification
```

---

## 📊 Ejemplo de Notificación

```
🚨 NOTICIA RELEVANTE 🚨

📰 Título:
"Escalation in Gaza conflict reaches critical point"

📝 Descripción:
International observers report significant developments
in the ongoing conflict, with calls for immediate
diplomatic intervention.

🔗 Fuente: BBC News
🕒 Publicado: Hace 15 minutos

📎 Leer más: [link]

⭐ Relevancia: 8.5/10
```

---

## 🔧 Configuración

### Requisitos

- n8n >= 1.0.0
- Node.js >= 18.0.0

### Credenciales Necesarias

1. **n8n API** - Para deployment
2. **NewsAPI Key** - Fuente de noticias (gratuito: 100 req/día)
3. **OpenAI/Claude/Gemini** - Filtrado con IA
4. **Telegram Bot Token** - Notificaciones

Ver [.env.example](.env.example) para configuración completa.

### Obtener NewsAPI Key (Gratis)

1. Visita [newsapi.org](https://newsapi.org/)
2. Regístrate con tu email
3. Copia tu API key
4. Pégala en `.env`

### Crear Bot de Telegram

1. Habla con [@BotFather](https://t.me/botfather) en Telegram
2. Usa `/newbot` y sigue las instrucciones
3. Copia el token
4. Obtén tu Chat ID: habla con [@userinfobot](https://t.me/userinfobot)
5. Configura en `.env`

---

## ⚙️ Personalización

### Cambiar Keywords de Búsqueda

Edita el workflow y modifica la query de NewsAPI:

```json
{
  "q": "(tus palabras clave) AND (latest OR breaking)"
}
```

### Ajustar Frecuencia

Modifica el Schedule Trigger en el workflow:
- Cada hora: `hoursInterval: 1`
- Cada 30 min: `minutesInterval: 30`
- Cada día: `daysInterval: 1`

### Cambiar Idiomas

En parámetros de NewsAPI:
```json
{
  "language": "es,en,fr"  // Español, Inglés, Francés
}
```

---

## 📚 Documentación

- [DOCUMENTACION-WORKFLOW-NOTICIAS.md](docs/DOCUMENTACION-WORKFLOW-NOTICIAS.md) - Documentación técnica completa

---

## 🔗 Proyectos Relacionados

- [n8n-mcp](../n8n-mcp/) - Servidor MCP para n8n
- [n8n-skills](../n8n-skills/) - Skills de Claude para n8n

---

## 📝 License

MIT License - Ver LICENSE para detalles

---

**¿Listo para monitorear noticias inteligentemente?** 📰
