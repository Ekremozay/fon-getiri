import math
from datetime import datetime, timedelta
from database import get_connection
from services.tefas_client import fetch_fund_info


def calculate_fund_score(fund_code, history_rows=None):
    if history_rows is None:
        end_dt = datetime.now()
        start_dt = end_dt - timedelta(days=365)
        history_rows = fetch_fund_info(
            start_dt.strftime("%Y-%m-%d"),
            end_dt.strftime("%Y-%m-%d"),
            fund_code=fund_code,
        )

    if not history_rows or len(history_rows) < 2:
        return None

    rows = sorted(history_rows, key=lambda x: x.get("tarih", ""))
    prices = [float(r.get("fiyat", 0)) for r in rows if r.get("fiyat")]
    if len(prices) < 2:
        return None

    latest_price = prices[-1]
    oldest_price = prices[0]

    if oldest_price > 0:
        perf_return = ((latest_price - oldest_price) / oldest_price) * 100
    else:
        perf_return = 0

    perf_score = min(max(perf_return / 10.0, 1), 10)

    if len(prices) >= 10:
        daily_returns = []
        for i in range(1, len(prices)):
            if prices[i - 1] > 0:
                daily_returns.append((prices[i] - prices[i - 1]) / prices[i - 1])

        if daily_returns:
            mean_r = sum(daily_returns) / len(daily_returns)
            variance = sum((r - mean_r) ** 2 for r in daily_returns) / len(daily_returns)
            volatility = math.sqrt(variance) * 100
            risk_score = min(max(volatility / 2.0, 1), 10)
        else:
            risk_score = 5
    else:
        risk_score = 5

    monthly_returns = []
    step = max(1, len(prices) // 12)
    for i in range(step, len(prices), step):
        if prices[i - step] > 0:
            mr = (prices[i] - prices[i - step]) / prices[i - step]
            monthly_returns.append(mr)

    if monthly_returns:
        positive = sum(1 for r in monthly_returns if r > 0)
        consistency_score = (positive / len(monthly_returns)) * 10
    else:
        consistency_score = 5

    portfolio_size = 0
    for r in rows:
        ps = r.get("portfoyBuyukluk")
        if ps:
            try:
                portfolio_size = max(portfolio_size, float(ps))
            except (ValueError, TypeError):
                pass

    if portfolio_size > 0:
        size_score = min(max(math.log10(portfolio_size) - 6, 1), 10)
    else:
        size_score = 5

    overall = (
        perf_score * 0.35
        + consistency_score * 0.30
        + (10 - risk_score) * 0.20
        + size_score * 0.15
    )

    return {
        "fund_code": fund_code,
        "performance": round(perf_score, 2),
        "risk": round(risk_score, 2),
        "consistency": round(consistency_score, 2),
        "size": round(size_score, 2),
        "overall": round(overall, 2),
        "latest_price": latest_price,
        "portfolio_size": portfolio_size,
        "return_pct": round(perf_return, 2),
    }


def score_all_katilim_funds(katilim_funds):
    results = []
    for fund in katilim_funds:
        code = fund.get("fonKodu", "")
        if not code:
            continue
        score = calculate_fund_score(code)
        if score:
            score["fund_name"] = fund.get("fonUnvan", "")
            score["category"] = fund.get("category", "diger")
            results.append(score)

    results.sort(key=lambda x: x["overall"], reverse=True)

    for i, r in enumerate(results):
        r["overall_rank"] = i + 1

    by_cat = {}
    for r in results:
        cat = r["category"]
        if cat not in by_cat:
            by_cat[cat] = []
        by_cat[cat].append(r)

    for cat, items in by_cat.items():
        items.sort(key=lambda x: x["overall"], reverse=True)
        for i, item in enumerate(items):
            item["category_rank"] = i + 1

    return results


def save_scores_to_db(scores):
    conn = get_connection()
    today = datetime.now().strftime("%Y-%m-%d")
    for s in scores:
        conn.execute(
            """INSERT OR REPLACE INTO fund_scores
            (fund_code, date, performance, risk, consistency, size, overall, category_rank, overall_rank)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)""",
            (
                s["fund_code"],
                today,
                s["performance"],
                s["risk"],
                s["consistency"],
                s["size"],
                s["overall"],
                s.get("category_rank"),
                s.get("overall_rank"),
            ),
        )
    conn.commit()
    conn.close()
