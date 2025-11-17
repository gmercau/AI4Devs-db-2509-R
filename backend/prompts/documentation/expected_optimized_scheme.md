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