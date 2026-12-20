select
    cast(d as date) as date_day,
    year(d) as year, month(d) as month, quarter(d) as quarter,
    strftime(d, '%Y-%m') as year_month,
    dayname(d) as day_name,
    dayofweek(d) in (0, 6) as is_weekend
from generate_series(date '2016-01-01', date '2018-12-31', interval 1 day) as t(d)
