# Delivery Logistics & SLA Performance Report (MySQL + Power BI)

![Dashboard Overview](dashboard_overview.png)

## 1. Business Context & Objectives
E-commerce and courier operations depend on keeping Service Level Agreement (SLA) delivery promises while controlling last-mile freight costs. Using the **Olist Brazilian E-Commerce dataset** (96,470 completed deliveries across 27 states), this project investigates:
1. **SLA Reliability:** Are parcels arriving on or before their promised delivery date?
2. **Regional Bottlenecks:** Which states suffer the highest late-delivery rates and shipping costs?
3. **Seasonal Capacity Strain:** How do peak shopping periods affect courier on-time performance?

---

## 2. Executive Findings (What -> So What -> Now What)

* **What:** Out of **96,470 delivered orders**, **91.9%** arrived on time (taking **12.5 days** on average), while **7,826 orders (8.1%)** arrived late.
* **So What:** That 91.9% on-time score looks great on the surface, **but** it is mostly protected by an extra **12-day cushion** built into the promised delivery dates (-11.9 days average SLA variance). Showing overly long delivery times at checkout can scare away shoppers, and that big cushion hides two real problems:
  * **Remote Regions Struggle:** Far Northern and Northeastern states (RR, AP, AM, AL, MA) have the highest late-delivery rates and the highest shipping costs because parcels travel much farther from the main Southern warehouses (SP, RJ).
  * **Peak Months Overwhelm Couriers:** During high-order months like **November 2017 (Black Friday)** and **March 2018**, carrier capacity could not keep up—dropping on-time delivery below **85%** and **80%** respectively.
* **Now What:**
  * **Set Realistic Delivery Dates by Region:** Stop using one giant delivery buffer for the whole country. Give customers in fast main cities (SP, RJ) shorter, accurate delivery dates so they don't abandon their carts, while giving remote Northern areas (RR, AP, AM) honest timelines that match real travel times.
  * **Bring in Extra Couriers Before Busy Months:** Prepare for predictable shopping rushes (like Black Friday in November) by lining up backup delivery partners early, and review the slow courier routes in the North to cut down late deliveries and high shipping fees.

---

## 3. Data Cleaning & SQL Architecture (MySQL)
To prepare raw CSV exports (orders, order_items, customers) for BI reporting, I built a reusable SQL View (vw_delivery_logistics):
* **Timestamp Standardization:** Converted text timestamps using STR_TO_DATE and NULLIF to handle blank delivery dates cleanly without import errors.
* **Preventing Row Duplication:** Aggregated order_items (SUM(freight_value), SUM(price), COUNT(*)) at the order_id level inside a Common Table Expression (CTE) before joining to orders—ensuring multi-item parcels did not inflate order counts or skew late-delivery percentages.
* **Feature Engineering:** Calculated total_delivery_days, sla_variance_days (delivered_dt - estimated_dt), and categorized each order as 'On Time' or 'Late'.

![MySQL View Architecture](sql_view_query.png)
---

## 4. Power BI Data Modeling & DAX Measures
Connected **Power BI Desktop** directly to the MySQL vw_delivery_logistics view, filtered out 8 records with null delivery timestamps in Power Query, and created dynamic DAX measures:
* Total Delivered Orders = COUNTROWS('vw_delivery_logistics')
* Late Deliveries = CALCULATE(COUNTROWS('vw_delivery_logistics'), 'vw_delivery_logistics'[delivery_status] = "Late")
* On-Time Delivery % = DIVIDE([Total Delivered Orders] - [Late Deliveries], [Total Delivered Orders], 0)
* Late Delivery % = DIVIDE([Late Deliveries], [Total Delivered Orders], 0)

