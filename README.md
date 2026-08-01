# Clothing E-Commerce Analytics

A comprehensive data model and Power BI dashboard for monitoring and analyzing the end-to-end performance of a clothing e-commerce platform. Order, inventory, web event, and product data are extracted from a relational database and visualized in a 3-page interactive dashboard.

📊 [**View the live dashboard**](https://app.powerbi.com/view?r=eyJrIjoiNTA4YjQ3N2EtNGVhNS00NWRjLTlmZjYtZTVmOGRlZmM2YjE4IiwidCI6IjIyMzk4NzFkLTBmNmItNDQ4NS04ZjIzLTM1NmE0MzJlYzNmYiJ9)

---

## Overview

The analytical solution processes data spanning from 2019 to 2024 across the entire e-commerce lifecycle (from user web sessions and cart abandonment to brand profitability and final order delivery). The dashboard is designed to provide stakeholders with actionable insights across three core pillars: user conversion tracking, product/brand profitability, and supply chain/logistics efficiency.

---

## Dashboard

The report is divided into three thematic pages, each containing specific global slicers for cross-filtering.

**Page 1 - Customer Behaviour & Conversion**
*Filtered by Date (2019-2024) and Acquisition Channel.*
* **KPIs:** Conversion Rate (%), Cart Abandonment Rate (%), Average Pages per Session, Revenue at Risk.
* **Purchase Conversion Funnel:** Tracks total sessions by stage (Visit → Add to Cart → Purchase).
* **Channel Performance:** Combo chart comparing buyer volume and conversion rate across marketing channels (Email, Adwords, Facebook, YouTube, Organic).
* **Abandonment vs. Conversion over Time:** Area chart tracking the historical trend of successful conversions versus abandoned carts over a 5-year period.

**Page 2 - Category & Brand Performance**
*Filtered by Date, Category, and Brand.*
* **KPIs:** Total Sales Revenue, Total Profit, Margin %, Total Items Sold, Return Rate %.
* **Category Performance Matrix:** A scatter plot mapping Return Rate vs. Margin, with marker size correlating to Total Profit, helping identify high-performing and problematic product categories.
* **Revenue Split by Gender:** Donut chart breaking down sales between Male and Female demographics.
* **Brand Performance Inventory:** A detailed matrix table tracking granular metrics per brand (e.g., Calvin Klein, Diesel), including a custom "Brand Health Score %".

**Page 3 - Logistics Efficiency & Distribution**
*Filtered by Date and Country.*
* **KPIs:** Total Orders Created, Delivery Rate %, Avg. Lead Time (Days), Returned Products Value.
* **Distribution Center Performance Metrics:** Table evaluating order volume, lead times, and delivery rates per distribution center (e.g., Charleston SC, Chicago IL).
* **Average Lead Time by Country:** Column chart displaying fulfillment speed across international markets.
* **Top 5 Product Categories by Returned Value:** Bar chart highlighting which specific clothing categories (Outerwear, Jeans, etc.) contribute most to financial loss via returns.
* **On-Time Delivery Rate:** Gauge chart tracking the overall success rate of meeting delivery targets.

---

## Data Architecture

### Database Schema & Power BI Data Model

The underlying data model has been optimized for Power BI, transitioning from a pure relational database schema into a star/snowflake schema designed for analytical reporting. It features primary fact tables surrounded by dimension tables, along with dedicated tables for time intelligence and measure management.

| Table | Description | Key Visible Fields |
|---|---|---|
| `order_items` | **Primary Fact Table:** Line-item transaction and fulfillment details | `id`, `order_id`, `product_id`, `inventory_item_id`, `sale_price`, `Lead Time (Days)` |
| `events` | **Secondary Fact Table:** Web session and pageview tracking | `id`, `session_id`, `product_id`, `traffic source`, `event_type` |
| `orders` | **Dimension:** Order-level header data and status | `order_id`, `user_id`, `status`, `created_at`, `delivered_at`, `gender` |
| `products` | **Dimension:** Product catalog and taxonomy | `id`, `distribution_center_id`, `category`, `brand`, `retail_price`, `cost`, `name` |
| `users` | **Dimension:** Customer demographics and geography | `id`, `country` |
| `distribution_centers` | **Dimension:** Logistics hubs | `id`, `name` |
| `Calendar` | **Dimension:** Date table for time-intelligence filtering | `Date`, `Month + Year`, `Year` |
| `Funnel Chart Stages` | **Reporting Helper:** Used for custom sorting in funnel visuals | `Stage`, `Stage Order` |
| `Dashboard Measures` | **Measure Table:** Dedicated repository for DAX calculations | *(Contains DAX measures like 'Average Lead Time' and 'Average Pages per Session')* |

*(Relationships: The architecture is built upon a strong star schema foundation, centered around two primary fact tables: `order_items` and `events`. These fact tables connect to shared conformed dimensions—such as `users`, `products`, and a central `Calendar`—enabling seamless cross-filtering between web behavior and sales data. To map the supply chain, the model utilizes a targeted snowflake design where the `products` dimension branches out to filter the `distribution_centers`.)*

---

## Project structure

```text
ecommerce_analytics/
├── postgres_db/
│   ├── database_schema.png
│   └── select_queries.sql
├── data_model/
│   └── PBI_model_view.png
├── .gitignore
└── README.md

## Key DAX Measures

To evaluate funnel conversions, financial risks, and supply chain efficiency, several custom DAX measures were developed utilizing advanced table functions, context transition, and conditional filtering. Some of them include:

**1. Estimeated Revenue at Risk**
Estimates lost revenue by isolating sessions with a cart addition but no purchase, then valuing each at the retail price of the product viewed immediately before the cart action. A proxy for what was added, since cart events don't record which product was carted.

```dax
Estimated Revenue at Risk = 
    VAR _AbandonedSessions =
        EXCEPT(
            CALCULATETABLE(VALUES(events[session_id]), events[event_type] = "cart"),
            CALCULATETABLE(VALUES(events[session_id]), events[event_type] = "purchase")
        )
RETURN
    CALCULATE(
        SUMX(events, RELATED(products[retail_price])),
        KEEPFILTERS(_AbandonedSessions),
        events[event_type] = "product",
        events[next_event_type] = "cart"
    )
```

**2. Brand Health Score**
A custom measure that balances profitability against product satisfaction by penalizing the profit margin with the actual return rate.

```dax
Total Sales Revenue = 
    CALCULATE(
        SUM(order_items[sale_price]), 
        order_items[status] <> "Cancelled", 
        order_items[status] <> "Returned"
    )

Total Profit = 
    CALCULATE(
        SUMX(order_items, order_items[sale_price] - RELATED(products[cost])), 
        order_items[status] <> "Cancelled", 
        order_items[status] <> "Returned"
    )

Margin % = DIVIDE([Total Profit], [Total Sales Revenue], 0)

Return Rate % = 
    DIVIDE(
        CALCULATE(COUNTROWS(order_items), order_items[status] = "Returned"),
        CALCULATE(COUNTROWS(order_items), order_items[status] IN {"Complete", "Returned"}), 
        0
    )

Brand Health Score % = [Margin %] - [Return Rate %]
```

**3. Cart Abandonment Rate (%)**
Evaluates the e-commerce purchase funnel by calculating the exact drop-off ratio between sessions with cart events and successful purchase events.

```dax
Cart Abandonment Rate (%) = 
    VAR _CartPurchaseSessions = 
        CALCULATE(
            DISTINCTCOUNT(events[session_id]),
            events[event_type] IN {"cart", "purchase"}
        )
    VAR _PurchaseSessions = 
        CALCULATE(
            DISTINCTCOUNT(events[session_id]),
            events[event_type] = "purchase"
        )
    VAR _CartSessions = 
        CALCULATE(
            DISTINCTCOUNT(events[session_id]),
            events[event_type] = "cart"
        )
    VAR _AbandonedSessions = _CartPurchaseSessions - _PurchaseSessions
RETURN
    DIVIDE(_AbandonedSessions, _CartSessions, 0)
```

**4. On-Time Delivery Rate (%)**
Tracks supply chain and fulfillment efficiency by calculating the percentage of successfully delivered (or returned) items that reached the customer within a strict 3-day service level agreement (SLA).

```dax
On-Time Delivery Rate % = 
    DIVIDE(
        CALCULATE(
            COUNTROWS(order_items), 
            order_items[status] IN {"Complete", "Returned"},
            order_items[Lead Time (Days)] <= 3
        ),
        CALCULATE(
            COUNTROWS(order_items), 
            order_items[status] IN {"Complete", "Returned"}
        ),
        0
    )
```

---

## Tech stack

* SQL - Data extraction, modeling, and transformation
* Power BI - Data modeling (Power Query/DAX), visualization, and interactive dashboarding

---

## Project Context

This project was developed collaboratively as part of a team project during the **Business Intelligence Bootcamp** at **Big Blue Data Academy**.

*Note: Dataset used in this project was provided by Big Blue Data Academy.*

---
*Built by [Georgios Sagris](https://www.linkedin.com/in/georgesagris/), [Dorothea Alexandropoulou](https://www.linkedin.com/in/dorothea-alexandropoulou/) & [Georgios Laskaris](https://www.linkedin.com/in/giwrgos-laskaris/)