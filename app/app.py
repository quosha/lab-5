import os
import psycopg2
from flask import Flask, render_template, request, redirect, url_for

app = Flask(__name__)

DB_HOST = os.environ.get("DB_HOST", "localhost")
DB_PORT = os.environ.get("DB_PORT", "5432")
DB_NAME = os.environ.get("DB_NAME", "service_center")
DB_USER = os.environ.get("DB_USER", "admin")
DB_PASS = os.environ.get("DB_PASS", "secret")


def get_db():
    return psycopg2.connect(
        host=DB_HOST,
        port=DB_PORT,
        dbname=DB_NAME,
        user=DB_USER,
        password=DB_PASS,
    )


def init_db():
    try:
        conn = get_db()
        cur = conn.cursor()
        cur.execute("""
            CREATE TABLE IF NOT EXISTS requests (
                id SERIAL PRIMARY KEY,
                client_name VARCHAR(100) NOT NULL,
                description TEXT NOT NULL,
                status VARCHAR(20) DEFAULT 'CREATED',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        """)
        conn.commit()
        cur.close()
        conn.close()
    except Exception as e:
        print(f"DB init error: {e}")


@app.route("/")
def index():
    try:
        conn = get_db()
        cur = conn.cursor()
        cur.execute("SELECT id, client_name, description, status, created_at FROM requests ORDER BY id DESC")
        rows = cur.fetchall()
        cur.close()
        conn.close()
        return render_template("index.html", requests=rows)
    except Exception as e:
        return f"DB error: {e}", 500


@app.route("/add", methods=["POST"])
def add():
    client_name = request.form.get("client_name")
    description = request.form.get("description")
    if not client_name or not description:
        return redirect(url_for("index"))
    try:
        conn = get_db()
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO requests (client_name, description) VALUES (%s, %s)",
            (client_name, description),
        )
        conn.commit()
        cur.close()
        conn.close()
    except Exception as e:
        return f"Insert error: {e}", 500
    return redirect(url_for("index"))


@app.route("/status/<int:req_id>/<status>")
def set_status(req_id, status):
    if status not in ("IN_WORK", "READY", "CANCELLED", "COMPLETED"):
        return redirect(url_for("index"))
    try:
        conn = get_db()
        cur = conn.cursor()
        cur.execute("UPDATE requests SET status = %s WHERE id = %s", (status, req_id))
        conn.commit()
        cur.close()
        conn.close()
    except Exception as e:
        return f"Update error: {e}", 500
    return redirect(url_for("index"))


if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5000, debug=False)
