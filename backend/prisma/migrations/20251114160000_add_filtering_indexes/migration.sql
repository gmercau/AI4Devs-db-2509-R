-- ============================================================================

-- MIGRATION: Add Filtering Indexes

-- Description: Creates indexes on frequently filtered columns

-- Priority: MEDIA (Rendimiento)

-- Dependencies: None

-- Rollback: Yes

-- ============================================================================



BEGIN;



-- Candidate indexes

CREATE INDEX IF NOT EXISTS "Candidate_email_idx" ON "Candidate"("email");

CREATE INDEX IF NOT EXISTS "Candidate_name_idx" ON "Candidate"("firstName", "lastName");



-- Education indexes

CREATE INDEX IF NOT EXISTS "Education_startDate_idx" ON "Education"("startDate");



-- WorkExperience indexes

CREATE INDEX IF NOT EXISTS "WorkExperience_startDate_idx" ON "WorkExperience"("startDate");



-- Resume indexes

CREATE INDEX IF NOT EXISTS "Resume_uploadDate_idx" ON "Resume"("uploadDate");



-- Employee indexes

CREATE INDEX IF NOT EXISTS "Employee_email_idx" ON "Employee"("email");

CREATE INDEX IF NOT EXISTS "Employee_isActive_idx" ON "Employee"("isActive");

CREATE INDEX IF NOT EXISTS "Employee_companyId_isActive_idx" ON "Employee"("companyId", "isActive");



-- Position indexes

CREATE INDEX IF NOT EXISTS "Position_status_idx" ON "Position"("status");

CREATE INDEX IF NOT EXISTS "Position_isVisible_idx" ON "Position"("isVisible");

CREATE INDEX IF NOT EXISTS "Position_status_isVisible_idx" ON "Position"("status", "isVisible");

CREATE INDEX IF NOT EXISTS "Position_companyId_status_idx" ON "Position"("companyId", "status");

CREATE INDEX IF NOT EXISTS "Position_applicationDeadline_idx" ON "Position"("applicationDeadline");

CREATE INDEX IF NOT EXISTS "Position_title_idx" ON "Position"("title");



-- Application indexes

CREATE INDEX IF NOT EXISTS "Application_status_idx" ON "Application"("status");

CREATE INDEX IF NOT EXISTS "Application_applicationDate_idx" ON "Application"("applicationDate");

CREATE INDEX IF NOT EXISTS "Application_positionId_status_idx" ON "Application"("positionId", "status");

CREATE INDEX IF NOT EXISTS "Application_candidateId_status_idx" ON "Application"("candidateId", "status");



-- Interview indexes

CREATE INDEX IF NOT EXISTS "Interview_interviewDate_idx" ON "Interview"("interviewDate");

CREATE INDEX IF NOT EXISTS "Interview_result_idx" ON "Interview"("result");

CREATE INDEX IF NOT EXISTS "Interview_employeeId_interviewDate_idx" ON "Interview"("employeeId", "interviewDate");



-- InterviewStep indexes

CREATE INDEX IF NOT EXISTS "InterviewStep_interviewFlowId_orderIndex_idx" ON "InterviewStep"("interviewFlowId", "orderIndex");



-- InterviewType indexes

CREATE INDEX IF NOT EXISTS "InterviewType_name_idx" ON "InterviewType"("name");



-- Company indexes

CREATE INDEX IF NOT EXISTS "Company_name_idx" ON "Company"("name");



COMMIT;

