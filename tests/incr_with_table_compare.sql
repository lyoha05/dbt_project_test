WITH differences AS (

    SELECT * FROM {{ ref('fct_transactions_incr') }}
    EXCEPT ALL
    SELECT * FROM {{ ref('fct_transactions') }}

    UNION ALL

    SELECT * FROM {{ ref('fct_transactions') }}
    EXCEPT ALL
    SELECT * FROM {{ ref('fct_transactions_incr') }}

)

SELECT *
FROM differences