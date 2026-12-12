import requests
import pandas as pd
from datetime import datetime, timedelta
from config import TEFAS_API_BASE

INFO_URL = f"{TEFAS_API_BASE}/fonGnlBlgSiraliGetir"
DIST_URL = f"{TEFAS_API_BASE}/dagilimSiraliGetirT"

HEADERS = {
    "Accept": "*/*",
    "Content-Type": "application/json",
    "Origin": "https://www.tefas.gov.tr",
    "Referer": "https://www.tefas.gov.tr/tr/fon-verileri",
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36"
    ),
}

MAX_DAYS = 28

KATILIM_KEYWORDS = ["KATILIM", "KATILIM FONU", "KATILIM ", "PARTICIPATION"]


def _build_body(start, end, kind="YAT", fund_code=None):
    return {
        "fonTipi": kind,
        "fonKodu": fund_code,
        "aramaMetni": None,
        "fonTurKod": None,
        "fonGrubu": None,
        "sfonTurKod": None,
        "fonTurAciklama": None,
        "kurucuKod": None,
        "basTarih": start.strftime("%Y%m%d"),
        "bitTarih": end.strftime("%Y%m%d"),
        "basSira": 1,
        "bitSira": 100000,
        "dil": "TR",
        "sFonTurKod": "",
        "fonKod": "",
        "fonGrup": "",
        "fonUnvanTip": "",
    }


def _split_range(start_dt, end_dt, max_days=MAX_DAYS):
    chunks = []
    cur = start_dt
    while cur <= end_dt:
        chunk_end = min(cur + timedelta(days=max_days - 1), end_dt)
        chunks.append((cur, chunk_end))
        cur = chunk_end + timedelta(days=1)
    return chunks


def _parse_date(d):
    if isinstance(d, datetime):
        return d
    if isinstance(d, str):
        return datetime.strptime(d, "%Y-%m-%d")
    raise ValueError(f"Tarih formati anlasilmadi: {d}")


def fetch_fund_info(start, end=None, kind="YAT", fund_code=None):
    start_dt = _parse_date(start)
    end_dt = _parse_date(end) if end else start_dt

    chunks = _split_range(start_dt, end_dt)
    all_rows = []

    for chunk_start, chunk_end in chunks:
        body = _build_body(chunk_start, chunk_end, kind, fund_code)
        try:
            resp = requests.post(INFO_URL, json=body, headers=HEADERS, timeout=60)
            resp.raise_for_status()
            data = resp.json()
        except Exception:
            continue

        err_msg = data.get("errorMessage", "")
        if err_msg and "out of bounds" not in err_msg.lower():
            continue

        rows = data.get("resultList") or []
        all_rows.extend(rows)

    return all_rows


def fetch_fund_breakdown(start, end=None, kind="YAT", fund_code=None):
    start_dt = _parse_date(start)
    end_dt = _parse_date(end) if end else start_dt

    chunks = _split_range(start_dt, end_dt)
    all_rows = []

    for chunk_start, chunk_end in chunks:
        body = _build_body(chunk_start, chunk_end, kind, fund_code)
        try:
            resp = requests.post(DIST_URL, json=body, headers=HEADERS, timeout=60)
            resp.raise_for_status()
            data = resp.json()
        except Exception:
            continue

        rows = data.get("resultList") or []
        all_rows.extend(rows)

    return all_rows


def is_katilim_fund(row):
    name = (row.get("fonUnvan") or "").upper()
    tur = (row.get("fonTurAciklama") or "").upper()
    grup = (row.get("fonGrup") or "").upper()
    tur_kod = (row.get("fonTurKod") or "").upper()

    text = f"{name} {tur} {grup} {tur_kod}"
    for kw in KATILIM_KEYWORDS:
        if kw in text:
            return True
    return False


def get_all_katilim_funds(reference_date=None):
    if reference_date is None:
        reference_date = datetime.now().strftime("%Y-%m-%d")

    rows = fetch_fund_info(reference_date, kind="YAT")
    if not rows:
        rows = fetch_fund_info(
            (datetime.now() - timedelta(days=1)).strftime("%Y-%m-%d"), kind="YAT"
        )

    katilim = [r for r in rows if is_katilim_fund(r)]
    return katilim


def get_fund_history(fund_code, days=30):
    end_dt = datetime.now()
    start_dt = end_dt - timedelta(days=days)
    rows = fetch_fund_info(
        start_dt.strftime("%Y-%m-%d"),
        end_dt.strftime("%Y-%m-%d"),
        fund_code=fund_code,
    )
    return rows


def get_fund_detail(fund_code):
    today = datetime.now().strftime("%Y-%m-%d")
    yesterday = (datetime.now() - timedelta(days=1)).strftime("%Y-%m-%d")

    rows = fetch_fund_info(yesterday, today, fund_code=fund_code)
    if rows:
        return rows[-1]
    return None


def calculate_returns(fund_code, periods=None):
    if periods is None:
        periods = [7, 30, 90, 180, 365]

    end_dt = datetime.now()
    start_dt = end_dt - timedelta(days=max(periods) + 5)

    rows = fetch_fund_info(
        start_dt.strftime("%Y-%m-%d"),
        end_dt.strftime("%Y-%m-%d"),
        fund_code=fund_code,
    )

    if not rows:
        return {}

    rows_sorted = sorted(rows, key=lambda x: x.get("tarih", ""))
    latest_price = float(rows_sorted[-1].get("fiyat", 0))
    returns = {}

    for p in periods:
        target_date = end_dt - timedelta(days=p)
        target_str = target_date.strftime("%Y%m%d")

        closest = None
        for r in rows_sorted:
            r_date = (r.get("tarih") or "").replace("/", "").replace("-", "")
            if r_date <= target_str:
                closest = r
            else:
                break

        if closest and float(closest.get("fiyat", 0)) > 0:
            old_price = float(closest["fiyat"])
            returns[f"{p}d"] = ((latest_price - old_price) / old_price) * 100
        else:
            returns[f"{p}d"] = None

    returns["latest_price"] = latest_price
    return returns


def categorize_fund(row):
    name = (row.get("fonUnvan") or "").upper()
    tur = (row.get("fonTurAciklama") or "").upper()

    if "PARA PIYASASI" in name or "PARA PİYASASI" in name or "PARA PIYASASI" in tur:
        return "para_piyasasi"
    if "BORÇLANMA" in name or "BORCLANMA" in name or "BORÇLANMA" in tur or "BORCLANMA" in tur:
        return "borclanma"
    if "HISSE" in name or "HİSSE" in name or "HISSE" in tur or "HİSSE" in tur:
        return "hisse"
    if "ALTIN" in name or "ALTIN" in tur or "KIYMETLI MADEN" in name or "KİYMETLİ MADEN" in name:
        return "altin"
    if "EUROBOND" in name or "EUROBOND" in tur or "DOVIZ" in name or "DÖVIZ" in name or "DOVIZ" in tur:
        return "doviz"
    if "YABANCI" in name or "YABANCI" in tur:
        return "yabanci"
    if "KARMA" in name or "KARMA" in tur:
        return "karma"
    return "diger"
