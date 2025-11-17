-- ============================================================================

-- MIGRATION: Add Indexes on Foreign Keys

-- Description: Creates indexes on all foreign key columns for query optimization

-- Priority: ALTA (Rendimiento)

-- Dependencies: None

-- Rollback: Yes

-- ============================================================================



BEGIN;



-- Core tables foreign key indexes

CREATE INDEX IF NOT EXISTS "Education_candidateId_idx" ON "Education"("candidateId");

CREATE INDEX IF NOT EXISTS "WorkExperience_candidateId_idx" ON "WorkExperience"("candidateId");

CREATE INDEX IF NOT EXISTS "Resume_candidateId_idx" ON "Resume"("candidateId");



-- Employee indexes

CREATE INDEX IF NOT EXISTS "Employee_companyId_idx" ON "Employee"("companyId");



-- InterviewStep indexes

CREATE INDEX IF NOT EXISTS "InterviewStep_interviewFlowId_idx" ON "InterviewStep"("interviewFlowId");

CREATE INDEX IF NOT EXISTS "InterviewStep_interviewTypeId_idx" ON "InterviewStep"("interviewTypeId");



-- Position indexes

CREATE INDEX IF NOT EXISTS "Position_companyId_idx" ON "Position"("companyId");

CREATE INDEX IF NOT EXISTS "Position_interviewFlowId_idx" ON "Position"("interviewFlowId");



-- Application indexes

CREATE INDEX IF NOT EXISTS "Application_positionId_idx" ON "Application"("positionId");

CREATE INDEX IF NOT EXISTS "Application_candidateId_idx" ON "Application"("candidateId");



-- Interview indexes

CREATE INDEX IF NOT EXISTS "Interview_applicationId_idx" ON "Interview"("applicationId");

CREATE INDEX IF NOT EXISTS "Interview_interviewStepId_idx" ON "Interview"("interviewStepId");

CREATE INDEX IF NOT EXISTS "Interview_employeeId_idx" ON "Interview"("employeeId");



COMMIT;

