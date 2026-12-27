import os

import psycopg2
from flask import Flask, jsonify
from prometheus_flask_exporter import PrometheusMetrics

app = Flask(__name__)
PrometheusMetrics(app, group_by="url_rule")  # publica /metrics para Prometheus


def get_db():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "db"),
        dbname=os.getenv("DB_NAME", "appdb"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD"),
    )


def run_query(sql):
    conn = get_db()
    try:
        with conn.cursor() as cur:
            cur.execute(sql)
            return cur.fetchall()
    finally:
        conn.close()


@app.get("/health")
def health():
    return jsonify({"status": "ok"})


@app.get("/users")
def users():
    rows = run_query("SELECT id, name FROM users ORDER BY id")
    return jsonify([{"id": r[0], "name": r[1]} for r in rows])


@app.get("/orders")
def orders():
    rows = run_query(
        "SELECT o.id, u.name, o.product, o.amount "
        "FROM orders o JOIN users u ON u.id = o.user_id ORDER BY o.id"
    )
    return jsonify(
        [{"id": r[0], "user": r[1], "product": r[2], "amount": float(r[3])} for r in rows]
    )
