
{{ config(materialized='table') }}

select
	transaction_time,
	sum(amount) as daily_revenue
FROM {{ref('fct_orders')}}
GROUP BY transaction_time
ORDER BY transaction_time
