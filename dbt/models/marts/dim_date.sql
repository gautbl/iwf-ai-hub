{{ config(materialized='table') }}

   with spine as (
       {{ dbt_utils.date_spine(
           datepart   = "day",
           start_date = "(select cast(min(event_date) as date) from " ~ ref('stg_results') ~ ")",
           end_date   = "(select cast(max(event_date) as date) + interval 1 day from " ~ ref('stg_results') ~ ")"
       ) }}
   ),

   final as (
       select
           cast(date_day as date)          as date_day,
           extract(year  from date_day)     as year,
           extract(month from date_day)     as month,
           monthname(date_day)              as month_name,
           quarter(date_day)                as quarter,
           dayname(date_day)                as day_of_week,
           dayofweek(date_day)              as day_of_week_num,
           case when dayofweek(date_day) in (0, 6)
                then true else false end    as is_weekend
       from spine
   )

   select * from final
