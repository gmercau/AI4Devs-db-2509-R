erDiagram

  %% ============================
  %% CANDIDATE & RELATED MODELS
  %% ============================
  Candidate {
    Int id PK
    String firstName
    String lastName
    String email
    String phone
    String address
    DateTime createdAt
    DateTime updatedAt
  }

  Education {
    Int id PK
    String institution
    String title
    DateTime startDate
    DateTime endDate
    Int candidateId FK
    DateTime createdAt
    DateTime updatedAt
  }

  WorkExperience {
    Int id PK
    String company
    String position
    String description
    DateTime startDate
    DateTime endDate
    Int candidateId FK
    DateTime createdAt
    DateTime updatedAt
  }

  Resume {
    Int id PK
    String filePath
    String fileType
    DateTime uploadDate
    Int candidateId FK
    DateTime createdAt
    DateTime updatedAt
  }

  Candidate ||--o{ Education : "educations"
  Candidate ||--o{ WorkExperience : "workExperiences"
  Candidate ||--o{ Resume : "resumes"


  %% ============================
  %% COMPANY & EMPLOYEE MODELS
  %% ============================
  Company {
    Int id PK
    String name
    String description
    DateTime createdAt
    DateTime updatedAt
  }

  Employee {
    Int id PK
    Int companyId FK
    String name
    String email
    EmployeeRole role
    Boolean isActive
    DateTime createdAt
    DateTime updatedAt
  }

  Company ||--o{ Employee : "employees"


  %% ============================
  %% POSITION & APPLICATION MODELS
  %% ============================
  Position {
    Int id PK
    Int companyId FK
    Int interviewFlowId FK
    String title
    String jobDescription
    PositionStatus status
    Boolean isVisible
    String location
    String requirements
    String responsibilities
    Decimal salaryMin
    Decimal salaryMax
    String employmentType
    String benefits
    DateTime applicationDeadline
    String contactInfo
    DateTime createdAt
    DateTime updatedAt
  }

  Application {
    Int id PK
    Int positionId FK
    Int candidateId FK
    DateTime applicationDate
    ApplicationStatus status
    String notes
    DateTime createdAt
    DateTime updatedAt
  }

  Company ||--o{ Position : "positions"
  Position ||--o{ Application : "applications"
  Candidate ||--o{ Application : "applications"


  %% ============================
  %% INTERVIEW SYSTEM MODELS
  %% ============================
  InterviewFlow {
    Int id PK
    String description
    DateTime createdAt
    DateTime updatedAt
  }

  InterviewType {
    Int id PK
    String name
    String description
    DateTime createdAt
    DateTime updatedAt
  }

  InterviewStep {
    Int id PK
    Int interviewFlowId FK
    Int interviewTypeId FK
    String name
    Int orderIndex
    DateTime createdAt
    DateTime updatedAt
  }

  Interview {
    Int id PK
    Int applicationId FK
    Int interviewStepId FK
    Int employeeId FK
    DateTime interviewDate
    InterviewResult result
    Int score
    String notes
    DateTime createdAt
    DateTime updatedAt
  }

  InterviewFlow ||--o{ InterviewStep : "steps"
  InterviewType ||--o{ InterviewStep : "steps"
  InterviewStep ||--o{ Interview : "interviews"
  Application ||--o{ Interview : "interviews"
  Employee ||--o{ Interview : "interviews"

  InterviewFlow ||--o{ Position : "positions"
