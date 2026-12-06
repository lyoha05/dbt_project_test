В качестве source приняты две таблицы: transactions и customers.

transactions:
- transaction_id 
- account_id
- merchant_id
- posted_at
- transaction_type
- direction
- amount
- channel
- description

customers:
- customer_id
- first_name
- last_name
- email
- city
- country
- home_branch_id
- joined_on
- risk_band
	
В оригинале были еще таблицы merchants и accounts,
но для примера было принято, что customer_id соответствует account_id и merchant_id.

Модели:
- stg:
  -	 stg_transactions - приведенная таблица из source.
    - transaction_id проверяется на уникальность здесь.
    - account_id и merchant_id тут не проверяются на NULL, так как, насколько я понимаю, в stg этого не требуется.
  - stg_customers - приведенная таблица из source.
    - customer_id проверяется на уникальность здесь.
- fct:
  - fct_transactions - результат join. По сути просто подставлены имена пользователей вместо id в stg_transactions.
    - transaction_id - проверяется на уникальность здесь тоже, но, наверно, это избыточно, так это результат двух join с stg_customers по уникальному полю stg_customers.customer_id.
  - fct_transactions_incr - fct_transactions, но с материализацией в виде инкрементации. unique_key = 'transaction_id', strategy='merge'. Через predicates и условие инкрементации merge сравнение реализовано для записей в диапазоне max(transaction_time) - 7 days.
    - transaction_id - проверяется на уникальность здесь тоже, но, наверно, это избыточно, так это результат двух join с stg_customers по уникальному полю stg_customers.customer_id.
- int:
  - int_transactions_quarantine - таблица карантина транзакций, где либо account_id OR merchant_id = NULL,																		либо account_id OR merchant_id NOT IN stg_customers.customer_id
    - transaction_id - проверяется на уникальность здесь тоже, но, наверно, это избыточно, так это результат двух join с stg_customers по уникальному полю stg_customers.customer_id.
- mart:
  - mart_daily_revenue - таблица суммарного потоко денег за день.
    - transaction_time и daily_revenue проверяются на NOT NULL.
Тесты:
- incr_with_table_compare - тест, который проверяет, что таблицы fct_transactions и fct_transactions_incr полностью совпадают.

# DBT DAG
![dbt DAG](!DAG.JPG)