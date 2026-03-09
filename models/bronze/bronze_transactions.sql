MODEL (
  name bronze.transactions,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column created_at
  ),
  grain (transaction_id),
  cron '@daily',
  description 'Bronze layer'
);


SELECT
    transaction_id,
    customer_id,
    transaction_codes,
    created_at,
    @end_date  AS _ingested_at,
    'transactions' AS _source_table
FROM
    transactions
WHERE
    created_at BETWEEN @start_date AND @end_date
