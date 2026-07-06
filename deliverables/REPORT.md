# REPORT - Webflix

## Problema resumido

El esquema base relacional de Webflix consolida el historial de consumo de manera global a nivel de cuenta (`user_id`) y contenido general (`content_id`). Esta abstracción enmascara el comportamiento real de los perfiles individuales de un hogar y carece de granularidad por episodios. Como consecuencia directa, el negocio no puede analizar perfiles, capítulos ni señales de abandono con la precisión requerida. Específicamente, impide cruzar ágilmente la inactividad real de los usuarios con eventos de cobros fallidos para predecir y mitigar la tasa de cancelación (*Churn Rate*). Este cruce es indispensable: un usuario con un pago fallido que mantiene una alta actividad familiar tiene intenciones de conservar el servicio, mientras que aquel que combina un impago con semanas de inactividad familiar es un candidato crítico de abandono al no poseer incentivos para reactivar su cuenta.

## Alcance elegido

**Sí entra:** 
* **Perfiles independientes (`profiles`)** — Separación de visualizaciones por miembro del hogar dentro de una misma cuenta para limpiar el historial analítico.
* **Desglose de Series (`episodes`)** — Inclusión de capítulos específicos de forma secuencial para medir interrupciones de contenido.
* **Historial de Reproducción Ajustado (`playback_events`)** — Registro a nivel perfil + episodio para medir de forma estricta el vínculo entre la baja actividad (Engagement) familiar y el abandono financiero.
* **Módulo de Suscripciones y Pagos (`subscriptions`, `payments`)** — Captura de estados de cobro e intentos fallidos recientes para contrastar contra la inactividad.

**No entra por ahora:** 
* Componentes avanzados de recomendación automatizada por Machine Learning.
* Redes de distribución de contenido (CDN) y optimización de infraestructura de streaming.
* Perfiles de restricción infantil, control parental o pasarelas de publicidad.
* Aplicaciones móviles completas y desarrollo de interfaz frontend (UI/UX).

## Entidades y relaciones

El proyecto se construye sobre el schema base del repositorio (`users_app`, `subscriptions`, `payments`, `content_items`, `playback_events`), al cual se le agregaron dos tablas adicionales como decisiones técnicas de diseño: `profiles` y `episodes`, modificando la granularidad de la tabla central de eventos.

### Entidades (nombres reales en la base de datos):
* `users_app` (Cuenta global del usuario / suscriptor principal)
* `subscriptions` (Membresía o contrato de suscripción asociado a la cuenta)
* `plans` (Catálogo de planes de precios y características de la plataforma)
* `payments` (Intentos de cobro, transacciones y estados de pago)
* `profiles` (Perfiles individuales del hogar)
* `content_items` (Películas o Series generales del catálogo)
* `episodes` (Capítulos específicos de las series)
* `playback_events` (Historial detallado de reproducciones)

### Relaciones del Modelo:

| Entidad 1 | Entidad 2 | Cardinalidad | Justificación |
| :--- | :--- | :---: | :--- |
| `users_app` | `profiles` | **1 : N** | Una cuenta principal se divide en perfiles independientes. El sistema ahora sabe exactamente quién consume dentro del hogar. |
| `profiles` | `playback_events` | **1 : N** | El historial de reproducción ya no apunta al usuario general que paga, sino al perfil específico frente a la pantalla. |
| `content_items` | `episodes` | **1 : N** | El catálogo se desglosa. Las series ahora tienen capítulos individuales asociados para medir deserción interna. |
| `episodes` | `playback_events` | **1 : N** | El reproductor registra el capítulo exacto visto por el perfil, permitiendo medir abandonos a mitad de temporada. |
| `users_app` | `subscriptions` | **1 : N** | Una cuenta mantiene el histórico de sus estados de suscripción (active, paused, cancelled). |
| `subscriptions` | `payments` | **1 : N** | Una suscripción genera múltiples intentos de cobro en el tiempo (failed, success, refunded). |

## Reglas de Negocio

1. **Límite de Perfiles por Cuenta:** Una cuenta de usuario (`users_app`) puede tener como máximo 5 perfiles (`profiles`) asociados para controlar el uso compartido.
2. **Estado de Suspensión por Impago:** Si un pago pasa a estado `'failed'`, la suscripción cambia a `'paused'` tras un periodo de gracia de 3 días, bloqueando el acceso al streaming sin borrar el historial para facilitar la reactivación.
3. **Criterio de Inactividad Familiar (Engagement):** Una cuenta se considera en estado de "Inactividad Familiar" si la sumatoria de minutos vistos (`watched_minutes`) por todos sus perfiles vinculados es igual a cero en los últimos 30 días.
4. **Granularidad por Tipo de Contenido:** Un evento en `playback_events` solo puede registrar un `episode_id` si el `content_id` asociado corresponde a un tipo `'series'`. Si es de tipo `'movie'`, el campo `episode_id` debe ser forzosamente `NULL`.
5. **Consistencia Financiera:** No se puede registrar ningún intento de cobro en la tabla `payments` que no haga referencia a una clave válida y existente dentro de la tabla `subscriptions`.

## Consulta relevante

Todas las consultas fueron estructuradas y diseñadas para validar las señales de abandono técnico y comportamiento de consumo dentro del entorno de Webflix.

### Consulta 1 - Cuentas Familiares en Riesgo Crítico (Inactividad + Impago):
*Busca aislar las cuentas con cobros fallidos recientes cuyos perfiles sumados reflejen señales de abandono real (menos de 15 minutos de reproducción en las últimas 3 semanas).*

```sql
SELECT 
    u.user_id, 
    u.full_name,
    p.payment_status,
    COALESCE(SUM(pe.watched_minutes), 0) AS minutos_totales_3_semanas
FROM users_app u
JOIN subscriptions s ON u.user_id = s.user_id
JOIN payments p ON s.subscription_id = p.subscription_id
LEFT JOIN profiles prof ON u.user_id = prof.user_id
LEFT JOIN playback_events pe ON prof.profile_id = pe.profile_id 
    AND pe.played_at >= NOW() - INTERVAL '21 days'
WHERE p.payment_status = 'failed'
  AND p.paid_at >= NOW() - INTERVAL '3 days'
GROUP BY u.user_id, u.full_name, p.payment_status
HAVING COALESCE(SUM(pe.watched_minutes), 0) < 15;
```

Identifica con precisión a los usuarios estancados en el embudo (ej. Cuentas con fallos de tarjeta que ya perdieron el interés en la app), permitiendo al negocio segmentar estrategias de retención financiera.

### Consulta 2 - Tasa de Interrupción y Deserción por Episodio (Churn de Contenido):
*Identifica qué capítulos específicos de las series acumulan caídas drásticas de audiencia, ayudando a detectar en qué punto los perfiles abandonan la temporada.*

```sql
SELECT 
    c.title AS serie,
    e.season_number,
    e.episode_number,
    e.title AS episodio,
    COUNT(DISTINCT pe.profile_id) AS reproducciones_totales
FROM episodes e
JOIN content_items c ON e.content_id = c.content_id
LEFT JOIN playback_events pe ON e.episode_id = pe.episode_id
GROUP BY c.title, e.season_number, e.episode_number, e.title
ORDER BY c.title, e.season_number, e.episode_number ASC;
```

## Decisión técnica o duda

El esquema base del repositorio asume un consumo directo desde la cuenta general hacia el contenido global, lo que contamina las métricas. Para solucionar esto y cumplir con el enfoque analítico requerido, se tomaron las siguientes decisiones de diseño:

### Decisión 1 — Separación de Perfil y Episodio como Entidades Propias
* **Justificación:** El modelo original mezclaba los minutos globales por cuenta. La normalización separando las tablas `profiles` y `episodes` evita la contaminación de datos analíticos. Mezclar hábitos de visualización de diferentes miembros del hogar imposibilita analizar el engagement real y las preferencias de uso. Al estructurar la reproducción a nivel de perfil + episodio, cada registro es atómico y limpio.

### Decisión 2 — Creación de un Índice Compuesto en `playback_events`
* **Justificación:** Se determinó añadir un índice compuesto que agrupe las columnas `(played_at, profile_id)`. Como registrar datos detallados por cada episodio y perfil multiplicará masivamente el tamaño de la tabla, esta decisión es crucial para evitar la saturación del sistema, permitiendo que las consultas que buscan la inactividad familiar encuentren la información en milisegundos en lugar de segundos.

### Ambas extensiones técnicas se implementaron de la siguiente manera:
* El modelo ahora permite trazar de forma fluida el consumo individual:  
  `sales` ➔ `payments` ➔ `subscriptions` ➔ `users_app` ➔ `profiles` ➔ `playback_events` ➔ `episodes` ➔ `content_items`

### Tradeoff aceptado y riesgo:
* **Complejidad vs. Precisión:** El modelo incrementa la complejidad de las consultas (requiere más operaciones `JOIN`) y asume un riesgo de volumen: la tabla `playback_events` experimentará ráfagas masivas de escrituras concurrentes cuando miles de usuarios sincronicen sus minutos vistos en tiempo real. 

### Duda o riesgo abierto:
* **Escalabilidad de Almacenamiento:** Mi duda actual es si una base de datos relacional estándar soportará esta carga analítica a largo plazo debido al volumen masivo de registros por segundo en las horas pico de streaming, o si eventualmente necesitaremos migrar la tabla `playback_events` hacia una solución NoSQL o un Data Lakehouse.

### Limitación reconocida y mejora futura
El modelo actual es estático respecto a los estados de la membresía; solo registra el estado actual en `subscriptions` pero no una línea de tiempo histórica de cuándo mutó (ej. de activa a pausada). Como mejora futura, se planea incorporar una tabla de auditoría de estados de suscripción para mapear con precisión matemática el ciclo de vida del suscriptor.