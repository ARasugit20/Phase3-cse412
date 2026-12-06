from flask import Blueprint, render_template

from db import query

bp = Blueprint("dashboard", __name__)


@bp.route("/")
def home():
    members = query("SELECT COUNT(*) AS total FROM member WHERE is_active = TRUE", one=True)["total"]
    clubs = query("SELECT COUNT(*) AS total FROM club", one=True)["total"]

    donations = query("SELECT SUM(amount) AS total FROM donation", one=True)["total"]
    dues = query("SELECT SUM(amount) AS total FROM dues_payment", one=True)["total"]
    raffle = query("SELECT SUM(quantity * unit_price) AS total FROM raffle_ticket_purchase", one=True)["total"]
    money = donations + dues + raffle

    events = query("""
        SELECT e.title, e.event_date, c.name AS club_name, e.capacity,
               COUNT(r.member_id) AS signed_up
        FROM event e
        JOIN club c ON e.club_id = c.club_id
        LEFT JOIN registration r ON e.event_id = r.event_id
        WHERE e.event_date >= CURRENT_DATE
        GROUP BY e.event_id, e.title, e.event_date, c.name, e.capacity
        ORDER BY e.event_date
    """)

    return render_template("dashboard.html", members=members, clubs=clubs, events=events,
                           money=money, donations=donations, dues=dues, raffle=raffle)
