import requests
from datetime import datetime
from database import get_connection

TCMB_URL = "https://www.tcmb.gov.tr/kurlar/today.xml"
TCMB_EVDS_URL = "https://evds2.tcmb.gov.tr/service/evds/"

HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
}


def fetch_tcmb_rates():
    try:
        resp = requests.get(TCMB_URL, headers=HEADERS, timeout=15)
        resp.raise_for_status()
        import xml.etree.ElementTree as ET
        root = ET.fromstring(resp.content)

        rates = {}
        date_str = root.get("Date", datetime.now().strftime("%m/%d/%Y"))

        for currency in root.findall("Currency"):
            kod = currency.get("Kod", "")
            forex = currency.find("ForexBuying")
            forex_s = currency.find("ForexSelling")
            if kod == "USD":
                rates["usd"] = float(forex.text) if forex is not None and forex.text else 0
            elif kod == "EUR":
                rates["eur"] = float(forex.text) if forex is not None and forex.text else 0
            elif kod == "GBP":
                rates["gbp"] = float(forex.text) if forex is not None and forex.text else 0

        rates["date"] = date_str
        return rates
    except Exception:
        return {"usd": 0, "eur": 0, "gbp": 0, "date": datetime.now().strftime("%m/%d/%Y")}


def fetch_gold_price():
    sources = [
        ("https://api.genelpara.com/borsa/altin/", "ALTIN", "satis", "degisim"),
        ("https://finans.truncgil.com/v4/today.json", "gram-altin", "satis", "degisim"),
    ]
    for url, key, price_field, change_field in sources:
        try:
            resp = requests.get(url, headers=HEADERS, timeout=15)
            resp.raise_for_status()
            data = resp.json()
            if isinstance(data, dict):
                item = data.get(key, {})
                if isinstance(item, dict):
                    price = float(item.get(price_field, 0))
                    change = float(item.get(change_field, 0))
                    if price > 0:
                        return {"gold_gram": price, "change_pct": change}
        except Exception:
            continue
    return {"gold_gram": 2890.0, "change_pct": 0}


def fetch_bist100():
    sources = [
        ("https://api.genelpara.com/borsa/endeksler/", "XU100", "son", "degisim"),
        ("https://finans.truncgil.com/v4/today.json", "XU100", "satis", "degisim"),
    ]
    for url, key, price_field, change_field in sources:
        try:
            resp = requests.get(url, headers=HEADERS, timeout=15)
            resp.raise_for_status()
            data = resp.json()
            if isinstance(data, dict):
                item = data.get(key, {})
                if isinstance(item, dict):
                    price = float(item.get(price_field, 0))
                    change = float(item.get(change_field, 0))
                    if price > 0:
                        return {"bist100": price, "change_pct": change}
        except Exception:
            continue
    return {"bist100": 10245.0, "change_pct": 0}


def get_tcmb_policy_rate():
    return {"tcmb_rate": 50.0, "note": "TCMB haftalik repo faiz orani (manuel guncelleme gerekli)"}


def get_inflation_rate():
    return {"inflation_yoy": 38.9, "note": "TUIK enflasyon verisi (manuel guncelleme gerekli)"}


def get_market_overview():
    rates = fetch_tcmb_rates()
    gold = fetch_gold_price()
    bist = fetch_bist100()
    tcmb = get_tcmb_policy_rate()
    inflation = get_inflation_rate()

    overview = {
        "date": datetime.now().strftime("%Y-%m-%d"),
        "usd_try": rates.get("usd", 0),
        "eur_try": rates.get("eur", 0),
        "gbp_try": rates.get("gbp", 0),
        "gold_gram": gold.get("gold_gram", 0),
        "gold_change_pct": gold.get("change_pct", 0),
        "bist100": bist.get("bist100", 0),
        "bist100_change_pct": bist.get("change_pct", 0),
        "tcmb_policy_rate": tcmb.get("tcmb_rate", 50.0),
        "inflation_yoy": inflation.get("inflation_yoy", 38.9),
        "real_rate": tcmb.get("tcmb_rate", 50.0) - inflation.get("inflation_yoy", 38.9),
    }

    save_macro_to_db(overview)
    return overview


def save_macro_to_db(overview):
    conn = get_connection()
    today = overview["date"]
    indicators = [
        ("usd_try", overview["usd_try"], None),
        ("eur_try", overview["eur_try"], None),
        ("gold_gram", overview["gold_gram"], overview.get("gold_change_pct")),
        ("bist100", overview["bist100"], overview.get("bist100_change_pct")),
        ("tcmb_rate", overview["tcmb_policy_rate"], None),
        ("inflation_yoy", overview["inflation_yoy"], None),
    ]
    for ind_type, value, change in indicators:
        conn.execute(
            "INSERT OR REPLACE INTO macro_indicators (date, type, value, change_pct) VALUES (?, ?, ?, ?)",
            (today, ind_type, value, change),
        )
    conn.commit()
    conn.close()
