select * from clean_data_orders;

select count(*) from clean_data_orders

-- Distribution of failure types

create view fact_failure_distribution as
select failure_type,
count(*) as total_cancellation_count,
((count(*)*100)::float/10716) as pct_of_count
from clean_data_orders
group by failure_type
order by pct_of_count desc;


-- When do failures happen (hourly distribution)

create view hourly_distribution_of_failures as
with hourly_count as(
select
order_hour,
failure_type,
count(*) as total_failure_count
from clean_data_orders
group by order_hour, failure_type
order by order_hour
),
hourly_total as(
select
order_hour,
sum(total_failure_count) as hourly_failure_sum
from hourly_count
group by order_hour
)
select 
hc.order_hour,
hc.failure_type,
hc.total_failure_count,
((hc.total_failure_count*100)/ht.hourly_failure_sum) as hourly_failure_pct
from hourly_count hc
join hourly_total ht on ht.order_hour = hc.order_hour
order by hc.order_hour, hc.total_failure_count desc;

-- average time of cancellations with and without driver

create view avg_cancellations_with_and_without_driver as
with base_data as(
select * from clean_data_orders
where cancellations_time_in_seconds is not null
),
filtered_data AS (
    SELECT *
    FROM base_data
    WHERE cancellations_time_in_seconds <= (
        SELECT PERCENTILE_CONT(0.99)
        WITHIN GROUP (ORDER BY cancellations_time_in_seconds)
        FROM base_data
    )
)
select 
order_hour,
is_driver_assigned_key,
count(*) as total_cancellations,
avg(cancellations_time_in_seconds) as avg_cancellation_time,
PERCENTILE_CONT(0.5) 
WITHIN GROUP (ORDER BY cancellations_time_in_seconds) AS median_cancellation_time_sec,
PERCENTILE_CONT(0.9) 
WITHIN GROUP (ORDER BY cancellations_time_in_seconds) AS p90_cancellation_time_sec
from filtered_data
group by order_hour, is_driver_assigned_key
order by order_hour, is_driver_assigned_key;


SELECT
    is_driver_assigned_key,
    COUNT(*) AS total_orders,
    AVG(cancellations_time_in_seconds) AS avg_cancellation_time
FROM clean_data_orders
WHERE cancellations_time_in_seconds IS NOT NULL
GROUP BY is_driver_assigned_key;


create view avg_eta_per_hour as
with base as(
	select *
	from clean_data_orders
	where m_order_eta is not null
)
select 
order_hour,
count(*) as total_orders,
avg(m_order_eta/60) as avg_eta_minutes
from base
group by order_hour
order by order_hour;
