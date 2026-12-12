from apscheduler.schedulers.background import BackgroundScheduler
from datetime import datetime
from services.tefas_client import get_all_katilim_funds, get_fund_history, calculate_returns, categorize_fund
from services.scoring import calculate_fund_score, score_all_katilim_funds, save_scores_to_db
from services.macro_data import get_market_overview
from services.ai_engine import generate_weekly_report, generate_monthly_report
from services.wallet_service import get_wallet, get_contributions
from database import get_connection
import json


def job_update_fund_prices():
    print(f"[{datetime.now()}] Fon fiyatlari guncelleniyor...")
    try:
        funds = get_all_katilim_funds()
        conn = get_connection()
        today = datetime.now().strftime("%Y-%m-%d")

        for fund in funds:
            code = fund.get("fonKodu", "")
            name = fund.get("fonUnvan", "")
            price = float(fund.get("fiyat", 0))
            ps = fund.get("portfoyBuyukluk")
            ic = fund.get("kisiSayisi")
            category = categorize_fund(fund)

            conn.execute(
                """INSERT OR REPLACE INTO fund_info
                (code, name, type, group_name, founder, category, updated_at)
                VALUES (?, ?, ?, ?, ?, ?, ?)""",
                (code, name, "", "", "", category, today),
            )

            if price > 0:
                conn.execute(
                    """INSERT OR REPLACE INTO fund_prices
                    (fund_code, date, price, portfolio_size, investor_count)
                    VALUES (?, ?, ?, ?, ?)""",
                    (code, today, price, float(ps) if ps else 0, int(ic) if ic else 0),
                )

        conn.commit()
        conn.close()
        print(f"[{datetime.now()}] {len(funds)} fon guncellendi.")
    except Exception as e:
        print(f"[{datetime.now()}] Fon guncelleme hatasi: {e}")


def job_update_macro():
    print(f"[{datetime.now()}] Makro veriler guncelleniyor...")
    try:
        get_market_overview()
        print(f"[{datetime.now()}] Makro veriler guncellendi.")
    except Exception as e:
        print(f"[{datetime.now()}] Makro veri hatasi: {e}")


def job_update_scores():
    print(f"[{datetime.now()}] Fon skorlari guncelleniyor...")
    try:
        funds = get_all_katilim_funds()
        for f in funds:
            f["category"] = categorize_fund(f)
        scores = score_all_katilim_funds(funds)
        save_scores_to_db(scores)
        print(f"[{datetime.now()}] {len(scores)} fon skorlandi.")
    except Exception as e:
        print(f"[{datetime.now()}] Skorlama hatasi: {e}")


def job_weekly_report():
    print(f"[{datetime.now()}] Haftalik AI raporu olusturuluyor...")
    try:
        funds = get_all_katilim_funds()
        for f in funds:
            f["category"] = categorize_fund(f)

        fund_returns = []
        for f in funds[:20]:
            code = f.get("fonKodu", "")
            returns = calculate_returns(code, [7])
            if returns:
                fund_returns.append({
                    "code": code,
                    "name": f.get("fonUnvan", ""),
                    "category": f.get("category", ""),
                    "weekly_return": returns.get("7d"),
                    "price": returns.get("latest_price"),
                })

        fund_returns.sort(key=lambda x: x.get("weekly_return") or -999, reverse=True)

        macro = get_market_overview()
        wallet = get_wallet()
        contributions = get_contributions()

        market_data = {
            "total_funds": len(funds),
            "categories": list(set(f.get("category", "") for f in funds)),
        }

        generate_weekly_report(market_data, fund_returns, macro, wallet, contributions)
        print(f"[{datetime.now()}] Haftalik rapor olusturuldu.")
    except Exception as e:
        print(f"[{datetime.now()}] Haftalik rapor hatasi: {e}")


def job_monthly_report():
    print(f"[{datetime.now()}] Aylik AI raporu olusturuluyor...")
    try:
        funds = get_all_katilim_funds()
        for f in funds:
            f["category"] = categorize_fund(f)

        scores = score_all_katilim_funds(funds)
        save_scores_to_db(scores)

        fund_returns = []
        for f in funds[:30]:
            code = f.get("fonKodu", "")
            returns = calculate_returns(code, [30, 90, 365])
            if returns:
                fund_returns.append({
                    "code": code,
                    "name": f.get("fonUnvan", ""),
                    "category": f.get("category", ""),
                    "monthly_return": returns.get("30d"),
                    "quarterly_return": returns.get("90d"),
                    "yearly_return": returns.get("365d"),
                    "price": returns.get("latest_price"),
                })

        macro = get_market_overview()
        wallet = get_wallet()
        contributions = get_contributions()

        wallet_codes = [w["fund_code"] for w in wallet]
        user_scores = [s for s in scores if s["fund_code"] in wallet_codes]

        generate_monthly_report(
            {"total_funds": len(funds)},
            fund_returns,
            scores[:20],
            macro,
            wallet,
            contributions,
            user_scores,
        )
        print(f"[{datetime.now()}] Aylik rapor olusturuldu.")
    except Exception as e:
        print(f"[{datetime.now()}] Aylik rapor hatasi: {e}")


def setup_scheduler():
    scheduler = BackgroundScheduler()

    scheduler.add_job(job_update_macro, "cron", hour=9, minute=0, id="macro_daily")
    scheduler.add_job(job_update_fund_prices, "cron", hour=18, minute=0, id="prices_daily")
    scheduler.add_job(job_update_scores, "cron", day_of_week="sun", hour=23, minute=0, id="scores_weekly")
    scheduler.add_job(job_weekly_report, "cron", day_of_week="mon", hour=9, minute=0, id="report_weekly")
    scheduler.add_job(job_monthly_report, "cron", day=1, hour=9, minute=0, id="report_monthly")

    return scheduler
