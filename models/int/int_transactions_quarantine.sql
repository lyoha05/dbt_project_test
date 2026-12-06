
{{ config(materialized='table') }}

select
	t.transaction_id,
	t.account_id,
	t.merchant_id,
	t.transaction_type,
	t.amount,
	t.transaction_time,
	CASE
		WHEN t.account_id is NULL or t.merchant_id is NULL THEN 'NULL user in transaction'
		ELSE 'No such account or merchant'
	END AS quarantine_reason
from {{ref('stg_transactions')}}  as t
LEFT JOIN {{ref('stg_customers')}} as c 
	ON c.customer_id=t.account_id
LEFT JOIN {{ref('stg_customers')}} as c1 
	ON c1.customer_id=t.merchant_id
WHERE 
	c.customer_id is NULL 
	OR t.account_id is NULL 
	OR t.merchant_id is NULL
	OR c1.customer_id is NULL