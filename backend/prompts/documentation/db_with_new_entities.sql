-- Script SQL generado desde diagrama Mermaid
-- Base de datos: PostgreSQL

-- Tabla COMPANY
CREATE TABLE COMPANY (
    id INTEGER PRIMARY KEY,
    name VARCHAR(255)
);

-- Tabla INTERVIEW_FLOW
CREATE TABLE INTERVIEW_FLOW (
    id INTEGER PRIMARY KEY,
    description VARCHAR(255)
);

-- Tabla INTERVIEW_TYPE
CREATE TABLE INTERVIEW_TYPE (
    id INTEGER PRIMARY KEY,
    name VARCHAR(255),
    description TEXT
);

-- Tabla EMPLOYEE
CREATE TABLE EMPLOYEE (
    id INTEGER PRIMARY KEY,
    company_id INTEGER,
    name VARCHAR(255),
    email VARCHAR(255),
    role VARCHAR(255),
    is_active BOOLEAN,
    FOREIGN KEY (company_id) REFERENCES COMPANY(id)
);

-- Tabla POSITION
CREATE TABLE POSITION (
    id INTEGER PRIMARY KEY,
    company_id INTEGER,
    interview_flow_id INTEGER,
    title VARCHAR(255),
    description TEXT,
    status VARCHAR(255),
    is_visible BOOLEAN,
    location VARCHAR(255),
    job_description TEXT,
    requirements TEXT,
    responsibilities TEXT,
    salary_min NUMERIC,
    salary_max NUMERIC,
    employment_type VARCHAR(255),
    benefits TEXT,
    company_description TEXT,
    application_deadline DATE,
    contact_info VARCHAR(255),
    FOREIGN KEY (company_id) REFERENCES COMPANY(id),
    FOREIGN KEY (interview_flow_id) REFERENCES INTERVIEW_FLOW(id)
);

-- Tabla INTERVIEW_STEP
CREATE TABLE INTERVIEW_STEP (
    id INTEGER PRIMARY KEY,
    interview_flow_id INTEGER,
    interview_type_id INTEGER,
    name VARCHAR(255),
    order_index INTEGER,
    FOREIGN KEY (interview_flow_id) REFERENCES INTERVIEW_FLOW(id),
    FOREIGN KEY (interview_type_id) REFERENCES INTERVIEW_TYPE(id)
);

-- Tabla CANDIDATE
CREATE TABLE CANDIDATE (
    id INTEGER PRIMARY KEY,
    firstName VARCHAR(255),
    lastName VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(255),
    address VARCHAR(255)
);

-- Tabla APPLICATION
CREATE TABLE APPLICATION (
    id INTEGER PRIMARY KEY,
    position_id INTEGER,
    candidate_id INTEGER,
    application_date DATE,
    status VARCHAR(255),
    notes TEXT,
    FOREIGN KEY (position_id) REFERENCES POSITION(id),
    FOREIGN KEY (candidate_id) REFERENCES CANDIDATE(id)
);

-- Tabla INTERVIEW
CREATE TABLE INTERVIEW (
    id INTEGER PRIMARY KEY,
    application_id INTEGER,
    interview_step_id INTEGER,
    employee_id INTEGER,
    interview_date DATE,
    result VARCHAR(255),
    score INTEGER,
    notes TEXT,
    FOREIGN KEY (application_id) REFERENCES APPLICATION(id),
    FOREIGN KEY (interview_step_id) REFERENCES INTERVIEW_STEP(id),
    FOREIGN KEY (employee_id) REFERENCES EMPLOYEE(id)
);