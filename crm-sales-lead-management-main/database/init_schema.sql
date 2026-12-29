-- ============================================================================
-- Customer Relationship and Sales Lead Management System (SalesDesk)
-- Repeatable, Non-Destructive MySQL 8.0 Schema Initialization Script
-- ============================================================================
-- Safe to run repeatedly:
--   - Does NOT drop, truncate, or modify any existing databases or tables.
--   - Creates crm_lead_db and its 5 InnoDB tables only if they do not exist.
--   - Safely adds idx_companies_status if upgrading from original schema.sql.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS crm_lead_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE crm_lead_db;

-- ----------------------------------------------------------------------------
-- 1. companies (Master client / prospect organizations)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS companies (
    company_id   BIGINT       NOT NULL AUTO_INCREMENT,
    company_name VARCHAR(150) NOT NULL,
    industry     VARCHAR(100) NOT NULL,
    website      VARCHAR(200) NULL,
    city         VARCHAR(100) NOT NULL,
    phone        VARCHAR(20)  NOT NULL,
    status       VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT pk_companies PRIMARY KEY (company_id),
    CONSTRAINT uq_companies_name UNIQUE (company_name),
    CONSTRAINT chk_companies_status CHECK (status IN ('ACTIVE', 'INACTIVE')),
    INDEX idx_companies_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. contacts (People belonging to a company)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS contacts (
    contact_id  BIGINT       NOT NULL AUTO_INCREMENT,
    company_id  BIGINT       NOT NULL,
    first_name  VARCHAR(80)  NOT NULL,
    last_name   VARCHAR(80)  NOT NULL,
    designation VARCHAR(100) NULL,
    email       VARCHAR(150) NOT NULL,
    phone       VARCHAR(20)  NOT NULL,
    CONSTRAINT pk_contacts PRIMARY KEY (contact_id),
    CONSTRAINT uq_contacts_email UNIQUE (email),
    CONSTRAINT fk_contacts_company FOREIGN KEY (company_id)
        REFERENCES companies (company_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    INDEX idx_contacts_company_id (company_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. leads (Sales leads linked to a company and optionally a contact)
--    Note: Named 'leads' because LEAD is a reserved keyword in MySQL 8.0+.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS leads (
    lead_id      BIGINT       NOT NULL AUTO_INCREMENT,
    lead_source  VARCHAR(60)  NOT NULL,
    company_id   BIGINT       NOT NULL,
    contact_id   BIGINT       NULL,
    assigned_to  VARCHAR(100) NOT NULL,
    created_date DATE         NOT NULL,
    status       VARCHAR(30)  NOT NULL DEFAULT 'NEW',
    rating       VARCHAR(20)  NOT NULL DEFAULT 'WARM',
    notes        TEXT         NULL,
    CONSTRAINT pk_leads PRIMARY KEY (lead_id),
    CONSTRAINT fk_leads_company FOREIGN KEY (company_id)
        REFERENCES companies (company_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_leads_contact FOREIGN KEY (contact_id)
        REFERENCES contacts (contact_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_leads_status CHECK (status IN ('NEW', 'CONTACTED', 'QUALIFIED', 'UNQUALIFIED', 'ARCHIVED')),
    CONSTRAINT chk_leads_rating CHECK (rating IN ('HOT', 'WARM', 'COLD')),
    INDEX idx_leads_company_id (company_id),
    INDEX idx_leads_contact_id (contact_id),
    INDEX idx_leads_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. activities (Follow-up calls, meetings, emails, demos tied to a lead)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS activities (
    activity_id    BIGINT       NOT NULL AUTO_INCREMENT,
    lead_id        BIGINT       NOT NULL,
    activity_type  VARCHAR(30)  NOT NULL,
    subject        VARCHAR(150) NOT NULL,
    due_date       DATETIME     NOT NULL,
    completed_date DATETIME     NULL,
    outcome        VARCHAR(150) NULL,
    notes          TEXT         NULL,
    CONSTRAINT pk_activities PRIMARY KEY (activity_id),
    CONSTRAINT fk_activities_lead FOREIGN KEY (lead_id)
        REFERENCES leads (lead_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_activities_type CHECK (activity_type IN ('CALL', 'MEETING', 'EMAIL', 'FOLLOW_UP', 'DEMO')),
    INDEX idx_activities_lead_id (lead_id),
    INDEX idx_activities_due_date (due_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. opportunities (Pipeline deals generated from qualified leads)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS opportunities (
    opportunity_id      BIGINT         NOT NULL AUTO_INCREMENT,
    lead_id             BIGINT         NOT NULL,
    opportunity_name    VARCHAR(150)   NOT NULL,
    estimated_value     DECIMAL(12, 2) NOT NULL,
    expected_close_date DATE           NOT NULL,
    stage               VARCHAR(30)    NOT NULL DEFAULT 'DISCOVERY',
    probability         INT            NOT NULL DEFAULT 25,
    CONSTRAINT pk_opportunities PRIMARY KEY (opportunity_id),
    CONSTRAINT fk_opportunities_lead FOREIGN KEY (lead_id)
        REFERENCES leads (lead_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_opportunities_value CHECK (estimated_value >= 0),
    CONSTRAINT chk_opportunities_stage CHECK (stage IN ('DISCOVERY', 'PROPOSAL', 'NEGOTIATION', 'CLOSED_WON', 'CLOSED_LOST')),
    CONSTRAINT chk_opportunities_prob CHECK (probability BETWEEN 0 AND 100),
    INDEX idx_opportunities_lead_id (lead_id),
    INDEX idx_opportunities_stage (stage)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Safe upgrade: ensure idx_companies_status exists if companies table was
-- previously created using the original database/schema.sql script.
-- ----------------------------------------------------------------------------
SET @idx_exists := (
    SELECT COUNT(*)
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = 'crm_lead_db'
      AND TABLE_NAME = 'companies'
      AND INDEX_NAME = 'idx_companies_status'
);

SET @ddl_stmt := IF(
    @idx_exists = 0,
    'CREATE INDEX idx_companies_status ON companies (status)',
    'SELECT ''idx_companies_status already exists'' AS info'
);

PREPARE stmt FROM @ddl_stmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
