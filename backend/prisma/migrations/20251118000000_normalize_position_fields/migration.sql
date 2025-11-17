-- ============================================================================

-- MIGRATION: Normalize Position Fields

-- Description: Moves companyDescription to Company, removes redundant description

-- Priority: MEDIA (Normalización)

-- Dependencies: None

-- Rollback: Yes

-- ============================================================================



BEGIN;



-- Step 1: Add description column to Company if it doesn't exist

ALTER TABLE "Company" 

  ADD COLUMN IF NOT EXISTS "description" TEXT;



-- Step 2: Migrate companyDescription from Position to Company

-- This assumes each Position has a unique companyId

-- If multiple positions have different companyDescriptions, you'll need to handle this

UPDATE "Company" c

SET "description" = (

    SELECT DISTINCT p."companyDescription"

    FROM "Position" p

    WHERE p."companyId" = c.id

      AND p."companyDescription" IS NOT NULL

    LIMIT 1

)

WHERE EXISTS (

    SELECT 1 FROM "Position" p 

    WHERE p."companyId" = c.id 

      AND p."companyDescription" IS NOT NULL

);



-- Step 3: Remove companyDescription from Position

ALTER TABLE "Position" 

  DROP COLUMN IF EXISTS "companyDescription";



-- Step 4: Remove redundant description column (keep jobDescription)

-- WARNING: This will delete data. Make sure jobDescription has the correct data first.

-- Uncomment only if you're sure description is redundant:

-- ALTER TABLE "Position" DROP COLUMN IF EXISTS "description";



COMMIT;

