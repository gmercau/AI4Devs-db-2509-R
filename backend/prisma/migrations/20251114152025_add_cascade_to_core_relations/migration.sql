-- ============================================================================

-- MIGRATION: Add CASCADE to Core Relations

-- Description: Updates foreign key constraints to use CASCADE on delete

--              for Education, WorkExperience, and Resume

-- Priority: ALTA (Integridad referencial)

-- Dependencies: None

-- Rollback: Yes

-- ============================================================================

BEGIN;

-- Drop existing foreign key constraints

ALTER TABLE "Education" 

  DROP CONSTRAINT IF EXISTS "Education_candidateId_fkey";

ALTER TABLE "WorkExperience" 

  DROP CONSTRAINT IF EXISTS "WorkExperience_candidateId_fkey";

ALTER TABLE "Resume" 

  DROP CONSTRAINT IF EXISTS "Resume_candidateId_fkey";

-- Recreate with CASCADE

ALTER TABLE "Education" 

  ADD CONSTRAINT "Education_candidateId_fkey" 

  FOREIGN KEY ("candidateId") 

  REFERENCES "Candidate"("id") 

  ON DELETE CASCADE 

  ON UPDATE CASCADE;

ALTER TABLE "WorkExperience" 

  ADD CONSTRAINT "WorkExperience_candidateId_fkey" 

  FOREIGN KEY ("candidateId") 

  REFERENCES "Candidate"("id") 

  ON DELETE CASCADE 

  ON UPDATE CASCADE;

ALTER TABLE "Resume" 

  ADD CONSTRAINT "Resume_candidateId_fkey" 

  FOREIGN KEY ("candidateId") 

  REFERENCES "Candidate"("id") 

  ON DELETE CASCADE 

  ON UPDATE CASCADE;

COMMIT;

