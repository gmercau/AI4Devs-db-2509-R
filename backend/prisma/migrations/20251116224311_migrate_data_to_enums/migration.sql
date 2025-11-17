-- ============================================================================
-- MIGRATION: Migrate Data to ENUMs
-- Description: Converts VARCHAR status fields to ENUM types
-- Priority: ALTA (Consistencia)
-- Dependencies: Phase 5 (ENUMs must exist)
-- Rollback: Yes (converts back to VARCHAR)
-- ============================================================================

BEGIN;

-- Step 1: Add temporary columns with ENUM type
ALTER TABLE "Application" 
  ADD COLUMN "status_new" "ApplicationStatus";

ALTER TABLE "Position" 
  ADD COLUMN "status_new" "PositionStatus";

ALTER TABLE "Interview" 
  ADD COLUMN "result_new" "InterviewResult";

ALTER TABLE "Employee" 
  ADD COLUMN "role_new" "EmployeeRole";

-- Step 2: Migrate Application status
-- Map common status values to enum (adjust based on your actual data)
UPDATE "Application" 
SET "status_new" = CASE
    WHEN UPPER(TRIM("status")) IN ('PENDING', 'PENDIENTE') THEN 'PENDING'::"ApplicationStatus"
    WHEN UPPER(TRIM("status")) IN ('REVIEWING', 'REVISANDO', 'IN_REVIEW') THEN 'REVIEWING'::"ApplicationStatus"
    WHEN UPPER(TRIM("status")) IN ('INTERVIEWING', 'ENTREVISTANDO', 'IN_INTERVIEW') THEN 'INTERVIEWING'::"ApplicationStatus"
    WHEN UPPER(TRIM("status")) IN ('OFFERED', 'OFERTA', 'OFFER') THEN 'OFFERED'::"ApplicationStatus"
    WHEN UPPER(TRIM("status")) IN ('ACCEPTED', 'ACEPTADA', 'ACCEPT') THEN 'ACCEPTED'::"ApplicationStatus"
    WHEN UPPER(TRIM("status")) IN ('REJECTED', 'RECHAZADA', 'REJECT') THEN 'REJECTED'::"ApplicationStatus"
    WHEN UPPER(TRIM("status")) IN ('WITHDRAWN', 'RETIRADA', 'WITHDRAW') THEN 'WITHDRAWN'::"ApplicationStatus"
    ELSE 'PENDING'::"ApplicationStatus"  -- Default for unknown values
END
WHERE "status" IS NOT NULL;

-- Step 3: Migrate Position status
UPDATE "Position" 
SET "status_new" = CASE
    WHEN UPPER(TRIM("status")) IN ('DRAFT', 'BORRADOR') THEN 'DRAFT'::"PositionStatus"
    WHEN UPPER(TRIM("status")) IN ('PUBLISHED', 'PUBLICADA', 'ACTIVE', 'ACTIVA') THEN 'PUBLISHED'::"PositionStatus"
    WHEN UPPER(TRIM("status")) IN ('CLOSED', 'CERRADA', 'CLOSED') THEN 'CLOSED'::"PositionStatus"
    WHEN UPPER(TRIM("status")) IN ('ARCHIVED', 'ARCHIVADA') THEN 'ARCHIVED'::"PositionStatus"
    ELSE 'DRAFT'::"PositionStatus"  -- Default for unknown values
END
WHERE "status" IS NOT NULL;

-- Step 4: Migrate Interview result
UPDATE "Interview" 
SET "result_new" = CASE
    WHEN UPPER(TRIM("result")) IN ('PENDING', 'PENDIENTE') THEN 'PENDING'::"InterviewResult"
    WHEN UPPER(TRIM("result")) IN ('PASSED', 'APROBADA', 'PASS', 'PASSED') THEN 'PASSED'::"InterviewResult"
    WHEN UPPER(TRIM("result")) IN ('FAILED', 'RECHAZADA', 'FAIL') THEN 'FAILED'::"InterviewResult"
    WHEN UPPER(TRIM("result")) IN ('CANCELLED', 'CANCELADA', 'CANCEL') THEN 'CANCELLED'::"InterviewResult"
    WHEN UPPER(TRIM("result")) IN ('RESCHEDULED', 'REPROGRAMADA', 'RESCHEDULE') THEN 'RESCHEDULED'::"InterviewResult"
    ELSE NULL  -- Keep NULL for unknown values
END
WHERE "result" IS NOT NULL;

-- Step 5: Migrate Employee role
UPDATE "Employee" 
SET "role_new" = CASE
    WHEN UPPER(TRIM("role")) IN ('RECRUITER', 'RECLUTADOR') THEN 'RECRUITER'::"EmployeeRole"
    WHEN UPPER(TRIM("role")) IN ('HIRING_MANAGER', 'GERENTE_CONTRATACION', 'HIRING MANAGER') THEN 'HIRING_MANAGER'::"EmployeeRole"
    WHEN UPPER(TRIM("role")) IN ('INTERVIEWER', 'ENTREVISTADOR') THEN 'INTERVIEWER'::"EmployeeRole"
    WHEN UPPER(TRIM("role")) IN ('ADMIN', 'ADMINISTRADOR', 'ADMINISTRATOR') THEN 'ADMIN'::"EmployeeRole"
    ELSE 'RECRUITER'::"EmployeeRole"  -- Default for unknown values
END
WHERE "role" IS NOT NULL;

-- Step 6: Verify migration (check for NULLs that shouldn't exist)
DO $$
DECLARE
    app_null_count INTEGER;
    pos_null_count INTEGER;
    emp_null_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO app_null_count FROM "Application" WHERE "status_new" IS NULL;
    SELECT COUNT(*) INTO pos_null_count FROM "Position" WHERE "status_new" IS NULL;
    SELECT COUNT(*) INTO emp_null_count FROM "Employee" WHERE "role_new" IS NULL;
    
    IF app_null_count > 0 OR pos_null_count > 0 OR emp_null_count > 0 THEN
        RAISE EXCEPTION 'Migration incomplete: NULL values found. App: %, Pos: %, Emp: %', 
            app_null_count, pos_null_count, emp_null_count;
    END IF;
END $$;

-- Step 7: Drop old columns and rename new ones
ALTER TABLE "Application" 
  DROP COLUMN "status";
ALTER TABLE "Application" 
  RENAME COLUMN "status_new" TO "status";

ALTER TABLE "Position" 
  DROP COLUMN "status";
ALTER TABLE "Position" 
  RENAME COLUMN "status_new" TO "status";

ALTER TABLE "Interview" 
  DROP COLUMN "result";
ALTER TABLE "Interview" 
  RENAME COLUMN "result_new" TO "result";

ALTER TABLE "Employee" 
  DROP COLUMN "role";
ALTER TABLE "Employee" 
  RENAME COLUMN "role_new" TO "role";

-- Step 8: Set NOT NULL constraints and defaults
ALTER TABLE "Application" 
  ALTER COLUMN "status" SET NOT NULL,
  ALTER COLUMN "status" SET DEFAULT 'PENDING'::"ApplicationStatus";

ALTER TABLE "Position" 
  ALTER COLUMN "status" SET NOT NULL,
  ALTER COLUMN "status" SET DEFAULT 'DRAFT'::"PositionStatus";

ALTER TABLE "Employee" 
  ALTER COLUMN "role" SET NOT NULL,
  ALTER COLUMN "role" SET DEFAULT 'RECRUITER'::"EmployeeRole";

COMMIT;

