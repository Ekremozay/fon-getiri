from datetime import datetime
from database import get_connection
from services.tefas_client import get_fund_detail


def get_wallet():
    conn = get_connection()
    rows = conn.execute("SELECT * FROM wallet_funds ORDER BY added_at").fetchall()
    wallet = [dict(r) for r in rows]
    conn.close()

    for item in wallet:
        detail = get_fund_detail(item["fund_code"])
        if detail:
            price = float(detail.get("fiyat", 0))
            item["current_price"] = price
            item["fund_name"] = detail.get("fonUnvan", "")
            item["current_value"] = round(item["units"] * price, 2)
            if item["avg_cost"] > 0:
                item["total_cost"] = round(item["units"] * item["avg_cost"], 2)
                item["gain"] = round(item["current_value"] - item["total_cost"], 2)
                item["gain_pct"] = round(
                    (item["current_value"] - item["total_cost"])
                    / item["total_cost"]
                    * 100,
                    2,
                ) if item["total_cost"] > 0 else 0
            else:
                item["total_cost"] = 0
                item["gain"] = 0
                item["gain_pct"] = 0
        else:
            item["current_price"] = 0
            item["fund_name"] = ""
            item["current_value"] = 0
            item["total_cost"] = 0
            item["gain"] = 0
            item["gain_pct"] = 0

    return wallet


def get_wallet_summary():
    wallet = get_wallet()
    total_value = sum(w["current_value"] for w in wallet)
    total_cost = sum(w["total_cost"] for w in wallet)
    total_gain = total_value - total_cost
    gain_pct = (total_gain / total_cost * 100) if total_cost > 0 else 0

    return {
        "total_value": round(total_value, 2),
        "total_cost": round(total_cost, 2),
        "total_gain": round(total_gain, 2),
        "gain_pct": round(gain_pct, 2),
        "fund_count": len(wallet),
        "funds": wallet,
    }


def add_fund_to_wallet(fund_code, units=0, avg_cost=0, is_favorite=0):
    conn = get_connection()
    now = datetime.now().isoformat()
    conn.execute(
        """INSERT OR REPLACE INTO wallet_funds
        (fund_code, units, avg_cost, is_favorite, added_at)
        VALUES (?, ?, ?, ?, ?)""",
        (fund_code.upper(), units, avg_cost, is_favorite, now),
    )
    conn.commit()
    conn.close()
    return {"status": "ok", "fund_code": fund_code.upper()}


def remove_fund_from_wallet(fund_code):
    conn = get_connection()
    conn.execute("DELETE FROM wallet_funds WHERE fund_code = ?", (fund_code.upper(),))
    conn.commit()
    conn.close()
    return {"status": "ok"}


def update_wallet_fund(fund_code, units=None, avg_cost=None, is_favorite=None):
    conn = get_connection()
    fund = conn.execute(
        "SELECT * FROM wallet_funds WHERE fund_code = ?", (fund_code.upper(),)
    ).fetchone()
    if not fund:
        conn.close()
        return {"status": "error", "message": "Fon cuzdanda yok"}

    updates = []
    params = []
    if units is not None:
        updates.append("units = ?")
        params.append(units)
    if avg_cost is not None:
        updates.append("avg_cost = ?")
        params.append(avg_cost)
    if is_favorite is not None:
        updates.append("is_favorite = ?")
        params.append(is_favorite)

    if updates:
        params.append(fund_code.upper())
        conn.execute(
            f"UPDATE wallet_funds SET {', '.join(updates)} WHERE fund_code = ?",
            params,
        )
        conn.commit()

    conn.close()
    return {"status": "ok"}


def add_contribution(fund_code, amount_tl, date=None, note=""):
    conn = get_connection()
    if date is None:
        date = datetime.now().strftime("%Y-%m-%d")
    conn.execute(
        "INSERT INTO contributions (fund_code, date, amount_tl, note) VALUES (?, ?, ?, ?)",
        (fund_code.upper(), date, amount_tl, note),
    )
    conn.commit()
    conn.close()
    return {"status": "ok"}


def get_contributions(limit=50):
    conn = get_connection()
    rows = conn.execute(
        "SELECT * FROM contributions ORDER BY date DESC LIMIT ?", (limit,)
    ).fetchall()
    conn.close()
    return [dict(r) for r in rows]
