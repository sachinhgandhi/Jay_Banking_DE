{{ config(
    materialized='incremental', 
    unique_key='transaction_id',
    transient=false,
    incremental_strategy='merge'
    ) 
}}

with dedup as (
    SELECT
        t.transaction_id,
        t.account_id,
        a.customer_id,
        t.amount,
        t.related_account_id,
        t.status,
        t.transaction_type,
        t.transaction_time,
        t.load_timestamp,
        row_number() over(
            partition by t.transaction_id
            order by t.transaction_time desc
        ) rn
    FROM {{ ref('stg_transactions') }} t
    LEFT JOIN {{ ref('stg_accounts') }} a
        ON t.account_id = a.account_id

    {% if is_incremental() %}
        where t.transaction_time >= (select max(transaction_time) from {{ this }})
    {% endif %}
)
Select
    transaction_id,
    account_id,
    customer_id,
    amount,
    related_account_id,
    status,
    transaction_type,
    transaction_time,
    load_timestamp
from 
    dedup
where
    rn = 1