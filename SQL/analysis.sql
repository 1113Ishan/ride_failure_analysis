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


