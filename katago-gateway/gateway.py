import os
from contextlib import asynccontextmanager
from typing import List, Optional

from fastapi import FastAPI
from pydantic import BaseModel

from katago_client import KataGoClient

katago: Optional[KataGoClient] = None

@asynccontextmanager
async def lifespan(app: FastAPI):
    global katago
    katago_path = os.getenv("KATAGO_PATH", "/opt/homebrew/bin/katago")
    config_path = os.getenv("KATAGO_CONFIG", "/Users/caixinyun/.katago/default_gtp.cfg")
    model_path = os.getenv("KATAGO_MODEL", "/Users/caixinyun/.katago/default_model.bin.gz")
    katago = KataGoClient(katago_path, config_path, model_path)
    yield
    katago.close()

app = FastAPI(title="KataGo Gateway", lifespan=lifespan)

class AnalyzeRequest(BaseModel):
    id: str
    moves: List[List[str]]
    rules: str = "chinese"
    komi: float = 7.5
    boardXSize: int = 19
    boardYSize: int = 19
    analyzeTurns: List[int]
    maxVisits: Optional[int] = 500

class GenmoveRequest(BaseModel):
    moves: List[List[str]]
    color: str
    rules: str = "chinese"
    komi: float = 7.5

@app.post("/analyze")
def analyze(req: AnalyzeRequest):
    return katago.analyze(req.model_dump())

@app.post("/analyze/batch")
def analyze_batch(req: AnalyzeRequest):
    return katago.analyze_multi(req.model_dump())

@app.post("/genmove")
def genmove(req: GenmoveRequest):
    move = katago.genmove(req.moves, req.color, req.rules, req.komi)
    return {"move": move}

@app.get("/health")
def health():
    return {"status": "UP" if katago.health() else "DOWN"}
