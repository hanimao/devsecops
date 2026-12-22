"""Sentinel - a small demo security portal for the ALB + WAF project.

Endpoints
  GET  /              landing page
  GET  /health        {"status": "ok"}  (ALB / ECS health checks)
  GET  /login         login form; also accepts ?username=&password= (for WAF tests)
  POST /login         form post or JSON {"username": ..., "password": ...}
  GET  /dashboard     shown after a successful login
  GET  /logout
  GET  /api/info      which container served the request (useful behind the ALB)

The login is a mock: credentials come from env vars, nothing touches a database.
"""
import hmac
import logging
import os
import platform
import socket
import time
from datetime import datetime, timezone

from flask import (Flask, jsonify, redirect, render_template, request,
                   session, url_for)

APP_VERSION = os.getenv("APP_VERSION", "1.0.0")
DEMO_USER = os.getenv("DEMO_USERNAME", "demo")
DEFAULT_PASS = "sentinel123"
DEMO_PASS = os.getenv("DEMO_PASSWORD", DEFAULT_PASS)
USING_DEFAULT_PASS = DEMO_PASS == DEFAULT_PASS
STARTED = time.time()

if USING_DEFAULT_PASS:
    logging.getLogger(__name__).warning(
        "DEMO_PASSWORD not set: using the default demo password. Set it outside local dev.")

app = Flask(__name__)
app.secret_key = os.getenv("SECRET_KEY") or os.urandom(32)
app.config.update(
    SESSION_COOKIE_HTTPONLY=True,
    SESSION_COOKIE_SAMESITE="Lax",
    SESSION_COOKIE_SECURE=os.getenv("COOKIE_SECURE", "false").lower() == "true",
    MAX_CONTENT_LENGTH=16 * 1024,  # login bodies are tiny; reject anything larger
)

# Simple in-memory feed of recent login attempts shown on the dashboard.
RECENT = []


def _record(username: str, ok: bool) -> None:
    RECENT.insert(0, {
        "user": username[:40] or "(blank)",
        "ok": ok,
        "ip": _client_ip(),
        "at": datetime.now(timezone.utc).strftime("%H:%M:%S UTC"),
    })
    del RECENT[10:]


def _client_ip() -> str:
    # The ALB appends the real client IP as the LAST X-Forwarded-For entry.
    # Earlier entries are whatever the client sent and can be spoofed.
    xff = request.headers.get("X-Forwarded-For", "")
    return xff.split(",")[-1].strip() if xff else (request.remote_addr or "-")


def _check(username: str, password: str) -> bool:
    # Compare bytes (str compare_digest rejects non-ASCII) and always run both
    # comparisons so response time doesn't reveal whether the username exists.
    user_ok = hmac.compare_digest(username.encode(), DEMO_USER.encode())
    pass_ok = hmac.compare_digest(password.encode(), DEMO_PASS.encode())
    return user_ok and pass_ok


def _wants_json() -> bool:
    return request.is_json or request.accept_mimetypes.best == "application/json"


@app.after_request
def security_headers(resp):
    resp.headers.setdefault("X-Content-Type-Options", "nosniff")
    resp.headers.setdefault("X-Frame-Options", "DENY")
    resp.headers.setdefault("Referrer-Policy", "no-referrer")
    resp.headers.setdefault(
        "Content-Security-Policy",
        "default-src 'self'; style-src 'self'; img-src 'self' data:; "
        "script-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'")
    resp.headers.setdefault("Strict-Transport-Security", "max-age=31536000; includeSubDomains")
    resp.headers.setdefault("Permissions-Policy", "camera=(), microphone=(), geolocation=()")
    resp.headers.setdefault("Cache-Control", "no-store")
    return resp


@app.get("/health")
def health():
    return jsonify(status="ok")


@app.get("/")
def index():
    return render_template("index.html", version=APP_VERSION)


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "GET":
        if request.args:
            # Query strings end up in ALB/WAF logs and browser history, so
            # credentials are never accepted here. This path exists so WAF tests
            # (e.g. /login?username=' or 1=1 --) have a real endpoint to hit.
            return jsonify(success=False,
                           message="Send credentials in a POST body"), 400
        return render_template("login.html", error=None, username="",
                               show_hint=USING_DEFAULT_PASS)

    data = request.get_json(silent=True) or request.form
    username = str(data.get("username", ""))[:128]
    password = str(data.get("password", ""))[:128]

    ok = _check(username, password)
    _record(username, ok)

    if _wants_json():
        code = 200 if ok else 401
        return jsonify(success=ok, user=username if ok else None,
                       message="Welcome back" if ok else "Invalid credentials"), code

    if ok:
        session.clear()  # fresh session on login (prevents session fixation)
        session["user"] = username
        return redirect(url_for("dashboard"))
    return render_template("login.html", error="Invalid username or password",
                           username=username, show_hint=USING_DEFAULT_PASS), 401


@app.get("/dashboard")
def dashboard():
    if "user" not in session:
        return redirect(url_for("login"))
    return render_template("dashboard.html", user=session["user"],
                           recent=RECENT, info=_info())


@app.get("/logout")
def logout():
    session.clear()
    return redirect(url_for("index"))


def _info() -> dict:
    return {
        "hostname": socket.gethostname(),
        "version": APP_VERSION,
        "python": platform.python_version(),
        "uptime_seconds": int(time.time() - STARTED),
        "region": os.getenv("AWS_REGION", "local"),
        "task": os.getenv("ECS_CONTAINER_METADATA_URI_V4", "").rsplit("/", 1)[-1] or "local",
    }


@app.get("/api/info")
def info():
    return jsonify(_info())


@app.errorhandler(404)
def not_found(_):
    if _wants_json():
        return jsonify(error="not found"), 404
    return render_template("error.html", code=404, message="Page not found"), 404


if __name__ == "__main__":  # local dev only; containers use gunicorn
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "8080")))
