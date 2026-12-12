from fastapi import APIRouter, Query
from services.tefas_client import (
    get_all_katilim_funds,
    get_fund_history,
    get_fund_detail,
    calculate_returns,
    categorize_fund,
    fetch_fund_breakdown,
)
from services.scoring import calculate_fund_score
from database import get_connection

router = APIRouter(prefix="/api/funds", tags=["funds"])


@router.get("/katilim")
def list_katilim_funds(category: str = Query(None)):
    funds = get_all_katilim_funds()
    result = []
    for f in funds:
        cat = categorize_fund(f)
        if category and cat != category:
            continue
        result.append({
            "code": f.get("fonKodu", ""),
            "name": f.get("fonUnvan", ""),
            "price": float(f.get("fiyat", 0)),
            "portfolio_size": float(f.get("portfoyBuyukluk", 0)) if f.get("portfoyBuyukluk") else 0,
            "investor_count": int(f.get("kisiSayisi", 0)) if f.get("kisiSayisi") else 0,
            "category": cat,
        })

    result.sort(key=lambda x: x["portfolio_size"], reverse=True)
    return {"count": len(result), "funds": result}


@router.get("/categories")
def list_categories():
    funds = get_all_katilim_funds()
    cats = {}
    for f in funds:
        cat = categorize_fund(f)
        if cat not in cats:
            cats[cat] = 0
        cats[cat] += 1
    return {"categories": cats}


@router.get("/top")
def top_funds(
    period: str = Query("1M", description="1W, 1M, 3M, 6M, 1Y"),
    category: str = Query(None),
    limit: int = Query(10),
):
    period_map = {"1W": 7, "1M": 30, "3M": 90, "6M": 180, "1Y": 365}
    days = period_map.get(period, 30)

    funds = get_all_katilim_funds()
    results = []

    for f in funds[:50]:
        code = f.get("fonKodu", "")
        cat = categorize_fund(f)
        if category and cat != category:
            continue
        returns = calculate_returns(code, [days])
        if returns and returns.get(f"{days}d") is not None:
            results.append({
                "code": code,
                "name": f.get("fonUnvan", ""),
                "category": cat,
                "price": returns.get("latest_price"),
                "return_pct": returns.get(f"{days}d"),
            })

    results.sort(key=lambda x: x["return_pct"], reverse=True)
    return {"period": period, "funds": results[:limit]}


@router.get("/{fund_code}")
def fund_detail(fund_code: str):
    detail = get_fund_detail(fund_code.upper())
    if not detail:
        return {"error": "Fon bulunamadi"}

    returns = calculate_returns(fund_code.upper())
    cat = categorize_fund(detail)

    return {
        "code": detail.get("fonKodu", ""),
        "name": detail.get("fonUnvan", ""),
        "price": float(detail.get("fiyat", 0)),
        "portfolio_size": float(detail.get("portfoyBuyukluk", 0)) if detail.get("portfoyBuyukluk") else 0,
        "investor_count": int(detail.get("kisiSayisi", 0)) if detail.get("kisiSayisi") else 0,
        "category": cat,
        "returns": returns,
    }


@router.get("/{fund_code}/history")
def fund_history(fund_code: str, days: int = Query(30)):
    rows = get_fund_history(fund_code.upper(), days)
    result = []
    for r in sorted(rows, key=lambda x: x.get("tarih", "")):
        result.append({
            "date": r.get("tarih", ""),
            "price": float(r.get("fiyat", 0)),
        })
    return {"fund_code": fund_code.upper(), "days": days, "history": result}


@router.get("/{fund_code}/score")
def fund_score(fund_code: str):
    score = calculate_fund_score(fund_code.upper())
    if not score:
        return {"error": "Skor hesaplanamadi"}
    return score


@router.get("/{fund_code}/breakdown")
def fund_breakdown(fund_code: str):
    rows = fetch_fund_breakdown(fund_code=fund_code.upper())
    if not rows:
        return {"error": "Portfoy dagilimi alinamadi"}
    return {"fund_code": fund_code.upper(), "breakdown": rows[-1] if rows else {}}
