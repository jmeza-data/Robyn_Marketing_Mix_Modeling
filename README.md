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
Economist & Junior Data Scientist  
Universidad Nacional de Colombia  
[GitHub](https://github.com/jmeza-data) · [LinkedIn](https://www.linkedin.com/in/jhoan-meza)

---

## 📋 Table of Contents

- [About the Project](#about-the-project)
- [Key Concepts](#key-concepts)
- [Repository Structure](#repository-structure)
- [Dataset](#dataset)
- [Methodology](#methodology)
- [Results](#results)
- [How to Run](#how-to-run)
- [Requirements](#requirements)

---

## 🎯 About the Project

Marketing Mix Modeling (MMM) is a statistical technique used to quantify the impact of media investments on sales. Unlike digital attribution models, MMM works across all channels — including TV, OOH, and Print — and provides business-interpretable metrics such as ROI, elasticities, and channel contribution.

This project implements a full MMM pipeline using **Meta's Robyn framework**, covering:

- Automated adstock and saturation transformation via Nevergrad optimization
- Prophet-based decomposition of trend, seasonality, and holidays
- Pareto-optimal model selection balancing prediction accuracy (NRMSE) and decomposition plausibility (DECOMP.RSSD)
- Budget reallocation recommendations to maximize media-attributed revenue

---

## 🧠 Key Concepts

### Adstock (Carryover)
Advertising effects do not die immediately after exposure — they carry over into subsequent weeks. The **Weibull CDF** adstock function models this decay with two parameters:
- `shapes`: controls the shape of the decay curve
- `scales`: controls the speed of decay (duration of effect)

### Saturation
Beyond a certain investment level, each additional unit of spend generates diminishing incremental sales. Modeled using the **Hill function** with:
- `alphas`: steepness of the saturation curve
- `gammas`: inflection point — where saturation begins

### NRMSE vs DECOMP.RSSD
Robyn generates thousands of models and organizes them in a **Pareto front** trading off two metrics:
- **NRMSE**: prediction error — lower is better
- **DECOMP.RSSD**: misalignment between spend share and effect share per channel — lower means more business-plausible results

---

## 📁 Repository Structure

```
Robyn_Marketing_Mix_Modeling/
│
├── MMM.R                          # Complete modeling script
│
├── outputs/
│   ├── pareto_front.png           # Pareto front — all 10,000 models
│   ├── pareto_clusters_wss.png    # Cluster selection (WSS method)
│   ├── pareto_clusters_detail.png # Cluster detail and model selection
│   ├── 5_830_1.png                # One-pager — Cluster 1 winner
│   ├── 3_906_2.png                # One-pager — Cluster 2 winner
│   └── prophet_decomp.png         # Prophet decomposition
│
└── README.md
```

---

## 📦 Dataset

The project uses **`dt_simulated_weekly`** — a synthetic FMCG dataset included in the Robyn package — and **`dt_prophet_holidays`** for holiday effects.

| Variable | Type | Description |
|----------|------|-------------|
| `DATE` | Date | Weekly time index (2015–2019) |
| `revenue` | Dependent variable | Weekly sales in $ |
| `tv_S` | Paid media spend | TV investment in $ |
| `ooh_S` | Paid media spend | Out-of-Home (billboards, transit) |
| `print_S` | Paid media spend | Print media investment |
| `facebook_S` | Paid media spend | Facebook/Meta investment |
| `search_S` | Paid media spend | Search/Google investment |
| `competitor_sales_B` | Context variable | Competitor sales — control variable |
| `events` | Context variable | Special brand events and promotions |

**Key stats:** 208 weeks · 5 paid media channels · 2 context variables · 0 missing values

---

## ⚙️ Methodology

### Pipeline

```
robyn_inputs()  →  robyn_run()  →  robyn_outputs()  →  robyn_allocator()
```

### Model Configuration

| Parameter | Value | Rationale |
|-----------|-------|-----------|
| Adstock type | Weibull CDF | Flexible decay shape — more realistic than geometric |
| Iterations | 2,000 per trial | Recommended minimum for stable Pareto front |
| Trials | 5 | Ensures convergence stability |
| Prophet components | trend, season, holiday | Isolates structural effects from media effects |
| Regression | Ridge (L2) | Handles multicollinearity between channels |

### Hyperparameter Ranges

| Channel | Shapes range | Scales range | Business rationale |
|---------|-------------|--------------|-------------------|
| `tv_S` | 0.1 – 1 | 0.3 – 0.9 | Long brand memory — effect persists weeks |
| `ooh_S` | 0.1 – 1 | 0.3 – 0.8 | Continuous exposure — moderate carryover |
| `print_S` | 0.5 – 3 | 0.1 – 0.5 | Medium memory — between TV and digital |
| `facebook_S` | 2 – 8 | 0.1 – 0.4 | Short digital effect — fast decay |
| `search_S` | 3 – 10 | 0.0001 – 0.2 | Near-immediate intent capture |

---

## 📈 Results

### Pareto Front — 10,000 Models Evaluated

> Each dot represents one model. Orange lines connect Pareto-optimal candidates. Dark blue dots were found in later iterations — indicating Nevergrad's optimization improvement over time. The target zone is the **bottom-left corner** (low NRMSE + low DECOMP.RSSD).

![Pareto Front](outputs/pareto_front.png)

---

### Cluster Selection (WSS Method)

> Robyn automatically selected **3 clusters** based on minimum WSS variance of 6%. The red line marks the threshold — adding more clusters beyond k=3 produces diminishing reductions in within-group variance.

![Cluster WSS](outputs/pareto_clusters_wss.png)

---

### Model Winner — Cluster 1: `5_830_1`

> **Adj.R² train = 0.853 | NRMSE val = 0.065 | DECOMP.RSSD = 0.338**  
> Selected for best predictive performance on the validation set.

![One-pager 5_830_1](outputs/5_830_1.png)

**Key findings:**

| Channel | Spend Share | Effect Share | Efficiency |
|---------|-------------|-------------|------------|
| `search_S` | 8.5% | 24.1% | ✅ Highly efficient |
| `print_S` | 5.3% | 15.8% | ✅ Highly efficient |
| `tv_S` | 21.3% | 25.1% | ✅ Balanced |
| `ooh_S` | 61.9% | 34.2% | ❌ Over-invested |
| `facebook_S` | 3.1% | 0.9% | ❌ Low efficiency |

**Immediate vs. Carryover:**
- `facebook_S` and `search_S`: ~90% immediate effect — digital channels with near-instant response
- `tv_S`: 42% immediate / 58% carryover — brand memory extends several weeks
- `ooh_S`: 90% immediate / 10% carryover — high immediate response from continuous exposure

---

### Model Winner — Cluster 2: `3_906_2`

> **Adj.R² train = 0.806 | NRMSE val = 0.126 | DECOMP.RSSD = 0.074**  
> Selected for lowest DECOMP.RSSD — most business-plausible channel decomposition.

![One-pager 3_906_2](outputs/3_906_2.png)

**Notable difference from Cluster 1:**  
`print_S` shows 0% immediate and 0% carryover response in this model — a signal that print's hyperparameter specification may require refinement or that the channel lacks sufficient spend variation for reliable estimation.

---

### Why Ridge Regression?

MMM data inherently exhibits **multicollinearity** — TV and Digital budgets often increase together during high-investment seasons. Ridge regression handles this by shrinking coefficients without eliminating any channel, which is critical since the client needs ROI estimates for every channel they invested in.

| Method | Eliminates variables | Handles multicollinearity | Use case |
|--------|---------------------|--------------------------|----------|
| OLS | No | ❌ Poor | Clean data, no correlation |
| **Ridge (L2)** | **No — shrinks** | **✅ Good** | **MMM — keep all channels** |
| Lasso (L1) | Yes — selects | ✅ Good | Variable selection needed |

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

> ⚠️ `robyn_run()` with 5 trials × 2,000 iterations takes approximately **25–30 minutes** depending on your hardware.

---

## 🛠️ Requirements

| Tool | Version |
|------|---------|
| R | ≥ 4.4.1 |
| Robyn | 3.12.1 |
| Python | ≥ 3.9 |
| nevergrad | 1.0.12 |
| reticulate | ≥ 1.4 |

---

## 📌 Key Takeaways

- **OOH is significantly over-invested** — absorbing 61.9% of media budget while generating only 34.2% of media-attributed effect
- **Search and Print show the highest efficiency** — generating 3x and 2x their spend share respectively
- **TV shows a healthy carryover effect** — 58% of its impact persists beyond the week of investment
- **Budget reallocation from OOH toward Search and TV** could increase media-attributed revenue by an estimated 27.8% without increasing total spend

---

*Built as part of NIQ MMM preparation · April 2026*
