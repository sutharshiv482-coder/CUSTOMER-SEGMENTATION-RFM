# 🛒 Customer Segmentation & RFM Analysis — DesiKart (Indian E-Commerce)
 
End-to-end customer analytics project using **Python, SQL, Excel and Power BI** to find DesiKart's most valuable customers, spot customers who are drifting away, and recommend retention and marketing actions for each customer group.
 
> ⚠️ **Note on data:** DesiKart is a fictional company and the dataset is **synthetic** (generated for learning and portfolio purposes). It was designed to behave like real Indian e-commerce data, including realistic data-quality problems. Findings describe this dataset, not a real business.

---

## 📊 Project Overview
 
DesiKart is a Bengaluru-based online marketplace selling electronics, fashion, home & kitchen, beauty, groceries, books, sports and toys across 22 Indian cities. Growth is flat while advertising costs rise, and every customer gets the same discounts and emails.
 
This project uses **RFM (Recency, Frequency, Monetary) analysis** to group **1,915 active customers** into 10 behaviour-based segments:
 
- 👑 Champions
- 💎 Loyal Customers
- 🌱 Potential Loyalists
- 🆕 Recent Customers
- ✨ Promising
- 🔔 Customers Needing Attention
- ⚠️ At Risk
- 🚨 Cannot Lose Them
- 💤 Hibernating
- 🔻 Lost Customers
 
**Python (Pandas)** handles data cleaning, EDA, RFM calculation and segmentation. **SQL** answers company-level business questions. **Excel** supports pivot-based reporting. **Power BI** presents the results in an interactive 4-page dashboard.
 
---

## 🎯 Business Objective
 
- Identify the most valuable customers and quantify their revenue share.
- Understand who buys often and who has stopped buying.
- Identify customers at risk of leaving, especially high-spending ones.
- Decide which customers should receive special offers (and which should not).
- Analyze revenue contribution by customer segment.
- Support targeted marketing and retention strategies instead of one-size-fits-all campaigns.
- Provide a basis for improving customer lifetime value.
 
---

## 📁 Dataset

| Property | Value |
|---|---|
| Source | Synthetic dataset generated for this project |
| Period | 1 Jan 2024 – 31 Dec 2025 |
| Raw Rows | 12,197 |
| Rows After Removing Duplicates | 12,067 |
| Columns | 18 |
| Unique Customers | 2,000 |
| Unique Orders | [FILL: unique Order_ID count after cleaning] |
| Product Categories | 8 |
| Cities | 22 |

**Important:** Each row represents one product line within an order, not one complete order or one customer.

For example, an order containing three products has three rows with the same `Order_ID`.

All order and customer counts are calculated using distinct IDs (`nunique()`), never simple row counts.

---

## 📖 Data Dictionary

| Column | Description |
|---|---|
| Customer_ID | Unique customer code (CUST0001...) |
| Customer_Name | Customer's full name |
| Gender | Male / Female |
| Age | Customer age in years |
| City | Customer city |
| State | Customer state |
| Registration_Date | Date the customer registered |
| Order_ID | Order code (ORD100001...) |
| Order_Date | Date of purchase |
| Product_ID | Product code (PRD1001...) |
| Product_Category | One of eight product categories |
| Product_Name | Purchased product name |
| Quantity | Number of units purchased |
| Unit_Price_INR | Price per unit in Indian Rupees |
| Discount | Discount percentage (10 = 10%) |
| Payment_Method | UPI, cards, net banking, COD, wallet |
| Order_Status | Delivered, Cancelled, Returned, Shipped |
| Total_Amount | Quantity × Unit Price × (1 − Discount/100) |

---

## ❓ Business Questions

1. Who are DesiKart's most valuable customers?
2. Which customers purchase frequently?
3. Which customers have stopped purchasing?
4. Which customers are at risk of leaving?
5. Which segments generate the most revenue, and what share of customers are they?
6. Which customers should receive special offers?
7. How much revenue is tied up in at-risk and lost customers?
8. What share of customers buy only once, and what does that cost the business?
9. How do sales vary by month, product category and city?
10. How can retention be improved and customer lifetime value increased?

---

# 🔄 Project Workflow
 
```text
1. Business Understanding
          ↓
2. Data Understanding & Quality Audit
          ↓
3. Data Cleaning (Pandas)
          ↓
4. Exploratory Data Analysis
          ↓
5. RFM Calculation & Segmentation
          ↓
6. SQL Business Analysis (25 questions)
          ↓
7. Power BI Dashboard
          ↓
8. Insights & Recommendations
```
 
---
 
# 1️⃣ Business Understanding
 
The business requirements were translated into analytical questions, stakeholder needs, and expected outcomes.
 
| Stakeholder | Business Requirement |
|---|---|
| CMO | Identify which customers to target and which campaigns to use |
| CRM / Retention team | Identify which customers should be contacted first |
| Category Heads | Understand which product categories attract repeat buyers |
| CEO / CFO | Understand revenue concentration and customer retention impact |
 
---

# 2️⃣ Data Understanding & Quality Audit
 
The raw dataset was inspected **before cleaning**. Every data-quality issue was documented in a data-quality log along with its proposed correction.
 
| Problem | Column(s) | Issue Type | Result / Cleaning Action |
|---|---|---|---|
| Exact duplicate rows | All | Duplicate | 130 duplicates identified and removed, keeping the first occurrence |
| Extra spaces / lowercase IDs | Customer_ID | Inconsistent | 70 values standardised using strip and uppercase; unique customers reduced from 2,029 to 2,000 |
| Missing values | Customer_Name, Gender, Age, City, Payment_Method | Missing | 25 / 241 / 362 / 181 / 120 missing values; not guessed in the analysis file |
| Missing dates | Order_Date | Missing | 20 blank dates; 8 recovered from other rows of the same order, while 12 remained blank |
| Mixed spellings & case | Gender, City, Payment_Method, Order_Status | Inconsistent | Standardised using mapping dictionaries (e.g., Bombay → Mumbai, COD → Cash on Delivery) |
| State abbreviations and wrong states | State | Inconsistent / invalid | Abbreviations standardised and State re-derived from City, which was treated as the reliable column |
| Currency symbols and commas | Total_Amount | Wrong data type | Removed ₹ formatting from 12 values and converted the column to numeric |
| Mixed date formats | Order_Date, Registration_Date | Inconsistent | Parsed using explicit date formats without guessing ambiguous dates (e.g., 03/04/2024) |
| Impossible ages (−5, 0, 150, 999) | Age | Invalid | 25 invalid values set to blank |
| Zero / negative / extreme quantity | Quantity | Invalid / outlier | 19 invalid values identified; all 19 recovered using stored totals |
| Zero / extreme prices | Unit_Price_INR | Invalid / outlier | 6 prices replaced using the median price of the same product |
| Invalid discounts (negative, ≥100, 0.25) | Discount | Invalid | 10 invalid values identified; all 10 recovered using stored totals |
| Total ≠ Quantity × Price × (1 − Discount) | Total_Amount | Invalid | 181 incorrect totals identified with clean multipliers (×0.1, ×0.5, ×1.18, ×1.5, ×2.0); 202 totals recalculated in total, including 15 missing totals |
| Registration date after first order | Registration_Date | Logical error | 40 rows identified; order date trusted, registration date corrected, and issue flagged |
 
> **🔎 Data Auditability:** Every correction is recorded in a corresponding Flag_* column. The original Total_Amount is retained so that changes can be traced and audited.
 
---

# 3️⃣ Data Cleaning Using Python (Pandas)

 Python and Pandas were used to clean, validate, and prepare the dataset for further analysis.
 
**Key Cleaning Principles:**
 
- **Raw data protection:** The original raw file is never edited. All operations are performed on a separate copy, and the cleaned output is saved separately.
- **Reproducible pipeline:** The complete cleaning process is maintained in one script, clean_data.py, which runs from beginning to end and produces consistent results.
- **Input validation:** A safety check warns if the input file does not contain the original 12,197 rows.
- **Data validation:** Every cleaning step is checked by comparing counts before and after processing. For example, mappings are checked to ensure they do not introduce new missing values.
- **No invented values:** Unknown values, such as age and gender, remain blank in the analysis file rather than being guessed.
- **Context-based outlier treatment:** Outliers are evaluated using business context. For example, product prices are compared with the median price of the same product instead of applying one global IQR rule that could incorrectly flag normal purchases of two or three units.

 **Cleaning Results:**
 
| Metric | Result |
|---|---|
| Raw rows | 12,197 |
| Exact duplicates removed | 130 |
| Cleaned rows | 12,067 |
| Unique customers | 2,000 |
| Unique orders | 8,273 |
 
**Business Assumptions:**

 The following assumptions were documented and applied during analysis:
 
1. **Order Status:** Complete is treated as Delivered.
2. **Revenue Calculation:** Revenue includes Delivered and Shipped orders.
3. **Cancelled Orders:** Excluded from revenue calculations (6.1% of order lines).
4. **Returned Orders:** Excluded from revenue calculations (5.8% of order lines).
5. **Shipped Orders:** Included so that recent buyers are not incorrectly classified as inactive.
6. **Missing Order Dates:** The 12 rows without an order date are excluded from revenue and RFM calculations because assigning an estimated date could distort Recency.
7. **Maximum Valid Discount:** 90% was used as the validation limit; the highest valid discount in the dataset is 30%.
8. **Display File:** A separate display-only file uses Unknown labels and estimated values for charts. All KPIs and RFM calculations use the strict cleaned analysis file.


 
---

# 4️⃣ Exploratory Data Analysis

 Exploratory Data Analysis was performed to understand revenue performance, customer behaviour, product categories, geographical performance, seasonality, and customer concentration.

### Headline KPIs

Based on Delivered and Shipped orders.
 
| KPI | Value |
|---|---|
| Total Revenue | ₹1,54,82,638 |
| Total Orders | 7,290 |
| Active Customers | 1,915 |
| Average Order Value | ₹2,123.82 |
| Repeat Customer Rate | 67.47% |
 
### Revenue by Product Category
 
| Product Category | Revenue Share |
|---|---|
| Electronics | 40.5% |
| Home & Kitchen | 17.4% |
| Fashion | 16.8% |
| Sports & Fitness | 6.5% |
| Beauty & Personal Care | 6.4% |
| Groceries | 6.3% |
| Toys & Games | 3.6% |
| Books & Stationery | 2.4% |
 
> **Note:** Orders and customers across categories cannot be added together because a single order or customer can appear in multiple product categories.
 
### Top Cities by Revenue

| City | Revenue Share |
|---|---|
| Mumbai | 13.2% |
| Delhi | 11.8% |
| Bengaluru | 9.3% |
 
### Seasonality Analysis

Revenue peaks during **October and November**, corresponding to the festive season.

- October and November together contributed **26.6% of 2024 revenue.**
- The same two months contributed **29.5% of 2025 revenue.**
- If revenue were distributed evenly across the year, two months would account for approximately 16.7%.
- November 2025 recorded the highest monthly revenue at **₹12.33 lakh.**
- March 2025 recorded the lowest monthly revenue at **₹3.83 lakh.**
- The highest month generated approximately **3.2 times** the revenue of the lowest month.
 
### Year-over-Year Revenue

| Year | Revenue |
|---|---|
| 2024 | ₹77.37 lakh |
| 2025 | ₹77.46 lakh |

### Customer Revenue Concentration

A relatively small group of customers contributes a large share of total revenue.

| Customer Group | Customers | Revenue Share |
|---|---|---|
| Top 10% | 191 | 43.8% |
| Top 20% | 383 | 63.8% |

 Revenue is concentrated among top customers, although the distribution does not follow a textbook 80/20 pattern.
 
---
 
### One-Time Buyers

| Metric | Result |
|---|---|
| One-Time Buyers | 623 |
| Share of Customers | 32.5% |
| Share of Revenue | 7.2% |

A significant proportion of customers purchased only once, highlighting an opportunity to improve repeat purchasing and customer retention.

---

# 6️⃣ Customer Segmentation
 
Customers are classified into 10 segments based on their **Recency (R) and Frequency (F)** scores.

The segmentation follows a priority-based approach: **the first matching rule determines the customer's segment.** Therefore, the order of the rules is important.

### Segmentation Rules

| Priority | RFM Condition | Customer Segment |
|---|---|---|
| 1 | R ≥ 4 and F ≥ 4 | 👑 Champions |
| 2 | R = 1 and F ≥ 4 | 🚨 Cannot Lose Them |
| 3 | R ≤ 2 and F ≥ 3 | ⚠️ At Risk |
| 4 | R ≥ 3 and F ≥ 3 | 💎 Loyal Customers |
| 5 | R ≥ 4 and F = 1 | 🆕 Recent Customers |
| 6 | R ≥ 3 and F = 2 | 🌱 Potential Loyalists |
| 7 | R = 3 and F = 1 | ✨ Promising |
| 8 | R = 2 and F = 2 | 🔔 Customers Needing Attention |
| 9 | R = 1 and F = 1 | 🔻 Lost Customers |
| 10 | Everything else | 💤 Hibernating |
 
### Customer Segment Summary

The following table presents the number of customers, revenue contribution, average spending, purchase frequency, and average recency for each segment.
 
| Segment | Customers | % of Customers | Revenue (₹) | % of Revenue | Avg spend (₹) | Avg Orders | Avg Recency (Days) |
|---|---|---|---|---|---|---|---|
| 👑 Champions | 309 | 16.1 | 68,74,211 | 44.4 | 22,247 | 9.4 | 31 |
| 💎 Loyal Customers | 343 | 17.9 | 37,12,500 | 24.0 | 10,824 | 5.2 | 119 |
| ⚠️ At Risk | 284 | 14.8 | 25,02,157 | 16.2 | 8,810 | 4.5 | 438 |
| 🌱 Potential Loyalists | 202 | 10.5 | 7,42,407 | 4.8 | 3,675 | 2.0 | 63 |
| 💤 Hibernating | 294 | 15.4 | 6,52,764 | 4.2 | 2,220 | 1.4 | 446 |
| 🆕 Recent Customers | 180 | 9.4 | 3,94,464 | 2.5 | 2,192 | 1.0 | 44 |
| 🔻 Lost Customers | 140 | 7.3 | 2,48,704 | 1.6 | 1,777 | 1.0 | 599 |
| ✨ Promising | 115 | 6.0 | 1,95,149 | 1.3 | 1,697 | 1.0 | 140 |
| 🔔 Customers Needing Attention | 47 | 2.5 | 1,47,165 | 1.0 | 3,131 | 2.0 | 392 |
| 🚨 Cannot Lose Them | 1 | 0.1 | 13,116 | 0.1 | 13,116 | 5.0 | 480 |
 
> **Key Observation:**

The **Champions** segment contributes the largest share of revenue, generating **44.4% of total revenue** from just **16.1% of customers.**

The **At Risk** segment represents another important business concern, contributing **16.2% of revenue.** These customers have previously purchased frequently but have not purchased recently.

The **Cannot Lose Them** segment contains only one customer. This segment requires both a Recency score of 1 (approximately 14 or more months without purchasing) and a high Frequency score. Most valuable inactive customers in this dataset are classified under **At Risk** instead.

These results highlight the importance of protecting high-value customers and prioritising retention efforts.
 
---

# 7️⃣ SQL Business Analysis (PostgreSQL)
 
25 business questions were answered in five levels. The full query file with expected results is in [View SQL Queries](https://github.com/sutharshiv482-coder/CUSTOMER-SEGMENTATION-RFM/blob/main/desikart_sql_queries.sql).
 
| Level | Skills | Questions |
|---|---|---|
| 1. Basics | `SELECT`, `WHERE`, `GROUP BY`, `ORDER BY`, `COALESCE` | Orders per status, top cities, revenue by category, top customers, payment methods |
| 2. Logic and joins | `CASE WHEN`, `JOIN`, `LEFT JOIN`, `HAVING`, subqueries | Buyer types, what Champions buy, discount per segment, customers who never completed an order |
| 3. CTEs and dates | `WITH`, `TO_CHAR`, percentages | Top customers with segment, monthly revenue, revenue share by state |
| 4. Window functions | `LAG`, `ROW_NUMBER`, `RANK`, running `SUM() OVER` | Month-over-month growth, top 3 customers per segment, running total, days between orders, best category per city |
| 5. Business decisions | Combined techniques | Churn list, At Risk priority list, cancellation and return rates, cohort repeat rate, festive share, AOV by discount band |
 
**Data reconciliation:** every query uses the same valid-order rule (`Delivered` and `Shipped`, order date not null), and category, state and monthly totals were checked against the total revenue of ₹1,54,82,638.20. A join that multiplied rows was caught this way during development.
 
**Findings from SQL:**
 
- Customers who reorder do so after about **120 days** on average (1,292 customers with two or more orders).
- **585 customers** bought in 2024 but not in 2025, worth ₹21.4 lakh of 2024 revenue.
- Orders with **no discount average ₹2,302**; orders with a 30% discount average ₹1,755. Deeper discounts did not increase order value in this data.
- Champions receive an average discount of **11.6%**, about the same as other segments, so the best customers get no special treatment today.
- Revenue in October 2025 was about **2.5×** September 2025 (festive effect).
- **85 customers** only ever cancelled or returned their orders and have no valid order.
- Toys & Games has the highest return rate (**6.8%**); Beauty and Groceries are lowest (4.5% and 4.9%).
- Older registration cohorts repeat more (91.5% for 2023-Q4 registrations against about 28–34% for 2025). Part of this is only because older customers had more time to reorder.
 
---

# 8️⃣ Power BI Dashboard
 
A one-page interactive dashboard built with Power Query, DAX measures and a relationship between the RFM table and the sales table on `Customer_ID`.
 
![DesiKart Dashboard](https://github.com/sutharshiv482-coder/CUSTOMER-SEGMENTATION-RFM/blob/main/Dashboard_Image.png?raw=true)
 
| Area | Content |
|---|---|
| KPI cards | Revenue, customers, orders, average order value, repeat rate |
| Slicers | Year, RFM segment, product category |
| Trend | Monthly revenue line chart |
| Segmentation | Customers by segment, revenue share by segment |
| Product | Revenue by category |
| Action list | Top 5 Champions (retain) and top 5 At Risk customers (win back) ranked by spend |
| Takeaways | Three key findings |
 
**Data and measures:** the import file is `desikart_powerbi_ready.csv`, filtered to `Is_Valid_Order = 1` (Delivered or Shipped, with an order date). Measures use `DISTINCTCOUNT` for orders and customers because one order has several product lines.
 
**Validation:** with no slicers selected the cards show ₹1.55 Cr, 1,916 customers, 7,301 orders, ₹2,122 AOV and 67.5% repeat rate. With Year = 2025 and Segment = Champions the dashboard shows ₹42.87 lakh, 309 customers, 1,844 orders, ₹2,325 AOV and 98.7% repeat rate, which matches an independent calculation in Python.
 
**Design choices:** two colours (navy and orange, with orange reserved for the At Risk action list), finding-style chart titles and a footnote stating the valid-order rule and the RFM date.
 
---

# 📈 Key Business Insights
 
### 👑 1. Champions generate almost half of revenue
309 customers (16.1%) generate **44.4%** of revenue (₹68.7 lakh). Their average spend (₹22,247) is about **2.8×** the average customer. Losing one Champion costs far more than losing a one-time buyer.
 
### 💎 2. Champions and Loyal Customers drive the business
Together they are **34% of customers but 68.4% of revenue**. Protecting these two segments is the first retention priority.
 
### 📊 3. Revenue is concentrated, but not 80/20
The top 10% of customers produce 43.8% of revenue and the top 20% produce 63.8%. Marketing spend should favour high-value customers, but the long tail still matters.
 
### ⚠️ 4. Revenue at risk
At Risk customers (284, 14.8%) hold **₹25.0 lakh (16.2%)** of historical revenue and have not purchased for **438 days on average**. They were previously active buyers, which makes them the best win-back target.
 
### 💤 5. Inactive customers carry little revenue
Hibernating and Lost customers are 434 customers (22.7%) but only **5.8% of revenue**. They justify low-cost reactivation only, not heavy discounts.
 
### 🛒 6. One-time buyers are a large untapped group
623 customers (32.5%) bought once and produce 7.2% of revenue. Moving even a share of them to a second order is the cheapest growth lever.
 
### 🎆 7. Festive season drives sales
Oct–Nov account for 26.6% (2024) and 29.5% (2025) of annual revenue. Campaigns for Champions and At Risk customers should start before this window.
 
### 📉 8. Revenue is flat year over year
₹77.37 lakh in 2024 against ₹77.46 lakh in 2025 (+0.1%). Growth has to come from retention and repeat purchases, not only new customers.
 
### 🛍️ 9. Electronics dominates
Electronics produce 40.5% of revenue and are the top category in every city, while Books & Stationery produce only 2.4%.
 
### 🏷️ 10. Discounts do not lift order value
Orders without a discount are worth more than orders with deep discounts, and Champions get the same average discount as everyone else. Discounts should be targeted, not blanket.
 
---

# 💡 Business Recommendations
 
| Segment | Recommended Action | Goal |
|---|---|---|
| 👑 Champions | VIP programme, early access to festive sales, no blanket discounts | Retain, protect margin |
| 💎 Loyal Customers | Loyalty points, cross-sell from other categories | Move up to Champions |
| 🌱 Potential Loyalists | Recommendations, small bundle offers | Raise frequency |
| 🆕 Recent Customers | Onboarding emails, second-purchase incentive around day 120 | Convert to repeat buyers |
| ✨ Promising | Targeted category offers | Build habit |
| 🔔 Customers Needing Attention | Personalised reminders, relevant promotions | Prevent drift |
| ⚠️ At Risk | Time-limited win-back offers, prioritised by past spend | Reactivate |
| 🚨 Cannot Lose Them | Personal outreach, strongest retention offer | Recover high-value accounts |
| 💤 Hibernating | Low-cost win-back email, light discount | Cheap reactivation |
| 🔻 Lost | Minimal spend; one final reactivation attempt | Avoid wasted budget |
 
### 🎯 Additional Actions
 
- Allocate marketing budget by segment value instead of equally.
- Track repeat purchase rate and segment migration monthly.
- Run campaigns as A/B tests with a control group to measure real impact.
- Plan festive-season campaigns around Oct–Nov demand.
- Reduce dependence on Electronics by cross-selling Home & Kitchen and Fashion to Champions.
 
---

# 📈 Business Impact
 
**Illustrative estimate (assumption-based):** At Risk customers hold ₹25.0 lakh of historical revenue. If 10% of them are reactivated and repeat their historical spending over a comparable period, about **₹2.5 lakh** of revenue is recovered. The 585 customers who bought in 2024 but not in 2025 follow the same logic. Estimates should always show their assumptions.
 
---
 
# 🛠️ Technology Stack
 
| Tool | Purpose |
|---|---|
| **Python (Pandas, Matplotlib)** | Cleaning, EDA, RFM calculation, segmentation |
| **PostgreSQL** | 25 business queries with CTEs and window functions |
| **Power BI (Power Query, DAX)** | Interactive dashboard |
| **Excel** | First-pass data inspection |
| **Jupyter Notebook** | Analysis workflow |
| **Git & GitHub** | Version control and portfolio |
 
---

# 📂 Repository Structure
 
```text
Customer-Segmentation-RFM-Analysis/
│
├── data/
│   ├── raw/                  # desikart_transactions.csv (never edited)
│   ├── cleaned/              # desikart_transactions_cleaned.csv, rfm_customers.csv
│   └── powerbi/              # desikart_transactions_cleaned.csv
├── sql_data/                 # desikart_transactions_cleaned.csv, rfm_customers.csv (database imports)
├── scripts/
│   ├── Cleaning_customer_segmentation.py
│   └── desikart_sql_queries.py
├── sql/
│   └── desikart_sql_queries.sql
├── powerbi/                  # DesiKart customber Dashboard .pbix
├── images/                   # Dashboard_Image.png
└── README.md
```
 
---
 
# ▶️ How to Reproduce
 
```bash
git clone https://github.com/sutharshiv482-coder/Customer-Segmentation-RFM-Analysis.git
cd Customer-Segmentation-RFM-Analysis
pip install pandas numpy matplotlib
python scripts/clean_data.py       # raw -> cleaned/desikart_transactions_cleaned.csv
python scripts/rfm_analysis.py     # cleaned -> cleaned/rfm_customers.csv
```
 
**SQL:** run the `CREATE TABLE` statements at the top of `sql/desikart_sql_queries.sql`, import `sql_data/desikart_transactions.csv` into `customer_orders` and `sql_data/rfm_customers.csv` into `customer_rfm`, then run the validation query before the 25 questions.
 
**Power BI:** import `data/powerbi/desikart_transactions_cleaned.csv` and `sql_data/rfm_customers.csv`, filter `Is_Valid_Order = 1`, and relate the two tables on `Customer_ID`.
 
Never open and save the raw CSV in Excel, which can silently change date formats.
 
---

# ⚠️ Limitations
 
- Synthetic data: patterns reflect how the data was generated, not real customer behaviour.
- No cost or margin data, so **profit** and loss-making customers cannot be analysed, only revenue.
- Two years of data limits detection of long-term churn.
- RFM does not include product mix, discount sensitivity or marketing channel.
- Segment thresholds are quintile-based and relative to this customer base.
- The "Cannot Lose Them" segment is almost empty (1 customer) under these rules.
 
---
 
# 🚀 Future Improvements
 
- Add margin data to move from revenue-based to profit-based segmentation.
- Redefine "Cannot Lose Them" using the Monetary score (for example R ≤ 2, F ≥ 4, M ≥ 4).
- Predict churn with a simple model (logistic regression) using RFM features.
- Compute customer lifetime value (CLV).
- Measure campaign impact with A/B testing.
- Automate refresh with a scheduled pipeline.
 
---
 
# 🧠 Skills Demonstrated
 
- Customer Segmentation and RFM Analysis
- Data Cleaning and Data Quality Auditing
- Exploratory Data Analysis
- Python (Pandas)
- SQL (PostgreSQL): CTEs, window functions, joins
- Power BI (Power Query, data modelling, DAX)
- KPI Design and Dashboard Storytelling
- Business Problem Solving and Recommendations
- Documentation and Reproducible Workflow
 
---
 
# 👨‍💻 Author
 
**Shiv Suthar**
 
- GitHub: [sutharshiv482-coder](https://github.com/sutharshiv482-coder)
- LinkedIn: [Shiv Suthar | Linkedin](https://www.linkedin.com/in/shiv-suthar-06777a344/)
- Email: sutharshiv482@gmail.com
 
---
 
⭐ If you found this project useful, consider giving it a Star on GitHub!
