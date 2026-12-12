# Fon Getiri AI - Katilim Fonu Kisisel Cuzdani

AI tabanli katilim fonu analiz ve takip platformu. TEFAS verilerini kullanarak Turkiye'deki tum katilim fonlarini analiz eder, DeepSeek v4 Pro ile haftalik/aylik raporlar olusturur.

## Ozellikler

- **Canli Fon Verisi**: TEFAS API'sinden 253+ katilim fonunun canli verisi
- **Dinamik Cuzdan**: Istediginiz kadar fonu cuzdaniniza ekleyin
- **AI Raporlar**: DeepSeek v4 Pro ile haftalik ve aylik analiz raporlari
  - Piyasa analizi (tum katilim fonlari)
  - Kisisel portfoy analizi (senin fonlarin)
- **Fon Skorlama**: Performans, risk, istikrar, boyut skoru (1-10)
- **Makro Veriler**: TCMB faizi, USD/EUR, altin, BIST 100, enflasyon
- **Birikim Projeksiyonu**: Bilesik getiri hesabi (3 ay - 5 yil)
- **Kategori Filtreleme**: Para piyasasi, altin, hisse, borclanma, doviz

## Mimari

```
backend/           → Python FastAPI + SQLite
  services/        → TEFAS, AI, makro, skor, cuzdan servisi
  routers/         → REST API endpoint'leri
flutter_app/       → Flutter (iOS + Android + Web)
  lib/screens/     → 5 ana ekran
```

## Kurulum

### Backend

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# .env dosyasini duzenle (API key'ler)
# DEEPSEEK_API_KEY=your-key-here

# Veritabani olustur
python database.py

# Sunucuyu baslat
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

API dokumantasyonu: http://localhost:8000/docs

### Flutter

```bash
cd flutter_app
flutter pub get
flutter run
```

## API Endpoint'leri

| Endpoint | Aciklama |
|---|---|
| `GET /api/funds/katilim` | Tum katilim fonlari |
| `GET /api/funds/top?period=1M` | En iyi fonlar |
| `GET /api/funds/{code}` | Fon detayi + getiriler |
| `GET /api/funds/{code}/history` | Fiyat gecmisi |
| `GET /api/funds/{code}/score` | AI fon skoru |
| `GET /api/wallet` | Cuzdan ozeti |
| `POST /api/wallet/add` | Cuzdana fon ekle |
| `GET /api/market/overview` | Makro ekonomik veriler |
| `POST /api/portfolio/project` | Birikim projeksiyonu |
| `GET /api/recommendations/latest` | AI raporlari |
| `POST /api/recommendations/generate/weekly` | Haftalik rapor olustur |
| `POST /api/recommendations/generate/monthly` | Aylik rapor olustur |

## Zamanlanmis Gorevler

| Gorev | Siklik | Saat |
|---|---|---|
| Makro veri guncelleme | Gunluk | 09:00 |
| Fon fiyat cekme | Gunluk | 18:00 |
| Fon skoralama | Haftalik | Pazar 23:00 |
| Haftalik AI raporu | Haftalik | Pazartesi 09:00 |
| Aylik AI raporu | Aylik | 1'i 09:00 |

## Teknolojiler

- **Backend**: Python, FastAPI, SQLite, APScheduler
- **AI**: DeepSeek v4 Pro API (OpenAI uyumlu)
- **Veri**: TEFAS API, TCMB, genelpara.com
- **Frontend**: Flutter, fl_chart, google_fonts, provider
