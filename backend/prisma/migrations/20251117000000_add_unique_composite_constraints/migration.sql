-- ============================================================================

-- MIGRATION: Add Unique Composite Constraints

-- Description: Adds unique constraints to prevent duplicate records

-- Priority: ALTA (Integridad)

-- Dependencies: None

-- Rollback: Yes

-- ============================================================================



BEGIN;



-- Validate data before adding constraints

DO $$

DECLARE

    dup_app_count INTEGER;

    dup_int_count INTEGER;

    dup_step_count INTEGER;

BEGIN

    -- Check for duplicate Applications

    SELECT COUNT(*) INTO dup_app_count

    FROM (

        SELECT "positionId", "candidateId", COUNT(*) as cnt

        FROM "Application"

        GROUP BY "positionId", "candidateId"

        HAVING COUNT(*) > 1

    ) duplicates;

    

    -- Check for duplicate Interviews

    SELECT COUNT(*) INTO dup_int_count

    FROM (

        SELECT "applicationId", "interviewStepId", COUNT(*) as cnt

        FROM "Interview"

        GROUP BY "applicationId", "interviewStepId"

        HAVING COUNT(*) > 1

    ) duplicates;

    

    -- Check for duplicate InterviewSteps

    SELECT COUNT(*) INTO dup_step_count

    FROM (

        SELECT "interviewFlowId", "orderIndex", COUNT(*) as cnt

        FROM "InterviewStep"

        GROUP BY "interviewFlowId", "orderIndex"

        HAVING COUNT(*) > 1

    ) duplicates;

    

    IF dup_app_count > 0 THEN

        RAISE EXCEPTION 'Duplicate Applications found: %. Please clean up before migration.', dup_app_count;

    END IF;

    

    IF dup_int_count > 0 THEN

        RAISE EXCEPTION 'Duplicate Interviews found: %. Please clean up before migration.', dup_int_count;

    END IF;

    

    IF dup_step_count > 0 THEN

        RAISE EXCEPTION 'Duplicate InterviewSteps found: %. Please clean up before migration.', dup_step_count;

    END IF;

END $$;



-- Add unique constraint on Application

CREATE UNIQUE INDEX IF NOT EXISTS "Application_positionId_candidateId_key" 

  ON "Application"("positionId", "candidateId");



-- Add unique constraint on Interview

CREATE UNIQUE INDEX IF NOT EXISTS "Interview_applicationId_interviewStepId_key" 

  ON "Interview"("applicationId", "interviewStepId");



-- Add unique constraint on InterviewStep

CREATE UNIQUE INDEX IF NOT EXISTS "InterviewStep_interviewFlowId_orderIndex_key" 

  ON "InterviewStep"("interviewFlowId", "orderIndex");



COMMIT;

