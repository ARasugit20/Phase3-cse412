"""Home dashboard (Sumedha). Starter version: real counts so the page works on day one."""
from flask import Blueprint, render_template

from db import query

bp = Blueprint("dashboard", __name__)


@bp.route("/")
def home():
    stats = query("""SELECT
        (SELECT COUNT(*) FROM member WHERE is_active)                AS active_members,
        (SELECT COUNT(*) FROM club)                                  AS clubs,
        (SELECT COUNT(*) FROM event WHERE event_date >= CURRENT_DATE) AS upcoming_events""",
                  one=True)
    return render_template("dashboard.html", stats=stats)
