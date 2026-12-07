# E-Commerce Funnel & Cohort Retention Analysis

## Overview
This repository provides SQL analytical scripts for measuring user retention, monthly customer acquisition cohorts, repeat purchase behaviors, and multi-stage conversion funnel drop-off metrics in an e-commerce platform.

## Key Analytical Frameworks
- **Monthly Acquisition Cohorts**: Groups customers by their initial signup/first purchase month to track retention decay curves over Month 0 to Month 12.
- **Repeat Purchase Rate (RPR)**: Calculates 30-day, 60-day, and 90-day repurchase frequencies among customer cohorts.
- **Conversion Funnel Analysis**: Measures user conversion and drop-off percentages across standard funnel stages:
  1. `Page View`
  2. `Product View`
  3. `Add to Cart`
  4. `Checkout Initiated`
  5. `Order Placed / Payment Completed`

## Repository Structure
- `sql/cohort_retention.sql`: Comprehensive SQL queries utilizing CTEs and window functions for cohort retention matrix, repeat purchase rate, and funnel conversion tracking.
- `README.md`: Project description, methodologies, and metric definitions.

## Key SQL Insights & Metrics
1. **Cohort Matrix Output**: Standardized grid displaying percentage of active returning users per cohort month.
2. **Funnel Drop-off Identification**: Pinpoints specific checkout friction points where conversion rates decline.
3. **Customer Lifetime Value (LTV) Indicators**: Correlates early repeat purchase behavior with 6-month historical customer spending.
