
{{ config(materialized='table') }}

select 
	CAST(customer_id as int) as customer_id,
	CAST(first_name as varchar) as first_name,
	CAST(last_name as varchar) as last_name,
	lower( CAST(email as varchar) ) as email,
	lower( CAST(city as varchar) ) as city,
	lower( CAST(country as varchar) ) as country
from {{source('initial_data','customers')}}