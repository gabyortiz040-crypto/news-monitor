# 📰 Workflow: Noticias de Guerra con Filtro IA (Cada Hora)

## 🎯 Descripción

Automatización en n8n que se ejecuta **cada hora** para:
1. Buscar noticias sobre conflictos bélicos y guerras
2. Filtrar con IA para identificar las más relevantes
3. Enviar notificaciones con las top 10 noticias priorizadas

## 🏗️ Arquitectura del Workflow

**Patrón utilizado:** Scheduled Task (Tarea Programada)

### Flujo de Datos:

```
Schedule (cada hora)
    ↓
Obtener Noticias (NewsAPI)
    ↓
Extraer Artículos
    ↓
Filtrar con IA (OpenAI) → Evaluar relevancia 1-10
    ↓
Procesar Evaluación
    ↓
Filtrar Relevantes (≥6/10)
    ↓
    ├─→ [HAY NOTICIAS] → Agrupar → Formatear → Notificar
    └─→ [NO HAY] → Mensaje "Sin noticias" → Notificar
```

## 📋 Nodos del Workflow

### 1. **Ejecutar Cada Hora** (Schedule Trigger)
- **Tipo:** `n8n-nodes-base.scheduleTrigger`
- **Configuración:** Cada 1 hora
- **Función:** Inicia el workflow automáticamente cada hora

### 2. **Obtener Noticias de Guerra** (HTTP Request)
- **Tipo:** `n8n-nodes-base.httpRequest`
- **API:** NewsAPI (https://newsapi.org)
- **Búsqueda:**
  - Keywords: war, guerra, conflict, Ukraine, Gaza, military + latest/breaking/urgent
  - Idiomas: Español e Inglés
  - Últimas: 1 hora
  - Cantidad: 50 artículos máximo
- **Requiere:** API Key de NewsAPI

### 3. **Extraer Artículos** (Code)
- **Tipo:** `n8n-nodes-base.code`
- **Función:** Convierte el array de artículos en items individuales
- **Output:** Un item por cada noticia encontrada

### 4. **Filtrar con IA** (OpenAI Chat Model)
- **Tipo:** `@n8n/n8n-nodes-langchain.lmChatOpenAi`
- **Modelo:** GPT-3.5/4
- **Temperatura:** 0.3 (más determinístico)
- **Función:** Evalúa cada noticia según:
  - **Alta Relevancia (9-10):** Escaladas mayores, víctimas masivas, decisiones políticas
  - **Media Relevancia (6-8):** Operaciones militares, declaraciones oficiales
  - **Baja Relevancia (1-5):** Opiniones, análisis sin datos nuevos
- **Output:** JSON con relevancia, categoría, razón y resumen
- **Requiere:** API Key de OpenAI

### 5. **Procesar Evaluación IA** (Code)
- **Tipo:** `n8n-nodes-base.code`
- **Función:** Parsea el JSON de la IA y combina con datos de la noticia
- **Maneja errores:** Si la IA no responde JSON válido, asigna relevancia media (5)

### 6. **Filtrar Relevantes (≥6)** (IF)
- **Tipo:** `n8n-nodes-base.if`
- **Condición:** `relevancia >= 6`
- **Resultado:**
  - ✅ True: Noticias relevantes → Continúa al reporte
  - ❌ False: Noticias poco relevantes → Descartadas

### 7. **Agrupar Noticias** (Aggregate)
- **Tipo:** `n8n-nodes-base.aggregate`
- **Función:** Agrupa todas las noticias filtradas en un solo item

### 8. **Formatear Mensaje** (Code)
- **Tipo:** `n8n-nodes-base.code`
- **Función:**
  - Ordena noticias por relevancia (mayor a menor)
  - Selecciona top 10
  - Genera estadísticas (total, por categoría)
  - Crea mensajes formateados para Slack y Email

### 9-11. **Canales de Notificación**

#### **Enviar a Slack**
- **Tipo:** `n8n-nodes-base.slack`
- **Canal:** #noticias-guerra (configurable)
- **Formato:** Markdown con emojis
- **Requiere:** Credenciales de Slack

#### **Enviar Email**
- **Tipo:** `n8n-nodes-base.emailSend`
- **Formato:** HTML responsive
- **Incluye:** Estadísticas, noticias ordenadas, enlaces
- **Requiere:** Credenciales SMTP

#### **Notificación Push** (Opcional)
- **Tipo:** `n8n-nodes-base.pushover`
- **Función:** Envía notificación al móvil
- **Requiere:** Cuenta de Pushover

### 12-13. **Manejo de "Sin Noticias"**
- **Función:** Si no hay noticias relevantes, envía un mensaje informativo
- **Evita:** Alarmas innecesarias

## 🔧 Configuración Necesaria

### 1. **NewsAPI (Obligatorio)**

**Obtener API Key:**
1. Ve a https://newsapi.org
2. Crea una cuenta gratuita
3. Copia tu API Key

**Configurar en n8n:**
1. Ve a **Credentials** → **New Credential**
2. Selecciona **HTTP Query Auth**
3. Nombre: `NewsAPI Credential`
4. Query Parameter Name: `apiKey`
5. Query Parameter Value: `TU_API_KEY_AQUI`

**Plan Gratuito:**
- ✅ 100 peticiones/día
- ✅ Noticias de hasta 1 mes
- ❌ No permite comercial

### 2. **OpenAI (Obligatorio)**

**Obtener API Key:**
1. Ve a https://platform.openai.com
2. Crea una cuenta
3. Ve a **API Keys** → **Create new secret key**
4. Copia la key (solo se muestra una vez)

**Configurar en n8n:**
1. Ve a **Credentials** → **New Credential**
2. Selecciona **OpenAI API**
3. Nombre: `OpenAI Credential`
4. API Key: `TU_API_KEY_AQUI`

**Costos estimados:**
- GPT-3.5-turbo: ~$0.002 por 1,000 tokens
- Evaluación de 50 noticias/hora: ~$0.10/día
- Mes completo (24h × 30): ~$3/mes

### 3. **Slack (Recomendado)**

**Configurar:**
1. Ve a https://api.slack.com/apps
2. Crea una nueva app
3. Activa **Incoming Webhooks** o **OAuth & Permissions**
4. Instala la app en tu workspace
5. Copia el token

**Configurar en n8n:**
1. Ve a **Credentials** → **New Credential**
2. Selecciona **Slack API**
3. Pega tu token OAuth
4. En el nodo, selecciona el canal deseado

### 4. **Email SMTP (Opcional)**

**Opciones:**
- Gmail (requiere app password)
- SendGrid
- Mailgun
- Servidor SMTP propio

**Configurar en n8n:**
1. Ve a **Credentials** → **New Credential**
2. Selecciona **SMTP**
3. Configura:
   - Host: smtp.gmail.com (o tu servidor)
   - Port: 587
   - Usuario: tu email
   - Contraseña: app password
   - Secure: TLS

### 5. **Pushover (Opcional)**

**Para notificaciones móviles:**
1. Descarga app Pushover ($5 one-time)
2. Crea cuenta en https://pushover.net
3. Obtén User Key y API Token
4. Configura credenciales en n8n

## 📥 Instalación del Workflow

### Opción 1: Importar JSON (Recomendado)

1. Abre n8n
2. Ve a **Workflows** → **Add Workflow**
3. Click en **⋮** (menú) → **Import from File**
4. Selecciona `workflow-noticias-guerra.json`
5. Click **Import**

### Opción 2: Crear desde cero

Sigue la estructura de nodos documentada arriba.

## ⚙️ Configuración Post-Importación

### 1. Configurar Credenciales

El workflow importado tendrá credenciales sin configurar. Debes:

1. **NewsAPI:**
   - Nodo: "Obtener Noticias de Guerra"
   - Credential: `newsapi_credential`
   - Acción: Crea o selecciona tu credencial de NewsAPI

2. **OpenAI:**
   - Nodo: "Filtrar con IA"
   - Credential: `openai_credential`
   - Acción: Crea o selecciona tu credencial de OpenAI

3. **Slack:**
   - Nodo: "Enviar a Slack"
   - Credential: `slack_credential`
   - Channel ID: Selecciona tu canal desde el dropdown
   - Acción: Crea o selecciona tu credencial de Slack

4. **Email:**
   - Nodo: "Enviar Email"
   - Credential: `smtp_credential`
   - From/To: Cambia los emails por los tuyos
   - Acción: Crea o selecciona tu credencial SMTP

5. **Pushover (Opcional):**
   - Nodo: "Notificación Push"
   - Puedes eliminarlo si no lo usas
   - O configurar credenciales de Pushover

### 2. Personalizar Configuración

**En el nodo "Obtener Noticias de Guerra":**
```javascript
// Personaliza keywords de búsqueda
q: "(war OR guerra OR conflict OR Ukraine OR Gaza OR military) AND (latest OR breaking)"

// Puedes agregar más términos específicos:
q: "(Russia Ukraine OR Israel Gaza OR Syria OR Yemen) AND breaking"

// Cambiar idioma
language: "es"  // Solo español
language: "en"  // Solo inglés
```

**En el nodo "Filtrar con IA":**
```javascript
// Ajustar umbral de relevancia
// Actualmente: >= 6/10
// Para más noticias: >= 5/10
// Para menos noticias: >= 7/10
```

**En el nodo "Ejecutar Cada Hora":**
```javascript
// Cambiar frecuencia
hoursInterval: 2  // Cada 2 horas
hoursInterval: 3  // Cada 3 horas

// O usar cron expression para horarios específicos
// Ejemplo: Solo de 8am a 8pm cada hora
// Ver: https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.scheduletrigger/
```

### 3. Probar el Workflow

**Antes de activar:**

1. Click en **Execute Workflow** (botón ▶️)
2. Espera que se complete
3. Revisa cada nodo:
   - ✅ Verde: Exitoso
   - ❌ Rojo: Error
4. Verifica las notificaciones (Slack/Email)

**Solución de problemas comunes:**

| Error | Solución |
|-------|----------|
| "Invalid API Key" (NewsAPI) | Verifica la API key en credenciales |
| "No items" en Extraer | NewsAPI no devolvió noticias, ajusta búsqueda |
| Error en IA | Verifica API key de OpenAI, revisa cuota |
| "Channel not found" (Slack) | Selecciona canal correcto desde dropdown |
| Email no llega | Verifica credenciales SMTP, revisa spam |

### 4. Activar el Workflow

1. Toggle en **Active** (esquina superior derecha)
2. El workflow se ejecutará automáticamente cada hora
3. Puedes ver ejecuciones en **Executions**

## 📊 Monitoreo y Mantenimiento

### Ver Ejecuciones

1. Ve a **Executions** en el menú lateral
2. Filtra por este workflow
3. Revisa ejecuciones exitosas y fallidas

### Métricas Importantes

**Monitorea:**
- Número de noticias analizadas por hora
- Porcentaje de alta relevancia
- Errores de API (NewsAPI o OpenAI)
- Tiempo de ejecución del workflow

### Costos Estimados (Mensual)

| Servicio | Costo |
|----------|-------|
| NewsAPI (gratuito) | $0 (hasta 100 req/día) |
| OpenAI (GPT-3.5) | ~$3-5/mes |
| Slack | $0 (gratis) |
| Email (Gmail) | $0 |
| Pushover | $5 one-time |
| **Total mensual** | **~$3-5** |

### Optimizaciones

**Para reducir costos de OpenAI:**

1. **Reducir frecuencia:**
   - Cada 2 horas en vez de cada 1
   - Solo en horario laboral (8am-8pm)

2. **Pre-filtrar noticias:**
   - Usar menos artículos (pageSize: 20 en vez de 50)
   - Filtrar por fuentes confiables

3. **Usar modelo más económico:**
   - GPT-3.5-turbo en vez de GPT-4
   - Reducir contexto enviado a IA

4. **Batch processing:**
   - Evaluar múltiples noticias en una sola llamada

## 🎨 Personalización Avanzada

### Cambiar Fuentes de Noticias

**Alternativas a NewsAPI:**

1. **RSS Feeds:**
   - Usar nodo RSS
   - Fuentes: BBC, Reuters, CNN
   ```
   Nodo: RSS Feed Read
   URL: https://feeds.bbci.co.uk/news/world/rss.xml
   ```

2. **Google News:**
   - Usar nodo HTTP Request con scraping
   - Más complejo pero gratuito

3. **APIs de medios:**
   - The Guardian API (gratuita)
   - NYTimes API (gratuita con límites)

### Agregar Más Canales

**Discord:**
```javascript
Nodo: Discord
Webhook URL: Tu webhook de Discord
Content: {{ $json.mensaje }}
```

**Telegram:**
```javascript
Nodo: Telegram
Chat ID: Tu chat ID
Message: {{ $json.mensaje }}
```

**WhatsApp (via Twilio):**
```javascript
Nodo: Twilio
From: whatsapp:+14155238886
To: whatsapp:+tu_numero
Body: {{ $json.mensaje }}
```

### Guardar en Base de Datos

**Agregar después de "Formatear Mensaje":**

```javascript
Nodo: Postgres/MySQL
Operation: Insert
Table: noticias_guerra
Columns:
  - fecha: {{ $now }}
  - total_analizadas: {{ $json.stats.total }}
  - alta_relevancia: {{ $json.stats.alta }}
  - noticias_json: {{ JSON.stringify($json.noticias) }}
```

### Crear Dashboard

**Usar los datos guardados:**

1. Conectar a Grafana/Metabase
2. Crear gráficos:
   - Noticias por hora
   - Tendencia de relevancia
   - Fuentes más frecuentes

## 🔍 Ejemplo de Salida

### Mensaje de Slack:

```
📰 *REPORTE HORARIO DE NOTICIAS DE GUERRA*
📅 12/04/2026, 14:00:00

📊 *Estadísticas:*
   • Total analizadas: 47
   • Alta relevancia: 3
   • Media relevancia: 8

🔥 *TOP 10 NOTICIAS MÁS RELEVANTES:*

🔴 *1. Escalada en conflicto: 50 víctimas reportadas*
   📊 Relevancia: 9/10
   📝 Ataque masivo reporta víctimas civiles en zona residencial
   🔗 https://newssite.com/article/123
   📰 Fuente: Reuters

🟡 *2. Declaración oficial sobre alto al fuego*
   📊 Relevancia: 8/10
   📝 Líderes mundiales anuncian negociaciones
   🔗 https://newssite.com/article/456
   📰 Fuente: BBC

...

---
💡 Automatizado por n8n + IA
```

## 🐛 Troubleshooting

### Problema: No recibo notificaciones

**Checklist:**
- [ ] ¿Workflow está activo? (toggle en ON)
- [ ] ¿Hay ejecuciones en la pestaña Executions?
- [ ] ¿Las ejecuciones son exitosas? (sin errores rojos)
- [ ] ¿Las credenciales están configuradas?
- [ ] ¿El canal de Slack existe?
- [ ] ¿El email SMTP es correcto?

### Problema: Muchas noticias irrelevantes

**Soluciones:**
1. Aumentar umbral de relevancia a 7 o 8
2. Mejorar el prompt de IA con más criterios
3. Filtrar por fuentes específicas en NewsAPI
4. Refinar keywords de búsqueda

### Problema: Muy pocas noticias

**Soluciones:**
1. Reducir umbral a 5
2. Ampliar keywords de búsqueda
3. Incluir más idiomas
4. Aumentar pageSize a 100

### Problema: Costos de OpenAI altos

**Soluciones:**
1. Reducir frecuencia del workflow
2. Usar GPT-3.5 en vez de GPT-4
3. Pre-filtrar con keywords antes de IA
4. Usar modelo local (Ollama + n8n)

## 📚 Recursos Adicionales

- **Documentación n8n:** https://docs.n8n.io
- **NewsAPI Docs:** https://newsapi.org/docs
- **OpenAI API:** https://platform.openai.com/docs
- **n8n Community:** https://community.n8n.io
- **Workflow Templates:** https://n8n.io/workflows

## 📝 Notas Finales

- **Privacidad:** Las noticias se procesan a través de OpenAI
- **Límites:** NewsAPI gratuito tiene 100 req/día
- **Idioma:** Prompts de IA en español para respuestas en español
- **Actualización:** Revisa periódicamente si las APIs cambian

## 🚀 Mejoras Futuras

**Ideas para expandir:**
- [ ] Análisis de sentimiento
- [ ] Detección de fake news
- [ ] Resúmenes con IA generativa
- [ ] Clasificación por regiones geográficas
- [ ] Alertas urgentes instantáneas (no cada hora)
- [ ] Dashboard web con histórico
- [ ] Comparación entre fuentes
- [ ] Traducción automática
- [ ] Audio-resumen con TTS

---

**Creado con:** n8n + Claude Code + IA

**Versión:** 1.0

**Fecha:** 12 de Abril, 2026
