# 🧹 World Layoffs 2025 — Data Cleaning & Standardization (MySQL)

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql) ![Status](https://img.shields.io/badge/Status-Completed-brightgreen) ![Type](https://img.shields.io/badge/Type-Data%20Cleaning-orange)

A hands-on SQL data cleaning project using a raw, intentionally messy dataset of **global company layoffs in 2025** (~140 records across 30+ countries). The project follows an industry-standard **two-layer staging approach** to safely transform data without ever modifying the original source.

---

## 📁 Project Structure

```
world-layoffs-2025-data-cleaning/
│
├── data/
│   └── layoffs_raw_2025.csv               # Original raw dataset (intentionally dirty)
│
├── sql/
│   ├── 1_raw_setup.sql                    # Raw table creation + view setup
│   ├── 2_staging1_deduplication.sql       # Staging Layer 1 — duplicate removal
│   └── 3_staging2_standardization.sql     # Staging Layer 2 — cleaning & standardization
│
└── README.md
```

---

## 🔄 Two-Layer Staging Process

The entire pipeline never touches the raw table. Each layer builds on the previous one through **views and staging tables**, keeping transformations safe and reversible.

---

### 📄 File 1 — `1_raw_setup.sql` (Raw Layer)

- Selected the database: `USE world_layoffs_2025`
- Queried the raw table `layoffs_raw_2025` to inspect the data
- Created a **view `l1`** pointing to the raw table as a safe read layer
- Created `layoffs_raw_2025_staging` using `CREATE TABLE ... LIKE` to copy schema
- Inserted all records from `l1` into the staging table
- Verified the data with `ORDER BY company`

> ✅ Raw table `layoffs_raw_2025` is never modified throughout the project.

---

### 📄 File 2 — `2_staging1_deduplication.sql` (Staging Layer 1)

- Created a **view `ls`** on `layoffs_raw_2025_staging` for clean querying
- Used `ROW_NUMBER() OVER (PARTITION BY company)` to spot duplicate companies
- Refined duplicate detection using `PARTITION BY company, location` inside a CTE
- Created `layoffs_raw_2025_staging2` with an added `row_no INT` column to hold the window function result
- Inserted all rows with their `row_no` into `staging2`
- Created **view `ls2`** on `staging2` for all further operations
- Deleted rows where `row_no > 1` to remove duplicates
- Specifically deleted the `'gorillas '` trailing-space duplicate via `WHERE company LIKE 'gorillas %'`
- Deleted the manually identified duplicate `'byjus'`

---

### 📄 File 3 — `3_staging2_standardization.sql` (Staging Layer 2 — Main Cleaning)

All operations were performed on **view `ls2`** (backed by `layoffs_raw_2025_staging2`).

#### 🔤 Company Name Standardization
| Operation | Detail |
|---|---|
| Trimmed whitespace | `UPDATE ls2 SET company = TRIM(company)` |
| Fixed lowercase company | `'microsoft'` → `'Microsoft'` using exact match update |

#### 🌍 Country Standardization
| Operation | Detail |
|---|---|
| Unified US variants | `'US'`, `'us'`, `'Us'`, `'USA'`, `'united states'`, `'United states'` → `'United States'` |
| Unified UK variants | `'UK'`, `'Uk'`, `'uk'` → `'United Kingdom'` |
| Fixed `'INDIA'` | → `'India'` |
| Fixed `'South korea'` | → `'South Korea'` |
| Fixed `'Saudi arabia'` | → `'Saudi Arabia'` |
| Auto-capitalized all lowercase-starting countries | Used `CONCAT(UPPER(LEFT(country,1)), SUBSTRING(country,2))` with `BINARY` check |
| Trimmed whitespace | `UPDATE ls2 SET country = TRIM(country)` |

#### 🏭 Industry Standardization
| Raw Value(s) | Standardized To |
|---|---|
| `'Tech'` | `'Technology'` |
| `'Edtech'` | `'EdTech'` |
| `'E Commerce'`, `'E-Commerce'`, `'Ecommerce'` | `'E-commerce'` |
| `'Food delivery'` | `'Food Delivery'` |
| `'Ride-Hailing'` | `'Ride Hailing'` |
| `'Quick commerce'` | `'Quick Commerce'` |
| `'Proptech'` | `'PropTech'` |
| `'Co-working'` | `'Co-Working'` |
| `'BNPL/FinTech'` | `'BNPL/Fintech'` |
| All lowercase-starting industries | Auto-capitalized using `CONCAT(UPPER(LEFT(...)))` + `BINARY` check |
| Trimmed whitespace | `UPDATE ls2 SET industry = TRIM(industry)` |

#### 📅 Date Standardization
| Operation | Detail |
|---|---|
| Identified mixed formats | Tested `STR_TO_DATE()` across 4 format patterns simultaneously |
| Converted `YYYY/MM/DD` format | `STR_TO_DATE(date, '%Y/%m/%d')` where `date LIKE '%/%'` |
| Handled month-name dates | Dates starting with `'J%'` (e.g., `'January 2025'`) set to `'2025-01-01'` |
| Changed column type | `ALTER TABLE ... MODIFY COLUMN date DATE` |

#### 🚫 NULL Handling
| Operation | Detail |
|---|---|
| Removed fully empty rows | Deleted where both `total_laid_off` and `percentage_laid_off` are NULL |
| Standardized blank strings | `percentage_laid_off = ''` → actual `NULL` |
| Verified null rows | Separate `SELECT` checks for both columns |

#### 🧽 Final Cleanup
- Dropped the helper `row_no` column: `ALTER TABLE layoffs_raw_2025_staging2 DROP row_no`
- Final verification: `SELECT * FROM ls2`

---

## 🐛 Raw Data Issues Found & Fixed

| Issue | Example | Fix Applied |
|---|---|---|
| Duplicate rows | `Gorillas`, `Byju's`/`byjus`, `Cabify` | `ROW_NUMBER()` + targeted deletes |
| Trailing spaces in company/location | `'gorillas '`, `'Bengaluru '` | `TRIM()` + `LIKE 'gorillas %'` delete |
| Inconsistent country names | `USA`, `US`, `united states` | Batch `UPDATE ... WHERE IN (...)` |
| Inconsistent industry labels | `Tech`, `tech`, `Technology` | Standardized to canonical values |
| Mixed date formats | `2025/01/10`, `January 2025`, `12-02-2025` | `STR_TO_DATE()` + column type alter |
| Blank strings stored as empty | `percentage_laid_off = ''` | Converted to actual `NULL` |
| Lowercase company/country names | `microsoft`, `india`, `germany` | `BINARY` check + `UPPER(LEFT(...))` |

---

## 🛠️ Tools & Concepts Used

**Tools:** MySQL 8.0, MySQL Workbench

**SQL Concepts:**
- `ROW_NUMBER()` window function with `PARTITION BY` for duplicate detection
- CTEs (`WITH` clause) for clean duplicate identification
- `STR_TO_DATE()` with multiple format patterns for date parsing
- `ALTER TABLE ... MODIFY COLUMN` for data type conversion
- `BINARY` operator for case-sensitive string comparison
- `CONCAT() + UPPER() + SUBSTRING()` for smart capitalization
- Views as abstraction layers (`l1`, `ls`, `ls2`) throughout the pipeline
- Two-layer staging pattern — raw data preserved end-to-end

---

## 🚀 How to Run

1. Clone this repo and open **MySQL Workbench**
2. Create the schema: `CREATE DATABASE world_layoffs_2025;`
3. Import `data/layoffs_raw_2025.csv` using the Table Data Import Wizard
4. Run the SQL files **in order**:

```bash
1_raw_setup.sql               # Sets up staging table and view l1, ls
2_staging1_deduplication.sql  # Removes duplicates into staging2
3_staging2_standardization.sql # Full cleaning — run this last
```

```sql
-- Final clean table
SELECT * FROM ls2;
-- or
SELECT * FROM layoffs_raw_2025_staging2;
```

---

## 👤 Author

**V Gokulakrishnan**  
B.E. Computer Science Engineering — Sathyabama Institute of Science and Technology (2026)  
[GitHub](https://github.com/Gokulkrish24) · [LinkedIn](https://linkedin.com/in/gokul-krishna)
