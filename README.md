
# Olist | E-Commerce Order, Delivery & Customer Performance Analysis

![MySQL](https://img.shields.io/badge/MySQL-Database-4479A1?logo=mysql&logoColor=white)
![Python](https://img.shields.io/badge/Python-Analytics-3776AB?logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-Data_Analysis-150458?logo=pandas&logoColor=white)
![Tableau](https://img.shields.io/badge/Tableau-Business_Intelligence-E97627?logo=tableau&logoColor=white)
![Status](https://img.shields.io/badge/Project-Completed-success)

An end-to-end business analytics project examining order operations, logistics performance, commercial trends, customer experience and purchasing behaviour across the Olist Brazilian e-commerce marketplace.

The project integrates relational database management, SQL-based business analysis, Python-driven customer segmentation and interactive business intelligence dashboards to translate historical transactional data into actionable business insights.

**[Explore the Interactive Tableau Dashboards](https://public.tableau.com/views/Olist_ECommerce_Performance/Dashboard1-ExecutivePerformance?:language=en-US&:display_count=n&:origin=viz_share_link)**

---

## 1. Executive Summary

E-commerce marketplaces must balance commercial growth, operational efficiency, delivery reliability and customer retention. Analysing these dimensions independently can obscure important relationships between fulfilment performance, customer satisfaction and purchasing behaviour.

This project evaluates 99,441 orders from the Olist marketplace using nine interconnected datasets covering transactions between 2016 and 2018.

The analysis identifies three major business priorities:

- Improving delivery reliability to protect customer satisfaction.
- Converting high-value one-time customers into repeat purchasers.
- Aligning seller performance and fulfilment capacity with geographic and seasonal demand.

### Key Performance Indicators

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Total order items | 112,650 |
| Unique customers | 96,096 |
| Total order value | R$15.84M |
| Average order value | R$160.58 |
| Delivered orders | 96,478 |
| Delivery success rate | 97.02% |
| On-time delivery rate | 93.23% |
| Average delivery duration | 12.50 days |
| Cancellation rate | 0.63% |
| Average customer review score | 4.09 / 5 |
| Repeat purchase rate | 3.00% |
| High-risk orders | 3,979 |
| High-risk order value | R$720,475 |

The results highlight a marketplace with strong overall fulfilment performance but substantial opportunities to improve delivery reliability and repeat purchasing.

---

## 2. Business Context and Objectives

Olist connects merchants with customers through an e-commerce marketplace involving multiple sellers, product categories, payment methods and geographic regions.

The analytical challenge is to consolidate fragmented transactional information into a reliable decision-support framework that addresses both operational and commercial performance.

### Business Questions

| Business Area | Analytical Question |
|---|---|
| Order Operations | How effectively are customer orders processed and fulfilled? |
| Logistics | How reliable are deliveries relative to estimated delivery dates? |
| Seller Performance | Which sellers handle the highest order volumes, and how does their performance vary? |
| Commercial Performance | Which product categories and payment methods contribute most to transaction value? |
| Geographic Demand | Where is customer demand concentrated? |
| Customer Experience | How is delivery performance associated with customer satisfaction? |
| Demand Planning | What monthly and weekday purchasing patterns are observable? |
| Customer Retention | Which customer segments present the strongest opportunities for re-engagement? |
| Operational Risk | Which orders combine delivery delays with poor customer feedback? |

---

## 3. Dataset Overview

**Source:** [Brazilian E-Commerce Public Dataset by Olist — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Period:** September 2016 – October 2018

**Currency:** Brazilian Real (BRL)

The project uses nine relational datasets.

| Dataset | Purpose |
|---|---|
| Customers | Customer identifiers and geographic information |
| Orders | Order status and lifecycle timestamps |
| Order Items | Product, seller, price and freight details |
| Order Payments | Payment methods, values and instalments |
| Order Reviews | Customer ratings and feedback |
| Products | Product attributes and categories |
| Sellers | Seller identifiers and locations |
| Geolocation | Postal code and geographic information |
| Category Translation | English product category descriptions |

The original datasets are available from the source link and are not duplicated in this repository.

See [Data Source and Setup Instructions](01_Raw_Data/README.md).

---

## 4. Tools and Technologies

| Technology | Application |
|---|---|
| MySQL | Relational database creation, data cleaning, integration and analytical queries |
| MySQL Workbench | SQL development, execution, validation and data export |
| Python | Customer-level behavioural analysis and RFM segmentation |
| Pandas | Data transformation, aggregation, scoring and validation |
| Tableau Public | Interactive dashboards, KPI monitoring and visual storytelling |
| Visual Studio Code | Python development and script management |
| GitHub | Project documentation, version control and portfolio publication |

### Technical Competencies Demonstrated

- Relational database design and SQL views
- Data quality assessment and validation
- Multi-table joins and aggregation
- Common Table Expressions (CTEs)
- SQL window functions and ranking
- Conditional aggregation and KPI calculation
- Database indexing and query optimisation
- Financial reconciliation
- Python-based customer segmentation
- Interactive dashboard development
- Business interpretation and decision support

---

## 5. Technical Architecture

```mermaid
flowchart TD
    A["Nine Olist Source Datasets"] --> B["MySQL Database"]
    B --> C["Data Quality Assessment"]
    C --> D["Data Cleaning and Standardisation"]
    D --> E["SQL Integration and Optimisation"]
    E --> F["Order-Level Analytical View"]
    E --> G["Item-Level Analytical View"]
    F --> H["SQL Business Analysis"]
    G --> H
    H --> I["Executive KPI Summary"]
    F --> J["Python RFM Segmentation"]
    J --> K["Customer-Level RFM Dataset"]
    J --> L["Segment-Level Summary"]
    F --> M["Tableau Executive Dashboard"]
    G --> M
    I -. Validation .-> M
    K --> N["Tableau RFM Dashboard"]
    L -. Validation .-> N
    M --> O["Business Insights and Recommendations"]
    N --> O
```

The architecture separates transactional data preparation, business analysis and customer segmentation while maintaining consistent analytical definitions across the workflow.

---

## 6. Data Preparation and Quality Assurance

### Database Setup

The nine source datasets were imported into a MySQL database named `olist_ecommerce`.

The original relational structure was retained, with SQL views used to support cleaning, integration and downstream analysis.

### Data Quality Assessment

Validation procedures addressed:

- Missing and duplicate identifiers.
- Referential integrity between related tables.
- Missing product category translations.
- Inconsistent or invalid delivery timestamps.
- Missing payment, item and review records.
- Geographic lookup duplication.
- Financial consistency between source and integrated datasets.

Across the recorded validation checks, 720,496 records were assessed, with 33 records flagged for investigation.

This figure represents the scope of the recorded quality checks rather than the total number of records across all source tables.

### Analytical Data Integration

Two analytical views were developed at different levels of granularity.

| Analytical View | Grain | Records |
|---|---|---:|
| `vw_order_analysis` | One row per order | 99,441 |
| `vw_order_item_analysis` | One row per order item | 112,650 |

Order items, payments and reviews were aggregated before integration into the order-level view.

This prevented the multiplication of transactional values caused by joining multiple one-to-many relationships directly.

The item-level view retained individual product and seller details for category analysis and seller benchmarking.

### Validation Outcomes

| Validation Check | Result |
|---|---|
| Original order count preserved | Passed |
| Duplicate order identifiers in integrated order view | 0 |
| Original item count preserved | Passed |
| Duplicate order-item combinations | 0 |
| Missing customer links in item-level view | 0 |
| Missing seller links in item-level view | 0 |
| Missing category links in item-level view | 0 |
| Product and freight value reconciliation | Passed |

Missing transactional information was retained where appropriate rather than removing entire orders and introducing unnecessary analytical bias.

### Database Optimisation

Database indexes were introduced to improve query performance across frequently joined and filtered fields.

Following optimisation, a previously slow item-level validation query completed in approximately 1.43 seconds in the project environment.

This is an observed development-environment result rather than a controlled performance benchmark.

---

## 7. SQL Business Analysis

The SQL analytical layer covers 15 business analysis tasks organised into six functional areas.

| Analysis Area | Scope |
|---|---|
| Order Operations and Delivery | Order health, lifecycle status, delivery duration and delays |
| Seller and Geographic Performance | Seller benchmarking and state/city demand distribution |
| Commercial Performance | Category performance, transaction value and payment behaviour |
| Customer Experience | Review distribution, delivery-related satisfaction and high-risk orders |
| Demand Trends and Retention | Monthly trends, weekday patterns and repeat purchasing |
| Executive Performance Summary | Consolidated business KPIs |

The SQL scripts use CTEs, joins, conditional aggregation, window functions, ranking and date calculations to translate transactional records into business metrics.

The consolidated executive summary contains 26 KPI fields and supports dashboard validation.

**[Explore the SQL Scripts](02_SQL/)**

**[View the Executive KPI Summary](03_Cleaned_Data/executive_kpi_summary.csv)**

---

## 8. Key Business Findings

### 8.1 Order Fulfilment and Delivery Reliability

Of the 99,441 orders analysed, 96,478 were successfully delivered, representing a delivery success rate of 97.02%.

However, 6,534 eligible delivered orders arrived after their estimated delivery dates.

| Delivery Metric | Result |
|---|---:|
| Eligible delivered orders | 96,470 |
| On-time deliveries | 89,936 |
| Late deliveries | 6,534 |
| On-time delivery rate | 93.23% |
| Late delivery rate | 6.77% |
| Average delivery duration | 12.50 days |
| Average delay among late orders | 10.62 days |

**Business implication:** A high delivery completion rate does not necessarily indicate reliable fulfilment. Monitoring delivery punctuality alongside completion rates provides a more meaningful operational performance assessment.

### 8.2 Delivery Performance and Customer Satisfaction

Customer ratings differ substantially between on-time and late deliveries.

| Delivery Performance | Average Review Score | Low-Rating Rate |
|---|---:|---:|
| On time | 4.29 / 5 | 9.23% |
| Late | 2.27 / 5 | 62.36% |

Late reviewed orders were approximately 6.76 times as likely to receive a low rating as on-time reviewed orders.

The analysis also identified 3,979 high-risk orders combining late delivery with an average review score of 2 or below.

These orders represented approximately R$720,475 in associated order value.

**Business implication:** Delivery reliability is strongly associated with customer experience. Proactive exception management and service recovery should be prioritised for delayed orders.

The associated order value represents operational exposure, not confirmed financial loss.

### 8.3 Geographic Demand Concentration

São Paulo was the largest customer market, accounting for 41,746 orders, or approximately 41.98% of total demand.

Rio de Janeiro and Minas Gerais were the next largest customer states by order volume.

**Business implication:** Geographic demand concentration provides a basis for evaluating regional fulfilment capacity, seller coverage and distribution priorities.

Regional demand should be considered alongside delivery costs and service performance before making network investment decisions.

### 8.4 Commercial and Product Performance

The marketplace generated approximately R$15.84 million in recorded order value, comprising:

| Component | Value |
|---|---:|
| Product value | R$13.59M |
| Freight value | R$2.25M |
| Total order value | R$15.84M |

Health and Beauty was the leading product category by product value, contributing approximately R$1.26 million.

Bed Bath Table recorded the highest number of distinct orders among product categories.

Credit cards accounted for approximately 73.92% of payment records and 78.34% of recorded payment value.

**Business implication:** Product categories should be assessed using both demand volume and commercial contribution. High-volume categories are not necessarily the highest-value categories.

### 8.5 Demand Trends

Monthly order volumes increased substantially throughout 2017, reaching a peak of 7,544 orders in November 2017.

Weekdays accounted for approximately 77.02% of recorded orders, with Monday representing the busiest purchasing day.

**Business implication:** Historical demand patterns can support capacity planning, seller coordination and operational resource allocation.

These patterns are descriptive observations and do not constitute a demand forecasting model.

### 8.6 Customer Retention

Among 93,358 customers with delivered purchases, only 2,801 placed more than one delivered order.

This resulted in a repeat purchase rate of 3.00%.

**Business implication:** The observed customer base is dominated by one-time purchasers, creating an opportunity to test second-purchase incentives and targeted re-engagement strategies.

---

## 9. Advanced Analytics — RFM Customer Segmentation

RFM analysis was implemented in Python to identify meaningful customer groups based on historical purchasing behaviour.

### RFM Framework

| Dimension | Definition | Interpretation |
|---|---|---|
| Recency | Days since the most recent delivered purchase | Lower values indicate more recent activity |
| Frequency | Number of distinct delivered orders | Higher values indicate more frequent purchasing |
| Monetary | Cumulative delivered order value, including freight | Higher values indicate greater historical spending |

### Analytical Methodology

The Python workflow:

1. Loads the integrated order-level dataset.
2. Validates the required analytical fields.
3. Filters the data to delivered purchases.
4. Aggregates transactions using `customer_unique_id`.
5. Calculates recency, frequency and monetary metrics.
6. Applies RFM scoring with consideration for frequency ties.
7. Assigns customers to seven behavioural segments.
8. Validates customer counts and monetary totals.
9. Exports customer-level and segment-level datasets.

**Historical reference date:** 30 August 2018.

Using a historical reference date ensures that recency calculations remain relevant to the dataset's observation period.

### RFM Results

| Metric | Result |
|---|---:|
| Customers segmented | 93,358 |
| Delivered orders | 96,478 |
| Total monetary value | R$15.42M |
| Customer segments | 7 |
| Repeat purchase rate | 3.00% |

### Customer Segment Distribution

| Customer Segment | Customers | Customer Share | Monetary Contribution |
|---|---:|---:|---:|
| High-Value One-Time Customers | 35,104 | 37.6% | R$10.53M |
| Inactive One-Time Customers | 22,426 | 24.0% | R$1.63M |
| Recent One-Time Customers | 21,836 | 23.4% | R$1.59M |
| Other One-Time Customers | 11,191 | 12.0% | R$0.81M |
| Champions | 995 | 1.1% | R$0.37M |
| At-Risk Repeat Customers | 982 | 1.1% | R$0.29M |
| Active Repeat Customers | 824 | 0.9% | R$0.21M |

*Values and percentages are rounded.*

### Strategic Customer Insights

High-value one-time customers account for 37.6% of the segmented customer base but contribute 68.3% of total delivered order value.

This segment represents a particularly important opportunity for testing second-purchase conversion strategies.

Champions have the highest average historical customer value at approximately R$371.56.

At-risk repeat customers have an average historical value of approximately R$292.41 and an average recency of 383.5 days, making them a relevant group for targeted reactivation.

### Segment-Based Engagement Strategies

| Customer Segment | Recommended Strategy |
|---|---|
| Champions | Loyalty recognition and personalised offers |
| Active Repeat Customers | Cross-selling and repeat-purchase incentives |
| At-Risk Repeat Customers | Targeted win-back campaigns |
| High-Value One-Time Customers | Personalised second-purchase incentives |
| Recent One-Time Customers | Post-purchase engagement and onboarding |
| Other One-Time Customers | Relevant product recommendations |
| Inactive One-Time Customers | Selective, cost-conscious reactivation |

These strategies are recommendations derived from historical behaviour and have not been experimentally validated.

**[Explore the Python RFM Analysis](04_Python_RFM/)**

---

## 10. Interactive Tableau Dashboards

Two complementary dashboards were developed to support executive decision-making and customer-level behavioural analysis.

### Dashboard 1 — Executive E-Commerce Performance

![Executive E-Commerce Performance Dashboard](05_Tableau/01_Executive_Performance_Dashboard.png)

The executive dashboard provides an integrated view of:

- Commercial and operational KPIs.
- Monthly order trends.
- Delivery reliability.
- Order status distribution.
- Geographic customer demand.
- Product category performance.
- Seller benchmarking.
- Customer review distribution.
- Customer satisfaction by delivery performance.

Interactive filters support exploration by purchase date, customer state, order status and product category.

Order status and product category filters apply to selected metrics and charts, reflecting their analytical scope.

### Dashboard 2 — RFM Customer Segmentation

![RFM Customer Segmentation Dashboard](05_Tableau/02_RFM_Customer_Segmentation_Dashboard.png)

The customer segmentation dashboard provides:

- Customer and monetary KPIs.
- Customer distribution by segment.
- Monetary contribution by segment.
- Average customer value.
- Average recency.
- RFM segment profiles.
- Repeat versus one-time purchasing behaviour.

Interactive filters enable exploration by customer segment and customer type.

### Explore the Dashboards

**[Open the Interactive Tableau Public Workbook](https://public.tableau.com/views/Olist_ECommerce_Performance/Dashboard1-ExecutivePerformance?:language=en-US&:display_count=n&:origin=viz_share_link)**

Both dashboards are available within the published workbook.

**[Download or Explore the Packaged Tableau Workbook](05_Tableau/)**

---

## 11. Business Recommendations

| Priority | Recommended Action | Suggested Success Measure |
|---|---|---|
| Delivery Reliability | Monitor dispatch delays, delivery exceptions and seller service performance | On-time delivery rate |
| Customer Experience | Introduce proactive delay notifications and targeted service recovery | Low-rating rate |
| Customer Retention | Test second-purchase incentives for high-value one-time customers | Repeat purchase conversion |
| Customer Reactivation | Target valuable but inactive repeat customers with win-back campaigns | Reactivation rate |
| Geographic Fulfilment | Evaluate capacity and service coverage in high-demand regions | Regional delivery performance |
| Demand Planning | Align operational resources with historical monthly and weekday demand patterns | Fulfilment performance during peak periods |
| Seller Management | Develop seller scorecards combining volume, delivery reliability and customer ratings | Seller-level service performance |

The recommendations prioritise operational reliability and customer retention while recognising the need for cost-benefit assessment and controlled testing before implementation.

---

## 12. Repository Structure

```text
olist-ecommerce-performance-analysis/
│
├── 01_Raw_Data/
│   └── README.md
│
├── 02_SQL/
│   └── Database setup, cleaning, integration,
│       optimisation and business analysis scripts
│
├── 03_Cleaned_Data/
│   ├── executive_kpi_summary.csv
│   ├── olist_order_analysis.csv.zip
│   └── olist_order_item_analysis.csv.zip
│
├── 04_Python_RFM/
│   ├── 13_rfm_customer_segmentation.py
│   ├── olist_customer_rfm.csv
│   ├── olist_rfm_segment_summary.csv
│   └── requirements.txt
│
├── 05_Tableau/
│   ├── Olist_ECommerce_Performance.twbx
│   ├── 01_Executive_Performance_Dashboard.png
│   └── 02_RFM_Customer_Segmentation_Dashboard.png
│
├── .gitignore
└── README.md
```

The repository includes analytical scripts, processed datasets, customer segmentation outputs and dashboard deliverables.

Large original datasets and redundant database backups are excluded to maintain a manageable repository size.

---

## 13. Reproducing the Project

### Prerequisites

- MySQL 8.0 or a compatible version.
- MySQL Workbench or MySQL command-line client.
- Python 3.
- Python dependencies listed in `requirements.txt`.
- Tableau Desktop or Tableau Public for local workbook exploration.

### Step 1 — Obtain the Repository

```bash
git clone https://github.com/vishnungirish/olist-ecommerce-performance-analysis.git

cd olist-ecommerce-performance-analysis
```

Alternatively, download the repository as a ZIP file through GitHub.

### Step 2 — Obtain the Source Data

Download the nine original CSV files from the Olist Kaggle dataset.

Extract them into the `01_Raw_Data` directory.

### Step 3 — Execute the SQL Workflow

Review the scripts in `02_SQL`.

Execute the environment checks, database setup, data import, quality validation, cleaning, integration and optimisation scripts before running the business analysis queries.

Enable `LOCAL INFILE` on the MySQL client and server where required.

The import script uses repository-relative file paths. When using MySQL Workbench, adjust these paths to match the local environment if necessary.

Run the analytical scripts numbered 06–11 after completing database preparation.

Use script 12 to reproduce the analytical data exports.

### Step 4 — Prepare the Integrated Datasets

Extract the two ZIP archives in `03_Cleaned_Data`.

The order-level CSV must be available at:

```text
03_Cleaned_Data/olist_order_analysis.csv
```

The included integrated datasets allow the Python analysis to be reproduced without rebuilding the MySQL database.

### Step 5 — Run the Python RFM Analysis

Install the required dependencies:

```bash
python3 -m pip install -r 04_Python_RFM/requirements.txt
```

Run the segmentation script from the repository root:

```bash
python3 04_Python_RFM/13_rfm_customer_segmentation.py
```

The customer-level and segment-level RFM outputs are generated in the Python analysis directory.

### Step 6 — Explore the Tableau Dashboards

Open the packaged Tableau workbook in `05_Tableau` or access the published interactive dashboards through Tableau Public.

The included dashboard images provide a static preview without requiring Tableau installation.

---

## 14. Analytical Definitions and Limitations

- **Historical scope:** The dataset represents historical transactions from 2016–2018. Results should not be interpreted as current Olist performance.
- **Financial measures:** Order value includes product and freight values. It does not represent net revenue, profit or marketplace commission.
- **Average order value:** Calculated using orders with recorded order values.
- **Delivery metrics:** Delivery success uses all orders, whereas on-time delivery metrics use eligible delivered orders with valid timestamps. Eight delivered orders were excluded from timing metrics.
- **Customer scope:** Executive customer metrics include all recorded unique customers, while RFM analysis uses customers with delivered purchases only.
- **Review aggregation:** Review distributions and order-level average review scores can differ because of aggregation grain and denominator definitions.
- **Customer retention:** Repeat purchase rate measures observed repeat purchasing within the dataset, not cohort retention, churn probability or customer lifetime value.
- **RFM methodology:** Customer segments are rule-based behavioural classifications rather than predictive machine learning outputs.
- **Risk classification:** High-risk orders are defined using late delivery and an average review score of 2 or below. Associated order value is exposure rather than confirmed loss.
- **Demand trends:** The main monthly trend visual focuses on January 2017–August 2018 because the boundary months contain sparse observations.
- **Causality:** Observed relationships between delivery performance and customer satisfaction do not independently establish causation.
- **Implementation:** Recommended business interventions have not been deployed or experimentally tested.

---

## 15. How to Explore This Project

For a quick business-focused review:

1. Start with the executive summary and key business findings.
2. Explore the two interactive Tableau dashboards.
3. Review the business recommendations and analytical limitations.

For a technical review:

1. Examine the SQL data preparation and integration scripts.
2. Review the analytical views and executive KPI calculations.
3. Explore the Python RFM methodology and validation workflow.
4. Inspect the processed datasets and packaged Tableau workbook.

---

## 16. Conclusion

This project demonstrates how relational data management, business analytics, customer segmentation and interactive visualisation can be combined into an integrated decision-support workflow.

The findings show that strong order fulfilment performance alone does not guarantee reliable delivery or sustained customer engagement.

Delivery punctuality is strongly associated with customer satisfaction, while the concentration of historical spending among high-value one-time customers highlights an important opportunity for retention-focused strategies.

By connecting operational, commercial and customer analytics, the project demonstrates how transactional data can support more informed decisions across e-commerce operations, logistics, customer experience and business strategy.

---

## Author

**Vishnu Narayanan Girishbabu**

MSc International Logistics and Supply Chain Management  
Business Analytics | Data Analytics | Supply Chain & Operations

[LinkedIn](https://www.linkedin.com/in/vishnu-narayanan-girishbabu-755905194/) | [GitHub Portfolio](https://github.com/vishnungirish)

---

## Acknowledgements

This project was developed as part of the HCL GUVI Business Analytics programme and subsequently adapted into a professional analytics portfolio project.

The original dataset is credited to Olist and its respective contributors.

[Original Dataset — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

Source data and derived datasets remain subject to the original dataset's applicable licence conditions. This repository does not claim ownership of the original dataset.
