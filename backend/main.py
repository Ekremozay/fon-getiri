from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
from database import init_db, seed_default_wallet
from routers import funds, wallet, recommendations, market, portfolio
from services.scheduler import setup_scheduler


@asynccontextmanager
async def lifespan(app: FastAPI):
    init_db()
    seed_default_wallet()
    scheduler = setup_scheduler()
    scheduler.start()
    print("Scheduler baslatildi.")
    yield
    scheduler.shutdown()
    print("Scheduler kapatildi.")


app = FastAPI(
    title="Fon Getiri AI",
    description="Katilim Fonu Kisisel Cuzdani - AI Tabanli Analiz Platformu",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(funds.router)
app.include_router(wallet.router)
app.include_router(recommendations.router)
app.include_router(market.router)
app.include_router(portfolio.router)


@app.get("/")
def root():
    return {
        "app": "Fon Getiri AI",
        "version": "1.0.0",
        "docs": "/docs",
        "endpoints": [
            "/api/funds/katilim",
            "/api/funds/top",
            "/api/funds/categories",
            "/api/funds/{code}",
            "/api/funds/{code}/history",
            "/api/funds/{code}/score",
            "/api/wallet",
            "/api/wallet/funds",
            "/api/wallet/add",
            "/api/wallet/contributions",
            "/api/market/overview",
            "/api/portfolio/project",
            "/api/portfolio/multi-period",
            "/api/recommendations/latest",
            "/api/recommendations/generate/weekly",
            "/api/recommendations/generate/monthly",
        ],
    }


@app.get("/health")
def health():
    return {"status": "healthy"}
