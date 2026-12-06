# Описание сущностей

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

Ошибки:
- если в добавить дубликат (customer_id или transaction_id), то DAG падает при запуске соответствующего stg, так как там проверка на уникальность.
- сначала еще написал неправильную логику fct_transactions_incr (вместо unique_key = 'transaction_id' написал transaction_id = 'customer_id'), тогда расхождение поймал тест incr_with_table_compare.

# DBT DAG
![dbt DAG](!DAG.JPG)

## Краткое описание
1. В БД уже имеется две таблицы transactions и customers - это источники.
2. Приводим их к необходимым типам, чтобы дальше работать без неожиданностей. Результат stg_transactions, stg_customers.
3. Формируются одинаковые по смыслу, но разные по материализации модели fct_transactions, fct_transactions_incr. Это результат join stg моделей. Результат именно inner join.
4. NULL в id юзеров, или нарушение условного foreign key references stg_customers(customer_id) идут отдельным DAG в int_transactions_quarantine.
5. На основе fct_transactions формируется mart_daily_revenue - сводная таблица суммарных денежных операций по дням.
6. Тест incr_with_table_compare выполняет проверку после формирования моделей из п.3. Сверяет, что эти таблицы одинаковы. По сути проверка инкрементальной модели.