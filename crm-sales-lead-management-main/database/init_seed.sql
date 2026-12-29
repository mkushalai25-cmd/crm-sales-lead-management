-- ============================================================================
-- Customer Relationship and Sales Lead Management System (SalesDesk)
-- Repeatable, Non-Destructive Expanded Demo Seed Script (Option B)
-- ============================================================================
-- Run AFTER database/init_schema.sql.
-- Safe to run repeatedly:
--   - Does NOT truncate, delete, or overwrite existing records.
--   - Preserves ALL original project-report sample records verbatim.
--   - Uses natural-key lookups & NOT EXISTS guards so re-runs insert 0 dupes.
--
-- Target totals (on a fresh database):
--   companies     : 12 (10 ACTIVE, 2 INACTIVE unreferenced for delete testing)
--   contacts      : 22 (multiple unreferenced contacts for delete testing)
--   leads         : 20 (NEW:4, CONTACTED:4, QUALIFIED:8, UNQUALIFIED:2, ARCHIVED:2)
--   activities    : 28 (12 completed, 6 overdue, 10 upcoming as of 2026-12-29)
--   opportunities : 14 (DISCOVERY:3, PROPOSAL:3, NEGOTIATION:3, CLOSED_WON:3, CLOSED_LOST:2)
-- ============================================================================

USE crm_lead_db;

-- ----------------------------------------------------------------------------
-- 1. COMPANIES (5 original report records + 7 expanded demo records)
-- ----------------------------------------------------------------------------
INSERT INTO companies (company_name, industry, website, city, phone, status)
SELECT src.company_name, src.industry, src.website, src.city, src.phone, src.status
FROM (
    -- Original report sample records
    SELECT 'Apex Tech Solutions'       AS company_name, 'Information Technology' AS industry, 'https://apextech.example.com'     AS website, 'Bengaluru' AS city, '080-41122334' AS phone, 'ACTIVE'   AS status
    UNION ALL SELECT 'GreenGrid Energy Pvt Ltd',  'Renewable Energy',        'https://greengrid.example.com',    'Hyderabad', '040-23344556', 'ACTIVE'
    UNION ALL SELECT 'MedCore Diagnostics',       'Healthcare',              'https://medcore.example.com',      'Chennai',   '044-28899001', 'ACTIVE'
    UNION ALL SELECT 'BlueWave Logistics',        'Supply Chain',            'https://bluewave.example.com',     'Mumbai',    '022-66554433', 'ACTIVE'
    UNION ALL SELECT 'Starlight Retail Co',       'Retail',                  'https://starlight.example.com',    'Pune',      '020-25566778', 'INACTIVE'
    -- Expanded demo records
    UNION ALL SELECT 'FinEdge Capital Services',  'Financial Services',      'https://finedge.example.com',      'Mumbai',    '022-40987611', 'ACTIVE'
    UNION ALL SELECT 'CloudNest Software',        'Cloud SaaS',              'https://cloudnest.example.com',    'Bengaluru', '080-61234567', 'ACTIVE'
    UNION ALL SELECT 'Horizon Manufacturing Ltd', 'Manufacturing',           'https://horizonmfg.example.com',   'Coimbatore','0422-2456789', 'ACTIVE'
    UNION ALL SELECT 'PulseEdu Technologies',     'EdTech',                  'https://pulseedu.example.com',     'Noida',     '0120-4556677', 'ACTIVE'
    UNION ALL SELECT 'Kaveri Agro Exports',       'AgriTech',                'https://kaveriagro.example.com',   'Mysuru',    '0821-2443322', 'ACTIVE'
    UNION ALL SELECT 'MetroBuild Infra Pvt Ltd',  'Real Estate & Infra',     'https://metrobuild.example.com',   'Ahmedabad', '079-26543210', 'ACTIVE'
    UNION ALL SELECT 'LegacyPrint Press',         'Publishing',              'https://legacyprint.example.com',  'Kolkata',   '033-22887766', 'INACTIVE'
) AS src
WHERE NOT EXISTS (
    SELECT 1 FROM companies c WHERE c.company_name = src.company_name
);

-- ----------------------------------------------------------------------------
-- 2. CONTACTS (6 original report records + 16 expanded demo records)
--    All contacts belong to ACTIVE companies. Unreferenced contacts include
--    Kavya Kulkarni (original #6) and several newly added contacts.
-- ----------------------------------------------------------------------------
INSERT INTO contacts (company_id, first_name, last_name, designation, email, phone)
SELECT c.company_id, src.first_name, src.last_name, src.designation, src.email, src.phone
FROM (
    -- Original report sample records
    SELECT 'Apex Tech Solutions'       AS company_name, 'Aarav'     AS first_name, 'Sharma'      AS last_name, 'VP Engineering'        AS designation, 'aarav.sharma@apextech.example.com'        AS email, '9845011223' AS phone
    UNION ALL SELECT 'Apex Tech Solutions',       'Sneha',     'Nair',       'Procurement Lead',      'sneha.nair@apextech.example.com',         '9845099887'
    UNION ALL SELECT 'GreenGrid Energy Pvt Ltd',  'Rohan',     'Reddy',      'Operations Director',   'rohan.reddy@greengrid.example.com',       '9849012345'
    UNION ALL SELECT 'MedCore Diagnostics',       'Priya',     'Menon',      'IT Manager',            'priya.menon@medcore.example.com',         '9840054321'
    UNION ALL SELECT 'BlueWave Logistics',        'Vikram',    'Desai',      'Fleet Head',            'vikram.desai@bluewave.example.com',       '9820067890'
    UNION ALL SELECT 'GreenGrid Energy Pvt Ltd',  'Kavya',     'Kulkarni',   'Finance Analyst',       'kavya.kulkarni@greengrid.example.com',    '9849077665'
    -- Expanded demo records
    UNION ALL SELECT 'MedCore Diagnostics',       'Arjun',     'Subramanian','Chief Medical Officer', 'arjun.s@medcore.example.com',             '9840122334'
    UNION ALL SELECT 'BlueWave Logistics',        'Neha',      'Kapoor',     'Supply Chain Analyst',  'neha.kapoor@bluewave.example.com',        '9820199881'
    UNION ALL SELECT 'FinEdge Capital Services',  'Dev',       'Malhotra',   'Head of Digital',       'dev.malhotra@finedge.example.com',        '9821122334'
    UNION ALL SELECT 'FinEdge Capital Services',  'Isha',      'Bansal',     'Compliance Lead',       'isha.bansal@finedge.example.com',         '9821155667'
    UNION ALL SELECT 'CloudNest Software',        'Kiran',     'Hegde',      'CTO',                   'kiran.hegde@cloudnest.example.com',       '9880112299'
    UNION ALL SELECT 'CloudNest Software',        'Pooja',     'Bhat',       'Product Manager',       'pooja.bhat@cloudnest.example.com',        '9880334455'
    UNION ALL SELECT 'Horizon Manufacturing Ltd', 'Suresh',    'Krishnan',   'Plant Head',            'suresh.k@horizonmfg.example.com',         '9443011223'
    UNION ALL SELECT 'Horizon Manufacturing Ltd', 'Divya',     'Rajan',      'ERP Coordinator',       'divya.rajan@horizonmfg.example.com',      '9443055668'
    UNION ALL SELECT 'PulseEdu Technologies',     'Nikhil',    'Verma',      'Growth Lead',           'nikhil.verma@pulseedu.example.com',       '9811022334'
    UNION ALL SELECT 'PulseEdu Technologies',     'Ritu',      'Saxena',     'Operations Manager',    'ritu.saxena@pulseedu.example.com',        '9811077889'
    UNION ALL SELECT 'Kaveri Agro Exports',       'Mahesh',    'Gowda',      'Export Director',       'mahesh.gowda@kaveriagro.example.com',     '9448012345'
    UNION ALL SELECT 'Kaveri Agro Exports',       'Anjali',    'Rao',        'Sales Coordinator',     'anjali.rao@kaveriagro.example.com',       '9448098765'
    UNION ALL SELECT 'MetroBuild Infra Pvt Ltd',  'Pranav',    'Patel',      'VP Projects',           'pranav.patel@metrobuild.example.com',     '9825011223'
    UNION ALL SELECT 'MetroBuild Infra Pvt Ltd',  'Shruti',    'Shah',       'Procurement Manager',   'shruti.shah@metrobuild.example.com',      '9825066778'
    UNION ALL SELECT 'Apex Tech Solutions',       'Aditya',    'Iyengar',    'Security Architect',    'aditya.iyengar@apextech.example.com',     '9845044556'
    UNION ALL SELECT 'CloudNest Software',        'Tanvi',     'Mehta',      'Finance Controller',    'tanvi.mehta@cloudnest.example.com',       '9880998877'
) AS src
JOIN companies c ON c.company_name = src.company_name
WHERE NOT EXISTS (
    SELECT 1 FROM contacts ct WHERE ct.email = src.email
);

-- ----------------------------------------------------------------------------
-- 3. LEADS (6 original report records + 14 expanded demo records = 20 total)
--    Status breakdown: NEW(4), CONTACTED(4), QUALIFIED(8), UNQUALIFIED(2), ARCHIVED(2)
--    Includes optional contact_id = NULL examples.
-- ----------------------------------------------------------------------------
INSERT INTO leads (lead_source, company_id, contact_id, assigned_to, created_date, status, rating, notes)
SELECT src.lead_source, c.company_id, ct.contact_id, src.assigned_to, src.created_date, src.status, src.rating, src.notes
FROM (
    -- Original report sample records
    SELECT 'Website'        AS lead_source, 'Apex Tech Solutions'       AS company_name, 'aarav.sharma@apextech.example.com'      AS contact_email, 'Varshith Kumar'  AS assigned_to, DATE '2026-11-10' AS created_date, 'QUALIFIED'   AS status, 'HOT'  AS rating, 'Requested enterprise CRM licensing proposal for 120 users.'             AS notes
    UNION ALL SELECT 'Referral',       'GreenGrid Energy Pvt Ltd',  'rohan.reddy@greengrid.example.com',     'Ananya Rao',     DATE '2026-11-14', 'QUALIFIED',   'HOT',  'Looking to track solar plant B2B deals across South India.'
    UNION ALL SELECT 'LinkedIn',       'MedCore Diagnostics',       'priya.menon@medcore.example.com',       'Varshith Kumar', DATE '2026-11-20', 'CONTACTED',   'WARM', 'Initial discovery call done; demo requested next week.'
    UNION ALL SELECT 'Trade Show',     'BlueWave Logistics',        NULL,                                    'Karthik Verma',  DATE '2026-11-25', 'NEW',         'WARM', 'Met logistics team at Mumbai Expo; primary contact to be confirmed.'
    UNION ALL SELECT 'Cold Call',      'Apex Tech Solutions',       'sneha.nair@apextech.example.com',       'Ananya Rao',     DATE '2026-11-28', 'QUALIFIED',   'HOT',  'Interested in automated analytics add-on module.'
    UNION ALL SELECT 'Website',        'BlueWave Logistics',        'vikram.desai@bluewave.example.com',     'Karthik Verma',  DATE '2026-11-05', 'UNQUALIFIED', 'COLD', 'Budget frozen until next financial quarter.'
    -- Expanded demo records (14 new leads)
    UNION ALL SELECT 'Partner',        'FinEdge Capital Services',  'dev.malhotra@finedge.example.com',      'Meera Joshi',    DATE '2026-11-12', 'QUALIFIED',   'HOT',  'Advisory desk needs unified pipeline tracking for 85 relationship managers.'
    UNION ALL SELECT 'Website',        'CloudNest Software',        'kiran.hegde@cloudnest.example.com',     'Siddharth Nair', DATE '2026-11-16', 'QUALIFIED',   'HOT',  'Migrating from spreadsheets; keen on API integration and executive reporting.'
    UNION ALL SELECT 'Referral',       'Horizon Manufacturing Ltd', 'suresh.k@horizonmfg.example.com',       'Meera Joshi',    DATE '2026-11-19', 'QUALIFIED',   'WARM', 'Distributor network across Tamil Nadu requires structured follow-up alerts.'
    UNION ALL SELECT 'Email Campaign', 'PulseEdu Technologies',     'nikhil.verma@pulseedu.example.com',     'Siddharth Nair', DATE '2026-11-22', 'QUALIFIED',   'HOT',  'Expanding B2B university partnerships; wants multi-stage deal forecasting.'
    UNION ALL SELECT 'LinkedIn',       'MetroBuild Infra Pvt Ltd',  'pranav.patel@metrobuild.example.com',   'Karthik Verma',  DATE '2026-11-26', 'QUALIFIED',   'WARM', 'Commercial leasing unit evaluating CRM for broker lead attribution.'
    UNION ALL SELECT 'Trade Show',     'Kaveri Agro Exports',       'mahesh.gowda@kaveriagro.example.com',   'Ananya Rao',     DATE '2026-12-02', 'CONTACTED',   'WARM', 'Met at Bengaluru Agri Summit; reviewing export buyer tracking requirements.'
    UNION ALL SELECT 'Website',        'MedCore Diagnostics',       'arjun.s@medcore.example.com',           'Meera Joshi',    DATE '2026-12-04', 'CONTACTED',   'HOT',  'Diagnostic lab chain interested in hospital partnership pipeline module.'
    UNION ALL SELECT 'Cold Call',      'CloudNest Software',        'pooja.bhat@cloudnest.example.com',      'Siddharth Nair', DATE '2026-12-07', 'CONTACTED',   'WARM', 'Initial walkthrough scheduled with product operations team.'
    UNION ALL SELECT 'Email Campaign', 'Horizon Manufacturing Ltd', NULL,                                    'Varshith Kumar', DATE '2026-12-18', 'NEW',         'WARM', 'Inbound download of B2B CRM checklist; awaiting direct contact mapping.'
    UNION ALL SELECT 'Website',        'PulseEdu Technologies',     'ritu.saxena@pulseedu.example.com',      'Ananya Rao',     DATE '2026-12-22', 'NEW',         'HOT',  'Requested pricing sheet for regional admissions sales pod.'
    UNION ALL SELECT 'LinkedIn',       'MetroBuild Infra Pvt Ltd',  'shruti.shah@metrobuild.example.com',    'Meera Joshi',    DATE '2026-12-26', 'NEW',         'COLD', 'Early-stage inquiry for upcoming Ahmedabad commercial tower launch.'
    UNION ALL SELECT 'Cold Call',      'Kaveri Agro Exports',       'anjali.rao@kaveriagro.example.com',     'Karthik Verma',  DATE '2026-10-28', 'UNQUALIFIED', 'COLD', 'Currently only manages repeat buyers via ERP; no active outbound sales need.'
    UNION ALL SELECT 'Referral',       'FinEdge Capital Services',  'isha.bansal@finedge.example.com',       'Varshith Kumar', DATE '2026-10-15', 'ARCHIVED',    'COLD', 'Duplicate compliance pilot inquiry consolidated under primary FinEdge lead.'
    UNION ALL SELECT 'Trade Show',     'BlueWave Logistics',        'neha.kapoor@bluewave.example.com',      'Siddharth Nair', DATE '2026-10-10', 'ARCHIVED',    'COLD', 'Old warehouse expansion initiative shelved; archived for historical reference.'
) AS src
JOIN companies c ON c.company_name = src.company_name
LEFT JOIN contacts ct ON ct.email = src.contact_email
WHERE NOT EXISTS (
    SELECT 1
    FROM leads l
    WHERE l.company_id = c.company_id
      AND l.lead_source = src.lead_source
      AND l.assigned_to = src.assigned_to
      AND l.created_date = src.created_date
      AND (
          (l.contact_id IS NULL AND ct.contact_id IS NULL)
          OR l.contact_id = ct.contact_id
      )
);

-- ----------------------------------------------------------------------------
-- 4. ACTIVITIES (7 original report records + 21 expanded demo records = 28 total)
--    Balanced as of 2026-12-29:
--      Completed : 12 (with completed_date & outcome populated)
--      Overdue   :  6 (completed_date IS NULL AND due_date < 2026-12-29)
--      Upcoming  : 10 (completed_date IS NULL AND due_date >= 2026-12-30)
--    Note: No pending activities are placed on ARCHIVED leads.
-- ----------------------------------------------------------------------------
INSERT INTO activities (lead_id, activity_type, subject, due_date, completed_date, outcome, notes)
SELECT l.lead_id, src.activity_type, src.subject, src.due_date, src.completed_date, src.outcome, src.notes
FROM (
    -- Original 7 report sample records
    SELECT 'Apex Tech Solutions'       AS company_name, 'Website'        AS lead_source, 'Varshith Kumar' AS assigned_to, DATE '2026-11-10' AS lead_date, 'CALL'      AS activity_type, 'Qualification Call'              AS subject, CAST('2026-11-12 11:00:00' AS DATETIME) AS due_date, CAST('2026-11-12 11:25:00' AS DATETIME) AS completed_date, 'Qualified - Budget Confirmed' AS outcome, 'Confirmed 120 seats and Q1 rollout timeline.'               AS notes
    UNION ALL SELECT 'Apex Tech Solutions',       'Website',        'Varshith Kumar', DATE '2026-11-10', 'DEMO',      'Product Architecture Demo',      CAST('2026-11-18 15:00:00' AS DATETIME), CAST('2026-11-18 16:00:00' AS DATETIME), 'Positive Feedback',            'Engineering team approved REST API integration.'
    UNION ALL SELECT 'GreenGrid Energy Pvt Ltd',  'Referral',       'Ananya Rao',     DATE '2026-11-14', 'MEETING',   'Requirement Gathering Workshop', CAST('2026-11-19 10:30:00' AS DATETIME), CAST('2026-11-19 11:45:00' AS DATETIME), 'Scope Finalized',              'Prepared custom pipeline stages for GreenGrid.'
    UNION ALL SELECT 'GreenGrid Energy Pvt Ltd',  'Referral',       'Ananya Rao',     DATE '2026-11-14', 'FOLLOW_UP', 'Send Final Pricing Sheet',       CAST('2026-12-01 14:00:00' AS DATETIME), NULL,                                     NULL,                           'Overdue follow-up: share revised annual pricing.'
    UNION ALL SELECT 'MedCore Diagnostics',       'LinkedIn',       'Varshith Kumar', DATE '2026-11-20', 'CALL',      'Schedule Live Demo',             CAST('2026-12-05 11:30:00' AS DATETIME), NULL,                                     NULL,                           'Confirm availability of MedCore clinical lead.'
    UNION ALL SELECT 'BlueWave Logistics',        'Trade Show',     'Karthik Verma',  DATE '2026-11-25', 'EMAIL',     'Intro Deck & Contact Check',     CAST('2026-12-06 09:30:00' AS DATETIME), NULL,                                     NULL,                           'Request direct decision-maker contact details.'
    UNION ALL SELECT 'Apex Tech Solutions',       'Cold Call',      'Ananya Rao',     DATE '2026-11-28', 'FOLLOW_UP', 'Analytics Add-on Walkthrough',   CAST('2026-12-08 16:00:00' AS DATETIME), NULL,                                     NULL,                           'Walk through reporting dashboard with Sneha.'
    -- Additional completed activities (9 new -> 12 completed total)
    UNION ALL SELECT 'FinEdge Capital Services',  'Partner',        'Meera Joshi',    DATE '2026-11-12', 'CALL',      'Executive Discovery Call',       CAST('2026-11-14 10:00:00' AS DATETIME), CAST('2026-11-14 10:40:00' AS DATETIME), 'Qualified - High Intent',      'Needs pipeline governance for 85 wealth managers.'
    UNION ALL SELECT 'FinEdge Capital Services',  'Partner',        'Meera Joshi',    DATE '2026-11-12', 'DEMO',      'Pipeline Dashboard Demo',        CAST('2026-11-21 14:30:00' AS DATETIME), CAST('2026-11-21 15:30:00' AS DATETIME), 'Approved for Proposal',        'VP Digital liked stage conversion charts and alerts.'
    UNION ALL SELECT 'CloudNest Software',        'Website',        'Siddharth Nair', DATE '2026-11-16', 'MEETING',   'Technical Fit Assessment',       CAST('2026-11-20 11:00:00' AS DATETIME), CAST('2026-11-20 12:00:00' AS DATETIME), 'API Fit Confirmed',            'Verified webhook and REST endpoint compatibility.'
    UNION ALL SELECT 'CloudNest Software',        'Website',        'Siddharth Nair', DATE '2026-11-16', 'EMAIL',     'Send Security & SLA Brief',      CAST('2026-11-24 09:30:00' AS DATETIME), CAST('2026-11-24 10:15:00' AS DATETIME), 'Reviewed Successfully',        'CTO acknowledged SLA terms and uptime commitments.'
    UNION ALL SELECT 'Horizon Manufacturing Ltd', 'Referral',       'Meera Joshi',    DATE '2026-11-19', 'CALL',      'Distributor Process Review',     CAST('2026-11-23 15:00:00' AS DATETIME), CAST('2026-11-23 15:35:00' AS DATETIME), 'Follow-up Demo Agreed',        'Plant head wants regional dealer visibility.'
    UNION ALL SELECT 'PulseEdu Technologies',     'Email Campaign', 'Siddharth Nair', DATE '2026-11-22', 'DEMO',      'Admissions CRM Walkthrough',     CAST('2026-11-29 11:00:00' AS DATETIME), CAST('2026-11-29 11:50:00' AS DATETIME), 'Strong Interest',              'Growth lead requested phased rollout quote.'
    UNION ALL SELECT 'MetroBuild Infra Pvt Ltd',  'LinkedIn',       'Karthik Verma',  DATE '2026-11-26', 'MEETING',   'Broker Attribution Workshop',    CAST('2026-12-03 16:00:00' AS DATETIME), CAST('2026-12-03 17:00:00' AS DATETIME), 'Requirements Captured',        'Mapped 4 broker tiers to lead sources.'
    UNION ALL SELECT 'Kaveri Agro Exports',       'Trade Show',     'Ananya Rao',     DATE '2026-12-02', 'EMAIL',     'Share Summit Follow-up Deck',    CAST('2026-12-05 10:00:00' AS DATETIME), CAST('2026-12-05 10:20:00' AS DATETIME), 'Delivered & Opened',           'Export director requested call after holiday week.'
    UNION ALL SELECT 'MedCore Diagnostics',       'Website',        'Meera Joshi',    DATE '2026-12-04', 'CALL',      'Hospital Outreach Scoping',      CAST('2026-12-10 14:00:00' AS DATETIME), CAST('2026-12-10 14:30:00' AS DATETIME), 'Demo Requested',               'Chief Medical Officer requested executive demo.'
    -- Additional overdue activities (2 new -> 6 overdue total)
    UNION ALL SELECT 'FinEdge Capital Services',  'Partner',        'Meera Joshi',    DATE '2026-11-12', 'FOLLOW_UP', 'Legal Redline Status Check',     CAST('2026-12-21 11:00:00' AS DATETIME), NULL,                                     NULL,                           'Overdue: confirm redlined MSA clauses with legal.'
    UNION ALL SELECT 'Horizon Manufacturing Ltd', 'Referral',       'Meera Joshi',    DATE '2026-11-19', 'EMAIL',     'Send Dealer Rollout Estimate',   CAST('2026-12-24 16:30:00' AS DATETIME), NULL,                                     NULL,                           'Overdue: attach phased license tier breakdown.'
    -- Upcoming activities (10 new -> all due 2026-12-30 to 2027-01-22)
    UNION ALL SELECT 'Apex Tech Solutions',       'Website',        'Varshith Kumar', DATE '2026-11-10', 'MEETING',   'Commercial Sign-off Review',     CAST('2026-12-30 11:00:00' AS DATETIME), NULL,                                     NULL,                           'Finalize discount band for 120-seat annual plan.'
    UNION ALL SELECT 'CloudNest Software',        'Website',        'Siddharth Nair', DATE '2026-11-16', 'CALL',      'Q1 Implementation Kickoff Prep', CAST('2026-12-31 15:00:00' AS DATETIME), NULL,                                     NULL,                           'Align onboarding dates and data migration owners.'
    UNION ALL SELECT 'PulseEdu Technologies',     'Email Campaign', 'Siddharth Nair', DATE '2026-11-22', 'FOLLOW_UP', 'Contract Negotiation Check-in',  CAST('2027-01-03 10:30:00' AS DATETIME), NULL,                                     NULL,                           'Review revised payment milestone schedule.'
    UNION ALL SELECT 'MetroBuild Infra Pvt Ltd',  'LinkedIn',       'Karthik Verma',  DATE '2026-11-26', 'DEMO',      'Commercial Leasing Module Demo', CAST('2027-01-05 14:00:00' AS DATETIME), NULL,                                     NULL,                           'Showcase pipeline filtering by expected close date.'
    UNION ALL SELECT 'MedCore Diagnostics',       'Website',        'Meera Joshi',    DATE '2026-12-04', 'DEMO',      'Executive Lab Network Demo',     CAST('2027-01-07 11:30:00' AS DATETIME), NULL,                                     NULL,                           'Present company-level analytics to CMO.'
    UNION ALL SELECT 'CloudNest Software',        'Cold Call',      'Siddharth Nair', DATE '2026-12-07', 'CALL',      'Product Ops Discovery Call',     CAST('2027-01-09 16:00:00' AS DATETIME), NULL,                                     NULL,                           'Validate quarterly reporting requirements.'
    UNION ALL SELECT 'Kaveri Agro Exports',       'Trade Show',     'Ananya Rao',     DATE '2026-12-02', 'MEETING',   'Export Buyer Tracking Review',   CAST('2027-01-12 10:00:00' AS DATETIME), NULL,                                     NULL,                           'Meet Mahesh to finalize scope before qualification.'
    UNION ALL SELECT 'PulseEdu Technologies',     'Website',        'Ananya Rao',     DATE '2026-12-22', 'EMAIL',     'Send Regional Pod Pricing',      CAST('2027-01-14 09:30:00' AS DATETIME), NULL,                                     NULL,                           'Include training pack options for admissions team.'
    UNION ALL SELECT 'Horizon Manufacturing Ltd', 'Email Campaign', 'Varshith Kumar', DATE '2026-12-18', 'CALL',      'Identify Primary ERP Contact',   CAST('2027-01-17 11:00:00' AS DATETIME), NULL,                                     NULL,                           'Follow up on inbound checklist download.'
    UNION ALL SELECT 'MetroBuild Infra Pvt Ltd',  'LinkedIn',       'Meera Joshi',    DATE '2026-12-26', 'FOLLOW_UP', 'Q2 Tower Launch Check-in',       CAST('2027-01-22 15:30:00' AS DATETIME), NULL,                                     NULL,                           'Revisit budget readiness for Ahmedabad tower.'
) AS src
JOIN companies c ON c.company_name = src.company_name
JOIN leads l ON l.company_id = c.company_id
            AND l.lead_source = src.lead_source
            AND l.assigned_to = src.assigned_to
            AND l.created_date = src.lead_date
WHERE NOT EXISTS (
    SELECT 1
    FROM activities a
    WHERE a.lead_id = l.lead_id
      AND a.activity_type = src.activity_type
      AND a.subject = src.subject
      AND a.due_date = src.due_date
);

-- ----------------------------------------------------------------------------
-- 5. OPPORTUNITIES (5 original report records + 9 expanded demo records = 14 total)
--    ALL opportunities strictly link to QUALIFIED leads (business rule).
--    Stages: DISCOVERY(3), PROPOSAL(3), NEGOTIATION(3), CLOSED_WON(3), CLOSED_LOST(2)
-- ----------------------------------------------------------------------------
INSERT INTO opportunities (lead_id, opportunity_name, estimated_value, expected_close_date, stage, probability)
SELECT l.lead_id, src.opportunity_name, src.estimated_value, src.expected_close_date, src.stage, src.probability
FROM (
    -- Original 5 report sample records
    SELECT 'Apex Tech Solutions'       AS company_name, 'Website'        AS lead_source, 'Varshith Kumar' AS assigned_to, DATE '2026-11-10' AS lead_date, 'Apex Enterprise CRM Rollout'        AS opportunity_name, 480000.00 AS estimated_value, DATE '2026-12-22' AS expected_close_date, 'NEGOTIATION' AS stage, 75  AS probability
    UNION ALL SELECT 'Apex Tech Solutions',       'Website',        'Varshith Kumar', DATE '2026-11-10', 'Apex Onboarding & Training Pack',     65000.00,  DATE '2026-12-28', 'PROPOSAL',    60
    UNION ALL SELECT 'GreenGrid Energy Pvt Ltd',  'Referral',       'Ananya Rao',     DATE '2026-11-14', 'GreenGrid B2B Sales Tracker',        320000.00,  DATE '2026-12-18', 'CLOSED_WON',  100
    UNION ALL SELECT 'Apex Tech Solutions',       'Cold Call',      'Ananya Rao',     DATE '2026-11-28', 'Apex Analytics Add-on License',      145000.00,  DATE '2027-01-15', 'DISCOVERY',   30
    UNION ALL SELECT 'GreenGrid Energy Pvt Ltd',  'Referral',       'Ananya Rao',     DATE '2026-11-14', 'GreenGrid Mobile Field App Pilot',    95000.00,  DATE '2026-12-10', 'CLOSED_LOST', 0
    -- Expanded demo records (9 new opportunities -> 14 total)
    UNION ALL SELECT 'FinEdge Capital Services',  'Partner',        'Meera Joshi',    DATE '2026-11-12', 'FinEdge Wealth Desk CRM Suite',      650000.00,  DATE '2027-01-18', 'NEGOTIATION', 80
    UNION ALL SELECT 'FinEdge Capital Services',  'Partner',        'Meera Joshi',    DATE '2026-11-12', 'FinEdge Compliance Reporting Add-on',180000.00,  DATE '2027-02-05', 'PROPOSAL',    55
    UNION ALL SELECT 'CloudNest Software',        'Website',        'Siddharth Nair', DATE '2026-11-16', 'CloudNest SaaS Pipeline Migration',  420000.00,  DATE '2026-12-20', 'CLOSED_WON',  100
    UNION ALL SELECT 'CloudNest Software',        'Website',        'Siddharth Nair', DATE '2026-11-16', 'CloudNest API Integration Bundle',   125000.00,  DATE '2027-01-25', 'DISCOVERY',   25
    UNION ALL SELECT 'Horizon Manufacturing Ltd', 'Referral',       'Meera Joshi',    DATE '2026-11-19', 'Horizon Dealer Network Portal',      390000.00,  DATE '2027-02-12', 'PROPOSAL',    50
    UNION ALL SELECT 'PulseEdu Technologies',     'Email Campaign', 'Siddharth Nair', DATE '2026-11-22', 'PulseEdu University Sales CRM',      275000.00,  DATE '2027-01-12', 'NEGOTIATION', 70
    UNION ALL SELECT 'PulseEdu Technologies',     'Email Campaign', 'Siddharth Nair', DATE '2026-11-22', 'PulseEdu Onboarding & Workshops',     85000.00,  DATE '2026-12-15', 'CLOSED_WON',  100
    UNION ALL SELECT 'MetroBuild Infra Pvt Ltd',  'LinkedIn',       'Karthik Verma',  DATE '2026-11-26', 'MetroBuild Broker Lead Platform',    510000.00,  DATE '2027-02-20', 'DISCOVERY',   35
    UNION ALL SELECT 'Horizon Manufacturing Ltd', 'Referral',       'Meera Joshi',    DATE '2026-11-19', 'Horizon Legacy ERP Connector',       110000.00,  DATE '2026-12-12', 'CLOSED_LOST', 0
) AS src
JOIN companies c ON c.company_name = src.company_name
JOIN leads l ON l.company_id = c.company_id
            AND l.lead_source = src.lead_source
            AND l.assigned_to = src.assigned_to
            AND l.created_date = src.lead_date
            AND l.status = 'QUALIFIED'
WHERE NOT EXISTS (
    SELECT 1
    FROM opportunities o
    WHERE o.lead_id = l.lead_id
      AND o.opportunity_name = src.opportunity_name
);
