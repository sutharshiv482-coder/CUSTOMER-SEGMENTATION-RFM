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
 
The business requirement was translated into analytical questions, stakeholders and expected outcomes.
 
| Stakeholder | Business Requirement |
|---|---|
| CMO | Identify which customers to target and which campaigns to use |
| CRM / Retention team | Identify which customers should be contacted first |
| Category Heads | Understand which product categories attract repeat buyers |
| CEO / CFO | Understand revenue concentration and customer retention impact |
 
---
