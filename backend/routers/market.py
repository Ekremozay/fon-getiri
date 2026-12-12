from fastapi import APIRouter
from services.macro_data import get_market_overview
from database import get_connection
from datetime import datetime

router = APIRouter(prefix="/api/market", tags=["market"])


@router.get("/overview")
def market_overview():
    return get_market_overview()


@router.get("/history")
def market_history(days: int = 30):
    conn = get_connection()
    cutoff = datetime.now().strftime("%Y-%m-%d")
    rows = conn.execute(
        "SELECT * FROM macro_indicators ORDER BY date DESC LIMIT ?",
        (days * 6,),
    ).fetchall()
    conn.close()
    return {"indicators": [dict(r) for r in rows]}
