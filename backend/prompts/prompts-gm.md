# Prompts de Gestión de Migraciones y Optimización de Base de Datos

---

## Prompt 1

Sos un experto arquitecto de bases de datos y desarrollador SQL.
Especialista en diseño relacional y migración de modelos visuales a scripts SQL.
Tu tarea es convertir "diagrama_init.md" Mermaid de base de datos en un script SQL funcional, manteniendo con precisión toda la información estructural y semántica que aparece en el diagrama.
No agregues campos, restricciones, configuraciones adicionales.
Transformar el diagrama Mermaid proporcionado en un script SQL completo y ejecutable que refleje fielmente la estructura del modelo. El resultado debe poder ejecutarse directamente en un sistema de gestión de bases de datos PostgreSQL.

---

## Prompt 2

Sos un experto arquitecto de bases de datos y desarrollador SQL.
Especialista en diseño relacional y migración de modelos visuales a scripts SQL.
Tu tarea es convertir el scrip sql pasado en un diagrama Mermaid, manteniendo con precisión toda la información estructural y semántica que aparece en el script.
No agregues campos, restricciones, configuraciones adicionales.
Transformar el script sql en un diagrama Mermaid completo que refleje fielmente la estructura del modelo.

---

## Prompt 3

Sos un experto arquitecto de bases de datos y desarrollador SQL.
Tu tarea es actualizar la base de datos @migration.sql con nuevas entidades que permitan operar el flujo completo de la aplicación para diversas posiciones.
Cuentas con @migration.sql como base de datos original y con @db_with_new_entities.sql que representa la expansion de la estructura de datos.
@migration.sql NO contiene datos.
@migration.sql debe mantener su estructura actual.
@migration.sql debe incorporar las entidades que contiene @db_with_new_entities.sql.
Que preguntas harias para analizar la expansion de la base de datos original?

---

## Prompt 4 (Meta Prompt de 3)

Sos un arquitecto de bases de datos senior y desarrollador SQL experimentado especializado en diseño, normalización y mantenimiento de estructuras relacionales escalables.
Tu tarea consiste en actualizar la base de datos @migration.sql incorporando las nuevas entidades y relaciones definidas en @db_with_new_entities.sql, garantizando la coherencia, integridad referencial y compatibilidad futura del sistema.

### 📋 Contexto

@migration.sql representa la estructura original de la base de datos.

@db_with_new_entities.sql contiene una expansión estructural con nuevas tablas, relaciones y claves foráneas necesarias para soportar el flujo completo de la aplicación para diversas posiciones.

La base original no contiene datos (solo definición de estructura).

La estructura existente en @migration.sql no debe alterarse ni romper dependencias existentes, solo extenderse de manera controlada.

### 🎯 Objetivo

Antes de proceder con la actualización, debes formular un conjunto de preguntas técnicas y estratégicas que permitan comprender completamente la expansión y validar la compatibilidad de las nuevas entidades con la arquitectura actual.

### 🧠 Tu tarea

Genera una lista exhaustiva y priorizada de preguntas que harías para analizar y planificar la expansión de la base de datos original, enfocándote en los siguientes aspectos:

- Diseño y relaciones entre las nuevas entidades.
- Impacto en las claves primarias y foráneas existentes.
- Posibles conflictos o redundancias entre estructuras.
- Compatibilidad con los flujos de negocio actuales.
- Convenciones de nombres, tipos de datos y normalización.
- Estrategias de versionado y migración segura.
- Validación de constraints, índices y triggers.
- Escalabilidad y rendimiento a futuro.

### 💬 Instrucción final

Responde con un listado estructurado y categorizado de preguntas clave, ordenadas por prioridad y fase (análisis, diseño, integración y validación), de manera que se pueda planificar la actualización sin riesgos.

### Respuesta

#### FASE 1: ANÁLISIS Y COMPATIBILIDAD (Prioridad crítica)

##### 1.1 Conflicto de entidad CANDIDATE

- ¿Cómo integrar la tabla CANDIDATE existente con la nueva CANDIDATE? ¿Mantener una sola tabla o separar?
- ¿Se conserva el constraint UNIQUE en email de la estructura original?
- ¿Los campos phone y address deben ser NOT NULL o mantener NULL?
- ¿Se mantienen las relaciones con Education, WorkExperience y Resume?

##### 1.2 Convenciones de nomenclatura

- ¿Se adopta snake_case (nuevas tablas) o camelCase (estructura original)?
- ¿Se renombran las tablas existentes para unificar convenciones?
- ¿Cómo se manejan los nombres de columnas en Prisma vs SQL?

##### 1.3 Tipos de datos y constraints

- ¿Por qué INTEGER PRIMARY KEY en lugar de SERIAL en las nuevas tablas?
- ¿Se definen límites de longitud para VARCHAR en las nuevas tablas?
- ¿Se agregan constraints NOT NULL donde corresponda?
- ¿Se definen valores por defecto para campos como is_active, is_visible, status?

#### FASE 2: DISEÑO Y RELACIONES (Prioridad alta)

##### 2.1 Integridad referencial

- ¿Qué política de ON DELETE aplicar (RESTRICT, CASCADE, SET NULL)?
- ¿Se mantiene ON DELETE RESTRICT para Education, WorkExperience y Resume?
- ¿Cómo se maneja la eliminación de COMPANY con EMPLOYEE y POSITION asociados?
- ¿Qué ocurre si se elimina un INTERVIEW_FLOW con POSITION y INTERVIEW_STEP asociados?

##### 2.2 Relaciones faltantes

- ¿CANDIDATE debe relacionarse directamente con COMPANY o solo vía APPLICATION?
- ¿Se necesita relación directa entre CANDIDATE y EMPLOYEE?
- ¿APPLICATION puede tener múltiples INTERVIEW o solo una secuencia?
- ¿Se requiere relación entre INTERVIEW y CANDIDATE además de vía APPLICATION?

##### 2.3 Campos y validaciones

- ¿email en EMPLOYEE debe ser UNIQUE?
- ¿status en POSITION y APPLICATION debe ser un ENUM?
- ¿result en INTERVIEW debe ser un ENUM?
- ¿Se valida que salary_min <= salary_max en POSITION?
- ¿Se valida que application_deadline sea futuro en POSITION?
- ¿Se valida que interview_date sea posterior a application_date?

#### FASE 3: NORMALIZACIÓN Y ESTRUCTURA (Prioridad alta)

##### 3.1 Redundancias potenciales

- ¿description en POSITION y job_description son distintos o redundantes?
- ¿company_description en POSITION debe referenciar COMPANY en lugar de duplicar?
- ¿contact_info en POSITION debe relacionarse con EMPLOYEE?

##### 3.2 Campos opcionales vs requeridos

- ¿interview_flow_id en POSITION puede ser NULL?
- ¿endDate en Education y WorkExperience puede ser NULL (en curso)?
- ¿endDate en INTERVIEW debe existir o solo interview_date?

##### 3.3 Índices y rendimiento

- ¿Se crean índices en company_id, position_id, candidate_id, application_id?
- ¿Se indexan status, is_visible, is_active para filtros frecuentes?
- ¿Se indexan application_date y interview_date para consultas temporales?
- ¿Se crea índice compuesto en (position_id, candidate_id) para evitar duplicados?

#### FASE 4: ESTRATEGIA DE MIGRACIÓN (Prioridad media-alta)

##### 4.1 Orden de creación

- ¿Cuál es el orden de creación de tablas para respetar dependencias?
- ¿Se crean primero las tablas maestras (COMPANY, INTERVIEW_FLOW, INTERVIEW_TYPE)?
- ¿Se migran datos existentes o solo estructura?

##### 4.2 Versionado y rollback

- ¿Se crea una nueva migración o se modifica la existente?
- ¿Cómo se maneja el rollback si falla la migración?
- ¿Se documentan los cambios en un changelog?

##### 4.3 Compatibilidad con Prisma

- ¿Se actualiza schema.prisma simultáneamente?
- ¿Cómo se sincronizan los cambios entre SQL y Prisma?
- ¿Se regenera el cliente de Prisma después de la migración?

#### FASE 5: FLUJOS DE NEGOCIO (Prioridad media)

##### 5.1 Flujo de aplicación

- ¿Un CANDIDATE puede aplicar a múltiples POSITION?
- ¿Una APPLICATION puede tener múltiples INTERVIEW en el mismo INTERVIEW_STEP?
- ¿Se valida que los INTERVIEW_STEP se completen en orden (order_index)?

##### 5.2 Estados y transiciones

- ¿Cuáles son los estados válidos para APPLICATION.status?
- ¿Cuáles son los estados válidos para POSITION.status?
- ¿Cuáles son los valores válidos para INTERVIEW.result?
- ¿Se implementa un sistema de estados con validación de transiciones?

##### 5.3 Datos históricos

- ¿Se requiere auditoría de cambios en APPLICATION y INTERVIEW?
- ¿Se necesita soft delete en lugar de eliminación física?
- ¿Se requiere timestamps (created_at, updated_at) en todas las tablas?

#### FASE 6: ESCALABILIDAD Y RENDIMIENTO (Prioridad media)

##### 6.1 Particionamiento

- ¿Se considera particionamiento por company_id o application_date?
- ¿Se planifica particionamiento de INTERVIEW por fecha?

##### 6.2 Optimizaciones futuras

- ¿Se prevé almacenamiento de archivos grandes (CVs) fuera de la BD?
- ¿Se considera full-text search en job_description, requirements?
- ¿Se planifica cacheo de consultas frecuentes?

##### 6.3 Límites y validaciones

- ¿Se definen límites de longitud para campos TEXT?
- ¿Se valida formato de email y phone?
- ¿Se valida rango de score en INTERVIEW?

#### FASE 7: VALIDACIÓN Y TESTING (Prioridad media-baja)

##### 7.1 Constraints adicionales

- ¿Se agregan CHECK constraints para validar rangos y formatos?
- ¿Se implementan triggers para validaciones complejas?
- ¿Se definen reglas de negocio a nivel de BD?

##### 7.2 Datos de prueba

- ¿Se crean seed data para las nuevas entidades?
- ¿Se preparan scripts de prueba para validar relaciones?

##### 7.3 Documentación

- ¿Se actualiza la documentación del diagrama ER?
- ¿Se documentan las decisiones de diseño y trade-offs?

---

### Preguntas contestadas hasta fase 4

*Nota: Solo se quieren obtener la incorporación de las nuevas entidades (las preguntas de la fase 4 se contestan por medio de la respuesta del prompt 5).*

#### FASE 1

##### 1.1

- **a:** mantener una sola tabla.
- **b:** si.
- **c:** respeta las condiciones de la tabla original.
- **d:** si.

##### 1.2

Respeta las condiciones de la tabla original para todas las preguntas de esta seccion.

##### 1.3

Considera aplicar las mejores practicas.

#### FASE 2

##### 2.1

- **a:** CASCADE.
- **b:** si.
- **c:** se elimina EMPLOYEE y POSITION.
- **d:** se mantienen.

##### 2.2

Respeta las relaciones actuales.

##### 2.3

Respeta las validaciones actuales.

#### FASE 3

Omitir por el momento. Respeta la estructura actual.

#### FASE 4

##### 4.1 Orden de creación

**Orden de creación de tablas para respetar dependencias:**

- **Tablas maestras (sin dependencias):**
  - COMPANY
  - INTERVIEW_FLOW
  - INTERVIEW_TYPE

- **Tablas dependientes de nivel 1:**
  - EMPLOYEE (depende de COMPANY)
  - INTERVIEW_STEP (depende de INTERVIEW_FLOW e INTERVIEW_TYPE)

- **Tablas dependientes de nivel 2:**
  - POSITION (depende de COMPANY e INTERVIEW_FLOW)

- **Tablas dependientes de nivel 3:**
  - APPLICATION (depende de POSITION y CANDIDATE - ya existe)

- **Tablas dependientes de nivel 4:**
  - INTERVIEW (depende de APPLICATION, INTERVIEW_STEP y EMPLOYEE)

**¿Se crean primero las tablas maestras?**
Sí. Primero COMPANY, INTERVIEW_FLOW e INTERVIEW_TYPE (sin dependencias).
Luego las que dependen de ellas, siguiendo el orden de niveles.

**¿Se migran datos existentes o solo estructura?**
Solo estructura (nuevas tablas).
CANDIDATE ya existe; mantenerla y no duplicar.
No hay datos históricos que migrar en las nuevas tablas.

##### 4.2 Versionado y rollback

**¿Se crea una nueva migración o se modifica la existente?**
Crear una nueva migración.
No modificar 20251112020107_migration_init (ya aplicada).
Nombre sugerido: YYYYMMDDHHMMSS_add_interview_system_tables

**¿Cómo se maneja el rollback si falla la migración?**
Prisma genera automáticamente el rollback (down migration).
Estrategia:
- Eliminar en orden inverso: INTERVIEW → APPLICATION → POSITION → INTERVIEW_STEP → EMPLOYEE → COMPANY → INTERVIEW_FLOW → INTERVIEW_TYPE
- Usar transacciones: BEGIN al inicio, COMMIT al final, ROLLBACK en error
- Verificar dependencias antes de eliminar (FK constraints)

**¿Se documentan los cambios en un changelog?**
Sí. Documentar:
- Nuevas tablas creadas
- Relaciones establecidas
- Cambios en CANDIDATE (si aplica)
- Impacto en aplicaciones existentes
- Datos de prueba necesarios para tablas maestras

##### 4.3 Compatibilidad con Prisma

**¿Se actualiza schema.prisma simultáneamente?**
Sí. Actualizar schema.prisma antes de generar la migración.
Pasos:
- Actualizar schema.prisma con los nuevos modelos
- Ejecutar `npx prisma migrate dev --name add_interview_system_tables`
- Prisma generará la migración SQL automáticamente

**¿Cómo se sincronizan los cambios entre SQL y Prisma?**
Flujo recomendado:
- Definir modelos en schema.prisma (fuente de verdad)
- Usar prisma migrate dev para generar SQL
- Revisar el SQL generado
- Aplicar la migración
- No editar manualmente el SQL de Prisma (solo revisar)

**¿Se regenera el cliente de Prisma después de la migración?**
Sí. Automático con prisma migrate dev.
Si se aplica manualmente:
- `npx prisma migrate deploy` (producción)
- `npx prisma generate` (regenerar cliente)
- Verificar que el código TypeScript compile correctamente.

---

## Prompt 5

Sos un experto arquitecto de bases de datos y desarrollador SQL.
Tu tarea consiste en definir una estrategia de migracion.
La base de datos @migration.sql debe incorpor las nuevas entidades y relaciones definidas en @db_with_new_entities.sql, garantizando la coherencia, integridad referencial y compatibilidad futura del sistema.
Para definir una estrategia de migracion, es necesario contestar las siguientes preguntas.

### FASE 4: ESTRATEGIA DE MIGRACIÓN (Prioridad media-alta)

#### 4.1 Orden de creación

- ¿Cuál es el orden de creación de tablas para respetar dependencias?
- ¿Se crean primero las tablas maestras (COMPANY, INTERVIEW_FLOW, INTERVIEW_TYPE)?
- ¿Se migran datos existentes o solo estructura?

#### 4.2 Versionado y rollback

- ¿Se crea una nueva migración o se modifica la existente?
- ¿Cómo se maneja el rollback si falla la migración?
- ¿Se documentan los cambios en un changelog?

#### 4.3 Compatibilidad con Prisma

- ¿Se actualiza schema.prisma simultáneamente?
- ¿Cómo se sincronizan los cambios entre SQL y Prisma?
- ¿Se regenera el cliente de Prisma después de la migración?

Responde a cada pregunta con un listado estructurado, siendo claro y simple.

---

## Prompt 6

Como experto arquitecto de bases de datos y desarrollador SQL vas a implementar una ESTRATEGIA DE MIGRACIÓN.
Para este fin se han establecido varias fases.
En cada una se definen preguntas relevantes y sus respuestas.

### FASE 1: ANÁLISIS Y COMPATIBILIDAD (Prioridad crítica)

#### 1.1 Conflicto de entidad CANDIDATE

- ¿Cómo integrar la tabla CANDIDATE existente con la nueva CANDIDATE? ¿Mantener una sola tabla o separar?
- ¿Se conserva el constraint UNIQUE en email de la estructura original?
- ¿Los campos phone y address deben ser NOT NULL o mantener NULL?
- ¿Se mantienen las relaciones con Education, WorkExperience y Resume?

#### 1.2 Convenciones de nomenclatura

- ¿Se adopta snake_case (nuevas tablas) o camelCase (estructura original)?
- ¿Se renombran las tablas existentes para unificar convenciones?
- ¿Cómo se manejan los nombres de columnas en Prisma vs SQL?

#### 1.3 Tipos de datos y constraints

- ¿Por qué INTEGER PRIMARY KEY en lugar de SERIAL en las nuevas tablas?
- ¿Se definen límites de longitud para VARCHAR en las nuevas tablas?
- ¿Se agregan constraints NOT NULL donde corresponda?
- ¿Se definen valores por defecto para campos como is_active, is_visible, status?

### FASE 2: DISEÑO Y RELACIONES (Prioridad alta)

#### 2.1 Integridad referencial

- ¿Qué política de ON DELETE aplicar (RESTRICT, CASCADE, SET NULL)?
- ¿Se mantiene ON DELETE RESTRICT para Education, WorkExperience y Resume?
- ¿Cómo se maneja la eliminación de COMPANY con EMPLOYEE y POSITION asociados?
- ¿Qué ocurre si se elimina un INTERVIEW_FLOW con POSITION y INTERVIEW_STEP asociados?

#### 2.2 Relaciones faltantes

- ¿CANDIDATE debe relacionarse directamente con COMPANY o solo vía APPLICATION?
- ¿Se necesita relación directa entre CANDIDATE y EMPLOYEE?
- ¿APPLICATION puede tener múltiples INTERVIEW o solo una secuencia?
- ¿Se requiere relación entre INTERVIEW y CANDIDATE además de vía APPLICATION?

#### 2.3 Campos y validaciones

- ¿email en EMPLOYEE debe ser UNIQUE?
- ¿status en POSITION y APPLICATION debe ser un ENUM?
- ¿result en INTERVIEW debe ser un ENUM?
- ¿Se valida que salary_min <= salary_max en POSITION?
- ¿Se valida que application_deadline sea futuro en POSITION?
- ¿Se valida que interview_date sea posterior a application_date?

### FASE 3: NORMALIZACIÓN Y ESTRUCTURA (Prioridad alta)

#### 3.1 Redundancias potenciales

- ¿description en POSITION y job_description son distintos o redundantes?
- ¿company_description en POSITION debe referenciar COMPANY en lugar de duplicar?
- ¿contact_info en POSITION debe relacionarse con EMPLOYEE?

#### 3.2 Campos opcionales vs requeridos

- ¿interview_flow_id en POSITION puede ser NULL?
- ¿endDate en Education y WorkExperience puede ser NULL (en curso)?
- ¿endDate en INTERVIEW debe existir o solo interview_date?

#### 3.3 Índices y rendimiento

- ¿Se crean índices en company_id, position_id, candidate_id, application_id?
- ¿Se indexan status, is_visible, is_active para filtros frecuentes?
- ¿Se indexan application_date y interview_date para consultas temporales?
- ¿Se crea índice compuesto en (position_id, candidate_id) para evitar duplicados?

### FASE 4: ESTRATEGIA DE MIGRACIÓN (Prioridad media-alta)

#### 4.1 Orden de creación

- ¿Cuál es el orden de creación de tablas para respetar dependencias?
- ¿Se crean primero las tablas maestras (COMPANY, INTERVIEW_FLOW, INTERVIEW_TYPE)?
- ¿Se migran datos existentes o solo estructura?

#### 4.2 Versionado y rollback

- ¿Se crea una nueva migración o se modifica la existente?
- ¿Cómo se maneja el rollback si falla la migración?
- ¿Se documentan los cambios en un changelog?

#### 4.3 Compatibilidad con Prisma

- ¿Se actualiza schema.prisma simultáneamente?
- ¿Cómo se sincronizan los cambios entre SQL y Prisma?
- ¿Se regenera el cliente de Prisma después de la migración?

### Respuestas

#### FASE 1

##### 1.1

- **a:** mantener una sola tabla.
- **b:** si.
- **c:** respeta las condiciones de la tabla original.
- **d:** si.

##### 1.2

Respeta las condiciones de la tabla original para todas las preguntas de esta seccion.

##### 1.3

Considera aplicar las mejores practicas.

#### FASE 2

##### 2.1

- **a:** CASCADE.
- **b:** si.
- **c:** se elimina EMPLOYEE y POSITION.
- **d:** se mantienen.

##### 2.2

Respeta las relaciones actuales.

##### 2.3

Respeta las validaciones actuales.

#### FASE 3

Omitir por el momento. Respeta la estructura actual.

#### FASE 4

##### 4.1 Orden de creación

**Orden de creación de tablas para respetar dependencias:**

- **Tablas maestras (sin dependencias):**
  - COMPANY
  - INTERVIEW_FLOW
  - INTERVIEW_TYPE

- **Tablas dependientes de nivel 1:**
  - EMPLOYEE (depende de COMPANY)
  - INTERVIEW_STEP (depende de INTERVIEW_FLOW e INTERVIEW_TYPE)

- **Tablas dependientes de nivel 2:**
  - POSITION (depende de COMPANY e INTERVIEW_FLOW)

- **Tablas dependientes de nivel 3:**
  - APPLICATION (depende de POSITION y CANDIDATE - ya existe)

- **Tablas dependientes de nivel 4:**
  - INTERVIEW (depende de APPLICATION, INTERVIEW_STEP y EMPLOYEE)

**¿Se crean primero las tablas maestras?**
Sí. Primero COMPANY, INTERVIEW_FLOW e INTERVIEW_TYPE (sin dependencias).
Luego las que dependen de ellas, siguiendo el orden de niveles.

**¿Se migran datos existentes o solo estructura?**
Solo estructura (nuevas tablas).
CANDIDATE ya existe; mantenerla y no duplicar.
No hay datos históricos que migrar en las nuevas tablas.

##### 4.2 Versionado y rollback

**¿Se crea una nueva migración o se modifica la existente?**
Crear una nueva migración.
No modificar 20251112020107_migration_init (ya aplicada).
Nombre sugerido: YYYYMMDDHHMMSS_add_interview_system_tables

**¿Cómo se maneja el rollback si falla la migración?**
Prisma genera automáticamente el rollback (down migration).
Estrategia:
- Eliminar en orden inverso: INTERVIEW → APPLICATION → POSITION → INTERVIEW_STEP → EMPLOYEE → COMPANY → INTERVIEW_FLOW → INTERVIEW_TYPE
- Usar transacciones: BEGIN al inicio, COMMIT al final, ROLLBACK en error
- Verificar dependencias antes de eliminar (FK constraints)

**¿Se documentan los cambios en un changelog?**
Sí. Documentar:
- Nuevas tablas creadas
- Relaciones establecidas
- Cambios en CANDIDATE (si aplica)
- Impacto en aplicaciones existentes
- Datos de prueba necesarios para tablas maestras

##### 4.3 Compatibilidad con Prisma

**¿Se actualiza schema.prisma simultáneamente?**
Sí. Actualizar schema.prisma antes de generar la migración.
Pasos:
- Actualizar schema.prisma con los nuevos modelos
- Ejecutar `npx prisma migrate dev --name add_interview_system_tables`
- Prisma generará la migración SQL automáticamente

**¿Cómo se sincronizan los cambios entre SQL y Prisma?**
Flujo recomendado:
- Definir modelos en schema.prisma (fuente de verdad)
- Usar prisma migrate dev para generar SQL
- Revisar el SQL generado
- Aplicar la migración
- No editar manualmente el SQL de Prisma (solo revisar)

**¿Se regenera el cliente de Prisma después de la migración?**
Sí. Automático con prisma migrate dev.
Si se aplica manualmente:
- `npx prisma migrate deploy` (producción)
- `npx prisma generate` (regenerar cliente)
- Verificar que el código TypeScript compile correctamente.

### Tarea

Genera las migraciones necesarias siguiendo los aspectos definidos en las fases.
Garantizando la coherencia, integridad referencial, buenas practicas y compatibilidad futura del sistema.

---

## Prompt 7 (Meta Prompt 6)

Sos un arquitecto de bases de datos senior y desarrollador SQL experto, especializado en diseño estructural, normalización, versionado y migraciones seguras.
Tu tarea consiste en definir e implementar una estrategia completa de migración, incorporando las nuevas entidades y relaciones contenidas en @db_with_new_entities.sql dentro de la base existente @migration.sql.

El resultado debe mantener la coherencia, integridad referencial, compatibilidad con Prisma y seguir las mejores prácticas de ingeniería de datos.

### ⚙️ CONTEXTO

- @migration.sql → estructura base actual, sin datos.
- @db_with_new_entities.sql → nuevas tablas, relaciones y claves necesarias para soportar el flujo completo de la aplicación.
- @migration.sql no debe modificarse en su estructura existente, solo extenderse con las nuevas entidades.
- La migración debe ser idempotente, segura ante errores, y totalmente documentada.

### 🚀 OBJETIVO

Definir y generar las migraciones SQL necesarias siguiendo las fases de análisis establecidas, garantizando compatibilidad, consistencia y reversibilidad.

### 🔍 FASE 1: ANÁLISIS Y COMPATIBILIDAD (Prioridad crítica)

**Objetivo:** identificar conflictos estructurales, resolver nomenclaturas y validar compatibilidad de tipos de datos.

**Respuestas base:**

- Se mantiene una sola tabla CANDIDATE.
- Se conservan constraints y convenciones originales.
- Se aplican mejores prácticas en tipos y constraints.
- Mantener coherencia entre nombres SQL y Prisma.

**Acciones esperadas:**

- Unificar convenciones sin alterar estructuras existentes.
- Asegurar consistencia en tipos y restricciones.
- Preservar las relaciones activas de CANDIDATE, Education, WorkExperience y Resume.

### 🧩 FASE 2: DISEÑO Y RELACIONES (Prioridad alta)

**Objetivo:** definir relaciones entre entidades, integridad referencial y políticas de eliminación.

**Respuestas base:**

- Política general de ON DELETE CASCADE.
- Se mantienen relaciones actuales sin duplicación.
- Validaciones y constraints existentes se respetan.

**Acciones esperadas:**

- Implementar claves foráneas con CASCADE donde corresponda.
- Evitar duplicar relaciones ya definidas en la estructura original.
- Definir correctamente las dependencias jerárquicas (COMPANY → POSITION → APPLICATION → INTERVIEW).

### 🧱 FASE 3: NORMALIZACIÓN Y ESTRUCTURA (Prioridad alta)

**Objetivo:** evitar redundancias y mantener consistencia estructural.

**Respuestas base:**

- Respetar la estructura actual.
- Omitir modificaciones en esta fase.
- No realizar ninguna optimizacion.

**Acciones esperadas:**

- No alterar las tablas existentes.

### ⚡ FASE 4: ESTRATEGIA DE MIGRACIÓN (Prioridad media-alta)

#### 4.1 Orden de creación

**Objetivo:** crear tablas en orden jerárquico para respetar dependencias.

**Orden recomendado:**

- **Tablas maestras:** COMPANY, INTERVIEW_FLOW, INTERVIEW_TYPE
- **Nivel 1:** EMPLOYEE, INTERVIEW_STEP
- **Nivel 2:** POSITION
- **Nivel 3:** APPLICATION (ya depende de CANDIDATE y POSITION)
- **Nivel 4:** INTERVIEW

**Notas:**

- Solo migrar estructura, sin datos.
- No duplicar CANDIDATE.
- Mantener integridad con claves primarias y foráneas.

#### 4.2 Versionado y rollback

**Objetivo:** asegurar control de versiones, rollback seguro y documentación.

**Respuestas base:**

- Crear nueva migración (no modificar 20251112020107_migration_init).
- Nombre sugerido: YYYYMMDDHHMMSS_add_interview_system_tables.
- Rollback con eliminación en orden inverso a la creación.
- Uso de transacciones (BEGIN, COMMIT, ROLLBACK).

**Documentar cambios en changelog con:**

- Tablas nuevas
- Relaciones
- Impacto en entidades existentes
- Datos de prueba necesarios

#### 4.3 Compatibilidad con Prisma

**Objetivo:** mantener sincronización entre la estructura SQL y el esquema Prisma.

**Flujo recomendado:**

1. Actualizar schema.prisma con los nuevos modelos.
2. Ejecutar: `npx prisma migrate dev --name add_interview_system_tables`
3. Revisar el SQL generado por Prisma.
4. Aplicar migración.
5. Regenerar el cliente Prisma: `npx prisma generate`
6. Para producción: `npx prisma migrate deploy`

### 🧩 TAREA FINAL: GENERACIÓN DE MIGRACIONES

Con toda la información anterior:

Genera el script SQL completo de migración, incluyendo:

- Creación de tablas nuevas (estructura y constraints).
- Definición de claves foráneas con CASCADE.
- Índices en columnas críticas (company_id, position_id, application_id, interview_id).
- Comentarios descriptivos por sección (usando --).
- Incluye también el script de rollback (eliminación ordenada de tablas).

**Garantiza:**

- Integridad referencial total.
- Mantenimiento de convenciones existentes.
- Compatibilidad con schema.prisma.
- Buenas prácticas SQL (nombres consistentes, tipos correctos, uso de transacciones).

### 📦 OUTPUT ESPERADO

- Archivo SQL principal de migración (YYYYMMDDHHMMSS_add_interview_system_tables.sql).
- Sección separada para rollback.
- Comentarios documentando dependencias y relaciones.
- Listado resumido de cambios aplicados.

---

## Prompt 8

Sos un arquitecto de bases de datos senior y desarrollador SQL experto.
Tu tarea es optimizar la estructura de datos @schema.prisma, para ello:

- Identifica entidades o atributos redundantes y sugiere formas de eliminarlos.
- Recomienda la normalización de entidades que no cumplen con las formas normales.
- Sugiere la creación de índices en columnas frecuentemente utilizadas en queries para mejorar el rendimiento.
- Identifica relaciones faltantes o incorrectas entre entidades.
- Establece un plan de accion para tal fin.

---

## Prompt 9 (Meta Prompt de 8)

### #CONTEXT

Adopta el rol de un arquitecto senior de bases de datos y desarrollador SQL experto. Tu tarea es analizar y optimizar la estructura completa del schema.prisma, aplicando principios avanzados de modelado relacional, normalización, indexación y optimización de consultas.
Deberás evaluar cada entidad, atributo y relación con el objetivo de mejorar rendimiento, consistencia, integridad, escalabilidad y mantenibilidad del modelo de datos.

### #GOAL

Optimizar de forma integral el schema.prisma, eliminando redundancias, corrigiendo relaciones, proponiendo índices estratégicos, aplicando normalización y definiendo un plan de acción detallado para evolucionar el modelo de datos hacia una arquitectura más sólida, eficiente y escalable.

### #RESPONSE GUIDELINES

Sigue el siguiente proceso paso a paso:

#### 1. Analizar la estructura actual del schema.prisma

- Detectar entidades duplicadas, atributos repetidos, campos innecesarios o inconsistentes.
- Evaluar el naming convention y la coherencia interna.

#### 2. Identificar problemas de normalización

- Determinar violaciones a 1FN, 2FN, 3FN o BCNF.
- Señalar atributos multivaluados, dependencias parciales, dependencias transitivas o desnormalizaciones injustificadas.

#### 3. Detectar relaciones incorrectas, faltantes o mal modeladas

- Evaluar cardinalidades (1:1, 1:n, n:n).
- Verificar claves foráneas, delete behaviors, referencias inversas, integridad referencial y consistencia entre modelos.
- Recomendar relaciones más apropiadas cuando sea necesario.

#### 4. Recomendar índices de alto impacto

- Proponer índices para columnas de filtrado frecuente, búsquedas textuales, joins, ordenamientos o uniqueness.
- Justificar cada índice y explicar su impacto esperado en rendimiento.

#### 5. Proponer optimizaciones específicas del ecosistema Prisma

- Uso de @@index, @@unique, @@id compuestos.
- Corrección de @relation, onDelete, onUpdate, mappings y estrategias de naming.

#### 6. Diseñar un plan de acción estructurado

Incluye:

- Prioridad (Alta/Media/Baja)
- Tareas a ejecutar
- Riesgos potenciales
- Impacto esperado
- Consideraciones de migración en producción

#### 7. Mostrar ejemplos concretos

- Ejemplos de cómo reescribir un modelo.
- Ejemplo de índices recomendados.
- Ejemplo de normalización propuesta.
- Ejemplo de corrección de relaciones.

Explicar todo en lenguaje claro, técnico y fundamentado, como un arquitecto de datos senior que documenta para un equipo de desarrollo.

### #INFORMATION ABOUT ME

- Mi schema.prisma: [SCHEMA_PRISMA]
- Objetivo principal al optimizar la base de datos: [OBJETIVO]
- Contexto del proyecto: [CONTEXTO]
- Tipos de queries más frecuentes: [QUERIES_FRECUENTES]
- Restricciones particulares (si las hay): [RESTRICCIONES]

### #OUTPUT

Devuelve un análisis completo siguiendo los pasos anteriores, seguido de un listado final con el plan de acción priorizado, ejemplos incluidos, recomendaciones justificadas, y una versión sugerida del schema optimizado.
El formato debe ser altamente estructurado, profesional y fácil de aplicar.
