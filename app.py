"""Club Membership Portal - CSE 412 Group 24.

Each teammate owns one file in routes/ so nobody edits the same file:
  routes/dashboard.py  - Sumedha (home dashboard)
  routes/members.py    - Aditya  (members CRUD + search)
  routes/events.py     - Aman    (events + registrations)
  routes/reports.py    - Meha    (reports)
"""
import os

from flask import Flask
from dotenv import load_dotenv

from routes.dashboard import bp as dashboard_bp
from routes.members import bp as members_bp
from routes.events import bp as events_bp
from routes.reports import bp as reports_bp

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv("SECRET_KEY", "dev-only-secret")

app.register_blueprint(dashboard_bp)
app.register_blueprint(members_bp)
app.register_blueprint(events_bp)
app.register_blueprint(reports_bp)

if __name__ == "__main__":
    app.run(debug=True)
