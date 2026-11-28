# 🇮🇳 Bharat PriceLens
### Agricultural Commodity Price Analysis | Excel • Python • SQL Server • Power BI

> **From raw mandi data to understanding agricultural price movements across India.**

## 🌱 About the Project

Agricultural prices change across markets, regions and seasons. The same commodity can have different prices in different markets, and its price can fluctuate significantly over time.

I wanted to take my interest in data analytics beyond conventional practice datasets and apply it to a real-world subject that has an everyday connection.

That is how **Bharat PriceLens** came into existence.

Bharat PriceLens is an end-to-end data analytics project that explores wholesale market price movements of three essential agricultural commodities:

- 🍅 Tomato
- 🧅 Onion
- 🥔 Potato

The project brings together data from six Indian states to understand how prices vary across markets and over time.

Rather than simply displaying numbers in dashboards, the objective is to explore patterns, identify unusual price movements, compare regional differences and turn raw market data into meaningful insights.

## 🎯 Project Objectives

- Understand how agricultural commodity prices change over time.
- Compare prices across states, districts and mandis.
- Identify seasonal price patterns and fluctuations.
- Measure price volatility across commodities and markets.
- Detect unusual price observations using statistical techniques.
- Examine missing reporting periods and data quality issues.
- Present findings through interactive Power BI dashboards.

## 📊 Dataset Overview

The project uses publicly available daily agricultural wholesale market price data from the Government of India's Open Government Data (OGD) Platform.

**Dataset:** [Current Daily Price of Various Commodities from Various Markets (Mandi)](https://data.gov.in/resource/current-daily-price-various-commodities-various-markets-mandi)

The dataset is generated through the AGMARKNET portal and provides daily wholesale minimum, maximum and modal prices.

### Dataset Scope

| Attribute | Details |
|---|---|
| Commodities | Tomato, Onion, Potato |
| States | 6 |
| Source CSV files | 18 |
| Time period | January 2024 – latest collected records in 2026 |
| Data granularity | Daily, mandi-level |
| Final dataset columns | 11 |

### States Covered

1. Andhra Pradesh
2. Gujarat
3. Karnataka
4. Maharashtra
5. Tamil Nadu
6. Telangana

### Dataset Columns

| Column | Description |
|---|---|
| Arrival_Date | Date of market price observation |
| Commodity | Agricultural commodity |
| Commodity_Code | Commodity identification code |
| District | District name |
| Grade | Commodity grade |
| Market | Mandi / market name |
| Max_Price | Maximum wholesale price |
| Min_Price | Minimum wholesale price |
| Modal_Price | Modal wholesale price |
| State | State name |
| Variety | Commodity variety |

## ⚙️ End-to-End Project Workflow

The project follows four major stages, moving from raw data consolidation to interactive visualisation.

### 1. Excel – Dataset Consolidation

**Objective: Organise multiple source datasets into a unified structure.**

- Collected 18 CSV files covering three commodities across six states.
- Consolidated commodity-wise and state-wise datasets.
- Inspected column structures and consistency.
- Prepared consolidated datasets for Python processing.

### 2. Python – Data Cleaning

**Objective: Improve data quality and prepare reliable datasets for analysis.**

Using Python and Pandas:

- Inspected dataset structures and data types.
- Handled missing and inconsistent values.
- Checked duplicate records.
- Standardised date, text and categorical fields.
- Validated price-related columns.
- Performed exploratory data analysis.
- Identified unusual price observations and reporting gaps.

### 3. SQL Server – Data Analysis

**Objective: Explore agricultural price behaviour using structured queries.**

Performed analytical queries to investigate:

- Commodity-wise price comparisons.
- State, district and market-level price differences.
- Monthly and yearly price trends.
- Month-over-month and year-over-year changes.
- Price volatility using Coefficient of Variation (CV).
- Outlier detection using the Interquartile Range (IQR) method.
- Missing reporting periods and data completeness.

### 4. Power BI – Interactive Visualisation

**Objective: Convert analytical findings into meaningful visual insights.**

Developed interactive dashboards to explore:

- Overall agricultural price trends.
- Commodity-wise performance.
- Regional price variations.
- Market-level comparisons.
- Seasonal movements.
- Price volatility and unusual observations.

## 🔍 Key Analytical Areas

| Analysis | Purpose |
|---|---|
| Price Trend Analysis | Understand how prices move over time |
| Regional Comparison | Compare prices across states and markets |
| Seasonal Analysis | Explore recurring monthly price patterns |
| Price Volatility | Measure fluctuations using CV |
| Outlier Detection | Identify unusual observations using IQR |
| Data Completeness | Examine missing reporting periods |

## 🛠️ Tools & Technologies

| Tool | Usage |
|---|---|
| Microsoft Excel | Dataset consolidation |
| Python | Data cleaning and exploratory analysis |
| Pandas | Data manipulation and preparation |
| Jupyter Notebook | Python analysis and documentation |
| SQL Server | Structured querying and analytical calculations |
| Power BI | Interactive dashboards and visualisations |

## 📁 Repository Structure

```text
Bharat-PriceLens/
│
├── Data/
│   ├── Raw/
│   └── Processed/
│
├── Excel/
│   └── Dataset_Consolidation/
│
├── Python/
│   ├── Data_Cleaning.ipynb
│   └── Exploratory_Data_Analysis.ipynb
│
├── SQL/
│   ├── Analysis_Queries.sql
│   └── SQL_Analysis_Notes.md
│
├── PowerBI/
│   ├── Bharat_PriceLens.pbix
│   └── Dashboard_Screenshots/
│
└── README.md
```

## 📈 Project Deliverables

- Consolidated agricultural commodity datasets.
- Python notebooks documenting data cleaning and exploratory analysis.
- SQL queries with analytical questions and findings.
- Power BI dashboards for interactive price exploration.
- End-to-end documentation of the analytics workflow.

## 💡 What This Project Demonstrates

This project helped me apply different data analytics tools together rather than treating them as separate skills.

It demonstrates my ability to:

- Work with multiple real-world datasets.
- Consolidate and prepare data for analysis.
- Identify and address data quality issues.
- Write SQL queries to answer analytical questions.
- Apply statistical methods to understand price behaviour.
- Translate analytical findings into interactive dashboards.

More importantly, it reinforced an important part of data analytics for me: **good analysis starts with understanding the data, not just creating visualisations.**

## ⚠️ Scope & Limitations

- This project focuses on wholesale mandi prices, not retail consumer prices.
- The analysis covers only Tomato, Onion and Potato across the six selected states.
- Price movements are descriptive and historical; they do not establish the causes of price changes.
- The project does not provide demand, supply, consumption or production analysis.
- Historical trends should not be interpreted as guaranteed future price predictions.
- Results depend on the completeness and accuracy of the published market data.

## 📚 Data Source & Acknowledgement

Data provided through:

**Government of India – Open Government Data Platform**

[Current Daily Price of Various Commodities from Various Markets (Mandi)](https://data.gov.in/resource/current-daily-price-various-commodities-various-markets-mandi)

The original data is associated with the Ministry of Agriculture and Farmers Welfare, Directorate of Marketing and Inspection.

This project is an independent educational analytics project.

## 👩‍💻 About Me

**Sandhya Dugginaboina**

Aspiring Data Analyst interested in transforming raw data into meaningful business insights.

I enjoy exploring datasets, solving data quality problems, understanding patterns and presenting findings through data visualisation.

**Tools:** Excel | Python | SQL | Power BI


