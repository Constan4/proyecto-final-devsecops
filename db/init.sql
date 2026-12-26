-- Postgres ejecuta este fichero solo la primera vez, cuando el volumen está vacío

CREATE TABLE users (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL
);

CREATE TABLE orders (
    id      SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users (id),
    product TEXT NOT NULL,
    amount  NUMERIC(10, 2) NOT NULL
);

INSERT INTO users (name) VALUES ('Ana'), ('Luis'), ('Marta');

INSERT INTO orders (user_id, product, amount) VALUES
    (1, 'Teclado', 45.90),
    (1, 'Auriculares', 19.95),
    (3, 'Monitor', 189.00);
