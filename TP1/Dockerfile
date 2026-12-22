# Étage 1 : installe les dépendances avec tous les outils de construction.
FROM python:3.12 AS TODO(TP1.2-a)
WORKDIR /app
COPY requirements.txt .
RUN python -m venv /venv && /venv/bin/pip install -r requirements.txt

# Étage 2 : image légère, sans les outils de construction.
FROM python:3.12-slim
COPY --from=TODO(TP1.2-b) /venv /venv
COPY app/ /app/app/
WORKDIR /app
# /data reçoit la base des scans : l'utilisateur de l'application doit pouvoir y écrire.
RUN useradd --create-home lots && mkdir /data && chown TODO(TP1.2-c) /data
# Le processus ne doit pas tourner en root.
USER TODO(TP1.2-d)
EXPOSE 8080
CMD ["/venv/bin/uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
