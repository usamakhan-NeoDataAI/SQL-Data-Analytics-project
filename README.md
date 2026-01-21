# SQL-Data-Analytics-project

# 🍔 Swiggy Sales Data Analysis – End-to-End SQL Analytics Project

## 📌 Project Overview

This project is a complete end-to-end Data Analytics case study built on Swiggy food delivery data.  
The goal of the project is to transform raw transactional data into a clean, analytical-ready data warehouse using SQL, and then generate business insights and KPIs through structured analysis.

The project simulates a real-world analytics workflow followed by data analysts in professional environments:

**Raw Data → Data Cleaning → Data Validation → Dimensional Modelling → KPI Development → Business Insights**

---

## 🎯 Business Objective

The business wants to understand:

- How Swiggy is performing across cities, states, restaurants, and cuisines  
- Which dishes and categories generate the most revenue  
- How customer spending and ratings behave over time  
- Key trends and patterns to support decision-making  

---

## 🗂 Dataset Description

**Source Table:** `swiggy_data`  

This table contains food delivery transactions with the following fields:

- State  
- City  
- Order_Date  
- Restaurant_Name  
- Location  
- Category  
- Dish_Name  
- Price_INR  
- Rating  
- Rating_Count  

Each row represents **one food order transaction**.

---

## 🔧 Phase 1 – Data Cleaning & Validation

Before any analysis, data quality is ensured using SQL.

### 1. Null Value Checks

Identify missing values in all business-critical columns:

- State, City, Order_Date  
- Restaurant_Name, Location  
- Category, Dish_Name  
- Price_INR, Rating, Rating_Count  

### 2. Blank / Empty String Checks

Detect empty strings that may not be caught by NULL checks.

### 3. Duplicate Detection

Find duplicate records by grouping on:

- State, City, Order_Date  
- Restaurant_Name, Location  
- Category, Dish_Name  
- Price_INR, Rating, Rating_Count  

### 4. Duplicate Removal

Use a **CTE with `ROW_NUMBER()`** to delete duplicates while keeping one clean record.

This step ensures:

- No double-counting  
- Reliable KPIs  
- Accurate reporting  

---

## 🏗 Phase 2 – Dimensional Modelling (Star Schema)

To make the data analytics-friendly, the dataset is redesigned using a **Star Schema**.

### Why Star Schema?

Star schema:

- Improves query performance  
- Makes analysis simpler  
- Reduces data redundancy  
- Works perfectly with BI tools  

This is the industry standard design used in real data warehouses.

---

## ⭐ Star Schema Design

### Dimension Tables

| Table Name        | Description |
|------------------|-------------|
| dim_date         | Year, Month, Quarter, Week |
| dim_location     | State, City, Location |
| dim_restaurant   | Restaurant_Name |
| dim_category     | Cuisine / Food Category |
| dim_dish         | Dish_Name |

### Fact Table

| Table Name            | Measures |
|----------------------|----------|
| fact_swiggy_orders   | Price_INR, Rating, Rating_Count + Foreign Keys |

All dimensions contain **distinct values**, and the fact table stores **clean transactional data**.

---

## 📊 Phase 3 – KPI Development

After modelling, key business KPIs are calculated.

### Core KPIs

- Total Orders  
- Total Revenue (INR)  
- Average Dish Price  
- Average Rating  

These KPIs answer:

> **“How is the business performing overall?”**

---

## 📈 Phase 4 – Business Analysis

This phase delivers real business insights.

### 1. Date-Based Analysis

- Monthly order trends  
- Quarterly growth  
- Year-wise performance  
- Day-of-week patterns  

### 2. Location-Based Analysis

- Top 10 cities by orders  
- Revenue by state  
- City-level demand patterns  

### 3. Food Performance

- Top 10 restaurants  
- Most ordered dishes  
- Best performing cuisines  
- Category-wise ratings  

### 4. Customer Spending Analysis

Customer spend buckets:

- Under 100  
- 100–199  
- 200–299  
- 300–499  
- 500+  

Shows how customers distribute their spending.

### 5. Ratings Analysis

- Distribution of ratings (1–5)  
- Identifies customer satisfaction trends  

---

## 🛠 Tools & Technologies

- SQL Server / MySQL / PostgreSQL  
- SQL (CTEs, Window Functions, Aggregations)  
- Dimensional Modelling  
- Analytical Thinking  

---

## 🧠 Skills Demonstrated

This project showcases:

- Real-world SQL problem solving  
- Data Cleaning & Validation  
- Data Warehousing Concepts  
- Star Schema Design  
- Business KPI Development  
- Analytical Storytelling  
- Portfolio-level project structure  

---

## 🚀 Why This Project Is Strong for Portfolio

This is not just random SQL queries.

This project shows that you can:

- Think like a **Data Analyst**  
- Design systems like a **Data Engineer**  
- Deliver insights like a **Business Analyst**  

It reflects how analytics is done in:

- E-commerce  
- Food tech  
- Fintech  
- Retail  
