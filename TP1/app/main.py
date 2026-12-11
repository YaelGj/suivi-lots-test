"""Suivi des lots, GrandArome (cas fictif, exercice pédagogique).

Chaque scan d'un sac de café est enregistré dans une base SQLite, dans /data.
"""
import os
import sqlite3
from contextlib import asynccontextmanager

from fastapi import FastAPI
from pydantic import BaseModel

VERSION = "1.0.0"
BASE = os.environ.get("BASE", "/data/scans.db")


def connexion():
    return sqlite3.connect(BASE)


@asynccontextmanager
async def demarrage(app):
    with connexion() as base:
        base.execute("CREATE TABLE IF NOT EXISTS scans (lot TEXT, lieu TEXT)")
    print(f"Démarrage de suivi-lots {VERSION}, base {BASE}", flush=True)
    yield


app = FastAPI(title="suivi-lots", lifespan=demarrage)


class Scan(BaseModel):
    lot: str
    lieu: str


@app.get("/health")
def health():
    return {"status": "ok", "version": VERSION}


@app.get("/version")
def version():
    return {"version": VERSION}


@app.get("/scans")
def lister_scans():
    with connexion() as base:
        lignes = base.execute("SELECT lot, lieu FROM scans").fetchall()
    return [{"lot": lot, "lieu": lieu} for lot, lieu in lignes]


@app.post("/scans", status_code=201)
def enregistrer_scan(scan: Scan):
    with connexion() as base:
        base.execute("INSERT INTO scans VALUES (?, ?)", (scan.lot, scan.lieu))
    return scan
