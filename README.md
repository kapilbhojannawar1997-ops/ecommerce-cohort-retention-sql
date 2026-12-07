# E-Commerce Funnel & Cohort Retention Analysis

## Overview
This repository provides SQL analytical scripts for measuring user retention, monthly customer acquisition cohorts, repeat purchase behaviors, and multi-stage conversion funnel drop-off metrics in an e-commerce platform.

## Key Analytical Frameworks
- **Monthly Acquisition Cohorts**: Groups customers by their initial signup/first purchase month to track retention decay curves over Month 0 to Month 12.
- **Repeat Purchase Rate (RPR)**: Calculates 30-day, 60-day, and 90-day repurchase frequencies among customer cohorts.
- **Conversion Funnel Analysis**: Measures user conversion and drop-off percentages across standard funnel stages:
  1. Page View
  2. Product View
  3. Add to Cart
  4. Checkout Initiated
  5. Order Placed / Payment Completed

## Python ETL Pipeline

### Prerequisites
Install the required dependencies using pandas and numpy:
```bash
pip install pandas numpy
```

### Usage
Run the Python ETL pipeline script `src/cohort_etl.py`:
```bash
python src/cohort_etl.py
```

### Input and Output File Paths
- **Input File**: `data/orders.csv` (or built-in sample fallback)
- **Output File**: `data/cohort_retention_matrix.csv`
