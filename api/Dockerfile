FROM python:3.13-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    && addgroup --system api \
    && adduser --system --uid 1000 --ingroup api api

COPY app.py .

# La API no se ejecuta como root
USER 1000
EXPOSE 5000
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--threads", "4", "--access-logfile", "-", "--no-control-socket", "app:app"]
