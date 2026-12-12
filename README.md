# 🛒 Customer Segmentation & RFM Analysis — DesiKart
### Indian E-Commerce Analytics Project

An end-to-end customer analytics project using **Python, SQL, Excel, and Power BI** to identify DesiKart's most valuable customers, detect customers who are drifting away, and recommend targeted marketing and customer retention strategies.

> ⚠️ **Dataset Disclaimer:** DesiKart is a fictional company, and the dataset is synthetic, generated for learning and portfolio purposes. It is designed to represent realistic Indian e-commerce data, including data-quality problems. All findings describe this dataset, not a real business.

---

## 📊 Project Overview

DesiKart is a Bengaluru-based online marketplace selling electronics, fashion, home & kitchen, beauty, groceries, books, sports, and toys across 22 Indian cities.

The company's revenue growth is slowing while advertising costs are increasing. Currently, all customers receive similar discounts and marketing emails, regardless of their purchasing behaviour.

This project uses **RFM (Recency, Frequency, Monetary) Analysis** to group customers into 10 behaviour-based segments:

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

**Tools and Responsibilities:**

- **Python (Pandas):** Data cleaning, exploratory data analysis (EDA), RFM calculation, and customer segmentation.
- **SQL:** Business analysis and answering company-level business questions.
- **Excel:** Pivot-based analysis and reporting.
- **Power BI:** Interactive four-page dashboard presenting analytical results.

---

## 🎯 Business Objective

- Identify the most valuable customers and quantify their revenue contribution.
- Understand customer purchasing frequency and behaviour.
- Identify customers who have stopped purchasing.
- Identify customers at risk of leaving, especially high-spending customers.
- Determine which customers should receive special offers and which should not.
- Analyse revenue contribution by customer segment.
- Support targeted marketing and customer retention strategies instead of one-size-fits-all campaigns.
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
5. Which segments generate the most revenue, and what percentage of customers do they represent?
6. Which customers should receive special offers?
7. How much revenue is associated with at-risk and lost customers?
8. What percentage of customers purchase only once, and what does this mean for the business?
9. How do sales vary by month, product category, and city?
10. How can customer retention and customer lifetime value be improved?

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
5. RFM Calculation
          ↓
6. Customer Segmentation
          ↓
7. SQL Business Analysis
          ↓
8. Excel Reporting
          ↓
9. Power BI Dashboard
          ↓
10. Insights & Recommendations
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
