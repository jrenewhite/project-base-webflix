# Proyecto Base - Webflix

Starter kit local para el caso **Webflix** del proyecto final de **Sistemas Avanzados de Bases de Datos**.

## Empresa

Webflix es una plataforma ficticia que necesita analizar reproducciones, suscripciones y pagos para entender retención y riesgo de cancelación.

## Qué incluye este starter kit

- entorno reproducible con PostgreSQL, workspace y Adminer
- documentos de contexto y alcance
- schema base incompleto
- seed pequeño y CSVs de muestra
- guía de checkpoint y deliverables

## Qué no incluye

No incluye recomendador final, app completa, dashboard final ni defensa resuelta.

## Cómo levantar el entorno

1. Abre Docker Desktop.
2. Abre este repo en VS Code.
3. Ejecuta `Dev Containers: Reopen in Container`.
4. Abre una terminal dentro del devcontainer.
5. Corre:

```bash
connection-info
check
```

## Cómo cargar schema y seed

El entorno inicial carga schema y seed al arrancar desde cero.

Para reconstruirlo:

```bash
./scripts/session.sh reset
```

Para volver a aplicar solo el seed:

```bash
./scripts/session.sh seed
```

## Qué sigue abierto

Faltan decisiones del alumno sobre:

- alcance final entre reproducciones, pagos y retención
- catálogos o relaciones a ampliar
- consultas prioritarias
- reglas más fuertes de suscripción
- una decisión técnica defendible
