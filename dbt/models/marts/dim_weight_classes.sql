{{ config(materialized='table') }}

-- Standardizes the weight classes for cleaner LLM querying
SELECT DISTINCT 
    -- stable under any insert or reorder
    {{ dbt_utils.generate_surrogate_key(['category_name']) }} as class_id, 
    category_name 
FROM {{ ref('stg_results') }}
GROUP BY category_name
