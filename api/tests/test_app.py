from decimal import Decimal
from unittest.mock import patch

from app import app, run_query


def test_health():
    response = app.test_client().get("/health")
    assert response.status_code == 200
    assert response.get_json() == {"status": "ok"}


def test_users():
    with patch("app.run_query", return_value=[(1, "Ana"), (2, "Luis")]):
        response = app.test_client().get("/users")
    assert response.status_code == 200
    assert response.get_json() == [{"id": 1, "name": "Ana"}, {"id": 2, "name": "Luis"}]


def test_orders():
    with patch("app.run_query", return_value=[(1, "Ana", "Teclado", Decimal("45.90"))]):
        response = app.test_client().get("/orders")
    assert response.status_code == 200
    assert response.get_json() == [{"id": 1, "user": "Ana", "product": "Teclado", "amount": 45.9}]


def test_run_query_cierra_la_conexion():
    with patch("app.psycopg2.connect") as connect:
        run_query("SELECT 1")
    connect.return_value.close.assert_called_once()
