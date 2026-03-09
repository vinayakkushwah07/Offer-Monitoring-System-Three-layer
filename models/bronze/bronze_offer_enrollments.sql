MODEL (
  name bronze.offer_enrollments,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column enrollment_date
  ),
  grain (customer_id, offer_id, enrollment_date),
  cron '@daily',
  description 'Bronze layer'
);

SELECT
    customer_id,
    offer_id,
    enrollment_date,
    @end_date  AS _ingested_at,
    'offer_enrollments' AS _source_table
FROM
    offer_enrollments
WHERE
    enrollment_date BETWEEN @start_date AND @end_date
