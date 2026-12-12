from fastapi import APIRouter
from services.ai_engine import get_latest_reports, get_report_by_id
from services.scheduler import job_weekly_report, job_monthly_report
from services.tefas_client import get_all_katilim_funds, calculate_returns, categorize_fund
from services.scoring import score_all_katilim_funds, save_scores_to_db
from services.macro_data import get_market_overview
from services.wallet_service import get_wallet, get_contributions
from services.ai_engine import generate_weekly_report, generate_monthly_report

router = APIRouter(prefix="/api/recommendations", tags=["recommendations"])


@router.get("/latest")
def latest_reports(limit: int = 10):
    return {"reports": get_latest_reports(limit)}


@router.get("/{report_id}")
def get_report(report_id: int):
    report = get_report_by_id(report_id)
    if not report:
        return {"error": "Rapor bulunamadi"}
    return report


@router.post("/generate/weekly")
def gen_weekly():
    job_weekly_report()
    return {"status": "ok", "message": "Haftalik rapor olusturuldu"}


@router.post("/generate/monthly")
def gen_monthly():
    job_monthly_report()
    return {"status": "ok", "message": "Aylik rapor olusturuldu"}
