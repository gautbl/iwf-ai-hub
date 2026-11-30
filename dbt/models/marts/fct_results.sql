-- dbt/models/marts/fct_results.sql

{{ config(
    materialized='incremental',
    unique_key='result_id',
    incremental_strategy='merge'
) }}

-- The fact table contains the quantitative metrics of the event.
-- It links the Athlete, the Weight Class, and the Date.

SELECT 
    -- Generate a unique ID for each result since the raw data might lack one
    -- stable under any insert or reorder
    {{ dbt_utils.generate_surrogate_key(['s.event_id', 's.athlete_name', 's.category_name']) }} as result_id, 
    
    -- Foreign Key to dim_athletes (via ref)
    a.athlete_id, 
    
    -- The date of the competition
    s.event_date as date_id, 
    
    -- Foreign Key to dim_weight_classes (via ref)
    wc.class_id, 
    
    -- The actual weight lifted (The quantitative metrics)
    s.snatch_total, 
    s.clean_jerk_total, 
    s.combined_total,
    ingested_at
    
FROM {{ ref('stg_results') }} s
-- We join with dimensions to transform the descriptive names from 
-- the CSV into consistent IDs.
JOIN {{ ref('dim_athletes') }} a 
    ON s.athlete_name = a.name
JOIN {{ ref('dim_weight_classes') }} wc 
    ON s.category_name = wc.category_name
{% if is_incremental() %}
    -- The fact names its own date column date_id, not event_date. Without the
    -- alias, DuckDB binds event_date to the outer s row, and an aggregate in
    -- the WHERE of a correlated subquery is a Binder Error.
    where s.ingested_at > (
        select coalesce(max(f.ingested_at), timestamptz '1900-01-01 00:00:00') from {{ this }} f
    )
{% endif %}
