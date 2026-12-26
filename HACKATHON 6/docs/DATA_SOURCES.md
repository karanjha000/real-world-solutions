# CropWise — Data Sources and Limitations

**Version:** 1.0.0
**Last Updated:** 2026-01-15

---

## 1. Data Source Inventory

CropWise aggregates data from multiple sources, each with distinct quality characteristics and update frequencies. Understanding these sources is critical for interpreting recommendations and for planning production data pipeline improvements.

---

## 2. Crop Reference Data

### 2.1 Source

The 10 crops in the Crop Encyclopedia (Wheat, Rice, Maize, Cotton, Sugarcane, Soybean, Mustard, Potato, Onion, Chickpea) are sourced from **publicly available agricultural extension data** compiled for the hackathon. The data is embedded as in-memory reference lists in `CropEndpoints` and seeded into the PostgreSQL `crops` table during initial migration.

### 2.2 Fields

| Field | Unit | Source Quality |
|---|---|---|
| `name` | string | Authoritative — common name |
| `category` | string | Standard agricultural taxonomy |
| `season` | enum: Kharif / Rabi / Annual | Authoritative for Indian agriculture |
| `avgYieldQuintalPerAcre` | quintals/acre | Approximate — state-level averages from agricultural yearbooks |
| `avgMarketPricePerQuintal` | Rs/quintal | Approximate — modal price from recent mandi data |
| `minWaterRequirementMm` | mm | Approximate — agronomic reference values |
| `minTemperatureC` / `maxTemperatureC` | degrees Celsius | Approximate — growing season range |
| `description` | string | Original — written for hackathon |

### 2.3 Limitations

- **Static dataset:** The 10 crops are a curated subset. Major crops like Barley, Bajra, Jowar, Groundnut, and Turmeric are not included.
- **No regional specificity:** Water and temperature values are pan-Indian averages. A crop suitable in Gwalior may not be suitable in Kerala.
- **No pest/disease data:** The current schema does not include pest susceptibility, disease resistance, or pesticide recommendations.
- **No soil-specific data:** While `soil_type` exists in the `farmers` table, crop suitability does not currently factor soil type.

---

## 3. Market Price Data

### 3.1 Source

Market prices are **simulated** for the hackathon. The 10 sample records in `market_prices` are modeled on real Indian mandi structures (Gwalior Mandi, Indore Mandi, Bhopal Mandi, etc.) with prices based on typical modal prices from the 2025-26 agricultural season.

### 3.2 Fields

| Field | Description |
|---|---|
| `cropName` | Matches `crops.name` |
| `mandiName` | Wholesale market name |
| `state` | Indian state |
| `district` | District containing the mandi |
| `minPricePerQuintal` | Lowest reported price for the day |
| `modalPricePerQuintal` | Most frequently traded price |
| `maxPricePerQuintal` | Highest reported price for the day |
| `priceUnit` | Always `Rs/quintal` |
| `arrivalDate` | Date of price reporting (YYYY-MM-DD) |
| `commodityGrade` | Quality grade: FAQ, Medium, Medium Staple |

### 3.3 Limitations

- **Not real-time:** Prices are static seed data. In production, prices would be stale within hours.
- **Limited geographic coverage:** Only 8 mandis across 4 states (Madhya Pradesh, Uttar Pradesh, Maharashtra). Major mandis like Azadpur (Delhi), Bangalore, and Chennai are not included.
- **Single arrival date per crop:** Each crop has only one price record. Real mandi data has daily variation.
- **No MSP data:** Minimum Support Price (MSP) declared by the Government of India is not included.
- **Simulated grades:** Commodity grades are illustrative, not verified by quality inspection.

### 3.4 Production Data Source Recommendations

| Source | URL | Coverage | Cost |
|---|---|---|---|
| **Agmarknet API** | https://agmarknet.gov.in/ | All India mandis, daily | Free |
| **e-NAM (National Agriculture Market)** | https://enam.gov.in/ | 1000+ mandis, real-time | Free |
| **Mandi Bhav APIs** | Various state portals | State-specific | Free |
| **Bloomberg Commodity** | https://www.bloomberg.com/markets/commodities | Global | Paid |

Integration with Agmarknet is the highest-priority production enhancement.

---

## 4. Community Post Data

### 4.1 Source

The 10 community posts are **original content written for the hackathon**, modeled on authentic farmer community discussions. They represent realistic topics (pest management, irrigation, seed selection, mandi selection, storage tips).

### 4.2 Limitations

- **Static dataset:** Posts do not update. No real user-generated content.
- **No moderation:** No content filtering, spam detection, or expert verification.
- **No user accounts:** Author names are strings, not linked to authenticated farmer profiles.
- **Like counts are simulated:** The `likes` field is seeded with plausible numbers but has no real user interaction history.

---

## 5. Advisory Data

### 5.1 Source

The crop recommendation engine (`recommendCrops`) uses **rule-based filtering** against the crop reference dataset. It does not use machine learning or external weather APIs.

### 5.2 Algorithm

```
For each crop in the reference dataset:
  if crop.season matches requested season OR crop.season == "Annual":
    if crop.minWaterRequirementMm <= availableWaterMm:
      if avgMinTempC >= crop.minTemperatureC:
        if avgMaxTempC <= crop.maxTemperatureC:
          INCLUDE crop in recommendations
```

### 5.3 Limitations

- **No weather integration:** Temperature and water inputs are user-provided, not fetched from live weather APIs.
- **No market integration:** Recommendations do not consider current market prices or demand forecasts.
- **No pest/disease risk:** The algorithm does not factor in pest prevalence or disease outbreaks for the season.
- **Binary inclusion:** Crops are either included or excluded. No suitability scoring or ranking.
- **No soil analysis:** Soil type, pH, and nutrient levels are not factored into recommendations.

### 5.4 Production Enhancement Recommendations

| Enhancement | Data Source | Priority |
|---|---|---|
| Live weather data | OpenWeatherMap API, IMD data portal | High |
| Soil data integration | Soil Health Card data (Govt. of India) | Medium |
| Market-aware recommendations | Agmarknet API price trends | Medium |
| Pest/disease alerts | ICAR pest surveillance data | Low |
| ML-based scoring | Historical yield + price + weather data | Low |

---

## 6. Farmer Profile Data

### 6.1 Source

The `farmers` table schema supports farmer profiles but is **not currently used by any endpoint**. No sample farmer data is seeded.

### 6.2 Limitations

- **No registration flow:** The Flutter app does not have a farmer registration screen.
- **No authentication:** No login, OTP, or phone verification.
- **No profile editing:** Farmers cannot update their soil type, preferred crops, or location.
- **Privacy considerations:** Collecting phone numbers and location data triggers DPDP Act compliance requirements.

---

## 7. Data Quality Summary

| Dataset | Freshness | Completeness | Accuracy | Suitability for Production |
|---|---|---|---|---|
| Crop reference | Static | 10 crops (subset) | Approximate | Needs expansion + regional specificity |
| Market prices | Static (simulated) | 10 records | Illustrative | Replace with Agmarknet integration |
| Community posts | Static (original) | 10 posts | N/A (content) | Needs real user UGC + moderation |
| Advisory | Rule-based | In-memory only | Algorithmic | Needs weather + market + ML scoring |
| Farmer profiles | Empty table | Schema only | N/A | Needs auth + registration flow |

---

## 8. Data Pipeline Recommendations

For production deployment, implement the following data pipeline:

```
                    ┌──────────────────┐
                    │  External APIs   │
                    │  (Agmarknet,     │
                    │   IMD Weather,   │
                    │   Soil Health)   │
                    └────────┬─────────┘
                             │
                    ┌────────▼─────────┐
                    │  ETL Scheduler   │
                    │  (daily cron)    │
                    └────────┬─────────┘
                             │
                    ┌────────▼─────────┐
                    │  Raw Data Store  │
                    │  (S3 / GCS)      │
                    └────────┬─────────┘
                             │
                    ┌────────▼─────────┐
                    │  Validation &    │
                    │  Transformation  │
                    └────────┬─────────┘
                             │
                    ┌────────▼─────────┐
                    │  PostgreSQL      │
                    │  (cropwise DB)   │
                    └────────┬─────────┘
                             │
                    ┌────────▼─────────┐
                    │  Cache Layer     │
                    │  (Redis)         │
                    └────────┬─────────┘
                             │
                    ┌────────▼─────────┐
                    │  Serverpod API   │
                    └──────────────────┘
```

---

## 9. Known Data Gaps for Hackathon Demo

The following data gaps are acknowledged and acceptable for the hackathon scope:

1. **No real-time price feeds** — Prices are static seed data.
2. **No live weather** — Temperature inputs are manual.
3. **No real user accounts** — Community posts are static.
4. **No machine learning** — Recommendations are rule-based.
5. **Limited crop coverage** — 10 crops vs. hundreds grown in India.

These gaps are documented here to set accurate expectations for judges and future contributors.
