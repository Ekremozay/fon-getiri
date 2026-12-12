import os
from dotenv import load_dotenv

load_dotenv()

DEEPSEEK_API_KEY = os.getenv("DEEPSEEK_API_KEY", "")
DEEPSEEK_BASE_URL = os.getenv("DEEPSEEK_BASE_URL", "https://api.deepseek.com")
DEEPSEEK_MODEL = os.getenv("DEEPSEEK_MODEL", "deepseek-v4-pro")

TEFAS_API_BASE = os.getenv("TEFAS_API_BASE", "https://www.tefas.gov.tr/api/funds")
DB_PATH = os.getenv("DB_PATH", "data/fon_getiri.db")

APP_HOST = os.getenv("APP_HOST", "0.0.0.0")
APP_PORT = int(os.getenv("APP_PORT", "8000"))

DATA_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")
