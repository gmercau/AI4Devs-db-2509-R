-- ============================================================================

-- MIGRATION: Add Timestamps to All Tables

-- Description: Adds createdAt and updatedAt columns to all existing tables

-- Priority: ALTA (Base para auditoría)

-- Dependencies: None

-- Rollback: Yes

-- ============================================================================



BEGIN;



-- Add timestamps to Candidate

ALTER TABLE "Candidate" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to Education

ALTER TABLE "Education" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to WorkExperience

ALTER TABLE "WorkExperience" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to Resume

ALTER TABLE "Resume" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to Company

ALTER TABLE "Company" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to InterviewFlow

ALTER TABLE "InterviewFlow" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to InterviewType

ALTER TABLE "InterviewType" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to Employee

ALTER TABLE "Employee" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to InterviewStep

ALTER TABLE "InterviewStep" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to Position

ALTER TABLE "Position" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to Application

ALTER TABLE "Application" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Add timestamps to Interview

ALTER TABLE "Interview" 

  ADD COLUMN IF NOT EXISTS "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

  ADD COLUMN IF NOT EXISTS "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;



-- Create function to update updatedAt automatically

CREATE OR REPLACE FUNCTION update_updated_at_column()

RETURNS TRIGGER AS $$

BEGIN

    NEW."updatedAt" = CURRENT_TIMESTAMP;

    RETURN NEW;

END;

$$ language 'plpgsql';



-- Create triggers for updatedAt (only if they don't exist)

DO $$

DECLARE

    table_name TEXT;

BEGIN

    FOR table_name IN 

        SELECT unnest(ARRAY[

            'Candidate', 'Education', 'WorkExperience', 'Resume',

            'Company', 'InterviewFlow', 'InterviewType', 'Employee',

            'InterviewStep', 'Position', 'Application', 'Interview'

        ])

    LOOP

        EXECUTE format('

            DROP TRIGGER IF EXISTS update_%s_updated_at ON "%s";

            CREATE TRIGGER update_%s_updated_at

                BEFORE UPDATE ON "%s"

                FOR EACH ROW

                EXECUTE FUNCTION update_updated_at_column();

        ', table_name, table_name, table_name, table_name);

    END LOOP;

END $$;



COMMIT;

