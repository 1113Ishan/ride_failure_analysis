import pandas as pd
import numpy as np

df = pd.read_csv('datasets/raw/data_orders.csv')


# --- Extract hours ---
def extract_hours(df):
    df['order_datetime'] = pd.to_datetime(df['order_datetime'], format='%H:%M:%S')
    df['order_hour'] = df['order_datetime'].dt.hour
    return df


# --- Extract minutes ---
def extract_minutes(df):
    df['cancellations_time_in_minutes'] = df['cancellations_time_in_seconds'] / 60
    return df


# --- Failure classification ---
def add_failure_type(df):
    conditions = [
        df['order_status_key'] == 9,
        (df['order_status_key'] == 4) & (df['is_driver_assigned_key'] == 0),
        (df['order_status_key'] == 4) & (df['is_driver_assigned_key'] == 1)
    ]

    choices = [
        'system_reject',
        'cancel_before_assignment',
        'cancel_after_assignment'
    ]

    df['failure_type'] = np.select(conditions, choices, default='unknown')
    return df


# --- Pipeline execution ---
df = extract_hours(df)
df = extract_minutes(df)
df = add_failure_type(df)


# --- Drop raw datetime ONLY after features are created ---
df = df.drop(columns=['order_datetime'])


# --- Clean column names ---
df.columns = df.columns.str.strip()


# --- Save cleaned dataset ---
df.to_csv('datasets/cleaned/clean_data_orders.csv', index=False)

print("Clean dataset created:", df.shape)