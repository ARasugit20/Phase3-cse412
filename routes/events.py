"""Club events and member registrations."""
from flask import Blueprint, abort, flash, redirect, render_template, request, url_for
from psycopg import errors

from db import execute, query

bp = Blueprint("events", __name__, url_prefix="/events")

EVENTS = """
    SELECT e.event_id, e.club_id, e.title, e.event_date, e.event_time, e.capacity,
           c.name AS club_name, v.name AS venue,
           (SELECT COUNT(*) FROM registration r WHERE r.event_id = e.event_id) AS registered
    FROM event e
    JOIN club c USING (club_id)
    JOIN venue v USING (venue_id)
"""


@bp.get("/")
def list_events():
    events = query(EVENTS + " ORDER BY e.event_date, e.event_time, e.event_id")
    return render_template("events.html", events=events)


@bp.get("/<int:event_id>")
def details(event_id):
    event = query(EVENTS + " WHERE e.event_id = %s", (event_id,), one=True)
    if not event:
        abort(404)
    members = query("""
        SELECT m.member_id, m.first_name, m.last_name, r.status
        FROM member m
        LEFT JOIN registration r ON r.member_id = m.member_id AND r.event_id = %s
        WHERE m.club_id = %s AND (m.is_active OR r.member_id IS NOT NULL)
        ORDER BY m.last_name, m.first_name, m.member_id
    """, (event_id, event["club_id"]))
    return render_template("event_details.html", event=event, members=members)


@bp.post("/<int:event_id>/register")
def register(event_id):
    member_id = request.form.get("member_id", type=int)
    try:
        added = execute("""
            INSERT INTO registration (event_id, member_id, club_id)
            SELECT e.event_id, m.member_id, e.club_id
            FROM event e JOIN member m USING (club_id)
            WHERE e.event_id = %s AND m.member_id = %s AND m.is_active
        """, (event_id, member_id))
        if added:
            flash("Registration added.", "success")
        else:
            flash("Select an active member of this club.", "error")
    except errors.UniqueViolation:
        flash("This member is already registered.", "error")
    except errors.RaiseException as error:
        if "is full (capacity" not in error.diag.message_primary:
            raise
        flash("This event is full.", "error")
    return redirect(url_for("events.details", event_id=event_id))


@bp.post("/<int:event_id>/cancel/<int:member_id>")
def cancel(event_id, member_id):
    removed = execute("""
        DELETE FROM registration
        WHERE event_id = %s AND member_id = %s AND status = 'registered'
    """, (event_id, member_id))
    if removed:
        flash("Registration canceled. One spot is now available again.", "success")
    else:
        flash("There is no active registration to cancel.", "error")
    return redirect(url_for("events.details", event_id=event_id))
