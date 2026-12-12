from fastapi import APIRouter
from pydantic import BaseModel
from services.wallet_service import (
    get_wallet,
    get_wallet_summary,
    add_fund_to_wallet,
    remove_fund_from_wallet,
    update_wallet_fund,
    add_contribution,
    get_contributions,
)

router = APIRouter(prefix="/api/wallet", tags=["wallet"])


class AddFundRequest(BaseModel):
    fund_code: str
    units: float = 0
    avg_cost: float = 0
    is_favorite: int = 0


class UpdateFundRequest(BaseModel):
    units: float | None = None
    avg_cost: float | None = None
    is_favorite: int | None = None


class ContributionRequest(BaseModel):
    fund_code: str
    amount_tl: float
    date: str | None = None
    note: str = ""


@router.get("")
def wallet_summary():
    return get_wallet_summary()


@router.get("/funds")
def wallet_funds():
    return {"funds": get_wallet()}


@router.post("/add")
def add_fund(req: AddFundRequest):
    return add_fund_to_wallet(req.fund_code, req.units, req.avg_cost, req.is_favorite)


@router.delete("/{fund_code}")
def remove_fund(fund_code: str):
    return remove_fund_from_wallet(fund_code)


@router.put("/{fund_code}")
def update_fund(fund_code: str, req: UpdateFundRequest):
    return update_wallet_fund(
        fund_code,
        units=req.units,
        avg_cost=req.avg_cost,
        is_favorite=req.is_favorite,
    )


@router.post("/contributions")
def add_contribution_endpoint(req: ContributionRequest):
    return add_contribution(req.fund_code, req.amount_tl, req.date, req.note)


@router.get("/contributions")
def list_contributions():
    return {"contributions": get_contributions()}
