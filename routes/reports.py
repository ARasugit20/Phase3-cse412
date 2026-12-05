"""Reports (Meha). Starter stub: put the two Phase 02 SELECTs here."""
from flask import Blueprint, render_template

bp = Blueprint("reports", __name__, url_prefix="/reports")


@bp.route("/")
def reports_home():
    return render_template("reports.html")
