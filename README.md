# Club Membership Portal (CSE 412, Group 24)

A web app for running a small nonprofit club: members, events, registrations, dues, donations and fundraisers in one PostgreSQL database. Built with Flask and PostgreSQL, both free and open source.

Team: Sumedha Gupta, Meha Patel, Aman Adhav, Aditya

## Tech stack
- **Database:** PostgreSQL 14+ (19 tables, PK/FK/UNIQUE/CHECK constraints, capacity trigger)
- **Back end:** Python 3.10+, Flask 3, psycopg 3
- **Front end:** Jinja2 HTML templates and CSS
- **Config:** python-dotenv (`.env` file)

## Project layout
```
app.py              Flask app; registers one blueprint per page
db.py               Database connection and query helpers
routes/             dashboard.py, members.py, events.py, reports.py
templates/          HTML pages (Jinja2)
static/style.css    Styles
db/01_schema.sql    Creates all 19 tables, constraints and the trigger
db/02_data.sql      Sample data for two clubs (221 rows)
db/members.csv      20 members, bulk-loaded with COPY
db/club_portal_dump.sql   Full pg_dump of the database (schema + data)
```

## Setup

### 1. Prerequisites
- Python 3.10 or newer
- PostgreSQL 14 or newer, running locally (Postgres.app or Homebrew on Mac)
- Git

### 2. Clone
```bash
git clone https://github.com/ARasugit20/Phase3-cse412.git
cd Phase3-cse412
```

### 3. Create and load the database
**Option A, from the dump (quickest):**
```bash
createdb club_portal
psql -d club_portal -f db/club_portal_dump.sql
```

**Option B, from the Phase 02 scripts:**
```bash
createdb club_portal
cp db/members.csv /Users/Shared/members.csv     # 02_data.sql reads the CSV from here (Mac)
psql -d club_portal -f db/01_schema.sql
psql -d club_portal -f db/02_data.sql
```
On Windows, copy `members.csv` to `C:/club_portal/members.csv` and change the `FROM` line in `02_data.sql` (see the comment in that file).

The last script prints row counts; `member` should be 20.

### 4. Install and configure
```bash
python3 -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env
```
Edit `DATABASE_URL` in `.env` to match your PostgreSQL user, for example
`postgresql://postgres:yourpassword@localhost:5432/club_portal`.

### 5. Run
```bash
flask run
```
Open http://127.0.0.1:5000.

**Expected output:** the Dashboard shows 19 active members, 2 clubs and the upcoming events. The Members page lists 19 active members across Sun City Seniors Club and Mesa Golden Years Club.

## Authentication
No login is required to test the app. It opens directly to the officer dashboard.

## Features
- **Members:** search by name or email with club and status filters; add, edit, deactivate/reactivate and delete members. Database constraints (unique email per club, preferred contact must have a matching detail, all-or-nothing address) are shown as clear messages.
- **Events and registrations:** register members, cancel registrations; the trigger blocks sign-ups once an event is full.
- **Reports:** members who have not renewed, fundraiser totals against goals.
- **Dashboard:** totals at a glance.
