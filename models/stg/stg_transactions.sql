
{{ config(materialized='table') }}

select 
	CAST(transaction_id as int) as transaction_id,
	CAST(account_id as int) as account_id,
	CAST(merchant_id as int) as merchant_id,
	CAST(transaction_type as varchar) as transaction_type,
	CAST(amount as numeric(18, 2)) as amount,
	lower(channel) as channel,
	CAST(posted_at as timestamp)::date AS transaction_time
from {{source('initial_data','transactions')}}