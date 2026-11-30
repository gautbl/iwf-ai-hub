{{ config(materialized='table') }}

-- Creates a unique list of athletes
SELECT 
    -- stable under any insert or reorder
    {{ dbt_utils.generate_surrogate_key(['athlete_name']) }} as athlete_id, 
    athlete_name as name, 
    'Unknown' as country -- Can be enriched later if source data allows
FROM {{ ref('stg_results') }}
GROUP BY athlete_name
