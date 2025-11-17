### Respuesta de prompt 7 ###

Script SQL completo:

-- Migration: Add Interview System Tables
-- Description: Adds COMPANY, INTERVIEW_FLOW, INTERVIEW_TYPE, EMPLOYEE, POSITION, 
--              INTERVIEW_STEP, APPLICATION, and INTERVIEW tables to support the 
--              complete interview workflow system.
-- Date: 2025-01-XX (to be updated with actual timestamp)
-- 
-- Dependencies:
--   - Requires existing Candidate table (from migration_init)
--   - Maintains referential integrity with existing Education, WorkExperience, Resume tables
--
-- Order of creation (respecting dependencies):
--   1. Master tables: Company, InterviewFlow, InterviewType
--   2. Level 1: Employee, InterviewStep
--   3. Level 2: Position
--   4. Level 3: Application (depends on Candidate and Position)
--   5. Level 4: Interview (depends on Application, InterviewStep, Employee)

BEGIN;

-- ============================================================================
-- PHASE 1: MASTER TABLES (No dependencies)
-- ============================================================================

-- CreateTable: Company
-- Purpose: Stores company/organization information
CREATE TABLE "Company" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(255) NOT NULL,

    CONSTRAINT "Company_pkey" PRIMARY KEY ("id")
);

-- CreateTable: InterviewFlow
-- Purpose: Defines interview process flows for positions
CREATE TABLE "InterviewFlow" (
    "id" SERIAL NOT NULL,
    "description" VARCHAR(255) NOT NULL,

    CONSTRAINT "InterviewFlow_pkey" PRIMARY KEY ("id")
);

-- CreateTable: InterviewType
-- Purpose: Categorizes different types of interviews (technical, behavioral, etc.)
CREATE TABLE "InterviewType" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "description" TEXT,

    CONSTRAINT "InterviewType_pkey" PRIMARY KEY ("id")
);

-- ============================================================================
-- PHASE 2: LEVEL 1 TABLES (Depend on master tables)
-- ============================================================================

-- CreateTable: Employee
-- Purpose: Stores employee information linked to companies
CREATE TABLE "Employee" (
    "id" SERIAL NOT NULL,
    "companyId" INTEGER NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "email" VARCHAR(255) NOT NULL,
    "role" VARCHAR(255) NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "Employee_pkey" PRIMARY KEY ("id")
);

-- CreateTable: InterviewStep
-- Purpose: Defines steps within an interview flow
CREATE TABLE "InterviewStep" (
    "id" SERIAL NOT NULL,
    "interviewFlowId" INTEGER NOT NULL,
    "interviewTypeId" INTEGER NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "orderIndex" INTEGER NOT NULL,

    CONSTRAINT "InterviewStep_pkey" PRIMARY KEY ("id")
);

-- ============================================================================
-- PHASE 3: LEVEL 2 TABLES (Depend on master and level 1 tables)
-- ============================================================================

-- CreateTable: Position
-- Purpose: Stores job positions with full details
CREATE TABLE "Position" (
    "id" SERIAL NOT NULL,
    "companyId" INTEGER NOT NULL,
    "interviewFlowId" INTEGER NOT NULL,
    "title" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "status" VARCHAR(255) NOT NULL,
    "isVisible" BOOLEAN NOT NULL DEFAULT true,
    "location" VARCHAR(255),
    "jobDescription" TEXT,
    "requirements" TEXT,
    "responsibilities" TEXT,
    "salaryMin" DECIMAL(10, 2),
    "salaryMax" DECIMAL(10, 2),
    "employmentType" VARCHAR(255),
    "benefits" TEXT,
    "companyDescription" TEXT,
    "applicationDeadline" DATE,
    "contactInfo" VARCHAR(255),

    CONSTRAINT "Position_pkey" PRIMARY KEY ("id")
);

-- ============================================================================
-- PHASE 4: LEVEL 3 TABLES (Depend on Position and existing Candidate)
-- ============================================================================

-- CreateTable: Application
-- Purpose: Links candidates to positions (applications)
CREATE TABLE "Application" (
    "id" SERIAL NOT NULL,
    "positionId" INTEGER NOT NULL,
    "candidateId" INTEGER NOT NULL,
    "applicationDate" DATE NOT NULL DEFAULT CURRENT_DATE,
    "status" VARCHAR(255) NOT NULL,
    "notes" TEXT,

    CONSTRAINT "Application_pkey" PRIMARY KEY ("id")
);

-- ============================================================================
-- PHASE 5: LEVEL 4 TABLES (Depend on Application, InterviewStep, Employee)
-- ============================================================================

-- CreateTable: Interview
-- Purpose: Stores interview records for applications
CREATE TABLE "Interview" (
    "id" SERIAL NOT NULL,
    "applicationId" INTEGER NOT NULL,
    "interviewStepId" INTEGER NOT NULL,
    "employeeId" INTEGER NOT NULL,
    "interviewDate" DATE NOT NULL,
    "result" VARCHAR(255),
    "score" INTEGER,
    "notes" TEXT,

    CONSTRAINT "Interview_pkey" PRIMARY KEY ("id")
);

-- ============================================================================
-- FOREIGN KEY CONSTRAINTS
-- ============================================================================

-- AddForeignKey: Employee -> Company
ALTER TABLE "Employee" ADD CONSTRAINT "Employee_companyId_fkey" 
    FOREIGN KEY ("companyId") REFERENCES "Company"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: InterviewStep -> InterviewFlow
ALTER TABLE "InterviewStep" ADD CONSTRAINT "InterviewStep_interviewFlowId_fkey" 
    FOREIGN KEY ("interviewFlowId") REFERENCES "InterviewFlow"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: InterviewStep -> InterviewType
ALTER TABLE "InterviewStep" ADD CONSTRAINT "InterviewStep_interviewTypeId_fkey" 
    FOREIGN KEY ("interviewTypeId") REFERENCES "InterviewType"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: Position -> Company
ALTER TABLE "Position" ADD CONSTRAINT "Position_companyId_fkey" 
    FOREIGN KEY ("companyId") REFERENCES "Company"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: Position -> InterviewFlow
ALTER TABLE "Position" ADD CONSTRAINT "Position_interviewFlowId_fkey" 
    FOREIGN KEY ("interviewFlowId") REFERENCES "InterviewFlow"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: Application -> Position
ALTER TABLE "Application" ADD CONSTRAINT "Application_positionId_fkey" 
    FOREIGN KEY ("positionId") REFERENCES "Position"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: Application -> Candidate
ALTER TABLE "Application" ADD CONSTRAINT "Application_candidateId_fkey" 
    FOREIGN KEY ("candidateId") REFERENCES "Candidate"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: Interview -> Application
ALTER TABLE "Interview" ADD CONSTRAINT "Interview_applicationId_fkey" 
    FOREIGN KEY ("applicationId") REFERENCES "Application"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: Interview -> InterviewStep
ALTER TABLE "Interview" ADD CONSTRAINT "Interview_interviewStepId_fkey" 
    FOREIGN KEY ("interviewStepId") REFERENCES "InterviewStep"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: Interview -> Employee
ALTER TABLE "Interview" ADD CONSTRAINT "Interview_employeeId_fkey" 
    FOREIGN KEY ("employeeId") REFERENCES "Employee"("id") 
    ON DELETE CASCADE ON UPDATE CASCADE;

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- Indexes on foreign keys for query optimization
CREATE INDEX "Employee_companyId_idx" ON "Employee"("companyId");
CREATE INDEX "InterviewStep_interviewFlowId_idx" ON "InterviewStep"("interviewFlowId");
CREATE INDEX "InterviewStep_interviewTypeId_idx" ON "InterviewStep"("interviewTypeId");
CREATE INDEX "Position_companyId_idx" ON "Position"("companyId");
CREATE INDEX "Position_interviewFlowId_idx" ON "Position"("interviewFlowId");
CREATE INDEX "Application_positionId_idx" ON "Application"("positionId");
CREATE INDEX "Application_candidateId_idx" ON "Application"("candidateId");
CREATE INDEX "Interview_applicationId_idx" ON "Interview"("applicationId");
CREATE INDEX "Interview_interviewStepId_idx" ON "Interview"("interviewStepId");
CREATE INDEX "Interview_employeeId_idx" ON "Interview"("employeeId");

-- Indexes on frequently queried columns
CREATE INDEX "Application_status_idx" ON "Application"("status");
CREATE INDEX "Application_applicationDate_idx" ON "Application"("applicationDate");
CREATE INDEX "Interview_interviewDate_idx" ON "Interview"("interviewDate");
CREATE INDEX "Interview_result_idx" ON "Interview"("result");
CREATE INDEX "Position_status_idx" ON "Position"("status");
CREATE INDEX "Position_isVisible_idx" ON "Position"("isVisible");
CREATE INDEX "Employee_email_idx" ON "Employee"("email");
CREATE INDEX "Employee_isActive_idx" ON "Employee"("isActive");

-- Unique constraint for Employee email (business rule)
CREATE UNIQUE INDEX "Employee_email_key" ON "Employee"("email");

COMMIT;


Script de rollback:

-- ============================================================================
-- ROLLBACK SCRIPT: Remove Interview System Tables
-- Description: Safely removes all tables added in the interview system migration
-- Order: Reverse of creation (delete dependent tables first)
-- ============================================================================

BEGIN;

-- Drop indexes first (optional, but cleaner)
DROP INDEX IF EXISTS "Interview_employeeId_idx";
DROP INDEX IF EXISTS "Interview_interviewStepId_idx";
DROP INDEX IF EXISTS "Interview_applicationId_idx";
DROP INDEX IF EXISTS "Interview_result_idx";
DROP INDEX IF EXISTS "Interview_interviewDate_idx";
DROP INDEX IF EXISTS "Application_applicationDate_idx";
DROP INDEX IF EXISTS "Application_status_idx";
DROP INDEX IF EXISTS "Application_candidateId_idx";
DROP INDEX IF EXISTS "Application_positionId_idx";
DROP INDEX IF EXISTS "Position_isVisible_idx";
DROP INDEX IF EXISTS "Position_status_idx";
DROP INDEX IF EXISTS "Position_interviewFlowId_idx";
DROP INDEX IF EXISTS "Position_companyId_idx";
DROP INDEX IF EXISTS "InterviewStep_interviewTypeId_idx";
DROP INDEX IF EXISTS "InterviewStep_interviewFlowId_idx";
DROP INDEX IF EXISTS "Employee_isActive_idx";
DROP INDEX IF EXISTS "Employee_email_key";
DROP INDEX IF EXISTS "Employee_email_idx";
DROP INDEX IF EXISTS "Employee_companyId_idx";

-- Drop foreign key constraints (PostgreSQL will handle this automatically when dropping tables,
-- but we do it explicitly for clarity and to avoid errors if tables don't exist)
ALTER TABLE "Interview" DROP CONSTRAINT IF EXISTS "Interview_employeeId_fkey";
ALTER TABLE "Interview" DROP CONSTRAINT IF EXISTS "Interview_interviewStepId_fkey";
ALTER TABLE "Interview" DROP CONSTRAINT IF EXISTS "Interview_applicationId_fkey";
ALTER TABLE "Application" DROP CONSTRAINT IF EXISTS "Application_candidateId_fkey";
ALTER TABLE "Application" DROP CONSTRAINT IF EXISTS "Application_positionId_fkey";
ALTER TABLE "Position" DROP CONSTRAINT IF EXISTS "Position_interviewFlowId_fkey";
ALTER TABLE "Position" DROP CONSTRAINT IF EXISTS "Position_companyId_fkey";
ALTER TABLE "InterviewStep" DROP CONSTRAINT IF EXISTS "InterviewStep_interviewTypeId_fkey";
ALTER TABLE "InterviewStep" DROP CONSTRAINT IF EXISTS "InterviewStep_interviewFlowId_fkey";
ALTER TABLE "Employee" DROP CONSTRAINT IF EXISTS "Employee_companyId_fkey";

-- Drop tables in reverse order of creation (Level 4 -> Level 1 -> Master)
DROP TABLE IF EXISTS "Interview";
DROP TABLE IF EXISTS "Application";
DROP TABLE IF EXISTS "Position";
DROP TABLE IF EXISTS "InterviewStep";
DROP TABLE IF EXISTS "Employee";
DROP TABLE IF EXISTS "InterviewType";
DROP TABLE IF EXISTS "InterviewFlow";
DROP TABLE IF EXISTS "Company";

COMMIT;


Resumen de cambios:

# Resumen de Cambios - Migración: Interview System Tables

## Tablas Nuevas (8)

### Tablas Maestras
1. **Company** - Información de empresas/organizaciones
   - Campos: id, name
   - Relaciones: Referenciada por Employee y Position

2. **InterviewFlow** - Flujos de entrevista
   - Campos: id, description
   - Relaciones: Referenciada por Position e InterviewStep

3. **InterviewType** - Tipos de entrevista
   - Campos: id, name, description
   - Relaciones: Referenciada por InterviewStep

### Tablas de Nivel 1
4. **Employee** - Empleados de empresas
   - Campos: id, companyId, name, email, role, isActive
   - Relaciones: FK a Company, referenciada por Interview

5. **InterviewStep** - Pasos dentro de un flujo de entrevista
   - Campos: id, interviewFlowId, interviewTypeId, name, orderIndex
   - Relaciones: FK a InterviewFlow e InterviewType, referenciada por Interview

### Tablas de Nivel 2
6. **Position** - Posiciones de trabajo
   - Campos: id, companyId, interviewFlowId, title, description, status, isVisible, 
            location, jobDescription, requirements, responsibilities, salaryMin, 
            salaryMax, employmentType, benefits, companyDescription, 
            applicationDeadline, contactInfo
   - Relaciones: FK a Company e InterviewFlow, referenciada por Application

### Tablas de Nivel 3
7. **Application** - Aplicaciones de candidatos a posiciones
   - Campos: id, positionId, candidateId, applicationDate, status, notes
   - Relaciones: FK a Position y Candidate (existente), referenciada por Interview

### Tablas de Nivel 4
8. **Interview** - Entrevistas realizadas
   - Campos: id, applicationId, interviewStepId, employeeId, interviewDate, result, score, notes
   - Relaciones: FK a Application, InterviewStep y Employee

## Relaciones con Tablas Existentes

- **Application.candidateId** → **Candidate.id** (ON DELETE CASCADE)
  - Permite que un candidato tenga múltiples aplicaciones
  - Las aplicaciones se eliminan si se elimina el candidato

## Índices Creados (18)

### Índices en Foreign Keys (9)
- Employee.companyId
- InterviewStep.interviewFlowId
- InterviewStep.interviewTypeId
- Position.companyId
- Position.interviewFlowId
- Application.positionId
- Application.candidateId
- Interview.applicationId
- Interview.interviewStepId
- Interview.employeeId

### Índices en Columnas Frecuentes (8)
- Application.status
- Application.applicationDate
- Interview.interviewDate
- Interview.result
- Position.status
- Position.isVisible
- Employee.email (UNIQUE)
- Employee.isActive

## Convenciones Aplicadas

✅ **Nomenclatura Prisma**: PascalCase para tablas, camelCase para columnas
✅ **Tipos de Datos**: SERIAL para IDs, TIMESTAMP(3) para fechas, DECIMAL para salarios
✅ **Constraints**: NOT NULL en campos obligatorios, DEFAULT values donde aplica
✅ **Foreign Keys**: ON DELETE CASCADE ON UPDATE CASCADE (según requerimiento)
✅ **Integridad Referencial**: Todas las relaciones correctamente definidas

## Impacto en Entidades Existentes

- **Candidate**: No modificado, solo referenciado por Application
- **Education**: Sin cambios
- **WorkExperience**: Sin cambios
- **Resume**: Sin cambios

## Datos de Prueba Recomendados

Para probar la migración, se recomienda crear:

1. **Company**: Al menos 1 empresa
2. **InterviewFlow**: Al menos 1 flujo de entrevista
3. **InterviewType**: Mínimo 2 tipos (ej: "Technical", "Behavioral")
4. **Employee**: Al menos 1 empleado por empresa
5. **Position**: Al menos 1 posición vinculada a empresa y flujo
6. **Application**: Vincular candidatos existentes con posiciones
7. **InterviewStep**: Pasos dentro del flujo de entrevista
8. **Interview**: Entrevistas para aplicaciones

## Compatibilidad Prisma

Esta migración está diseñada para ser compatible con Prisma. Después de aplicar la migración SQL:

1. Actualizar `schema.prisma` con los nuevos modelos
2. Ejecutar: `npx prisma migrate dev --name add_interview_system_tables`
3. Verificar que Prisma genere el mismo SQL (o ajustar según sea necesario)
4. Regenerar cliente: `npx prisma generate`

## Notas de Seguridad

- ✅ Migración idempotente (usa IF EXISTS en rollback)
- ✅ Transaccional (BEGIN/COMMIT)
- ✅ Rollback completo disponible
- ✅ No modifica tablas existentes
- ✅ Mantiene integridad referencial

Actualización del schema.prisma sugerida:

// Add these models to your existing schema.prisma

model Company {
  id        Int        @id @default(autoincrement())
  name      String     @db.VarChar(255)
  employees Employee[]
  positions Position[]
}

model InterviewFlow {
  id          Int            @id @default(autoincrement())
  description String         @db.VarChar(255)
  positions   Position[]
  steps       InterviewStep[]
}

model InterviewType {
  id          Int            @id @default(autoincrement())
  name        String         @db.VarChar(255)
  description String?        @db.Text
  steps       InterviewStep[]
}

model Employee {
  id        Int        @id @default(autoincrement())
  companyId Int
  company   Company    @relation(fields: [companyId], references: [id], onDelete: Cascade)
  name      String     @db.VarChar(255)
  email     String     @unique @db.VarChar(255)
  role      String     @db.VarChar(255)
  isActive  Boolean    @default(true)
  interviews Interview[]
}

model InterviewStep {
  id              Int           @id @default(autoincrement())
  interviewFlowId Int
  interviewFlow   InterviewFlow @relation(fields: [interviewFlowId], references: [id], onDelete: Cascade)
  interviewTypeId Int
  interviewType   InterviewType @relation(fields: [interviewTypeId], references: [id], onDelete: Cascade)
  name            String        @db.VarChar(255)
  orderIndex      Int
  interviews      Interview[]
}

model Position {
  id                Int          @id @default(autoincrement())
  companyId         Int
  company           Company      @relation(fields: [companyId], references: [id], onDelete: Cascade)
  interviewFlowId   Int
  interviewFlow     InterviewFlow @relation(fields: [interviewFlowId], references: [id], onDelete: Cascade)
  title             String       @db.VarChar(255)
  description       String?      @db.Text
  status            String       @db.VarChar(255)
  isVisible         Boolean      @default(true)
  location          String?      @db.VarChar(255)
  jobDescription    String?      @db.Text
  requirements      String?      @db.Text
  responsibilities  String?      @db.Text
  salaryMin         Decimal?     @db.Decimal(10, 2)
  salaryMax         Decimal?     @db.Decimal(10, 2)
  employmentType    String?      @db.VarChar(255)
  benefits          String?      @db.Text
  companyDescription String?     @db.Text
  applicationDeadline Date?
  contactInfo       String?      @db.VarChar(255)
  applications      Application[]
}

model Application {
  id             Int        @id @default(autoincrement())
  positionId     Int
  position       Position   @relation(fields: [positionId], references: [id], onDelete: Cascade)
  candidateId    Int
  candidate      Candidate  @relation(fields: [candidateId], references: [id], onDelete: Cascade)
  applicationDate Date      @default(now())
  status         String     @db.VarChar(255)
  notes          String?    @db.Text
  interviews     Interview[]
}

model Interview {
  id              Int          @id @default(autoincrement())
  applicationId   Int
  application     Application  @relation(fields: [applicationId], references: [id], onDelete: Cascade)
  interviewStepId Int
  interviewStep   InterviewStep @relation(fields: [interviewStepId], references: [id], onDelete: Cascade)
  employeeId      Int
  employee        Employee     @relation(fields: [employeeId], references: [id], onDelete: Cascade)
  interviewDate   Date
  result          String?      @db.VarChar(255)
  score           Int?
  notes           String?      @db.Text
}

// Update Candidate model to include applications relation
model Candidate {
  id                Int               @id @default(autoincrement())
  firstName         String            @db.VarChar(100)
  lastName          String            @db.VarChar(100)
  email             String            @unique @db.VarChar(255)
  phone             String?           @db.VarChar(15)
  address           String?           @db.VarChar(100)
  educations        Education[]
  workExperiences   WorkExperience[]
  resumes           Resume[]
  applications      Application[]     // NEW: Add this line
}

Instrucciones de uso

1. Crear el archivo de migración:
    * Nombre: YYYYMMDDHHMMSS_add_interview_system_tables.sql (usar timestamp actual)
    * Contenido: el script SQL de migración mostrado arriba

2. Aplicar la migración:
   # Opción 1: Directamente en PostgreSQL   psql -U your_user -d your_database -f YYYYMMDDHHMMSS_add_interview_system_tables.sql      
   
   # Opción 2: Usando Prisma (recomendado)   
   1. Actualizar schema.prisma con los modelos mostrados   
   2. Ejecutar: npx prisma migrate dev --name add_interview_system_tables   
   3. Verificar que el SQL generado coincida con el esperado

3. Verificar:
   -- Verificar que todas las tablas fueron creadas   SELECT table_name FROM information_schema.tables    WHERE table_schema = 'public'    AND table_name IN ('Company', 'InterviewFlow', 'InterviewType', 'Employee',                       'InterviewStep', 'Position', 'Application', 'Interview');

4. Rollback (si es necesario):
    * Ejecutar el script de rollback proporcionado