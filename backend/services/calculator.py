def calculate_projection(
    initial_amount,
    monthly_contribution,
    annual_return_pct,
    months,
):
    monthly_rate = (annual_return_pct / 100) / 12
    balance = initial_amount
    total_contributed = initial_amount
    monthly_data = []

    for m in range(1, months + 1):
        balance = balance * (1 + monthly_rate) + monthly_contribution
        total_contributed += monthly_contribution
        gain = balance - total_contributed
        monthly_data.append({
            "month": m,
            "balance": round(balance, 2),
            "total_contributed": round(total_contributed, 2),
            "gain": round(gain, 2),
            "gain_pct": round((gain / total_contributed) * 100, 2) if total_contributed > 0 else 0,
        })

    return {
        "initial_amount": initial_amount,
        "monthly_contribution": monthly_contribution,
        "annual_return_pct": annual_return_pct,
        "months": months,
        "final_balance": round(balance, 2),
        "total_contributed": round(total_contributed, 2),
        "total_gain": round(balance - total_contributed, 2),
        "monthly_data": monthly_data,
    }


def calculate_multi_period(initial, monthly, annual_pct):
    periods = [
        {"label": "3 Ay", "months": 3},
        {"label": "6 Ay", "months": 6},
        {"label": "1 Yil", "months": 12},
        {"label": "2 Yil", "months": 24},
        {"label": "3 Yil", "months": 36},
        {"label": "5 Yil", "months": 60},
    ]

    results = []
    for p in periods:
        proj = calculate_projection(initial, monthly, annual_pct, p["months"])
        results.append({
            "label": p["label"],
            "months": p["months"],
            "final_balance": proj["final_balance"],
            "total_contributed": proj["total_contributed"],
            "total_gain": proj["total_gain"],
        })

    return results


def estimate_annual_return_from_history(fund_code, history_rows):
    if not history_rows or len(history_rows) < 2:
        return 48.0

    rows = sorted(history_rows, key=lambda x: x.get("tarih", ""))
    prices = [float(r.get("fiyat", 0)) for r in rows if r.get("fiyat")]
    if len(prices) < 2:
        return 48.0

    oldest = prices[0]
    latest = prices[-1]
    if oldest <= 0:
        return 48.0

    days = len(prices)
    total_return = (latest - oldest) / oldest
    if days > 0:
        annual_return = ((1 + total_return) ** (365 / days) - 1) * 100
    else:
        annual_return = 48.0

    if annual_return < 0 or annual_return > 200:
        return 48.0

    return round(annual_return, 2)
