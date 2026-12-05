-- =====================================================================
-- CSE 412 Phase 02 -- Club Membership Portal (Group 24)
-- File 1 of 3: DDL -- tables, keys and constraints
--
-- Implements the Phase 01 ER diagram: 16 entities plus the
-- Registration, Delivery and FamilyCoverage relationships.
--
-- Run in its own database so it can't clash with the TPC-H tables:
--     CREATE DATABASE club_portal;   -- then connect to club_portal
-- Re-runnable: it drops everything first.
--
-- Design pattern used for the cross-club rules ("members register only
-- for their own club's events", etc.): child tables carry club_id and use
-- COMPOSITE foreign keys such as (member_id, club_id) -> member, so
-- PostgreSQL itself rejects any row that mixes two clubs.
-- =====================================================================

DROP TABLE IF EXISTS delivery, announcement, role_assignment, committee,
    raffle_ticket_purchase, donation, donor, fundraiser, registration, event,
    venue, family_coverage, dues_payment, membership_term, fee_schedule,
    admin, member, household, club CASCADE;
DROP FUNCTION IF EXISTS check_event_capacity() CASCADE;

-- ---------------------------------------------------------------------
-- Club
-- ---------------------------------------------------------------------
CREATE TABLE club (
    club_id        SERIAL       PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    contact_email  VARCHAR(120) NOT NULL,
    founding_year  SMALLINT     CHECK (founding_year BETWEEN 1800 AND 2100)
);

-- ---------------------------------------------------------------------
-- Household (HasHousehold: exactly one club). Address is a composite
-- attribute, so it becomes four columns.
-- ---------------------------------------------------------------------
CREATE TABLE household (
    household_id  SERIAL       PRIMARY KEY,
    club_id       INT          NOT NULL REFERENCES club(club_id),
    street        VARCHAR(120) NOT NULL,
    city          VARCHAR(60)  NOT NULL,
    state         CHAR(2)      NOT NULL,
    zip           CHAR(5)      NOT NULL CHECK (zip ~ '^[0-9]{5}$'),
    UNIQUE (household_id, club_id)          -- target for composite FK below
);

-- ---------------------------------------------------------------------
-- Member (BelongsTo: exactly one club; InHousehold: at most one)
-- ---------------------------------------------------------------------
CREATE TABLE member (
    member_id         SERIAL       PRIMARY KEY,
    club_id           INT          NOT NULL REFERENCES club(club_id),
    household_id      INT,
    first_name        VARCHAR(50)  NOT NULL,
    last_name         VARCHAR(50)  NOT NULL,
    email             VARCHAR(120),
    phone             VARCHAR(20),
    street            VARCHAR(120),            -- mailing_address (composite, optional)
    city              VARCHAR(60),
    state             CHAR(2),
    zip               CHAR(5)      CHECK (zip ~ '^[0-9]{5}$'),
    preferred_contact VARCHAR(5)   NOT NULL CHECK (preferred_contact IN ('email','phone','mail')),
    join_date         DATE         NOT NULL DEFAULT CURRENT_DATE,
    pin_hash          VARCHAR(100),            -- NULL for members served by an admin
    is_active         BOOLEAN      NOT NULL DEFAULT TRUE,   -- Rule 5: never deleted

    -- Member and household must share a club
    FOREIGN KEY (household_id, club_id) REFERENCES household(household_id, club_id),
    -- Rule 3: email unique within the club
    UNIQUE (club_id, email),
    -- Mailing address is all-or-nothing
    CONSTRAINT address_complete CHECK (
        (street IS NULL AND city IS NULL AND state IS NULL AND zip IS NULL) OR
        (street IS NOT NULL AND city IS NOT NULL AND state IS NOT NULL AND zip IS NOT NULL)),
    -- Rule 2: the preferred method must have a matching contact detail
    -- (this also guarantees at least one way to be contacted)
    CONSTRAINT preferred_contact_present CHECK (
        (preferred_contact = 'email' AND email  IS NOT NULL) OR
        (preferred_contact = 'phone' AND phone  IS NOT NULL) OR
        (preferred_contact = 'mail'  AND street IS NOT NULL)),
    -- Targets for composite FKs in child tables
    UNIQUE (member_id, club_id),
    UNIQUE (member_id, household_id)
);

-- Self-service phone logins must be unique within a club, but members
-- without a PIN (served by an admin) may share a household phone.
CREATE UNIQUE INDEX member_selfservice_phone
    ON member (club_id, phone) WHERE pin_hash IS NOT NULL AND phone IS NOT NULL;

-- ---------------------------------------------------------------------
-- Admin: partial ISA of Member, shares member_id as its key
-- ---------------------------------------------------------------------
CREATE TABLE admin (
    member_id       INT          PRIMARY KEY REFERENCES member(member_id),
    credential_hash VARCHAR(100) NOT NULL,
    access_level    VARCHAR(10)  NOT NULL CHECK (access_level IN ('owner','editor','viewer'))
);

-- ---------------------------------------------------------------------
-- FeeSchedule: weak entity of Club, partial key (year, tier)
-- ---------------------------------------------------------------------
CREATE TABLE fee_schedule (
    club_id  INT           NOT NULL REFERENCES club(club_id),
    year     SMALLINT      NOT NULL CHECK (year BETWEEN 2000 AND 2100),
    tier     VARCHAR(10)   NOT NULL CHECK (tier IN ('individual','family','waived')),
    amount   NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    PRIMARY KEY (club_id, year, tier),
    CHECK (tier <> 'waived' OR amount = 0)          -- waived tier uses a zero fee
);

-- ---------------------------------------------------------------------
-- MembershipTerm: weak entity of Member, partial key year (Rule 7).
-- club_id implements UsesFeeSchedule: the term's club, year and tier
-- must match a FeeSchedule row, and the club must be the member's club.
-- ---------------------------------------------------------------------
CREATE TABLE membership_term (
    member_id  INT         NOT NULL,
    year       SMALLINT    NOT NULL,
    club_id    INT         NOT NULL,
    tier       VARCHAR(10) NOT NULL CHECK (tier IN ('individual','family','waived')),
    status     VARCHAR(10) NOT NULL CHECK (status IN ('active','lapsed','waived')),
    PRIMARY KEY (member_id, year),
    FOREIGN KEY (member_id, club_id)   REFERENCES member(member_id, club_id),
    FOREIGN KEY (club_id, year, tier)  REFERENCES fee_schedule(club_id, year, tier),
    UNIQUE (member_id, year, tier)              -- target for family_coverage
);

-- ---------------------------------------------------------------------
-- DuesPayment (PaidFor: exactly one membership term, Rule 9)
-- ---------------------------------------------------------------------
CREATE TABLE dues_payment (
    payment_id    SERIAL        PRIMARY KEY,
    member_id     INT           NOT NULL,
    year          SMALLINT      NOT NULL,
    amount        NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    payment_date  DATE          NOT NULL DEFAULT CURRENT_DATE,
    method        VARCHAR(5)    NOT NULL CHECK (method IN ('cash','check','card')),
    FOREIGN KEY (member_id, year) REFERENCES membership_term(member_id, year)
);

-- ---------------------------------------------------------------------
-- FamilyCoverage: only family-tier terms, linked to the member's OWN
-- household. Both rules are enforced by composite FKs.
-- ---------------------------------------------------------------------
CREATE TABLE family_coverage (
    member_id     INT         NOT NULL,
    year          SMALLINT    NOT NULL,
    tier          VARCHAR(10) NOT NULL DEFAULT 'family' CHECK (tier = 'family'),
    household_id  INT         NOT NULL,
    PRIMARY KEY (member_id, year),                                       -- term covered at most once
    FOREIGN KEY (member_id, year, tier)    REFERENCES membership_term(member_id, year, tier),
    FOREIGN KEY (member_id, household_id)  REFERENCES member(member_id, household_id)
);

-- ---------------------------------------------------------------------
-- Venue (shared across clubs) and Event (Rule 12)
-- ---------------------------------------------------------------------
CREATE TABLE venue (
    venue_id          SERIAL       PRIMARY KEY,
    name              VARCHAR(100) NOT NULL,
    address           VARCHAR(200) NOT NULL,
    wheelchair_access BOOLEAN      NOT NULL DEFAULT FALSE,
    parking           BOOLEAN      NOT NULL DEFAULT FALSE,
    UNIQUE (name, address)
);

CREATE TABLE event (
    event_id    SERIAL       PRIMARY KEY,
    club_id     INT          NOT NULL REFERENCES club(club_id),    -- Hosts
    venue_id    INT          NOT NULL REFERENCES venue(venue_id),  -- AtVenue
    title       VARCHAR(120) NOT NULL,
    event_date  DATE         NOT NULL,
    event_time  TIME         NOT NULL,
    capacity    INT          NOT NULL CHECK (capacity > 0),
    UNIQUE (event_id, club_id)
);

-- Registration: M:N Member-Event, once per pair (Rule 13), own club only
CREATE TABLE registration (
    member_id  INT         NOT NULL,
    event_id   INT         NOT NULL,
    club_id    INT         NOT NULL,
    status     VARCHAR(10) NOT NULL DEFAULT 'registered'
               CHECK (status IN ('registered','attended','no_show')),
    PRIMARY KEY (member_id, event_id),
    FOREIGN KEY (member_id, club_id) REFERENCES member(member_id, club_id),
    FOREIGN KEY (event_id,  club_id) REFERENCES event(event_id, club_id)
);

-- Rule 13: registrations cannot exceed capacity. A CHECK can't count
-- other rows, so a trigger does it. FOR UPDATE locks the event row, so
-- two people grabbing the last seat at once can't both succeed.
CREATE FUNCTION check_event_capacity() RETURNS TRIGGER AS $$
DECLARE
    cap INT;
BEGIN
    SELECT capacity INTO cap FROM event WHERE event_id = NEW.event_id FOR UPDATE;
    IF (SELECT COUNT(*) FROM registration WHERE event_id = NEW.event_id) >= cap THEN
        RAISE EXCEPTION 'Event % is full (capacity %)', NEW.event_id, cap;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER registration_capacity
    BEFORE INSERT ON registration
    FOR EACH ROW EXECUTE FUNCTION check_event_capacity();

-- ---------------------------------------------------------------------
-- Fundraiser (Rule 11): one club, optionally held at one of that club's events
-- ---------------------------------------------------------------------
CREATE TABLE fundraiser (
    fundraiser_id  SERIAL        PRIMARY KEY,
    club_id        INT           NOT NULL REFERENCES club(club_id),
    event_id       INT,
    name           VARCHAR(120)  NOT NULL,
    type           VARCHAR(10)   NOT NULL CHECK (type IN ('raffle','bake_sale','auction','drive','other')),
    start_date     DATE          NOT NULL,
    end_date       DATE          NOT NULL,
    goal_amount    NUMERIC(10,2) NOT NULL CHECK (goal_amount >= 0),
    CHECK (end_date >= start_date),
    FOREIGN KEY (event_id, club_id) REFERENCES event(event_id, club_id),
    UNIQUE (fundraiser_id, club_id),
    UNIQUE (fundraiser_id, club_id, type)
);

-- ---------------------------------------------------------------------
-- Donor (LinkedMember 0..1 on both sides -> nullable UNIQUE FK)
-- ---------------------------------------------------------------------
CREATE TABLE donor (
    donor_id         SERIAL       PRIMARY KEY,
    member_id        INT          UNIQUE REFERENCES member(member_id),
    name             VARCHAR(100) NOT NULL,
    email            VARCHAR(120),
    phone            VARCHAR(20),
    mailing_address  VARCHAR(200)
);

-- Donation (Rule 10): one donor, one club, unique receipt, optional
-- fundraiser that must belong to the same club
CREATE TABLE donation (
    donation_id     SERIAL        PRIMARY KEY,
    donor_id        INT           NOT NULL REFERENCES donor(donor_id),   -- Makes
    club_id         INT           NOT NULL REFERENCES club(club_id),     -- ReceivedBy
    fundraiser_id   INT,                                                 -- SupportsFundraiser
    amount          NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    donation_date   DATE          NOT NULL DEFAULT CURRENT_DATE,
    receipt_number  VARCHAR(20)   NOT NULL UNIQUE,
    FOREIGN KEY (fundraiser_id, club_id) REFERENCES fundraiser(fundraiser_id, club_id)
);

-- RaffleTicketPurchase: own ID (repeat purchases allowed). Only members
-- of the fundraiser's club, and only for raffle-type fundraisers.
CREATE TABLE raffle_ticket_purchase (
    purchase_id      SERIAL       PRIMARY KEY,
    member_id        INT          NOT NULL,
    fundraiser_id    INT          NOT NULL,
    club_id          INT          NOT NULL,
    fundraiser_type  VARCHAR(10)  NOT NULL DEFAULT 'raffle' CHECK (fundraiser_type = 'raffle'),
    purchase_date    DATE         NOT NULL DEFAULT CURRENT_DATE,
    quantity         INT          NOT NULL CHECK (quantity > 0),
    unit_price       NUMERIC(6,2) NOT NULL CHECK (unit_price > 0),
    FOREIGN KEY (member_id, club_id)
        REFERENCES member(member_id, club_id),
    FOREIGN KEY (fundraiser_id, club_id, fundraiser_type)
        REFERENCES fundraiser(fundraiser_id, club_id, type)
);

-- ---------------------------------------------------------------------
-- Committee and RoleAssignment (Rule 14)
-- ---------------------------------------------------------------------
CREATE TABLE committee (
    committee_id  SERIAL       PRIMARY KEY,
    club_id       INT          NOT NULL REFERENCES club(club_id),
    name          VARCHAR(80)  NOT NULL,      -- includes 'Club officers'
    purpose       VARCHAR(200),
    UNIQUE (club_id, name),
    UNIQUE (committee_id, club_id)
);

CREATE TABLE role_assignment (
    role_assignment_id  SERIAL      PRIMARY KEY,   -- new term = new row, history kept
    member_id           INT         NOT NULL,
    committee_id        INT         NOT NULL,
    club_id             INT         NOT NULL,
    role                VARCHAR(30) NOT NULL,
    start_date          DATE        NOT NULL,
    end_date            DATE,                      -- NULL = still serving
    CHECK (end_date IS NULL OR end_date >= start_date),
    FOREIGN KEY (member_id, club_id)    REFERENCES member(member_id, club_id),
    FOREIGN KEY (committee_id, club_id) REFERENCES committee(committee_id, club_id)
);

-- ---------------------------------------------------------------------
-- Announcement (Rule 15) and Delivery (Rule 16)
-- ---------------------------------------------------------------------
CREATE TABLE announcement (
    announcement_id  SERIAL       PRIMARY KEY,
    club_id          INT          NOT NULL REFERENCES club(club_id),   -- ForClub
    author_id        INT          NOT NULL REFERENCES admin(member_id),-- Writes
    subject          VARCHAR(150) NOT NULL,
    body             TEXT         NOT NULL,
    sent_date        DATE,                                             -- NULL = draft
    FOREIGN KEY (author_id, club_id) REFERENCES member(member_id, club_id),  -- author in same club
    UNIQUE (announcement_id, club_id)
);

CREATE TABLE delivery (
    announcement_id  INT         NOT NULL,
    member_id        INT         NOT NULL,
    club_id          INT         NOT NULL,
    channel          VARCHAR(5)  NOT NULL CHECK (channel IN ('email','phone','mail')),
    status           VARCHAR(12) NOT NULL,
    PRIMARY KEY (announcement_id, member_id),               -- at most one per member
    FOREIGN KEY (announcement_id, club_id) REFERENCES announcement(announcement_id, club_id),
    FOREIGN KEY (member_id, club_id)       REFERENCES member(member_id, club_id),
    -- Each channel has its own allowed outcomes
    CONSTRAINT status_matches_channel CHECK (
        (channel = 'email' AND status IN ('sent','bounced')) OR
        (channel = 'mail'  AND status = 'mailed') OR
        (channel = 'phone' AND status IN ('pending','contacted','unreachable')))
);
