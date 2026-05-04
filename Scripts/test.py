import pandas as pd

df = pd.read_csv('datasets/cleaned/clean_data_orders.csv')

print(df['failure_type'].value_counts())

