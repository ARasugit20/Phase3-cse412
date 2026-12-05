--
-- PostgreSQL database dump
--

\restrict ToKG3RAmWh79xhvbwEUs9y38no81mxaFfohlLktodD591lLKW1uIEu9bofnyYwG

-- Dumped from database version 16.15 (Homebrew)
-- Dumped by pg_dump version 16.15 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: check_event_capacity(); Type: FUNCTION; Schema: public; Owner: adityaranjan
--

CREATE FUNCTION public.check_event_capacity() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    cap INT;
BEGIN
    SELECT capacity INTO cap FROM event WHERE event_id = NEW.event_id FOR UPDATE;
    IF (SELECT COUNT(*) FROM registration WHERE event_id = NEW.event_id) >= cap THEN
        RAISE EXCEPTION 'Event % is full (capacity %)', NEW.event_id, cap;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.check_event_capacity() OWNER TO adityaranjan;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: admin; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.admin (
    member_id integer NOT NULL,
    credential_hash character varying(100) NOT NULL,
    access_level character varying(10) NOT NULL,
    CONSTRAINT admin_access_level_check CHECK (((access_level)::text = ANY ((ARRAY['owner'::character varying, 'editor'::character varying, 'viewer'::character varying])::text[])))
);


ALTER TABLE public.admin OWNER TO adityaranjan;

--
-- Name: announcement; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.announcement (
    announcement_id integer NOT NULL,
    club_id integer NOT NULL,
    author_id integer NOT NULL,
    subject character varying(150) NOT NULL,
    body text NOT NULL,
    sent_date date
);


ALTER TABLE public.announcement OWNER TO adityaranjan;

--
-- Name: announcement_announcement_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.announcement_announcement_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.announcement_announcement_id_seq OWNER TO adityaranjan;

--
-- Name: announcement_announcement_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.announcement_announcement_id_seq OWNED BY public.announcement.announcement_id;


--
-- Name: club; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.club (
    club_id integer NOT NULL,
    name character varying(100) NOT NULL,
    contact_email character varying(120) NOT NULL,
    founding_year smallint,
    CONSTRAINT club_founding_year_check CHECK (((founding_year >= 1800) AND (founding_year <= 2100)))
);


ALTER TABLE public.club OWNER TO adityaranjan;

--
-- Name: club_club_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.club_club_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.club_club_id_seq OWNER TO adityaranjan;

--
-- Name: club_club_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.club_club_id_seq OWNED BY public.club.club_id;


--
-- Name: committee; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.committee (
    committee_id integer NOT NULL,
    club_id integer NOT NULL,
    name character varying(80) NOT NULL,
    purpose character varying(200)
);


ALTER TABLE public.committee OWNER TO adityaranjan;

--
-- Name: committee_committee_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.committee_committee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.committee_committee_id_seq OWNER TO adityaranjan;

--
-- Name: committee_committee_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.committee_committee_id_seq OWNED BY public.committee.committee_id;


--
-- Name: delivery; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.delivery (
    announcement_id integer NOT NULL,
    member_id integer NOT NULL,
    club_id integer NOT NULL,
    channel character varying(5) NOT NULL,
    status character varying(12) NOT NULL,
    CONSTRAINT delivery_channel_check CHECK (((channel)::text = ANY ((ARRAY['email'::character varying, 'phone'::character varying, 'mail'::character varying])::text[]))),
    CONSTRAINT status_matches_channel CHECK (((((channel)::text = 'email'::text) AND ((status)::text = ANY ((ARRAY['sent'::character varying, 'bounced'::character varying])::text[]))) OR (((channel)::text = 'mail'::text) AND ((status)::text = 'mailed'::text)) OR (((channel)::text = 'phone'::text) AND ((status)::text = ANY ((ARRAY['pending'::character varying, 'contacted'::character varying, 'unreachable'::character varying])::text[])))))
);


ALTER TABLE public.delivery OWNER TO adityaranjan;

--
-- Name: donation; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.donation (
    donation_id integer NOT NULL,
    donor_id integer NOT NULL,
    club_id integer NOT NULL,
    fundraiser_id integer,
    amount numeric(10,2) NOT NULL,
    donation_date date DEFAULT CURRENT_DATE NOT NULL,
    receipt_number character varying(20) NOT NULL,
    CONSTRAINT donation_amount_check CHECK ((amount > (0)::numeric))
);


ALTER TABLE public.donation OWNER TO adityaranjan;

--
-- Name: donation_donation_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.donation_donation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.donation_donation_id_seq OWNER TO adityaranjan;

--
-- Name: donation_donation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.donation_donation_id_seq OWNED BY public.donation.donation_id;


--
-- Name: donor; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.donor (
    donor_id integer NOT NULL,
    member_id integer,
    name character varying(100) NOT NULL,
    email character varying(120),
    phone character varying(20),
    mailing_address character varying(200)
);


ALTER TABLE public.donor OWNER TO adityaranjan;

--
-- Name: donor_donor_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.donor_donor_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.donor_donor_id_seq OWNER TO adityaranjan;

--
-- Name: donor_donor_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.donor_donor_id_seq OWNED BY public.donor.donor_id;


--
-- Name: dues_payment; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.dues_payment (
    payment_id integer NOT NULL,
    member_id integer NOT NULL,
    year smallint NOT NULL,
    amount numeric(10,2) NOT NULL,
    payment_date date DEFAULT CURRENT_DATE NOT NULL,
    method character varying(5) NOT NULL,
    CONSTRAINT dues_payment_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT dues_payment_method_check CHECK (((method)::text = ANY ((ARRAY['cash'::character varying, 'check'::character varying, 'card'::character varying])::text[])))
);


ALTER TABLE public.dues_payment OWNER TO adityaranjan;

--
-- Name: dues_payment_payment_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.dues_payment_payment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.dues_payment_payment_id_seq OWNER TO adityaranjan;

--
-- Name: dues_payment_payment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.dues_payment_payment_id_seq OWNED BY public.dues_payment.payment_id;


--
-- Name: event; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.event (
    event_id integer NOT NULL,
    club_id integer NOT NULL,
    venue_id integer NOT NULL,
    title character varying(120) NOT NULL,
    event_date date NOT NULL,
    event_time time without time zone NOT NULL,
    capacity integer NOT NULL,
    CONSTRAINT event_capacity_check CHECK ((capacity > 0))
);


ALTER TABLE public.event OWNER TO adityaranjan;

--
-- Name: event_event_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.event_event_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.event_event_id_seq OWNER TO adityaranjan;

--
-- Name: event_event_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.event_event_id_seq OWNED BY public.event.event_id;


--
-- Name: family_coverage; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.family_coverage (
    member_id integer NOT NULL,
    year smallint NOT NULL,
    tier character varying(10) DEFAULT 'family'::character varying NOT NULL,
    household_id integer NOT NULL,
    CONSTRAINT family_coverage_tier_check CHECK (((tier)::text = 'family'::text))
);


ALTER TABLE public.family_coverage OWNER TO adityaranjan;

--
-- Name: fee_schedule; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.fee_schedule (
    club_id integer NOT NULL,
    year smallint NOT NULL,
    tier character varying(10) NOT NULL,
    amount numeric(10,2) NOT NULL,
    CONSTRAINT fee_schedule_amount_check CHECK ((amount >= (0)::numeric)),
    CONSTRAINT fee_schedule_check CHECK ((((tier)::text <> 'waived'::text) OR (amount = (0)::numeric))),
    CONSTRAINT fee_schedule_tier_check CHECK (((tier)::text = ANY ((ARRAY['individual'::character varying, 'family'::character varying, 'waived'::character varying])::text[]))),
    CONSTRAINT fee_schedule_year_check CHECK (((year >= 2000) AND (year <= 2100)))
);


ALTER TABLE public.fee_schedule OWNER TO adityaranjan;

--
-- Name: fundraiser; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.fundraiser (
    fundraiser_id integer NOT NULL,
    club_id integer NOT NULL,
    event_id integer,
    name character varying(120) NOT NULL,
    type character varying(10) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    goal_amount numeric(10,2) NOT NULL,
    CONSTRAINT fundraiser_check CHECK ((end_date >= start_date)),
    CONSTRAINT fundraiser_goal_amount_check CHECK ((goal_amount >= (0)::numeric)),
    CONSTRAINT fundraiser_type_check CHECK (((type)::text = ANY ((ARRAY['raffle'::character varying, 'bake_sale'::character varying, 'auction'::character varying, 'drive'::character varying, 'other'::character varying])::text[])))
);


ALTER TABLE public.fundraiser OWNER TO adityaranjan;

--
-- Name: fundraiser_fundraiser_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.fundraiser_fundraiser_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.fundraiser_fundraiser_id_seq OWNER TO adityaranjan;

--
-- Name: fundraiser_fundraiser_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.fundraiser_fundraiser_id_seq OWNED BY public.fundraiser.fundraiser_id;


--
-- Name: household; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.household (
    household_id integer NOT NULL,
    club_id integer NOT NULL,
    street character varying(120) NOT NULL,
    city character varying(60) NOT NULL,
    state character(2) NOT NULL,
    zip character(5) NOT NULL,
    CONSTRAINT household_zip_check CHECK ((zip ~ '^[0-9]{5}$'::text))
);


ALTER TABLE public.household OWNER TO adityaranjan;

--
-- Name: household_household_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.household_household_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.household_household_id_seq OWNER TO adityaranjan;

--
-- Name: household_household_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.household_household_id_seq OWNED BY public.household.household_id;


--
-- Name: member; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.member (
    member_id integer NOT NULL,
    club_id integer NOT NULL,
    household_id integer,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    email character varying(120),
    phone character varying(20),
    street character varying(120),
    city character varying(60),
    state character(2),
    zip character(5),
    preferred_contact character varying(5) NOT NULL,
    join_date date DEFAULT CURRENT_DATE NOT NULL,
    pin_hash character varying(100),
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT address_complete CHECK ((((street IS NULL) AND (city IS NULL) AND (state IS NULL) AND (zip IS NULL)) OR ((street IS NOT NULL) AND (city IS NOT NULL) AND (state IS NOT NULL) AND (zip IS NOT NULL)))),
    CONSTRAINT member_preferred_contact_check CHECK (((preferred_contact)::text = ANY ((ARRAY['email'::character varying, 'phone'::character varying, 'mail'::character varying])::text[]))),
    CONSTRAINT member_zip_check CHECK ((zip ~ '^[0-9]{5}$'::text)),
    CONSTRAINT preferred_contact_present CHECK (((((preferred_contact)::text = 'email'::text) AND (email IS NOT NULL)) OR (((preferred_contact)::text = 'phone'::text) AND (phone IS NOT NULL)) OR (((preferred_contact)::text = 'mail'::text) AND (street IS NOT NULL))))
);


ALTER TABLE public.member OWNER TO adityaranjan;

--
-- Name: member_member_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.member_member_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.member_member_id_seq OWNER TO adityaranjan;

--
-- Name: member_member_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.member_member_id_seq OWNED BY public.member.member_id;


--
-- Name: membership_term; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.membership_term (
    member_id integer NOT NULL,
    year smallint NOT NULL,
    club_id integer NOT NULL,
    tier character varying(10) NOT NULL,
    status character varying(10) NOT NULL,
    CONSTRAINT membership_term_status_check CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'lapsed'::character varying, 'waived'::character varying])::text[]))),
    CONSTRAINT membership_term_tier_check CHECK (((tier)::text = ANY ((ARRAY['individual'::character varying, 'family'::character varying, 'waived'::character varying])::text[])))
);


ALTER TABLE public.membership_term OWNER TO adityaranjan;

--
-- Name: raffle_ticket_purchase; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.raffle_ticket_purchase (
    purchase_id integer NOT NULL,
    member_id integer NOT NULL,
    fundraiser_id integer NOT NULL,
    club_id integer NOT NULL,
    fundraiser_type character varying(10) DEFAULT 'raffle'::character varying NOT NULL,
    purchase_date date DEFAULT CURRENT_DATE NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(6,2) NOT NULL,
    CONSTRAINT raffle_ticket_purchase_fundraiser_type_check CHECK (((fundraiser_type)::text = 'raffle'::text)),
    CONSTRAINT raffle_ticket_purchase_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT raffle_ticket_purchase_unit_price_check CHECK ((unit_price > (0)::numeric))
);


ALTER TABLE public.raffle_ticket_purchase OWNER TO adityaranjan;

--
-- Name: raffle_ticket_purchase_purchase_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.raffle_ticket_purchase_purchase_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.raffle_ticket_purchase_purchase_id_seq OWNER TO adityaranjan;

--
-- Name: raffle_ticket_purchase_purchase_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.raffle_ticket_purchase_purchase_id_seq OWNED BY public.raffle_ticket_purchase.purchase_id;


--
-- Name: registration; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.registration (
    member_id integer NOT NULL,
    event_id integer NOT NULL,
    club_id integer NOT NULL,
    status character varying(10) DEFAULT 'registered'::character varying NOT NULL,
    CONSTRAINT registration_status_check CHECK (((status)::text = ANY ((ARRAY['registered'::character varying, 'attended'::character varying, 'no_show'::character varying])::text[])))
);


ALTER TABLE public.registration OWNER TO adityaranjan;

--
-- Name: role_assignment; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.role_assignment (
    role_assignment_id integer NOT NULL,
    member_id integer NOT NULL,
    committee_id integer NOT NULL,
    club_id integer NOT NULL,
    role character varying(30) NOT NULL,
    start_date date NOT NULL,
    end_date date,
    CONSTRAINT role_assignment_check CHECK (((end_date IS NULL) OR (end_date >= start_date)))
);


ALTER TABLE public.role_assignment OWNER TO adityaranjan;

--
-- Name: role_assignment_role_assignment_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.role_assignment_role_assignment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.role_assignment_role_assignment_id_seq OWNER TO adityaranjan;

--
-- Name: role_assignment_role_assignment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.role_assignment_role_assignment_id_seq OWNED BY public.role_assignment.role_assignment_id;


--
-- Name: venue; Type: TABLE; Schema: public; Owner: adityaranjan
--

CREATE TABLE public.venue (
    venue_id integer NOT NULL,
    name character varying(100) NOT NULL,
    address character varying(200) NOT NULL,
    wheelchair_access boolean DEFAULT false NOT NULL,
    parking boolean DEFAULT false NOT NULL
);


ALTER TABLE public.venue OWNER TO adityaranjan;

--
-- Name: venue_venue_id_seq; Type: SEQUENCE; Schema: public; Owner: adityaranjan
--

CREATE SEQUENCE public.venue_venue_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.venue_venue_id_seq OWNER TO adityaranjan;

--
-- Name: venue_venue_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: adityaranjan
--

ALTER SEQUENCE public.venue_venue_id_seq OWNED BY public.venue.venue_id;


--
-- Name: announcement announcement_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.announcement ALTER COLUMN announcement_id SET DEFAULT nextval('public.announcement_announcement_id_seq'::regclass);


--
-- Name: club club_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.club ALTER COLUMN club_id SET DEFAULT nextval('public.club_club_id_seq'::regclass);


--
-- Name: committee committee_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.committee ALTER COLUMN committee_id SET DEFAULT nextval('public.committee_committee_id_seq'::regclass);


--
-- Name: donation donation_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donation ALTER COLUMN donation_id SET DEFAULT nextval('public.donation_donation_id_seq'::regclass);


--
-- Name: donor donor_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donor ALTER COLUMN donor_id SET DEFAULT nextval('public.donor_donor_id_seq'::regclass);


--
-- Name: dues_payment payment_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.dues_payment ALTER COLUMN payment_id SET DEFAULT nextval('public.dues_payment_payment_id_seq'::regclass);


--
-- Name: event event_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.event ALTER COLUMN event_id SET DEFAULT nextval('public.event_event_id_seq'::regclass);


--
-- Name: fundraiser fundraiser_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.fundraiser ALTER COLUMN fundraiser_id SET DEFAULT nextval('public.fundraiser_fundraiser_id_seq'::regclass);


--
-- Name: household household_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.household ALTER COLUMN household_id SET DEFAULT nextval('public.household_household_id_seq'::regclass);


--
-- Name: member member_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.member ALTER COLUMN member_id SET DEFAULT nextval('public.member_member_id_seq'::regclass);


--
-- Name: raffle_ticket_purchase purchase_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.raffle_ticket_purchase ALTER COLUMN purchase_id SET DEFAULT nextval('public.raffle_ticket_purchase_purchase_id_seq'::regclass);


--
-- Name: role_assignment role_assignment_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.role_assignment ALTER COLUMN role_assignment_id SET DEFAULT nextval('public.role_assignment_role_assignment_id_seq'::regclass);


--
-- Name: venue venue_id; Type: DEFAULT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.venue ALTER COLUMN venue_id SET DEFAULT nextval('public.venue_venue_id_seq'::regclass);


--
-- Data for Name: admin; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.admin (member_id, credential_hash, access_level) FROM stdin;
1	$2b$12$adminMariaGarcia000000000000000000000000000000000	owner
5	$2b$12$adminEvelynBrooks00000000000000000000000000000000	editor
13	$2b$12$adminAnhNguyen0000000000000000000000000000000000	owner
\.


--
-- Data for Name: announcement; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.announcement (announcement_id, club_id, author_id, subject, body, sent_date) FROM stdin;
1	1	1	Fall Potluck this Saturday	Join us Saturday at noon at Bell Recreation Center. Bring a dish to share!	2026-10-12
2	1	5	Medicare Q&A on November 14	A licensed counselor will answer open-enrollment questions in Library Room B.	2026-11-02
3	2	13	Garden Walk sign-ups open	Only 4 spots for the October 24 garden walk. Register early.	2026-10-10
4	1	5	Holiday Luncheon menu	Draft: menu and raffle prizes for December 12.	\N
\.


--
-- Data for Name: club; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.club (club_id, name, contact_email, founding_year) FROM stdin;
1	Sun City Seniors Club	info@suncityseniors.example	1998
2	Mesa Golden Years Club	hello@mesagolden.example	2004
\.


--
-- Data for Name: committee; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.committee (committee_id, club_id, name, purpose) FROM stdin;
1	1	Club officers	President, treasurer and secretary of the club
2	1	Events Committee	Plans socials, talks and outings
3	1	Outreach Committee	Welcomes new members and checks on inactive ones
4	2	Club officers	President, treasurer and secretary of the club
5	2	Events Committee	Plans socials, talks and outings
\.


--
-- Data for Name: delivery; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.delivery (announcement_id, member_id, club_id, channel, status) FROM stdin;
1	1	1	email	sent
1	2	1	email	sent
1	3	1	mail	mailed
1	4	1	phone	contacted
1	5	1	email	sent
1	6	1	email	bounced
1	7	1	email	sent
1	8	1	mail	mailed
1	9	1	email	sent
1	11	1	phone	unreachable
1	12	1	email	sent
2	1	1	email	sent
2	2	1	email	sent
2	3	1	mail	mailed
2	4	1	phone	pending
2	5	1	email	sent
2	6	1	email	sent
2	7	1	email	sent
2	8	1	mail	mailed
2	9	1	email	sent
2	11	1	phone	contacted
2	12	1	email	sent
3	13	2	email	sent
3	14	2	email	sent
3	15	2	email	sent
3	16	2	mail	mailed
3	17	2	email	sent
3	18	2	phone	contacted
3	19	2	email	sent
3	20	2	email	sent
\.


--
-- Data for Name: donation; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.donation (donation_id, donor_id, club_id, fundraiser_id, amount, donation_date, receipt_number) FROM stdin;
1	1	1	2	250.00	2026-09-10	R2026-0001
2	2	1	2	500.00	2026-09-18	R2026-0002
3	3	1	2	1000.00	2026-10-01	R2026-0003
4	4	1	\N	75.00	2026-10-05	R2026-0004
5	5	2	3	120.00	2026-04-15	R2026-0005
6	6	2	\N	300.00	2026-06-30	R2026-0006
7	3	1	1	200.00	2026-11-03	R2026-0007
8	4	2	4	50.00	2026-10-20	R2026-0008
\.


--
-- Data for Name: donor; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.donor (donor_id, member_id, name, email, phone, mailing_address) FROM stdin;
1	1	Maria Garcia	maria.garcia@example.com	602-555-0101	\N
2	7	Betty Johnson	betty.j@example.com	\N	\N
3	\N	Desert Sun Credit Union	giving@desertsun.example	623-555-0900	4400 W Bell Rd, Glendale, AZ 85308
4	\N	Patricia Ramos	pramos@example.com	\N	\N
5	15	Raj Patel	raj.patel@example.com	\N	\N
6	\N	Mesa Rotary Club	info@mesarotary.example	\N	263 N Center St, Mesa, AZ 85201
\.


--
-- Data for Name: dues_payment; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.dues_payment (payment_id, member_id, year, amount, payment_date, method) FROM stdin;
1	1	2025	50.00	2025-01-15	check
2	3	2025	50.00	2025-01-22	cash
3	5	2025	30.00	2025-01-10	card
4	6	2025	30.00	2025-02-03	card
5	8	2025	30.00	2025-02-14	cash
6	9	2025	30.00	2025-03-01	check
7	12	2025	30.00	2025-06-02	card
8	13	2025	60.00	2025-01-18	card
9	15	2025	60.00	2025-02-20	check
10	17	2025	38.00	2025-01-12	card
11	18	2025	38.00	2025-03-08	cash
12	19	2025	38.00	2025-01-25	card
13	20	2025	38.00	2025-04-11	check
14	1	2026	55.00	2026-01-09	check
15	3	2026	55.00	2026-01-20	cash
16	5	2026	35.00	2026-01-07	card
17	12	2026	35.00	2026-02-15	card
18	13	2026	65.00	2026-01-16	card
19	15	2026	65.00	2026-01-28	check
20	17	2026	40.00	2026-01-11	card
21	19	2026	40.00	2026-02-02	cash
\.


--
-- Data for Name: event; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.event (event_id, club_id, venue_id, title, event_date, event_time, capacity) FROM stdin;
1	1	1	Fall Potluck Social	2026-10-17	12:00:00	40
2	1	2	Medicare Open Enrollment Q&A	2026-11-14	10:00:00	25
3	1	1	Holiday Raffle Luncheon	2026-12-12	11:30:00	60
4	2	3	Community Garden Walk	2026-10-24	09:00:00	4
5	2	4	Tech Help: Smartphones	2026-11-21	13:00:00	15
\.


--
-- Data for Name: family_coverage; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.family_coverage (member_id, year, tier, household_id) FROM stdin;
1	2025	family	1
2	2025	family	1
3	2025	family	2
4	2025	family	2
13	2025	family	3
14	2025	family	3
15	2025	family	4
16	2025	family	4
1	2026	family	1
2	2026	family	1
3	2026	family	2
4	2026	family	2
13	2026	family	3
14	2026	family	3
15	2026	family	4
16	2026	family	4
\.


--
-- Data for Name: fee_schedule; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.fee_schedule (club_id, year, tier, amount) FROM stdin;
1	2025	individual	30.00
1	2025	family	50.00
1	2025	waived	0.00
1	2026	individual	35.00
1	2026	family	55.00
1	2026	waived	0.00
2	2025	individual	38.00
2	2025	family	60.00
2	2025	waived	0.00
2	2026	individual	40.00
2	2026	family	65.00
2	2026	waived	0.00
\.


--
-- Data for Name: fundraiser; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.fundraiser (fundraiser_id, club_id, event_id, name, type, start_date, end_date, goal_amount) FROM stdin;
1	1	3	Holiday Raffle 2026	raffle	2026-11-01	2026-12-12	1500.00
2	1	\N	Scholarship Drive	drive	2026-09-01	2026-12-31	5000.00
3	2	\N	Spring Bake Sale	bake_sale	2026-04-01	2026-04-30	800.00
4	2	4	Garden Walk Raffle	raffle	2026-10-01	2026-10-24	600.00
\.


--
-- Data for Name: household; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.household (household_id, club_id, street, city, state, zip) FROM stdin;
1	1	10210 W Thunderbird Blvd	Sun City	AZ	85351
2	1	9805 W Peoria Ave	Sun City	AZ	85351
3	2	1550 S Power Rd	Mesa	AZ	85206
4	2	2233 E Brown Rd	Mesa	AZ	85213
\.


--
-- Data for Name: member; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.member (member_id, club_id, household_id, first_name, last_name, email, phone, street, city, state, zip, preferred_contact, join_date, pin_hash, is_active) FROM stdin;
1	1	1	Maria	Garcia	maria.garcia@example.com	602-555-0101	10210 W Thunderbird Blvd	Sun City	AZ	85351	email	2019-03-12	$2b$12$pinMariaGarcia00000000000000000000000000000000000	t
2	1	1	Luis	Garcia	luis.garcia@example.com	602-555-0102	10210 W Thunderbird Blvd	Sun City	AZ	85351	email	2019-03-12	$2b$12$pinLuisGarcia000000000000000000000000000000000000	t
3	1	2	Dorothy	Thompson	\N	623-555-0110	9805 W Peoria Ave	Sun City	AZ	85351	mail	2015-06-01	\N	t
4	1	2	Harold	Thompson	\N	623-555-0110	9805 W Peoria Ave	Sun City	AZ	85351	phone	2015-06-01	\N	t
5	1	\N	Evelyn	Brooks	evelyn.brooks@example.com	\N	\N	\N	\N	\N	email	2021-01-20	$2b$12$pinEvelynBrooks0000000000000000000000000000000000	t
6	1	\N	Walter	Kim	walter.kim@example.com	602-555-0120	\N	\N	\N	\N	email	2022-09-05	$2b$12$pinWalterKim000000000000000000000000000000000000	t
7	1	\N	Betty	Johnson	betty.j@example.com	623-555-0133	10050 W Bell Rd	Sun City	AZ	85351	email	2018-11-15	$2b$12$pinBettyJohnson00000000000000000000000000000000000	t
8	1	\N	George	Miller	\N	623-555-0140	9940 W Union Hills Dr	Sun City	AZ	85373	mail	2017-02-28	\N	t
9	1	\N	Ruth	Anderson	ruth.anderson@example.com	\N	\N	\N	\N	\N	email	2023-04-10	$2b$12$pinRuthAnderson00000000000000000000000000000000000	t
10	1	\N	Frank	Wilson	frank.wilson@example.com	602-555-0155	\N	\N	\N	\N	email	2016-08-22	$2b$12$pinFrankWilson000000000000000000000000000000000000	f
11	1	\N	Shirley	Davis	shirley.davis@example.com	623-555-0160	13000 N 103rd Ave	Sun City	AZ	85351	phone	2024-01-08	$2b$12$pinShirleyDavis00000000000000000000000000000000000	t
12	1	\N	Carl	Moore	carl.moore@example.com	\N	\N	\N	\N	\N	email	2025-05-30	$2b$12$pinCarlMoore000000000000000000000000000000000000	t
13	2	3	Anh	Nguyen	anh.nguyen@example.com	480-555-0201	1550 S Power Rd	Mesa	AZ	85206	email	2020-02-14	$2b$12$pinAnhNguyen000000000000000000000000000000000000	t
14	2	3	Minh	Nguyen	minh.nguyen@example.com	480-555-0202	1550 S Power Rd	Mesa	AZ	85206	email	2020-02-14	$2b$12$pinMinhNguyen00000000000000000000000000000000000	t
15	2	4	Raj	Patel	raj.patel@example.com	480-555-0210	2233 E Brown Rd	Mesa	AZ	85213	email	2021-07-19	$2b$12$pinRajPatel0000000000000000000000000000000000000	t
16	2	4	Sunita	Patel	\N	480-555-0211	2233 E Brown Rd	Mesa	AZ	85213	mail	2021-07-19	\N	t
17	2	\N	Joan	Clark	joan.clark@example.com	480-555-0220	\N	\N	\N	\N	email	2018-10-03	$2b$12$pinJoanClark000000000000000000000000000000000000	t
18	2	\N	Arthur	Lewis	\N	480-555-0230	\N	\N	\N	\N	phone	2019-12-12	\N	t
19	2	\N	Helen	Young	helen.young@example.com	\N	\N	\N	\N	\N	email	2022-03-27	$2b$12$pinHelenYoung00000000000000000000000000000000000	t
20	2	\N	Robert	Hall	robert.hall@example.com	480-555-0245	6800 E Main St	Mesa	AZ	85205	email	2023-08-14	$2b$12$pinRobertHall00000000000000000000000000000000000	t
\.


--
-- Data for Name: membership_term; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.membership_term (member_id, year, club_id, tier, status) FROM stdin;
1	2025	1	family	active
2	2025	1	family	active
3	2025	1	family	active
4	2025	1	family	active
5	2025	1	individual	active
6	2025	1	individual	active
7	2025	1	waived	waived
8	2025	1	individual	active
9	2025	1	individual	active
11	2025	1	waived	waived
12	2025	1	individual	active
13	2025	2	family	active
14	2025	2	family	active
15	2025	2	family	active
16	2025	2	family	active
17	2025	2	individual	active
18	2025	2	individual	active
19	2025	2	individual	active
20	2025	2	individual	active
1	2026	1	family	active
2	2026	1	family	active
3	2026	1	family	active
4	2026	1	family	active
5	2026	1	individual	active
7	2026	1	waived	waived
9	2026	1	individual	lapsed
11	2026	1	waived	waived
12	2026	1	individual	active
13	2026	2	family	active
14	2026	2	family	active
15	2026	2	family	active
16	2026	2	family	active
17	2026	2	individual	active
19	2026	2	individual	active
20	2026	2	individual	lapsed
\.


--
-- Data for Name: raffle_ticket_purchase; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.raffle_ticket_purchase (purchase_id, member_id, fundraiser_id, club_id, fundraiser_type, purchase_date, quantity, unit_price) FROM stdin;
1	1	1	1	raffle	2026-11-02	10	2.00
2	2	1	1	raffle	2026-11-02	5	2.00
3	7	1	1	raffle	2026-11-03	20	2.00
4	12	1	1	raffle	2026-11-04	4	2.00
5	5	1	1	raffle	2026-11-05	10	2.00
6	1	1	1	raffle	2026-11-06	10	2.00
7	13	4	2	raffle	2026-10-05	10	1.00
8	14	4	2	raffle	2026-10-05	5	1.00
9	17	4	2	raffle	2026-10-12	8	1.00
10	19	4	2	raffle	2026-10-18	6	1.00
\.


--
-- Data for Name: registration; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.registration (member_id, event_id, club_id, status) FROM stdin;
1	1	1	attended
2	1	1	attended
3	1	1	attended
4	1	1	attended
5	1	1	attended
7	1	1	attended
9	1	1	no_show
1	2	1	registered
5	2	1	registered
6	2	1	registered
11	2	1	registered
1	3	1	registered
2	3	1	registered
7	3	1	registered
12	3	1	registered
13	4	2	attended
14	4	2	attended
15	4	2	no_show
17	4	2	attended
16	5	2	registered
19	5	2	registered
20	5	2	registered
\.


--
-- Data for Name: role_assignment; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.role_assignment (role_assignment_id, member_id, committee_id, club_id, role, start_date, end_date) FROM stdin;
1	7	1	1	president	2022-01-01	2025-12-31
2	1	1	1	president	2026-01-01	\N
3	1	1	1	treasurer	2023-01-01	2025-12-31
4	5	1	1	treasurer	2026-01-01	\N
5	5	2	1	chair	2024-01-01	2025-12-31
6	6	2	1	chair	2026-01-01	\N
7	11	3	1	chair	2025-03-01	\N
8	13	4	2	president	2024-01-01	\N
9	15	4	2	treasurer	2024-01-01	\N
10	17	5	2	chair	2025-01-01	\N
\.


--
-- Data for Name: venue; Type: TABLE DATA; Schema: public; Owner: adityaranjan
--

COPY public.venue (venue_id, name, address, wheelchair_access, parking) FROM stdin;
1	Bell Recreation Center	16820 N 99th Ave, Sun City, AZ 85351	t	t
2	Sun City Library Room B	16828 N 99th Ave, Sun City, AZ 85351	t	f
3	Mesa Community Garden Gate	1100 N Gilbert Rd, Mesa, AZ 85203	f	t
4	Red Mountain Senior Center	7550 E Adobe Rd, Mesa, AZ 85207	t	t
\.


--
-- Name: announcement_announcement_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.announcement_announcement_id_seq', 4, true);


--
-- Name: club_club_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.club_club_id_seq', 2, true);


--
-- Name: committee_committee_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.committee_committee_id_seq', 5, true);


--
-- Name: donation_donation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.donation_donation_id_seq', 8, true);


--
-- Name: donor_donor_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.donor_donor_id_seq', 6, true);


--
-- Name: dues_payment_payment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.dues_payment_payment_id_seq', 21, true);


--
-- Name: event_event_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.event_event_id_seq', 5, true);


--
-- Name: fundraiser_fundraiser_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.fundraiser_fundraiser_id_seq', 4, true);


--
-- Name: household_household_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.household_household_id_seq', 4, true);


--
-- Name: member_member_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.member_member_id_seq', 20, true);


--
-- Name: raffle_ticket_purchase_purchase_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.raffle_ticket_purchase_purchase_id_seq', 10, true);


--
-- Name: role_assignment_role_assignment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.role_assignment_role_assignment_id_seq', 10, true);


--
-- Name: venue_venue_id_seq; Type: SEQUENCE SET; Schema: public; Owner: adityaranjan
--

SELECT pg_catalog.setval('public.venue_venue_id_seq', 4, true);


--
-- Name: admin admin_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.admin
    ADD CONSTRAINT admin_pkey PRIMARY KEY (member_id);


--
-- Name: announcement announcement_announcement_id_club_id_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.announcement
    ADD CONSTRAINT announcement_announcement_id_club_id_key UNIQUE (announcement_id, club_id);


--
-- Name: announcement announcement_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.announcement
    ADD CONSTRAINT announcement_pkey PRIMARY KEY (announcement_id);


--
-- Name: club club_name_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.club
    ADD CONSTRAINT club_name_key UNIQUE (name);


--
-- Name: club club_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.club
    ADD CONSTRAINT club_pkey PRIMARY KEY (club_id);


--
-- Name: committee committee_club_id_name_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT committee_club_id_name_key UNIQUE (club_id, name);


--
-- Name: committee committee_committee_id_club_id_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT committee_committee_id_club_id_key UNIQUE (committee_id, club_id);


--
-- Name: committee committee_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT committee_pkey PRIMARY KEY (committee_id);


--
-- Name: delivery delivery_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.delivery
    ADD CONSTRAINT delivery_pkey PRIMARY KEY (announcement_id, member_id);


--
-- Name: donation donation_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donation
    ADD CONSTRAINT donation_pkey PRIMARY KEY (donation_id);


--
-- Name: donation donation_receipt_number_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donation
    ADD CONSTRAINT donation_receipt_number_key UNIQUE (receipt_number);


--
-- Name: donor donor_member_id_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donor
    ADD CONSTRAINT donor_member_id_key UNIQUE (member_id);


--
-- Name: donor donor_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donor
    ADD CONSTRAINT donor_pkey PRIMARY KEY (donor_id);


--
-- Name: dues_payment dues_payment_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.dues_payment
    ADD CONSTRAINT dues_payment_pkey PRIMARY KEY (payment_id);


--
-- Name: event event_event_id_club_id_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.event
    ADD CONSTRAINT event_event_id_club_id_key UNIQUE (event_id, club_id);


--
-- Name: event event_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.event
    ADD CONSTRAINT event_pkey PRIMARY KEY (event_id);


--
-- Name: family_coverage family_coverage_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.family_coverage
    ADD CONSTRAINT family_coverage_pkey PRIMARY KEY (member_id, year);


--
-- Name: fee_schedule fee_schedule_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.fee_schedule
    ADD CONSTRAINT fee_schedule_pkey PRIMARY KEY (club_id, year, tier);


--
-- Name: fundraiser fundraiser_fundraiser_id_club_id_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.fundraiser
    ADD CONSTRAINT fundraiser_fundraiser_id_club_id_key UNIQUE (fundraiser_id, club_id);


--
-- Name: fundraiser fundraiser_fundraiser_id_club_id_type_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.fundraiser
    ADD CONSTRAINT fundraiser_fundraiser_id_club_id_type_key UNIQUE (fundraiser_id, club_id, type);


--
-- Name: fundraiser fundraiser_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.fundraiser
    ADD CONSTRAINT fundraiser_pkey PRIMARY KEY (fundraiser_id);


--
-- Name: household household_household_id_club_id_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.household
    ADD CONSTRAINT household_household_id_club_id_key UNIQUE (household_id, club_id);


--
-- Name: household household_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.household
    ADD CONSTRAINT household_pkey PRIMARY KEY (household_id);


--
-- Name: member member_club_id_email_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_club_id_email_key UNIQUE (club_id, email);


--
-- Name: member member_member_id_club_id_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_member_id_club_id_key UNIQUE (member_id, club_id);


--
-- Name: member member_member_id_household_id_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_member_id_household_id_key UNIQUE (member_id, household_id);


--
-- Name: member member_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_pkey PRIMARY KEY (member_id);


--
-- Name: membership_term membership_term_member_id_year_tier_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.membership_term
    ADD CONSTRAINT membership_term_member_id_year_tier_key UNIQUE (member_id, year, tier);


--
-- Name: membership_term membership_term_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.membership_term
    ADD CONSTRAINT membership_term_pkey PRIMARY KEY (member_id, year);


--
-- Name: raffle_ticket_purchase raffle_ticket_purchase_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.raffle_ticket_purchase
    ADD CONSTRAINT raffle_ticket_purchase_pkey PRIMARY KEY (purchase_id);


--
-- Name: registration registration_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.registration
    ADD CONSTRAINT registration_pkey PRIMARY KEY (member_id, event_id);


--
-- Name: role_assignment role_assignment_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.role_assignment
    ADD CONSTRAINT role_assignment_pkey PRIMARY KEY (role_assignment_id);


--
-- Name: venue venue_name_address_key; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.venue
    ADD CONSTRAINT venue_name_address_key UNIQUE (name, address);


--
-- Name: venue venue_pkey; Type: CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.venue
    ADD CONSTRAINT venue_pkey PRIMARY KEY (venue_id);


--
-- Name: member_selfservice_phone; Type: INDEX; Schema: public; Owner: adityaranjan
--

CREATE UNIQUE INDEX member_selfservice_phone ON public.member USING btree (club_id, phone) WHERE ((pin_hash IS NOT NULL) AND (phone IS NOT NULL));


--
-- Name: registration registration_capacity; Type: TRIGGER; Schema: public; Owner: adityaranjan
--

CREATE TRIGGER registration_capacity BEFORE INSERT ON public.registration FOR EACH ROW EXECUTE FUNCTION public.check_event_capacity();


--
-- Name: admin admin_member_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.admin
    ADD CONSTRAINT admin_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.member(member_id);


--
-- Name: announcement announcement_author_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.announcement
    ADD CONSTRAINT announcement_author_id_club_id_fkey FOREIGN KEY (author_id, club_id) REFERENCES public.member(member_id, club_id);


--
-- Name: announcement announcement_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.announcement
    ADD CONSTRAINT announcement_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.admin(member_id);


--
-- Name: announcement announcement_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.announcement
    ADD CONSTRAINT announcement_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.club(club_id);


--
-- Name: committee committee_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT committee_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.club(club_id);


--
-- Name: delivery delivery_announcement_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.delivery
    ADD CONSTRAINT delivery_announcement_id_club_id_fkey FOREIGN KEY (announcement_id, club_id) REFERENCES public.announcement(announcement_id, club_id);


--
-- Name: delivery delivery_member_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.delivery
    ADD CONSTRAINT delivery_member_id_club_id_fkey FOREIGN KEY (member_id, club_id) REFERENCES public.member(member_id, club_id);


--
-- Name: donation donation_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donation
    ADD CONSTRAINT donation_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.club(club_id);


--
-- Name: donation donation_donor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donation
    ADD CONSTRAINT donation_donor_id_fkey FOREIGN KEY (donor_id) REFERENCES public.donor(donor_id);


--
-- Name: donation donation_fundraiser_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donation
    ADD CONSTRAINT donation_fundraiser_id_club_id_fkey FOREIGN KEY (fundraiser_id, club_id) REFERENCES public.fundraiser(fundraiser_id, club_id);


--
-- Name: donor donor_member_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.donor
    ADD CONSTRAINT donor_member_id_fkey FOREIGN KEY (member_id) REFERENCES public.member(member_id);


--
-- Name: dues_payment dues_payment_member_id_year_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.dues_payment
    ADD CONSTRAINT dues_payment_member_id_year_fkey FOREIGN KEY (member_id, year) REFERENCES public.membership_term(member_id, year);


--
-- Name: event event_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.event
    ADD CONSTRAINT event_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.club(club_id);


--
-- Name: event event_venue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.event
    ADD CONSTRAINT event_venue_id_fkey FOREIGN KEY (venue_id) REFERENCES public.venue(venue_id);


--
-- Name: family_coverage family_coverage_member_id_household_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.family_coverage
    ADD CONSTRAINT family_coverage_member_id_household_id_fkey FOREIGN KEY (member_id, household_id) REFERENCES public.member(member_id, household_id);


--
-- Name: family_coverage family_coverage_member_id_year_tier_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.family_coverage
    ADD CONSTRAINT family_coverage_member_id_year_tier_fkey FOREIGN KEY (member_id, year, tier) REFERENCES public.membership_term(member_id, year, tier);


--
-- Name: fee_schedule fee_schedule_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.fee_schedule
    ADD CONSTRAINT fee_schedule_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.club(club_id);


--
-- Name: fundraiser fundraiser_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.fundraiser
    ADD CONSTRAINT fundraiser_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.club(club_id);


--
-- Name: fundraiser fundraiser_event_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.fundraiser
    ADD CONSTRAINT fundraiser_event_id_club_id_fkey FOREIGN KEY (event_id, club_id) REFERENCES public.event(event_id, club_id);


--
-- Name: household household_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.household
    ADD CONSTRAINT household_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.club(club_id);


--
-- Name: member member_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_club_id_fkey FOREIGN KEY (club_id) REFERENCES public.club(club_id);


--
-- Name: member member_household_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_household_id_club_id_fkey FOREIGN KEY (household_id, club_id) REFERENCES public.household(household_id, club_id);


--
-- Name: membership_term membership_term_club_id_year_tier_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.membership_term
    ADD CONSTRAINT membership_term_club_id_year_tier_fkey FOREIGN KEY (club_id, year, tier) REFERENCES public.fee_schedule(club_id, year, tier);


--
-- Name: membership_term membership_term_member_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.membership_term
    ADD CONSTRAINT membership_term_member_id_club_id_fkey FOREIGN KEY (member_id, club_id) REFERENCES public.member(member_id, club_id);


--
-- Name: raffle_ticket_purchase raffle_ticket_purchase_fundraiser_id_club_id_fundraiser_ty_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.raffle_ticket_purchase
    ADD CONSTRAINT raffle_ticket_purchase_fundraiser_id_club_id_fundraiser_ty_fkey FOREIGN KEY (fundraiser_id, club_id, fundraiser_type) REFERENCES public.fundraiser(fundraiser_id, club_id, type);


--
-- Name: raffle_ticket_purchase raffle_ticket_purchase_member_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.raffle_ticket_purchase
    ADD CONSTRAINT raffle_ticket_purchase_member_id_club_id_fkey FOREIGN KEY (member_id, club_id) REFERENCES public.member(member_id, club_id);


--
-- Name: registration registration_event_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.registration
    ADD CONSTRAINT registration_event_id_club_id_fkey FOREIGN KEY (event_id, club_id) REFERENCES public.event(event_id, club_id);


--
-- Name: registration registration_member_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.registration
    ADD CONSTRAINT registration_member_id_club_id_fkey FOREIGN KEY (member_id, club_id) REFERENCES public.member(member_id, club_id);


--
-- Name: role_assignment role_assignment_committee_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.role_assignment
    ADD CONSTRAINT role_assignment_committee_id_club_id_fkey FOREIGN KEY (committee_id, club_id) REFERENCES public.committee(committee_id, club_id);


--
-- Name: role_assignment role_assignment_member_id_club_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: adityaranjan
--

ALTER TABLE ONLY public.role_assignment
    ADD CONSTRAINT role_assignment_member_id_club_id_fkey FOREIGN KEY (member_id, club_id) REFERENCES public.member(member_id, club_id);


--
-- PostgreSQL database dump complete
--

\unrestrict ToKG3RAmWh79xhvbwEUs9y38no81mxaFfohlLktodD591lLKW1uIEu9bofnyYwG

