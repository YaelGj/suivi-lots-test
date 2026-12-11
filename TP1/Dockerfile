# Étage 1 : installe les dépendances avec tous les outils de construction.
FROM python:3.12 AS construction
WORKDIR /app
COPY requirements.txt .
RUN python -m venv /venv && /venv/bin/pip install -r requirements.txt

# Étage 2 : image légère, sans les outils de construction.
FROM python:3.12-slim
COPY --from=construction /venv /venv
COPY app/ /app/app/
WORKDIR /app
# /data reçoit la base des scans : il doit appartenir à lots.
RUN useradd --create-home lots && mkdir /data && chown lots /data
USER lots
EXPOSE 8080
CMD ["/venv/bin/uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
