
# 📊 Marketing Mix Modeling (MMM) with Robyn

![R](https://img.shields.io/badge/Language-R-276DC3?style=flat&logo=r&logoColor=white)
![Robyn](https://img.shields.io/badge/Framework-Robyn%203.12.1-0082FB?style=flat)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen?style=flat)
![Domain](https://img.shields.io/badge/Domain-FMCG%20%7C%20Marketing%20Analytics-orange?style=flat)

> **End-to-end Marketing Mix Modeling implementation using Meta's Robyn framework in R.**  
> This project applies adstock transformations, saturation modeling, Pareto-optimal model selection, and budget allocation optimization across 5 paid media channels over 4 years of weekly FMCG data.

---

## 👤 Author

**Jhoan Sebastian Meza**  
Economist & Junior Data Scientist · Universidad Nacional de Colombia  
[GitHub](https://github.com/jmeza-data)

---

## 📋 Table of Contents
- [About the Project](#about-the-project)
- [Dataset](#dataset)
- [Methodology](#methodology)
- [Results](#results)
- [Budget Allocation](#budget-allocation)
- [How to Run](#how-to-run)
- [Requirements](#requirements)

---

## 🎯 About the Project

Marketing Mix Modeling (MMM) is a statistical technique used to quantify the impact of media investments on sales. Unlike digital attribution models, MMM works across **all channels** — including TV, OOH, and Print — and provides business-interpretable metrics such as ROI, elasticities, and channel contribution.

This project implements a full MMM pipeline using **Meta's Robyn framework**, covering:
- Automated adstock and saturation transformation via Nevergrad optimization
- Prophet-based decomposition of trend, seasonality, and holidays
- Pareto-optimal model selection balancing NRMSE and DECOMP.RSSD
- Budget reallocation recommendations to maximize media-attributed revenue

---

## 📦 Dataset

The project uses **`dt_simulated_weekly`** — a synthetic FMCG dataset included in the Robyn package.

| Variable | Type | Description |
|----------|------|-------------|
| `DATE` | Date | Weekly time index (2015–2019) |
| `revenue` | Dependent variable | Weekly sales in $ |
| `tv_S` | Paid media spend | TV investment |
| `ooh_S` | Paid media spend | Out-of-Home (billboards, transit) |
| `print_S` | Paid media spend | Print media |
| `facebook_S` | Paid media spend | Facebook/Meta investment |
| `search_S` | Paid media spend | Search/Google investment |
| `competitor_sales_B` | Context variable | Competitor sales — control |
| `events` | Context variable | Special brand events and promotions |

**208 weeks · 5 paid media channels · 2 context variables · 0 missing values**

---

## ⚙️ Methodology

### Pipeline
```
robyn_inputs() → robyn_run() → robyn_outputs() → robyn_allocator()
```

### Key design decisions

| Parameter | Value | Rationale |
|-----------|-------|-----------|
| Adstock type | Weibull CDF | Flexible decay — more realistic than geometric |
| Iterations | 2,000 per trial | Recommended minimum for stable Pareto front |
| Trials | 5 | Ensures convergence stability |
| Regression | Ridge (L2) | Handles multicollinearity between channels |
| Prophet | trend + season + holiday | Isolates structural effects from media effects |

### Hyperparameter ranges by channel

| Channel | Shapes | Scales | Business rationale |
|---------|--------|--------|--------------------|
| `tv_S` | 0.1–1 | 0.3–0.9 | Long brand memory — effect lasts weeks |
| `ooh_S` | 0.1–1 | 0.3–0.8 | Continuous exposure — moderate carryover |
| `print_S` | 0.5–3 | 0.1–0.5 | Medium memory — between TV and digital |
| `facebook_S` | 2–8 | 0.1–0.4 | Short digital effect — fast decay |
| `search_S` | 3–10 | 0.0001–0.2 | Near-immediate intent capture |

---

## 📈 Results

### Pareto Front — 10,000 Models Evaluated

Each dot is one model. Orange lines connect **Pareto-optimal candidates** — models where you cannot improve NRMSE without worsening DECOMP.RSSD. Dark blue dots were found in later iterations, showing Nevergrad's progressive optimization. The target zone is the **bottom-left corner**.

![Pareto Front](pareto_front.png)

---

### Cluster Selection

Robyn automatically selected **3 clusters** using the WSS (Within Sum of Squares) method. The red line marks the 6% variance threshold — adding more clusters beyond k=3 produces diminishing improvements.

![Cluster WSS](pareto_clusters_wss.png)

---

### Cluster Detail & Model Selection

Each cluster's winning model is shown in the Pareto space. The selection criterion balances prediction accuracy (NRMSE) and business plausibility (DECOMP.RSSD).

![Cluster Detail](pareto_clusters_detail.png)

---

### Prophet Decomposition

Before estimating media contributions, Prophet decomposes total sales into structural components — **trend, seasonality, and holidays**. This prevents the model from incorrectly attributing seasonal peaks to media channels.

![Prophet Decomposition](prophet_decomp.png)

---

### Model Winner — Cluster 1: `5_830_1`

**Adj.R² train = 0.853 | NRMSE val = 0.065 | DECOMP.RSSD = 0.338**

Selected for best predictive performance on the validation set.

![One-pager Model 5_830_1](5_830_1.png)

**Channel efficiency summary:**

| Channel | Spend Share | Effect Share | Verdict |
|---------|-------------|-------------|---------|
| `search_S` | 8.5% | 24.1% | ✅ Highly efficient |
| `print_S` | 5.3% | 15.8% | ✅ Highly efficient |
| `tv_S` | 21.3% | 25.1% | ✅ Balanced |
| `ooh_S` | 61.9% | 34.2% | ❌ Over-invested |
| `facebook_S` | 3.1% | 0.9% | ❌ Low efficiency |

**Immediate vs. Carryover highlights:**
- `search_S` & `facebook_S`: ~90% immediate — digital channels with near-instant response
- `tv_S`: 42% immediate / 58% carryover — brand memory extends several weeks after campaign
- `ooh_S`: 90% immediate / 10% carryover — driven by continuous physical exposure

---

### Model Winner — Cluster 2: `3_906_2`

**Adj.R² train = 0.806 | NRMSE val = 0.126 | DECOMP.RSSD = 0.074**

Selected for the lowest DECOMP.RSSD — most business-plausible channel decomposition.

![One-pager Model 3_906_2](3_906_2.png)

**Notable finding:** `print_S` shows 0% immediate and 0% carryover response in this model — indicating that print's hyperparameter ranges may require refinement or that the channel lacks sufficient spend variation for reliable estimation in this specification.

---

## 💰 Budget Allocation

### Scenario: max_response — Model `2_994_1`

Using `robyn_allocator()` with the `max_response` scenario on the Día 3 reference model:

![Budget Allocation](2_994_1_reallocated_best_cpa.png)

**Key result:** By simply **redistributing the existing $11.9M budget** — without increasing total spend — the model projects a **+27.8% increase in media-attributed revenue** (from $17.4M to $22.2M), reducing overall CPA from $0.68 to $0.54.

| Channel | Current spend | Optimal spend | Change |
|---------|-------------|--------------|--------|
| `ooh_S` | $57K/week | $31K/week | ⬇️ -46% |
| `tv_S` | $15K/week | $31K/week | ⬆️ +107% |
| `search_S` | $4.2K/week | $8.5K/week | ⬆️ +102% |
| `print_S` | $4.3K/week | $8.5K/week | ⬆️ +98% |
| `facebook_S` | $2.2K/week | $4.3K/week | ⬆️ +95% |

---

## 🚀 How to Run

### 1. Clone the repository
```bash
git clone https://github.com/jmeza-data/Robyn_Marketing_Mix_Modeling.git
cd Robyn_Marketing_Mix_Modeling
```

### 2. Install dependencies in R
```r
install.packages("remotes")
remotes::install_github("facebookexperimental/Robyn/R")
install.packages("reticulate")
reticulate::py_install("nevergrad", pip = TRUE)
```

### 3. Run the model
```r
source("MMM.R")
```

> ⚠️ `robyn_run()` with 5 trials × 2,000 iterations takes approximately **25–30 minutes** depending on hardware.

---

## 🛠️ Requirements

| Tool | Version |
|------|---------|
| R | ≥ 4.4.1 |
| Robyn | 3.12.1 |
| Python | ≥ 3.9 |
| nevergrad | 1.0.12 |
| reticulate | ≥ 1.46 |

---

## 📌 Key Takeaways

- **OOH is significantly over-invested** — absorbing 61.9% of media budget while generating only 34.2% of effect
- **Search and Print show the highest efficiency** — generating 3x and 2x their spend share respectively  
- **TV shows healthy carryover** — 58% of its impact persists beyond the week of investment
- **Budget reallocation from OOH toward TV and Search** could increase media revenue by +27.8% with zero additional spend

---

*Built as part of NIQ Analyst preparation · April 2026 · Bogotá, Colombia*
