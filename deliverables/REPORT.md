# REPORT - Webflix

## Problema resumido

El esquema base relacional de Webflix consolida el historial de consumo de manera global a nivel de cuenta (`user_id`) y contenido general (`content_id`). Esta abstracción enmascara el comportamiento real de los perfiles individuales de un hogar y carece de granularidad por episodios, lo que impide cruzar ágilmente la inactividad real de los usuarios con eventos de cobros fallidos para predecir y mitigar la tasa de cancelación (*Churn Rate*). Este cruce es indispensable, ya que un usuario con un pago fallido que mantiene una alta actividad tiene intenciones de conservar el servicio, mientras que aquel que combina un impago con semanas de inactividad familiar es un candidato crítico de abandono, al no poseer incentivos para reactivar su cuenta."

## Alcance elegido

* **Sí entra:** La optimización del módulo de consumo mediante la separación de visualizaciones por perfiles y capítulos/episodios secuenciales, enfocándose estrictamente en medir el vínculo entre la baja actividad (*Engagement*) familiar y el abandono financiero. Esto se logrará cruzando la suma de minutos reproducidos por todos los perfiles de una cuenta con el estado de sus últimos intentos de cobro, permitiendo identificar si la falta de uso es la causa real de que el usuario decida no pagar.
* **No entra por ahora:** Componentes avanzados de recomendación por Machine Learning, redes de distribución de contenido (CDN), perfiles de restricción infantil, pasarelas de publicidad y aplicaciones móviles completas.

## Entidades y relaciones

Para generar las métricas deseadas sin alterar la base financiera, contrastamos la estructura original del repositorio con el diseño propuesto:

### El Sistema "Antes" (Starter Kit)
En el diseño original, el flujo de datos es directo pero plano, lo que genera pérdida de métricas en cuentas compartidas:
* **`users_app` ➔ `subscriptions` ➔ `payments`**: El flujo financiero funciona bien (un usuario tiene una suscripción y genera pagos).
* **`users_app` ➔ `playback_events` ➔ `content_items`**: El flujo de reproducción es limitado. Si un usuario le da play a una serie, los minutos se le acumulan a la cuenta global del cliente, mezclando los gustos de toda la familia y perdiendo el rastro de qué capítulo específico se vio.

### El Sistema "Después" (Propuesta)
Introducemos un puente analítico mediante dos nuevas entidades para dar granularidad al consumo familiar e individual:
* **`users_app` ➔ (1:M) ➔ `profiles` (NUEVA)**: La cuenta principal se divide en perfiles independientes. Ahora el sistema sabe exactamente quién consume el contenido dentro del hogar.
* **`profiles` ➔ (1:M) ➔ `playback_events` (AJUSTADA)**: El historial de reproducción ya no apunta al usuario general que paga, sino al perfil específico que está frente a la pantalla.
* **`content_items` ➔ (1:M) ➔ `episodes` (NUEVA)**: El catálogo se desglosa. Las series ahora tienen capítulos individuales asociados.
* **`episodes` ➔ (1:M) ➔ `playback_events`**: El reproductor registra el capítulo exacto visto por el perfil, permitiendo medir la deserción o abandono a mitad de una temporada.

## Regla importante

**Inactividad Familiar y Suspensión por Impago:** Una cuenta se considera en "Abandono Crítico" si la suma de minutos vistos por todos sus perfiles es igual a cero en los últimos 30 días. Además, si un cobro falla, la cuenta no se cancela de inmediato: se dan 3 días de gracia y luego pasa automáticamente a estado `'paused'`. Esto bloquea el acceso al streaming para que no consuman gratis, pero mantiene intacto su historial para facilitar que se reactiven cuando paguen.

## Consulta relevante

**Identificación de Cuentas Familiares en Riesgo Crítico (Inactividad + Impago):** Una consulta diseñada para cruzar simultáneamente las tablas de usuarios (`users_app`), pagos (`payments`) e historial ajustado de reproducciones (`playback_events`). Su objetivo es aislar las cuentas de aquellos clientes que cumplen con dos condiciones alarmantes en paralelo:
1. Tienen un registro de cobro con estado `'failed'` (fallido) en los últimos **3 días**.
2. La sumatoria total de minutos reproducidos entre **todos los perfiles** vinculados a su cuenta familiar es menor a 15 minutos en las últimas 3 semanas.

Esta consulta aporta coherencia al modelo, ya que permite al negocio detectar la combinación exacta de señales que anticipa el *churn* real.

## Decisión técnica o duda

**Decisión técnica tomada:** Crear un **índice compuesto** en la tabla de reproducciones que agrupe las columnas de tiempo (`played_at`) y perfil (`profile_id`). Como registrar datos detallados por cada episodio y perfil va a multiplicar masivamente el tamaño de la tabla, esta decisión es crucial para evitar la saturación del sistema.

El índice funciona como el "índice de un libro", permitiendo que las consultas que buscan la inactividad familiar encuentren la información en milisegundos, evitando que el servidor se vuelva lento o se trabe al procesar los pagos y el uso diario de la app.
