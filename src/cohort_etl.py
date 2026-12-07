import os
import pandas as pd
import numpy as np

file_path = 'data/orders.csv'
if os.path.exists(file_path):
    df = pd.read_csv(file_path)
else:
    data = {
        'order_id': range(1, 11),
        'customer_id': [101, 102, 101, 103, 102, 101, 104, 103, 102, 105],
        'order_date': [
            '2023-01-15', '2023-01-20', '2023-02-10', '2023-02-15',
            '2023-02-28', '2023-03-05', '2023-03-12', '2023-03-20',
            '2023-03-25', '2023-03-28'
        ]
    }
    df = pd.DataFrame(data)

df['order_date'] = pd.to_datetime(df['order_date'])
df['order_month'] = df['order_date'].dt.to_period('M')

first_purchase = df.groupby('customer_id')['order_date'].min().dt.to_period('M').reset_index()
first_purchase.rename(columns={'order_date': 'cohort_month'}, inplace=True)

df = pd.merge(df, first_purchase, on='customer_id')

df['cohort_index'] = (df['order_month'].dt.year - df['cohort_month'].dt.year) * 12 + (df['order_month'].dt.month - df['cohort_month'].dt.month)

cohort_data = df.groupby(['cohort_month', 'cohort_index'])['customer_id'].nunique().reset_index()
cohort_pivot = cohort_data.pivot(index='cohort_month', columns='cohort_index', values='customer_id')

cohort_size = cohort_pivot.iloc[:, 0]
retention_matrix = cohort_pivot.divide(cohort_size, axis=0) * 100.0

os.makedirs('data', exist_ok=True)
retention_matrix.to_csv('data/cohort_retention_matrix.csv')
