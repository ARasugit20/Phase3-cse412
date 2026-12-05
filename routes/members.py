"""Members pages (Aditya): list/search, add, view, edit, deactivate, delete."""
from flask import Blueprint, flash, redirect, render_template, request, url_for
from psycopg import errors

from db import execute, query

bp = Blueprint("members", __name__, url_prefix="/members")

FIELDS = ["club_id", "household_id", "first_name", "last_name", "email", "phone",
          "preferred_contact", "street", "city", "state", "zip"]

# Friendly messages for the Phase 02 constraints, so the user never sees a stack trace.
CONSTRAINT_MESSAGES = {
    "member_club_id_email_key": "That email is already used by another member of this club.",
    "address_complete": "Fill in all of street, city, state and ZIP, or leave all four empty.",
    "preferred_contact_present": "The preferred contact method needs a matching email, phone or street address.",
    "member_zip_check": "ZIP must be exactly 5 digits.",
}


def form_values():
    """Read the form; empty boxes become NULL instead of ''."""
    vals = {f: (request.form.get(f) or "").strip() or None for f in FIELDS}
    if vals["state"]:
        vals["state"] = vals["state"].upper()
    return vals


def db_error_message(e):
    name = getattr(e.diag, "constraint_name", None)
    if name in CONSTRAINT_MESSAGES:
        return CONSTRAINT_MESSAGES[name]
    if isinstance(e, errors.UniqueViolation):
        return "That email is already used by another member of this club."
    if isinstance(e, errors.ForeignKeyViolation):
        return "The household must belong to the same club as the member."
    return f"Database rejected the change: {e.diag.message_primary}"


def dropdowns():
    clubs = query("SELECT club_id, name FROM club ORDER BY name")
    households = query("""SELECT h.household_id, h.club_id, h.street, c.name AS club_name
                          FROM household h JOIN club c USING (club_id)
                          ORDER BY c.name, h.street""")
    return clubs, households


# ---------------------------------------------------------------- READ / SEARCH
@bp.route("/")
def list_members():
    q = request.args.get("q", "").strip()
    club_id = request.args.get("club_id", "")
    status = request.args.get("status", "active")

    sql = """SELECT m.member_id, m.first_name, m.last_name, m.email, m.phone,
                    m.preferred_contact, m.join_date, m.is_active, c.name AS club_name
             FROM member m JOIN club c ON c.club_id = m.club_id
             WHERE 1=1"""
    params = []
    if q:  # name or email, case-insensitive
        sql += """ AND (m.first_name ILIKE %s OR m.last_name ILIKE %s OR m.email ILIKE %s
                        OR (m.first_name || ' ' || m.last_name) ILIKE %s)"""
        params += [f"%{q}%"] * 4
    if club_id:
        sql += " AND m.club_id = %s"
        params.append(club_id)
    if status == "active":
        sql += " AND m.is_active"
    elif status == "inactive":
        sql += " AND NOT m.is_active"
    sql += " ORDER BY m.last_name, m.first_name"

    members = query(sql, params)
    clubs = query("SELECT club_id, name FROM club ORDER BY name")
    return render_template("members/list.html", members=members, clubs=clubs,
                           q=q, club_id=club_id, status=status)


@bp.route("/<int:member_id>")
def view_member(member_id):
    m = query("""SELECT m.*, c.name AS club_name
                 FROM member m JOIN club c ON c.club_id = m.club_id
                 WHERE m.member_id = %s""", [member_id], one=True)
    if not m:
        flash("Member not found.", "error")
        return redirect(url_for("members.list_members"))
    terms = query("""SELECT * FROM membership_term WHERE member_id = %s ORDER BY year DESC""",
                  [member_id])
    events = query("""SELECT e.event_id, e.title, e.event_date, r.status
                      FROM registration r JOIN event e ON e.event_id = r.event_id
                      WHERE r.member_id = %s ORDER BY e.event_date DESC""", [member_id])
    return render_template("members/view.html", m=m, terms=terms, events=events)


# ---------------------------------------------------------------- CREATE (INSERT)
@bp.route("/new", methods=["GET", "POST"])
def new_member():
    clubs, households = dropdowns()
    if request.method == "POST":
        v = form_values()
        try:
            row = execute("""INSERT INTO member (club_id, household_id, first_name, last_name, email,
                                                 phone, preferred_contact, street, city, state, zip)
                             VALUES (%(club_id)s, %(household_id)s, %(first_name)s, %(last_name)s,
                                     %(email)s, %(phone)s, %(preferred_contact)s, %(street)s,
                                     %(city)s, %(state)s, %(zip)s)
                             RETURNING member_id""", v, returning=True)
            flash(f"Added {v['first_name']} {v['last_name']} (member #{row['member_id']}).", "success")
            return redirect(url_for("members.view_member", member_id=row["member_id"]))
        except errors.IntegrityError as e:
            flash(db_error_message(e), "error")
            return render_template("members/form.html", m=v, clubs=clubs, households=households,
                                   mode="new")
    return render_template("members/form.html", m={"preferred_contact": "email"}, clubs=clubs,
                           households=households, mode="new")


# ---------------------------------------------------------------- UPDATE
@bp.route("/<int:member_id>/edit", methods=["GET", "POST"])
def edit_member(member_id):
    clubs, households = dropdowns()
    if request.method == "POST":
        v = form_values()
        v["member_id"] = member_id
        try:
            execute("""UPDATE member SET club_id=%(club_id)s, household_id=%(household_id)s,
                              first_name=%(first_name)s, last_name=%(last_name)s, email=%(email)s,
                              phone=%(phone)s, preferred_contact=%(preferred_contact)s,
                              street=%(street)s, city=%(city)s, state=%(state)s, zip=%(zip)s
                       WHERE member_id=%(member_id)s""", v)
            flash("Member updated.", "success")
            return redirect(url_for("members.view_member", member_id=member_id))
        except errors.IntegrityError as e:
            flash(db_error_message(e), "error")
            return render_template("members/form.html", m=v, clubs=clubs, households=households,
                                   mode="edit")
    m = query("SELECT * FROM member WHERE member_id = %s", [member_id], one=True)
    if not m:
        flash("Member not found.", "error")
        return redirect(url_for("members.list_members"))
    return render_template("members/form.html", m=m, clubs=clubs, households=households, mode="edit")


@bp.route("/<int:member_id>/toggle-active", methods=["POST"])
def toggle_active(member_id):
    # Business rule 5: members with history are deactivated, not deleted.
    row = execute("""UPDATE member SET is_active = NOT is_active WHERE member_id = %s
                     RETURNING is_active""", [member_id], returning=True)
    flash("Member reactivated." if row["is_active"] else "Member deactivated.", "success")
    return redirect(url_for("members.view_member", member_id=member_id))


# ---------------------------------------------------------------- DELETE
@bp.route("/<int:member_id>/delete", methods=["POST"])
def delete_member(member_id):
    try:
        execute("DELETE FROM member WHERE member_id = %s", [member_id])
        flash(f"Member #{member_id} deleted.", "success")
        return redirect(url_for("members.list_members"))
    except errors.ForeignKeyViolation:
        # The foreign keys protect history (dues, registrations, donations...).
        flash("This member has dues, registrations or other history, so the database will not "
              "delete them. Deactivate them instead.", "error")
        return redirect(url_for("members.view_member", member_id=member_id))
