{% snapshot accounts_snapshot %}
    {{ 
        config(
            target_schema='ANALYSTICS',
            unique_key='account_id',
            strategy='check',
            check_cols=['customer_id', 'account_type', 'balance']
        )
    }}

    Select * from {{ ref('stg_accounts')}}
{% endsnapshot%}