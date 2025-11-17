-- ============================================================================

-- MIGRATION: Create ENUM Types

-- Description: Creates PostgreSQL ENUM types for status fields

-- Priority: ALTA (Consistencia)

-- Dependencies: None

-- Rollback: Yes

-- ============================================================================



BEGIN;



-- Create ApplicationStatus enum

DO $$ BEGIN

    CREATE TYPE "ApplicationStatus" AS ENUM (

        'PENDING',

        'REVIEWING',

        'INTERVIEWING',

        'OFFERED',

        'ACCEPTED',

        'REJECTED',

        'WITHDRAWN'

    );

EXCEPTION

    WHEN duplicate_object THEN null;

END $$;



-- Create PositionStatus enum

DO $$ BEGIN

    CREATE TYPE "PositionStatus" AS ENUM (

        'DRAFT',

        'PUBLISHED',

        'CLOSED',

        'ARCHIVED'

    );

EXCEPTION

    WHEN duplicate_object THEN null;

END $$;



-- Create InterviewResult enum

DO $$ BEGIN

    CREATE TYPE "InterviewResult" AS ENUM (

        'PENDING',

        'PASSED',

        'FAILED',

        'CANCELLED',

        'RESCHEDULED'

    );

EXCEPTION

    WHEN duplicate_object THEN null;

END $$;



-- Create EmployeeRole enum

DO $$ BEGIN

    CREATE TYPE "EmployeeRole" AS ENUM (

        'RECRUITER',

        'HIRING_MANAGER',

        'INTERVIEWER',

        'ADMIN'

    );

EXCEPTION

    WHEN duplicate_object THEN null;

END $$;



COMMIT;

