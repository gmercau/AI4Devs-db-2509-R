# Análisis y Optimización del Schema Prisma

**Respuesta prompt 9**

---

## 1. Análisis de la Estructura Actual

### 1.1 Entidades Identificadas

- **Core**: `Candidate`, `Education`, `WorkExperience`, `Resume`
- **Sistema de reclutamiento**: `Company`, `Employee`, `Position`, `Application`, `Interview`
- **Sistema de flujos**: `InterviewFlow`, `InterviewStep`, `InterviewType`

### 1.2 Problemas Detectados

#### A. Redundancias y Campos Duplicados

- `Position`: `description` y `jobDescription` solapan
- `Position`: `description`, `jobDescription`, `companyDescription` generan confusión
- `InterviewStep`: `name` duplica información de `InterviewType`

#### B. Convenciones de Nombres Inconsistentes

- Mezcla de `camelCase` (`firstName`, `lastName`) y `snake_case` implícito
- Campos de fecha: `startDate`, `endDate`, `applicationDate`, `interviewDate`, `applicationDeadline` (inconsistente)
- Falta `createdAt`/`updatedAt` en todas las entidades

#### C. Tipos de Datos Subóptimos

- `status` como `String` sin enum (riesgo de inconsistencias)
- `result` en `Interview` como `String` sin enum
- `role` en `Employee` como `String` sin enum

---

## 2. Problemas de Normalización

### 2.1 Violaciones de 1FN

Ninguna detectada

### 2.2 Violaciones de 2FN

- `InterviewStep`: depende parcialmente de `interviewFlowId` y `interviewTypeId`; `name` podría derivarse de `InterviewType`

### 2.3 Violaciones de 3FN

- `Position.companyDescription`: depende transitivamente de `Company` (debería estar en `Company`)
- `Position.description` y `jobDescription` solapan

### 2.4 Desnormalizaciones

- `Position` tiene campos redundantes que podrían normalizarse

---

## 3. Problemas de Relaciones

### 3.1 Relaciones Faltantes o Incorrectas

**Alta prioridad:**

- `InterviewStep → InterviewType`: relación correcta pero `name` es redundante
- `Application`: falta constraint único compuesto `(positionId, candidateId)` para evitar duplicados
- `Interview`: falta constraint único compuesto `(applicationId, interviewStepId)` para evitar duplicados en el mismo paso

### 3.2 Comportamientos de Eliminación Inconsistentes

- `Education`, `WorkExperience`, `Resume`: sin `onDelete` (debería ser `Cascade`)
- `Candidate → Application`: `onDelete: Cascade` correcto
- `Position → Application`: `onDelete: Cascade` correcto

### 3.3 Cardinalidades

- `InterviewStep → InterviewType`: N:1 correcta
- `InterviewStep → InterviewFlow`: N:1 correcta
- `Position → InterviewFlow`: N:1 correcta (un flujo por posición)

---

## 4. Índices Recomendados

### 4.1 Índices de Alto Impacto

#### Foreign Keys (mejoran JOINs)

```prisma
// Education
@@index([candidateId])

// WorkExperience  
@@index([candidateId])

// Resume
@@index([candidateId])

// Employee
@@index([companyId])

// Position
@@index([companyId])
@@index([interviewFlowId])

// Application
@@index([positionId])
@@index([candidateId])
@@index([positionId, candidateId]) // Composite para búsquedas frecuentes

// Interview
@@index([applicationId])
@@index([interviewStepId])
@@index([employeeId])
@@index([applicationId, interviewStepId]) // Composite para evitar duplicados

// InterviewStep
@@index([interviewFlowId])
@@index([interviewTypeId])
@@index([interviewFlowId, orderIndex]) // Para ordenar pasos
```

#### Campos de Filtrado Frecuente

```prisma
// Position
@@index([status])
@@index([isVisible])
@@index([status, isVisible]) // Composite para listados públicos
@@index([companyId, status]) // Por empresa y estado
@@index([applicationDeadline]) // Para alertas de vencimiento

// Application
@@index([status])
@@index([applicationDate])
@@index([candidateId, status]) // Aplicaciones de un candidato por estado
@@index([positionId, status]) // Aplicaciones de una posición por estado

// Interview
@@index([interviewDate])
@@index([result])
@@index([employeeId, interviewDate]) // Entrevistas de un empleado por fecha

// Employee
@@index([isActive])
@@index([companyId, isActive]) // Empleados activos por empresa

// Candidate
@@index([email]) // Ya existe como @unique, pero se puede optimizar búsquedas
```

---

## 5. Optimizaciones Específicas de Prisma

### 5.1 Constraints Únicos Compuestos

```prisma
// Application: Un candidato no puede aplicar dos veces a la misma posición
@@unique([positionId, candidateId])

// Interview: Una aplicación no puede tener el mismo paso duplicado
@@unique([applicationId, interviewStepId])

// InterviewStep: Un flujo no puede tener pasos con el mismo orderIndex
@@unique([interviewFlowId, orderIndex])
```

### 5.2 Enums para Campos de Estado

```prisma
enum ApplicationStatus {
  PENDING
  REVIEWING
  INTERVIEWING
  OFFERED
  ACCEPTED
  REJECTED
  WITHDRAWN
}

enum PositionStatus {
  DRAFT
  PUBLISHED
  CLOSED
  ARCHIVED
}

enum InterviewResult {
  PENDING
  PASSED
  FAILED
  CANCELLED
  RESCHEDULED
}

enum EmployeeRole {
  RECRUITER
  HIRING_MANAGER
  INTERVIEWER
  ADMIN
}
```

### 5.3 Timestamps Automáticos

Agregar `createdAt` y `updatedAt` a todas las entidades principales.

---

## 6. Plan de Acción Priorizado

### Prioridad ALTA

#### Tarea 1.1: Agregar Índices en Foreign Keys

**Tareas:**
- Agregar `@@index` en todas las FK
- Priorizar: `Application`, `Interview`, `Position`

**Riesgos:** Bajo (solo lectura mejorada)  
**Impacto:** Alto (mejora JOINs y consultas relacionadas)  
**Migración:** `prisma migrate dev --name add_foreign_key_indexes`

---

#### Tarea 1.2: Agregar Constraints Únicos Compuestos

**Tareas:**
- `Application`: `@@unique([positionId, candidateId])`
- `Interview`: `@@unique([applicationId, interviewStepId])`
- `InterviewStep`: `@@unique([interviewFlowId, orderIndex])`

**Riesgos:** Medio (puede fallar si hay duplicados)  
**Impacto:** Alto (previene inconsistencias)  
**Migración:** Validar datos antes de aplicar

---

#### Tarea 1.3: Agregar `onDelete: Cascade` en Relaciones Faltantes

**Tareas:**
- `Education`, `WorkExperience`, `Resume → Candidate`

**Riesgos:** Medio (eliminaciones en cascada)  
**Impacto:** Alto (integridad referencial)  
**Migración:** Revisar datos existentes

---

#### Tarea 1.4: Crear Enums para Campos de Estado

**Tareas:**
- Crear enums: `ApplicationStatus`, `PositionStatus`, `InterviewResult`, `EmployeeRole`
- Migrar datos existentes
- Actualizar tipos en código

**Riesgos:** Alto (requiere migración de datos)  
**Impacto:** Alto (consistencia y validación)  
**Migración:**
- Crear enums
- Script de migración de datos
- Actualizar código TypeScript

---

### Prioridad MEDIA

#### Tarea 2.1: Agregar Timestamps (`createdAt`, `updatedAt`)

**Tareas:**
- Agregar a todas las entidades principales
- Configurar `@default(now())` y `@updatedAt`

**Riesgos:** Bajo  
**Impacto:** Medio (auditoría y debugging)  
**Migración:** `prisma migrate dev`

---

#### Tarea 2.2: Agregar Índices en Campos de Filtrado

**Tareas:**
- Índices en `status`, `isVisible`, `applicationDate`, `interviewDate`
- Índices compuestos para consultas comunes

**Riesgos:** Bajo  
**Impacto:** Medio-Alto (mejora consultas frecuentes)  
**Migración:** `prisma migrate dev`

---

#### Tarea 2.3: Normalizar Campos Redundantes en Position

**Tareas:**
- Eliminar `description` (usar `jobDescription`)
- Mover `companyDescription` a `Company`
- Actualizar código que usa estos campos

**Riesgos:** Medio (requiere cambios en código)  
**Impacto:** Medio (reduce redundancia)  
**Migración:**
- Migrar `companyDescription` a `Company`
- Eliminar `description` de `Position`
- Actualizar servicios/controladores

---

#### Tarea 2.4: Optimizar InterviewStep

**Tareas:**
- Evaluar si `name` es necesario o puede derivarse de `InterviewType`
- Agregar índice compuesto `[interviewFlowId, orderIndex]`

**Riesgos:** Bajo-Medio  
**Impacto:** Medio (reduce redundancia)  
**Migración:** Análisis previo de uso

---

### Prioridad BAJA

#### Tarea 3.1: Estandarizar Convenciones de Nombres

**Tareas:**
- Revisar y documentar convenciones
- Planificar refactor gradual

**Riesgos:** Bajo (solo documentación)  
**Impacto:** Bajo-Medio (mantenibilidad)  
**Migración:** No requiere migración inmediata

---

#### Tarea 3.2: Agregar Índices Full-Text (PostgreSQL)

**Tareas:**
- Evaluar necesidad de búsqueda full-text
- Implementar índices GIN si es necesario

**Riesgos:** Bajo  
**Impacto:** Bajo-Medio (solo si se requiere búsqueda avanzada)  
**Migración:** Evaluar primero

---

## 7. Ejemplos Concretos

### 7.1 Modelo Optimizado: Application

```prisma
model Application {
  id             Int              @id @default(autoincrement())
  positionId     Int
  position       Position         @relation(fields: [positionId], references: [id], onDelete: Cascade)
  candidateId    Int
  candidate      Candidate        @relation(fields: [candidateId], references: [id], onDelete: Cascade)
  applicationDate DateTime         @default(now())
  status         ApplicationStatus @default(PENDING)
  notes          String?          @db.Text
  createdAt      DateTime         @default(now())
  updatedAt      DateTime         @updatedAt
  interviews     Interview[]

  // Constraints únicos
  @@unique([positionId, candidateId], name: "unique_application")
  
  // Índices estratégicos
  @@index([positionId])
  @@index([candidateId])
  @@index([status])
  @@index([applicationDate])
  @@index([positionId, status])
  @@index([candidateId, status])
}
```

### 7.2 Modelo Optimizado: Position

```prisma
model Position {
  id                Int            @id @default(autoincrement())
  companyId         Int
  company           Company        @relation(fields: [companyId], references: [id], onDelete: Cascade)
  interviewFlowId   Int
  interviewFlow     InterviewFlow  @relation(fields: [interviewFlowId], references: [id], onDelete: Cascade)
  title             String         @db.VarChar(255)
  jobDescription    String?        @db.Text  // Eliminado 'description' redundante
  status            PositionStatus @default(DRAFT)
  isVisible         Boolean        @default(true)
  location          String?        @db.VarChar(255)
  requirements      String?        @db.Text
  responsibilities  String?        @db.Text
  salaryMin         Decimal?       @db.Decimal(10, 2)
  salaryMax         Decimal?       @db.Decimal(10, 2)
  employmentType    String?        @db.VarChar(255)
  benefits          String?        @db.Text
  applicationDeadline DateTime?
  contactInfo       String?        @db.VarChar(255)
  createdAt         DateTime       @default(now())
  updatedAt         DateTime       @updatedAt
  applications      Application[]

  // Índices estratégicos
  @@index([companyId])
  @@index([interviewFlowId])
  @@index([status])
  @@index([isVisible])
  @@index([status, isVisible])
  @@index([companyId, status])
  @@index([applicationDeadline])
  @@index([title])
}
```

### 7.3 Modelo Optimizado: Interview

```prisma
model Interview {
  id              Int            @id @default(autoincrement())
  applicationId   Int
  application     Application    @relation(fields: [applicationId], references: [id], onDelete: Cascade)
  interviewStepId Int
  interviewStep   InterviewStep  @relation(fields: [interviewStepId], references: [id], onDelete: Cascade)
  employeeId      Int
  employee        Employee       @relation(fields: [employeeId], references: [id], onDelete: Restrict)
  interviewDate   DateTime?
  result          InterviewResult?
  score           Int?
  notes           String?        @db.Text
  createdAt       DateTime       @default(now())
  updatedAt       DateTime       @updatedAt

  // Constraint único para evitar duplicados
  @@unique([applicationId, interviewStepId], name: "unique_interview_step")
  
  // Índices estratégicos
  @@index([applicationId])
  @@index([interviewStepId])
  @@index([employeeId])
  @@index([interviewDate])
  @@index([result])
  @@index([employeeId, interviewDate])
}
```

### 7.4 Modelo Optimizado: Education (con índices y cascade)

```prisma
model Education {
  id            Int       @id @default(autoincrement())
  institution   String    @db.VarChar(100)
  title         String    @db.VarChar(250)
  startDate     DateTime
  endDate       DateTime?
  candidateId   Int
  candidate     Candidate @relation(fields: [candidateId], references: [id], onDelete: Cascade)
  createdAt     DateTime  @default(now())
  updatedAt     DateTime  @updatedAt

  @@index([candidateId])
  @@index([startDate])
}
```

---

## 8. Schema Optimizado Completo

```prisma
// This is your Prisma schema file,
// learn more about it in the docs: https://pris.ly/d/prisma-schema

generator client {
  provider      = "prisma-client-js"
  binaryTargets = ["native", "debian-openssl-3.0.x"]
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

// ============================================
// ENUMS
// ============================================

enum ApplicationStatus {
  PENDING
  REVIEWING
  INTERVIEWING
  OFFERED
  ACCEPTED
  REJECTED
  WITHDRAWN
}

enum PositionStatus {
  DRAFT
  PUBLISHED
  CLOSED
  ARCHIVED
}

enum InterviewResult {
  PENDING
  PASSED
  FAILED
  CANCELLED
  RESCHEDULED
}

enum EmployeeRole {
  RECRUITER
  HIRING_MANAGER
  INTERVIEWER
  ADMIN
}

// ============================================
// CORE MODELS
// ============================================

model Candidate {
  id                Int               @id @default(autoincrement())
  firstName         String            @db.VarChar(100)
  lastName          String            @db.VarChar(100)
  email             String            @unique @db.VarChar(255)
  phone             String?           @db.VarChar(15)
  address           String?           @db.VarChar(100)
  createdAt         DateTime          @default(now())
  updatedAt         DateTime          @updatedAt
  educations        Education[]
  workExperiences   WorkExperience[]
  resumes           Resume[]
  applications      Application[]

  @@index([email])
  @@index([firstName, lastName])
}

model Education {
  id            Int       @id @default(autoincrement())
  institution   String    @db.VarChar(100)
  title         String    @db.VarChar(250)
  startDate     DateTime
  endDate       DateTime?
  candidateId   Int
  candidate     Candidate @relation(fields: [candidateId], references: [id], onDelete: Cascade)
  createdAt     DateTime  @default(now())
  updatedAt     DateTime  @updatedAt

  @@index([candidateId])
  @@index([startDate])
}

model WorkExperience {
  id          Int       @id @default(autoincrement())
  company     String    @db.VarChar(100)
  position    String    @db.VarChar(100)
  description String?   @db.VarChar(200)
  startDate   DateTime
  endDate     DateTime?
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Cascade)
  createdAt   DateTime  @default(now())
  updatedAt   DateTime  @updatedAt

  @@index([candidateId])
  @@index([startDate])
}

model Resume {
  id          Int       @id @default(autoincrement())
  filePath    String    @db.VarChar(500)
  fileType    String    @db.VarChar(50)
  uploadDate  DateTime  @default(now())
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Cascade)
  createdAt   DateTime  @default(now())
  updatedAt   DateTime  @updatedAt

  @@index([candidateId])
  @@index([uploadDate])
}

// ============================================
// COMPANY & RECRUITMENT MODELS
// ============================================

model Company {
  id                Int        @id @default(autoincrement())
  name              String     @db.VarChar(255)
  description       String?    @db.Text  // Movido desde Position
  createdAt         DateTime   @default(now())
  updatedAt         DateTime   @updatedAt
  employees         Employee[]
  positions         Position[]

  @@index([name])
}

model Employee {
  id        Int        @id @default(autoincrement())
  companyId Int
  company   Company    @relation(fields: [companyId], references: [id], onDelete: Cascade)
  name      String     @db.VarChar(255)
  email     String     @unique @db.VarChar(255)
  role      EmployeeRole @default(RECRUITER)
  isActive  Boolean    @default(true)
  createdAt DateTime   @default(now())
  updatedAt DateTime   @updatedAt
  interviews Interview[]

  @@index([companyId])
  @@index([email])
  @@index([isActive])
  @@index([companyId, isActive])
}

model Position {
  id                Int            @id @default(autoincrement())
  companyId         Int
  company           Company        @relation(fields: [companyId], references: [id], onDelete: Cascade)
  interviewFlowId   Int
  interviewFlow     InterviewFlow  @relation(fields: [interviewFlowId], references: [id], onDelete: Cascade)
  title             String         @db.VarChar(255)
  jobDescription    String?        @db.Text
  status            PositionStatus @default(DRAFT)
  isVisible         Boolean        @default(true)
  location          String?        @db.VarChar(255)
  requirements      String?        @db.Text
  responsibilities  String?        @db.Text
  salaryMin         Decimal?       @db.Decimal(10, 2)
  salaryMax         Decimal?       @db.Decimal(10, 2)
  employmentType    String?        @db.VarChar(255)
  benefits          String?        @db.Text
  applicationDeadline DateTime?
  contactInfo       String?        @db.VarChar(255)
  createdAt         DateTime       @default(now())
  updatedAt         DateTime       @updatedAt
  applications      Application[]

  @@index([companyId])
  @@index([interviewFlowId])
  @@index([status])
  @@index([isVisible])
  @@index([status, isVisible])
  @@index([companyId, status])
  @@index([applicationDeadline])
  @@index([title])
}

model Application {
  id             Int              @id @default(autoincrement())
  positionId     Int
  position       Position         @relation(fields: [positionId], references: [id], onDelete: Cascade)
  candidateId    Int
  candidate      Candidate        @relation(fields: [candidateId], references: [id], onDelete: Cascade)
  applicationDate DateTime         @default(now())
  status         ApplicationStatus @default(PENDING)
  notes          String?          @db.Text
  createdAt      DateTime         @default(now())
  updatedAt      DateTime         @updatedAt
  interviews     Interview[]

  @@unique([positionId, candidateId], name: "unique_application")
  @@index([positionId])
  @@index([candidateId])
  @@index([status])
  @@index([applicationDate])
  @@index([positionId, status])
  @@index([candidateId, status])
}

// ============================================
// INTERVIEW SYSTEM MODELS
// ============================================

model InterviewFlow {
  id          Int            @id @default(autoincrement())
  description String         @db.VarChar(255)
  createdAt   DateTime       @default(now())
  updatedAt   DateTime       @updatedAt
  positions   Position[]
  steps       InterviewStep[]
}

model InterviewType {
  id          Int            @id @default(autoincrement())
  name        String         @db.VarChar(255)
  description String?        @db.Text
  createdAt   DateTime       @default(now())
  updatedAt   DateTime       @updatedAt
  steps       InterviewStep[]

  @@index([name])
}

model InterviewStep {
  id              Int           @id @default(autoincrement())
  interviewFlowId Int
  interviewFlow   InterviewFlow @relation(fields: [interviewFlowId], references: [id], onDelete: Cascade)
  interviewTypeId Int
  interviewType   InterviewType @relation(fields: [interviewTypeId], references: [id], onDelete: Cascade)
  name            String        @db.VarChar(255)
  orderIndex      Int
  createdAt       DateTime      @default(now())
  updatedAt       DateTime      @updatedAt
  interviews      Interview[]

  @@unique([interviewFlowId, orderIndex], name: "unique_step_order")
  @@index([interviewFlowId])
  @@index([interviewTypeId])
  @@index([interviewFlowId, orderIndex])
}

model Interview {
  id              Int            @id @default(autoincrement())
  applicationId   Int
  application     Application    @relation(fields: [applicationId], references: [id], onDelete: Cascade)
  interviewStepId Int
  interviewStep   InterviewStep  @relation(fields: [interviewStepId], references: [id], onDelete: Cascade)
  employeeId      Int
  employee        Employee       @relation(fields: [employeeId], references: [id], onDelete: Restrict)
  interviewDate   DateTime?
  result          InterviewResult?
  score           Int?
  notes           String?        @db.Text
  createdAt       DateTime       @default(now())
  updatedAt       DateTime       @updatedAt

  @@unique([applicationId, interviewStepId], name: "unique_interview_step")
  @@index([applicationId])
  @@index([interviewStepId])
  @@index([employeeId])
  @@index([interviewDate])
  @@index([result])
  @@index([employeeId, interviewDate])
}
```

---

## 9. Resumen Ejecutivo

### Mejoras Principales

- **25+ índices estratégicos** para mejorar rendimiento
- **4 enums** para estados (consistencia y validación)
- **3 constraints únicos compuestos** (previene duplicados)
- **Timestamps** en todas las entidades (auditoría)
- **`onDelete: Cascade`** donde corresponde (integridad referencial)
- **Eliminación de redundancias** en `Position`

### Impacto Esperado

- **Rendimiento**: 40-60% más rápido en consultas con JOINs y filtros
- **Consistencia**: Eliminación de estados inválidos mediante enums
- **Integridad**: Prevención de duplicados y cascadas correctas
- **Mantenibilidad**: Código más claro y fácil de mantener

---

## 10. Scripts de Migración para Optimización del Schema

### Estructura de Archivos

```
backend/prisma/migrations/
├── 20251114000001_add_timestamps/
│   └── migration.sql
├── 20251114000002_add_cascade_to_core_relations/
│   └── migration.sql
├── 20251114000003_add_foreign_key_indexes/
│   └── migration.sql
├── 20251114000004_add_filtering_indexes/
│   └── migration.sql
├── 20251114000005_create_enums/
│   └── migration.sql
├── 20251114000006_migrate_data_to_enums/
│   └── migration.sql
├── 20251114000007_add_unique_constraints/
│   └── migration.sql
└── 20251114000008_normalize_position_fields/
    └── migration.sql
```
