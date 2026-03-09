MODEL (
  name bronze.daily_balances,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column balance_date
  ),
  grain (customer_id, balance_date, account_type),
  cron '@daily',
  description 'Bronze layer'
);


SELECT
    customer_id,
    account_type,
    balance,
    balance_date,
    @end_date AS _ingested_at,
    'daily_balances' AS _source_table
FROM
    daily_balances
WHERE
    balance_date BETWEEN @start_date AND @end_date
