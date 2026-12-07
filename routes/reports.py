"""Reports for renewals, fundraising goals, and money received by club."""
from datetime import date

from flask import Blueprint, render_template, request

from db import query

bp = Blueprint("reports", __name__, url_prefix="/reports")

# this part is for keeping the three Reports SELECT queries together -MP

RENEWALS = """
SELECT c.name AS club, m.member_id, m.first_name, m.last_name,
       COALESCE(t.status, 'No term') AS term_status,
       m.preferred_contact,
       CASE m.preferred_contact
            WHEN 'email' THEN m.email
            WHEN 'phone' THEN m.phone
            ELSE m.street || ', ' || m.city || ', ' || m.state || ' ' || m.zip
       END AS how_to_reach
FROM member m
JOIN club c ON c.club_id = m.club_id
LEFT JOIN membership_term t ON t.member_id = m.member_id AND t.year = %(year)s
WHERE m.is_active
  AND NOT EXISTS (SELECT 1 FROM membership_term x
                  WHERE x.member_id = m.member_id AND x.year = %(year)s
                    AND x.status IN ('active','waived'))
  AND (%(club_id)s::integer IS NULL OR c.club_id = %(club_id)s)
ORDER BY c.name, m.last_name, m.first_name, m.member_id
"""

FUNDRAISERS = """
SELECT f.name AS fundraiser, c.name AS club, f.type, f.goal_amount,
       COALESCE(r.ticket_total, 0)                                  AS ticket_total,
       COALESCE(d.donation_total, 0)                                AS donation_total,
       COALESCE(r.ticket_total, 0) + COALESCE(d.donation_total, 0) AS total_raised,
       ROUND(100 * (COALESCE(r.ticket_total, 0) + COALESCE(d.donation_total, 0))
             / NULLIF(f.goal_amount, 0), 1)                                    AS pct_of_goal
FROM fundraiser f
JOIN club c ON c.club_id = f.club_id
LEFT JOIN (SELECT fundraiser_id, SUM(quantity * unit_price) AS ticket_total
           FROM raffle_ticket_purchase GROUP BY fundraiser_id) r
       ON r.fundraiser_id = f.fundraiser_id
LEFT JOIN (SELECT fundraiser_id, SUM(amount) AS donation_total
           FROM donation GROUP BY fundraiser_id) d
       ON d.fundraiser_id = f.fundraiser_id
WHERE (%(club_id)s::integer IS NULL OR c.club_id = %(club_id)s)
ORDER BY pct_of_goal DESC NULLS LAST, c.name, f.name, f.fundraiser_id
"""

CLUB_TOTALS = """
WITH donations_by_club AS (
    SELECT club_id, SUM(amount) AS total
    FROM donation
    GROUP BY club_id
), dues_by_club AS (
    SELECT t.club_id, SUM(p.amount) AS total
    FROM dues_payment p
    JOIN membership_term t ON t.member_id = p.member_id AND t.year = p.year
    GROUP BY t.club_id
), tickets_by_club AS (
    SELECT club_id, SUM(quantity * unit_price) AS total
    FROM raffle_ticket_purchase
    GROUP BY club_id
)
SELECT c.name AS club,
       COALESCE(d.total, 0) AS donation_total,
       COALESCE(r.total, 0) AS ticket_total,
       COALESCE(p.total, 0) AS dues_total,
       COALESCE(d.total, 0) + COALESCE(r.total, 0) + COALESCE(p.total, 0) AS total_raised
FROM club c
LEFT JOIN donations_by_club d ON d.club_id = c.club_id
LEFT JOIN tickets_by_club r ON r.club_id = c.club_id
LEFT JOIN dues_by_club p ON p.club_id = c.club_id
WHERE (%(club_id)s::integer IS NULL OR c.club_id = %(club_id)s)
ORDER BY total_raised DESC, c.name, c.club_id
"""


@bp.route("/")
def reports_home():
    clubs = query("SELECT club_id, name FROM club ORDER BY name")
    years = {row["year"] for row in query("SELECT DISTINCT year FROM fee_schedule")}
    current_year = date.today().year
    years.add(current_year)

    club_id = request.args.get("club_id", type=int)
    if club_id not in {club["club_id"] for club in clubs}:
        club_id = None
    year = request.args.get("year", default=current_year, type=int)
    if year not in years:
        year = current_year

    club_filter = {"club_id": club_id}
    return render_template(
        "reports.html",
        clubs=clubs,
        club_id=club_id,
        years=sorted(years, reverse=True),
        year=year,
        renewals=query(RENEWALS, {**club_filter, "year": year}),
        fundraisers=query(FUNDRAISERS, club_filter),
        club_totals=query(CLUB_TOTALS, club_filter),
    )
