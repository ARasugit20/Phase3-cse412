-- =====================================================================
-- CSE 412 Phase 02 -- Club Membership Portal (Group 24)
-- File 2 of 3: Data population (INSERT + COPY)
--
-- Run after 01_schema.sql. Parents are loaded before children.
-- Before running, put members.csv in the folder named in Step 3:
--   Mac:     /Users/Shared/members.csv   (works as is)
--   Windows: C:/club_portal/members.csv  (swap the FROM line, see Step 3)
-- =====================================================================

-- Step 1: clubs
INSERT INTO club (name, contact_email, founding_year) VALUES
  ('Sun City Seniors Club',  'info@suncityseniors.example', 1998),
  ('Mesa Golden Years Club', 'hello@mesagolden.example',    2004);

-- Step 2: households (shared address, stored separately from members')
INSERT INTO household (club_id, street, city, state, zip) VALUES
  (1, '10210 W Thunderbird Blvd', 'Sun City', 'AZ', '85351'),   -- Garcia
  (1, '9805 W Peoria Ave',        'Sun City', 'AZ', '85351'),   -- Thompson
  (2, '1550 S Power Rd',          'Mesa',     'AZ', '85206'),   -- Nguyen
  (2, '2233 E Brown Rd',          'Mesa',     'AZ', '85213');   -- Patel

-- Step 3: members, bulk-loaded from CSV with COPY (20 rows, member_id 1-20)
-- Mac: leave the FROM line as is.
-- Windows: replace the FROM line with:  FROM 'C:/club_portal/members.csv'
COPY member (club_id, household_id, first_name, last_name, email, phone,
             street, city, state, zip, preferred_contact, join_date, pin_hash, is_active)
FROM '/Users/Shared/members.csv'
WITH (FORMAT csv, HEADER true);
-- If COPY fails with "permission denied" or "could not open file", use
-- pgAdmin instead: right-click the member table > Import/Export Data >
-- Import, pick members.csv, turn Header on, then run the rest of this
-- file from Step 4 down.

-- Step 4: admins (partial ISA of member)
INSERT INTO admin (member_id, credential_hash, access_level) VALUES
  (1,  '$2b$12$adminMariaGarcia000000000000000000000000000000000', 'owner'),
  (5,  '$2b$12$adminEvelynBrooks00000000000000000000000000000000', 'editor'),
  (13, '$2b$12$adminAnhNguyen0000000000000000000000000000000000', 'owner');

-- Step 5: fee schedules (weak entity: club + year + tier; waived = 0)
INSERT INTO fee_schedule (club_id, year, tier, amount) VALUES
  (1, 2025, 'individual', 30.00), (1, 2025, 'family', 50.00), (1, 2025, 'waived', 0.00),
  (1, 2026, 'individual', 35.00), (1, 2026, 'family', 55.00), (1, 2026, 'waived', 0.00),
  (2, 2025, 'individual', 38.00), (2, 2025, 'family', 60.00), (2, 2025, 'waived', 0.00),
  (2, 2026, 'individual', 40.00), (2, 2026, 'family', 65.00), (2, 2026, 'waived', 0.00);

-- Step 6: membership terms (weak entity: member + year)
-- 2026: members 6, 8 and 18 have no term yet; 9 and 20 are lapsed (unpaid).
INSERT INTO membership_term (member_id, year, club_id, tier, status) VALUES
  (1,2025,1,'family','active'),     (2,2025,1,'family','active'),
  (3,2025,1,'family','active'),     (4,2025,1,'family','active'),
  (5,2025,1,'individual','active'), (6,2025,1,'individual','active'),
  (7,2025,1,'waived','waived'),     (8,2025,1,'individual','active'),
  (9,2025,1,'individual','active'), (11,2025,1,'waived','waived'),
  (12,2025,1,'individual','active'),
  (13,2025,2,'family','active'),    (14,2025,2,'family','active'),
  (15,2025,2,'family','active'),    (16,2025,2,'family','active'),
  (17,2025,2,'individual','active'),(18,2025,2,'individual','active'),
  (19,2025,2,'individual','active'),(20,2025,2,'individual','active'),
  (1,2026,1,'family','active'),     (2,2026,1,'family','active'),
  (3,2026,1,'family','active'),     (4,2026,1,'family','active'),
  (5,2026,1,'individual','active'), (7,2026,1,'waived','waived'),
  (9,2026,1,'individual','lapsed'), (11,2026,1,'waived','waived'),
  (12,2026,1,'individual','active'),
  (13,2026,2,'family','active'),    (14,2026,2,'family','active'),
  (15,2026,2,'family','active'),    (16,2026,2,'family','active'),
  (17,2026,2,'individual','active'),(19,2026,2,'individual','active'),
  (20,2026,2,'individual','lapsed');

-- Step 7: family coverage (family-tier terms -> the member's own household)
INSERT INTO family_coverage (member_id, year, household_id) VALUES
  (1,2025,1),(2,2025,1),(3,2025,2),(4,2025,2),(13,2025,3),(14,2025,3),(15,2025,4),(16,2025,4),
  (1,2026,1),(2,2026,1),(3,2026,2),(4,2026,2),(13,2026,3),(14,2026,3),(15,2026,4),(16,2026,4);

-- Step 8: dues payments (one family fee per household per year)
INSERT INTO dues_payment (member_id, year, amount, payment_date, method) VALUES
  (1, 2025, 50.00,'2025-01-15','check'), (3, 2025, 50.00,'2025-01-22','cash'),
  (5, 2025, 30.00,'2025-01-10','card'),  (6, 2025, 30.00,'2025-02-03','card'),
  (8, 2025, 30.00,'2025-02-14','cash'),  (9, 2025, 30.00,'2025-03-01','check'),
  (12,2025, 30.00,'2025-06-02','card'),  (13,2025, 60.00,'2025-01-18','card'),
  (15,2025, 60.00,'2025-02-20','check'), (17,2025, 38.00,'2025-01-12','card'),
  (18,2025, 38.00,'2025-03-08','cash'),  (19,2025, 38.00,'2025-01-25','card'),
  (20,2025, 38.00,'2025-04-11','check'),
  (1, 2026, 55.00,'2026-01-09','check'), (3, 2026, 55.00,'2026-01-20','cash'),
  (5, 2026, 35.00,'2026-01-07','card'),  (12,2026, 35.00,'2026-02-15','card'),
  (13,2026, 65.00,'2026-01-16','card'),  (15,2026, 65.00,'2026-01-28','check'),
  (17,2026, 40.00,'2026-01-11','card'),  (19,2026, 40.00,'2026-02-02','cash');

-- Step 9: venues (shared by all clubs)
INSERT INTO venue (name, address, wheelchair_access, parking) VALUES
  ('Bell Recreation Center',     '16820 N 99th Ave, Sun City, AZ 85351', TRUE,  TRUE),
  ('Sun City Library Room B',    '16828 N 99th Ave, Sun City, AZ 85351', TRUE,  FALSE),
  ('Mesa Community Garden Gate', '1100 N Gilbert Rd, Mesa, AZ 85203',    FALSE, TRUE),
  ('Red Mountain Senior Center', '7550 E Adobe Rd, Mesa, AZ 85207',      TRUE,  TRUE);

-- Step 10: events (event 4 has capacity 4 and fills up)
INSERT INTO event (club_id, venue_id, title, event_date, event_time, capacity) VALUES
  (1, 1, 'Fall Potluck Social',          '2026-10-17', '12:00', 40),
  (1, 2, 'Medicare Open Enrollment Q&A', '2026-11-14', '10:00', 25),
  (1, 1, 'Holiday Raffle Luncheon',      '2026-12-12', '11:30', 60),
  (2, 3, 'Community Garden Walk',        '2026-10-24', '09:00',  4),
  (2, 4, 'Tech Help: Smartphones',       '2026-11-21', '13:00', 15);

-- Step 11: registrations (members only register for their own club's events)
INSERT INTO registration (member_id, event_id, club_id, status) VALUES
  (1,1,1,'attended'),(2,1,1,'attended'),(3,1,1,'attended'),(4,1,1,'attended'),
  (5,1,1,'attended'),(7,1,1,'attended'),(9,1,1,'no_show'),
  (1,2,1,'registered'),(5,2,1,'registered'),(6,2,1,'registered'),(11,2,1,'registered'),
  (1,3,1,'registered'),(2,3,1,'registered'),(7,3,1,'registered'),(12,3,1,'registered'),
  (13,4,2,'attended'),(14,4,2,'attended'),(15,4,2,'no_show'),(17,4,2,'attended'),
  (16,5,2,'registered'),(19,5,2,'registered'),(20,5,2,'registered');

-- Step 12: fundraisers (an optional event must belong to the same club)
INSERT INTO fundraiser (club_id, event_id, name, type, start_date, end_date, goal_amount) VALUES
  (1, 3,    'Holiday Raffle 2026', 'raffle',    '2026-11-01', '2026-12-12', 1500.00),
  (1, NULL, 'Scholarship Drive',   'drive',     '2026-09-01', '2026-12-31', 5000.00),
  (2, NULL, 'Spring Bake Sale',    'bake_sale', '2026-04-01', '2026-04-30',  800.00),
  (2, 4,    'Garden Walk Raffle',  'raffle',    '2026-10-01', '2026-10-24',  600.00);

-- Step 13: donors (members or outside supporters)
INSERT INTO donor (member_id, name, email, phone, mailing_address) VALUES
  (1,    'Maria Garcia',            'maria.garcia@example.com', '602-555-0101', NULL),
  (7,    'Betty Johnson',           'betty.j@example.com',      NULL,           NULL),
  (NULL, 'Desert Sun Credit Union', 'giving@desertsun.example', '623-555-0900', '4400 W Bell Rd, Glendale, AZ 85308'),
  (NULL, 'Patricia Ramos',          'pramos@example.com',       NULL,           NULL),
  (15,   'Raj Patel',               'raj.patel@example.com',    NULL,           NULL),
  (NULL, 'Mesa Rotary Club',        'info@mesarotary.example',  NULL,           '263 N Center St, Mesa, AZ 85201');

-- Step 14: donations (unique receipts; donor 3 and 4 give to both clubs)
INSERT INTO donation (donor_id, club_id, fundraiser_id, amount, donation_date, receipt_number) VALUES
  (1, 1, 2,     250.00, '2026-09-10', 'R2026-0001'),
  (2, 1, 2,     500.00, '2026-09-18', 'R2026-0002'),
  (3, 1, 2,    1000.00, '2026-10-01', 'R2026-0003'),
  (4, 1, NULL,   75.00, '2026-10-05', 'R2026-0004'),
  (5, 2, 3,     120.00, '2026-04-15', 'R2026-0005'),
  (6, 2, NULL,  300.00, '2026-06-30', 'R2026-0006'),
  (3, 1, 1,     200.00, '2026-11-03', 'R2026-0007'),
  (4, 2, 4,      50.00, '2026-10-20', 'R2026-0008');

-- Step 15: raffle ticket purchases (member 1 buys twice -> two rows)
INSERT INTO raffle_ticket_purchase (member_id, fundraiser_id, club_id, purchase_date, quantity, unit_price) VALUES
  (1, 1,1,'2026-11-02',10,2.00), (2, 1,1,'2026-11-02', 5,2.00),
  (7, 1,1,'2026-11-03',20,2.00), (12,1,1,'2026-11-04', 4,2.00),
  (5, 1,1,'2026-11-05',10,2.00), (1, 1,1,'2026-11-06',10,2.00),
  (13,4,2,'2026-10-05',10,1.00), (14,4,2,'2026-10-05', 5,1.00),
  (17,4,2,'2026-10-12', 8,1.00), (19,4,2,'2026-10-18', 6,1.00);

-- Step 16: committees (club-wide officers use 'Club officers')
INSERT INTO committee (club_id, name, purpose) VALUES
  (1, 'Club officers',      'President, treasurer and secretary of the club'),
  (1, 'Events Committee',   'Plans socials, talks and outings'),
  (1, 'Outreach Committee', 'Welcomes new members and checks on inactive ones'),
  (2, 'Club officers',      'President, treasurer and secretary of the club'),
  (2, 'Events Committee',   'Plans socials, talks and outings');

-- Step 17: role assignments (dated; a new term is a new row)
INSERT INTO role_assignment (member_id, committee_id, club_id, role, start_date, end_date) VALUES
  (7,  1, 1, 'president', '2022-01-01', '2025-12-31'),
  (1,  1, 1, 'president', '2026-01-01', NULL),
  (1,  1, 1, 'treasurer', '2023-01-01', '2025-12-31'),
  (5,  1, 1, 'treasurer', '2026-01-01', NULL),
  (5,  2, 1, 'chair',     '2024-01-01', '2025-12-31'),
  (6,  2, 1, 'chair',     '2026-01-01', NULL),
  (11, 3, 1, 'chair',     '2025-03-01', NULL),
  (13, 4, 2, 'president', '2024-01-01', NULL),
  (15, 4, 2, 'treasurer', '2024-01-01', NULL),
  (17, 5, 2, 'chair',     '2025-01-01', NULL);

-- Step 18: announcements (written by an admin of that club; NULL sent_date = draft)
INSERT INTO announcement (club_id, author_id, subject, body, sent_date) VALUES
  (1, 1,  'Fall Potluck this Saturday',
          'Join us Saturday at noon at Bell Recreation Center. Bring a dish to share!', '2026-10-12'),
  (1, 5,  'Medicare Q&A on November 14',
          'A licensed counselor will answer open-enrollment questions in Library Room B.', '2026-11-02'),
  (2, 13, 'Garden Walk sign-ups open',
          'Only 4 spots for the October 24 garden walk. Register early.', '2026-10-10'),
  (1, 5,  'Holiday Luncheon menu',
          'Draft: menu and raffle prizes for December 12.', NULL);

-- Step 19: deliveries -- one per active member of the club at sending time,
-- by preferred contact. Phone starts 'pending' until an admin logs the call.
INSERT INTO delivery (announcement_id, member_id, club_id, channel, status) VALUES
  (1,1,1,'email','sent'),(1,2,1,'email','sent'),(1,3,1,'mail','mailed'),
  (1,4,1,'phone','contacted'),(1,5,1,'email','sent'),(1,6,1,'email','bounced'),
  (1,7,1,'email','sent'),(1,8,1,'mail','mailed'),(1,9,1,'email','sent'),
  (1,11,1,'phone','unreachable'),(1,12,1,'email','sent'),
  (2,1,1,'email','sent'),(2,2,1,'email','sent'),(2,3,1,'mail','mailed'),
  (2,4,1,'phone','pending'),(2,5,1,'email','sent'),(2,6,1,'email','sent'),
  (2,7,1,'email','sent'),(2,8,1,'mail','mailed'),(2,9,1,'email','sent'),
  (2,11,1,'phone','contacted'),(2,12,1,'email','sent'),
  (3,13,2,'email','sent'),(3,14,2,'email','sent'),(3,15,2,'email','sent'),
  (3,16,2,'mail','mailed'),(3,17,2,'email','sent'),(3,18,2,'phone','contacted'),
  (3,19,2,'email','sent'),(3,20,2,'email','sent');

-- Verify: row counts for every table (screenshot for the report)
SELECT 'club' AS table_name, COUNT(*) AS row_count FROM club
UNION ALL SELECT 'household',              COUNT(*) FROM household
UNION ALL SELECT 'member',                 COUNT(*) FROM member
UNION ALL SELECT 'admin',                  COUNT(*) FROM admin
UNION ALL SELECT 'fee_schedule',           COUNT(*) FROM fee_schedule
UNION ALL SELECT 'membership_term',        COUNT(*) FROM membership_term
UNION ALL SELECT 'family_coverage',        COUNT(*) FROM family_coverage
UNION ALL SELECT 'dues_payment',           COUNT(*) FROM dues_payment
UNION ALL SELECT 'venue',                  COUNT(*) FROM venue
UNION ALL SELECT 'event',                  COUNT(*) FROM event
UNION ALL SELECT 'registration',           COUNT(*) FROM registration
UNION ALL SELECT 'fundraiser',             COUNT(*) FROM fundraiser
UNION ALL SELECT 'donor',                  COUNT(*) FROM donor
UNION ALL SELECT 'donation',               COUNT(*) FROM donation
UNION ALL SELECT 'raffle_ticket_purchase', COUNT(*) FROM raffle_ticket_purchase
UNION ALL SELECT 'committee',              COUNT(*) FROM committee
UNION ALL SELECT 'role_assignment',        COUNT(*) FROM role_assignment
UNION ALL SELECT 'announcement',           COUNT(*) FROM announcement
UNION ALL SELECT 'delivery',               COUNT(*) FROM delivery;
