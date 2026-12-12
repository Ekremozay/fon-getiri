from fastapi import APIRouter
from pydantic import BaseModel
from services.calculator import calculate_projection, calculate_multi_period
from services.wallet_service import get_wallet
from services.tefas_client import get_fund_history
from services.calculator import estimate_annual_return_from_history

router = APIRouter(prefix="/api/portfolio", tags=["portfolio"])


class ProjectionRequest(BaseModel):
    initial_amount: float = 64000
    monthly_contribution: float = 27000
    annual_return_pct: float | None = None
    months: int = 12
    fund_code: str | None = None


@router.post("/project")
def project_portfolio(req: ProjectionRequest):
    annual_pct = req.annual_return_pct

    if annual_pct is None and req.fund_code:
        history = get_fund_history(req.fund_code, 365)
        annual_pct = estimate_annual_return_from_history(req.fund_code, history)
    elif annual_pct is None:
        annual_pct = 48.0

    result = calculate_projection(
        req.initial_amount,
        req.monthly_contribution,
        annual_pct,
        req.months,
    )
    result["annual_return_pct"] = annual_pct
    return result


@router.get("/multi-period")
def multi_period(
    initial: float = 64000,
    monthly: float = 27000,
    annual_pct: float = 48.0,
):
    return {
        "initial_amount": initial,
        "monthly_contribution": monthly,
        "annual_return_pct": annual_pct,
        "projections": calculate_multi_period(initial, monthly, annual_pct),
    }


@router.get("/status")
def portfolio_status():
    from services.wallet_service import get_wallet_summary
    return get_wallet_summary()
