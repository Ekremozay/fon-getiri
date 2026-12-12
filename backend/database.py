import sqlite3
import os
from config import DB_PATH, DATA_DIR


def get_connection():
    os.makedirs(DATA_DIR, exist_ok=True)
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA journal_mode=WAL")
    conn.execute("PRAGMA foreign_keys=ON")
    return conn


SCHEMA = """
CREATE TABLE IF NOT EXISTS fund_info (
    code TEXT PRIMARY KEY,
    name TEXT,
    type TEXT,
    group_name TEXT,
    founder TEXT,
    category TEXT,
    updated_at TEXT
);

CREATE TABLE IF NOT EXISTS fund_prices (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    fund_code TEXT NOT NULL,
    date TEXT NOT NULL,
    price REAL,
    portfolio_size REAL,
    investor_count INTEGER,
    UNIQUE(fund_code, date)
);

CREATE TABLE IF NOT EXISTS fund_scores (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    fund_code TEXT NOT NULL,
    date TEXT NOT NULL,
    performance REAL,
    risk REAL,
    consistency REAL,
    size REAL,
    overall REAL,
    category_rank INTEGER,
    overall_rank INTEGER,
    UNIQUE(fund_code, date)
);

CREATE TABLE IF NOT EXISTS wallet_funds (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    fund_code TEXT UNIQUE NOT NULL,
    units REAL DEFAULT 0,
    avg_cost REAL DEFAULT 0,
    is_favorite INTEGER DEFAULT 0,
    added_at TEXT
);

CREATE TABLE IF NOT EXISTS contributions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    fund_code TEXT NOT NULL,
    date TEXT NOT NULL,
    amount_tl REAL NOT NULL,
    note TEXT
);

CREATE TABLE IF NOT EXISTS ai_reports (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    type TEXT NOT NULL,
    scope TEXT NOT NULL,
    date TEXT NOT NULL,
    content TEXT,
    fund_scores_json TEXT,
    created_at TEXT
);

CREATE TABLE IF NOT EXISTS macro_indicators (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date TEXT NOT NULL,
    type TEXT NOT NULL,
    value REAL,
    change_pct REAL,
    UNIQUE(date, type)
);

CREATE TABLE IF NOT EXISTS news_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date TEXT NOT NULL,
    source TEXT,
    title TEXT,
    summary TEXT,
    url TEXT,
    category TEXT,
    ai_relevance REAL
);

CREATE INDEX IF NOT EXISTS idx_prices_code_date ON fund_prices(fund_code, date);
CREATE INDEX IF NOT EXISTS idx_scores_code_date ON fund_scores(fund_code, date);
CREATE INDEX IF NOT EXISTS idx_reports_type_date ON ai_reports(type, date);
"""


def init_db():
    conn = get_connection()
    conn.executescript(SCHEMA)
    conn.commit()
    conn.close()


def seed_default_wallet():
    conn = get_connection()
    existing = conn.execute("SELECT COUNT(*) as c FROM wallet_funds").fetchone()["c"]
    if existing == 0:
        from datetime import datetime
        now = datetime.now().isoformat()
        conn.execute(
            "INSERT OR IGNORE INTO wallet_funds (fund_code, units, avg_cost, is_favorite, added_at) VALUES (?, ?, ?, 1, ?)",
            ("KLU", 71316.0, 0.897432, now),
        )
        conn.commit()
    conn.close()


if __name__ == "__main__":
    init_db()
    seed_default_wallet()
    print("Veritabani olusturuldu.")
