MODEL (
  name bronze.offers,
  kind FULL,
  grain (offer_id),
  cron '@daily',
  description 'Bronze layer'
);

SELECT
    offer_id,
    offer_is_enabled,
    created_at,
    CURRENT_DATE AS _ingested_at,
    'offers'  AS _source_table
FROM
  offers
