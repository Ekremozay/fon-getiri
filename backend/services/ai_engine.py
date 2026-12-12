import json
from datetime import datetime
from openai import OpenAI
from config import DEEPSEEK_API_KEY, DEEPSEEK_BASE_URL, DEEPSEEK_MODEL
from database import get_connection

SYSTEM_PROMPT = """Sen profesyonel bir katilim fonu (Islamic participation fund) analistisin.
Turkiye'deki katilim fonu piyasasini derinlemesine analiz ediyorsun.
Gorevlerin:
1. Genel piyasadaki tum katilim fonlarini inceleyip onneri yapmak
2. Kullanicinin kisisel portfoyunu analiz etmek
3. Veriye dayali, net, eyleme gecirilebilir tavsiyeler vermek
4. Turkce yanit vermek
5. Markdown formatinda rapor hazirlamak
Finansal tavsiyelerinin sorumlu oldugunu, kullaniciyi bilgilendirdigini unutma."""


def get_client():
    return OpenAI(api_key=DEEPSEEK_API_KEY, base_url=DEEPSEEK_BASE_URL)


def call_deepseek(prompt, system=None, thinking=True):
    client = get_client()
    messages = [
        {"role": "system", "content": system or SYSTEM_PROMPT},
        {"role": "user", "content": prompt},
    ]
    try:
        kwargs = {
            "model": DEEPSEEK_MODEL,
            "messages": messages,
            "stream": False,
        }
        if thinking:
            kwargs["extra_body"] = {"thinking": {"type": "enabled"}}
            kwargs["reasoning_effort"] = "high"

        response = client.chat.completions.create(**kwargs)
        return response.choices[0].message.content
    except Exception as e:
        return f"AI raporu olusturulurken hata: {e}"


def get_wallet_data():
    conn = get_connection()
    rows = conn.execute("SELECT * FROM wallet_funds").fetchall()
    conn.close()
    return [dict(r) for r in rows]


def get_contributions_data():
    conn = get_connection()
    rows = conn.execute(
        "SELECT * FROM contributions ORDER BY date DESC LIMIT 20"
    ).fetchall()
    conn.close()
    return [dict(r) for r in rows]


WEEKLY_MARKET_PROMPT = """Bu hafta Turkiye katilim fonu piyasasini analiz et.

PIYASA VERILERI:
{market_data}

FON GETIRILERI (Son 7 gun):
{fund_returns}

MAKRO VERILER:
{macro_data}

Asagidaki formatta yanit ver (Markdown):

# Haftalik Katilim Fonu Bulteni - {date}

## Piyasa Ozeti
[2-3 cumlelik genel degerlendirme]

## Bu Haftanin Kazananlari
[En iyi 3 fon, getiri yuzdeleri ve kisa yorum]

## Bu Haftanin Kaybedenleri
[En kotu 3 fon]

## Makro Gorunum
[Faiz, enflasyon, doviz, altin etkisi]

## AI Fon Onnerileri
[Hangi fonlari oneriyorsun ve neden?]

## Gelecek Hafta Beklentisi
[1-2 cumlelik ongoru]
"""

WEEKLY_PERSONAL_PROMPT = """Kullanicinin kisisel portfoyunu analiz et.

KULLANICI PORTFOYU:
{wallet_data}

EKLEME GECMISI:
{contributions}

SON HAFTALIK GETIRILER:
{fund_returns}

Asagidaki formatta yanit ver (Markdown):

## Senin Portfoyun - Haftalik Analiz

### Fon Bazli Degerlendirme
[Her fon icin ayri degerlendirme]

### Portfoy Genel Durumu
[Toplam getiri, risk, dagilim]

### Bu Hafta Tavsiye
[Kisisel tavsiye - mevcut stratejiyi degistirmeli mi?]
"""

MONTHLY_MARKET_PROMPT = """Son 30 gunluk Turkiye katilim fonu piyasasini detayli analiz et.

PIYASA VERILERI (30 gun):
{market_data}

FON GETIRILERI (30 gun):
{fund_returns}

FON SKORLARI:
{fund_scores}

MAKRO VERILER:
{macro_data}

Asagidaki formatta detayli rapor hazirla (Markdown):

# Aylik Katilim Fonu Raporu - {date}

## 1. Piyasa Genel Gorunumu
- Toplam katilim fonu sayisi
- Ortalama aylik getiri
- En yuksek ve en dusuk getiri

## 2. Kategori Bazli Analiz
### Para Piyasasi Katilim Fonlari
[Tablo formatinda fonlar, getiriler, skorlar]

### Altin Katilim Fonlari
[Benzer tablo]

### Hisse Katilim Fonlari
[Benzer tablo]

### Borclanma Araclari Katilim Fonlari
[Benzer tablo]

## 3. Ayin En Iyi 5 Fonu
[Skor ve getiriye gore sirali, nedenleriyle]

## 4. Makro Analiz
- TCMB faiz politikasi
- Enflasyon ve reel getiri
- Doviz ve altin etkisi
- BIST 100 etkisi

## 5. AI Fon Onnerileri
- Yuksek getiri arayanlara: [fon onerileri]
- Guvenli liman arayanlara: [fon onerileri]
- Doviz korumali: [fon onerileri]
- Enflasyon korumali: [fon onerileri]

## 6. Gelecek Ay Beklentisi
[TCMB toplantisi, enflasyon beklentisi, global piyasa]
"""

MONTHLY_PERSONAL_PROMPT = """Kullanicinin kisisel portfoyunu detayli analiz et.

KULLANICI PORTFOYU:
{wallet_data}

EKLEME GECMISI:
{contributions}

FON SKORLARI (Kullanici fonlari):
{user_fund_scores}

SON 30 GUN GETIRILER:
{fund_returns}

MAKRO VERILER:
{macro_data}

Asagidaki formatta detayli rapor hazirla (Markdown):

## Senin Portfoyun - Aylik Detayli Analiz

### 1. Fon Bazli Detayli Degerlendirme
[Her fon icin ayri bolum: getiri, risk, skor, AI onerisi]

### 2. Portfoy Genel Degerlendirmesi
- Toplam aylik getiri
- Risk skoru
- Diversifikasyon degerlendirmesi
- AI guven skoru

### 3. Risk Analizi
[Portfoy risk profili]

### 4. Strateji Onerisi
[Mevcut dagilim dogru mu? Ne degistirilmeli?]

### 5. Gelecek Ay Icin Kisisel Plan
[Kullaniciya ozel eylem plani]
"""


def generate_weekly_report(market_data, fund_returns, macro_data, wallet_data, contributions):
    date_str = datetime.now().strftime("%d %B %Y")

    market_prompt = WEEKLY_MARKET_PROMPT.format(
        market_data=json.dumps(market_data, ensure_ascii=False, indent=2),
        fund_returns=json.dumps(fund_returns, ensure_ascii=False, indent=2),
        macro_data=json.dumps(macro_data, ensure_ascii=False, indent=2),
        date=date_str,
    )
    market_report = call_deepseek(market_prompt)

    personal_prompt = WEEKLY_PERSONAL_PROMPT.format(
        wallet_data=json.dumps(wallet_data, ensure_ascii=False, indent=2),
        contributions=json.dumps(contributions, ensure_ascii=False, indent=2),
        fund_returns=json.dumps(fund_returns, ensure_ascii=False, indent=2),
    )
    personal_report = call_deepseek(personal_prompt)

    combined = market_report + "\n\n---\n\n" + personal_report

    save_report("weekly", "combined", combined)
    return combined


def generate_monthly_report(market_data, fund_returns, fund_scores, macro_data, wallet_data, contributions, user_fund_scores):
    date_str = datetime.now().strftime("%B %Y")

    market_prompt = MONTHLY_MARKET_PROMPT.format(
        market_data=json.dumps(market_data, ensure_ascii=False, indent=2),
        fund_returns=json.dumps(fund_returns, ensure_ascii=False, indent=2),
        fund_scores=json.dumps(fund_scores, ensure_ascii=False, indent=2),
        macro_data=json.dumps(macro_data, ensure_ascii=False, indent=2),
        date=date_str,
    )
    market_report = call_deepseek(market_prompt)

    personal_prompt = MONTHLY_PERSONAL_PROMPT.format(
        wallet_data=json.dumps(wallet_data, ensure_ascii=False, indent=2),
        contributions=json.dumps(contributions, ensure_ascii=False, indent=2),
        user_fund_scores=json.dumps(user_fund_scores, ensure_ascii=False, indent=2),
        fund_returns=json.dumps(fund_returns, ensure_ascii=False, indent=2),
        macro_data=json.dumps(macro_data, ensure_ascii=False, indent=2),
    )
    personal_report = call_deepseek(personal_prompt)

    combined = market_report + "\n\n---\n\n" + personal_report

    save_report("monthly", "combined", combined, fund_scores)
    return combined


def save_report(report_type, scope, content, fund_scores=None):
    conn = get_connection()
    now = datetime.now().isoformat()
    today = datetime.now().strftime("%Y-%m-%d")
    scores_json = json.dumps(fund_scores, ensure_ascii=False) if fund_scores else None

    conn.execute(
        "INSERT INTO ai_reports (type, scope, date, content, fund_scores_json, created_at) VALUES (?, ?, ?, ?, ?, ?)",
        (report_type, scope, today, content, scores_json, now),
    )
    conn.commit()
    conn.close()


def get_latest_reports(limit=10):
    conn = get_connection()
    rows = conn.execute(
        "SELECT * FROM ai_reports ORDER BY date DESC, created_at DESC LIMIT ?",
        (limit,),
    ).fetchall()
    conn.close()
    return [dict(r) for r in rows]


def get_report_by_id(report_id):
    conn = get_connection()
    row = conn.execute("SELECT * FROM ai_reports WHERE id = ?", (report_id,)).fetchone()
    conn.close()
    return dict(row) if row else None
