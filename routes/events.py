"""Events and registrations (Aman). Starter stub: replace with the real pages."""
from flask import Blueprint, render_template

from db import query

bp = Blueprint("events", __name__, url_prefix="/events")


@bp.route("/")
def list_events():
    events = query("""SELECT e.event_id, e.title, e.event_date, e.capacity, c.name AS club_name,
                             (SELECT COUNT(*) FROM registration r WHERE r.event_id = e.event_id) AS registered
                      FROM event e JOIN club c USING (club_id)
                      ORDER BY e.event_date""")
    return render_template("events.html", events=events)
