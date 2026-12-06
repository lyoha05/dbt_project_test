
{{ config(materialized='table') }}

select
	t.transaction_id,
	c.first_name as account_first_name,
	c.last_name as account_last_name,
	c1.first_name as merchant_first_name,
	c1.last_name as merchant_last_name,
	t.transaction_type,
	t.amount,
	t.channel,
	t.transaction_time
from {{ref('stg_transactions')}}  as t
INNER JOIN {{ref('stg_customers')}} as c ON c.customer_id=t.account_id
INNER JOIN {{ref('stg_customers')}} as c1 ON c1.customer_id=t.merchant_id