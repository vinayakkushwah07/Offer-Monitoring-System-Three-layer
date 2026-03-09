MODEL (
  name silver.new_account_bonus_2025,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column evaluation_date
  ),
  grain (customer_id, offer_id, evaluation_date),
  cron '@daily',
  description 'Silver layer'
);


JINJA_QUERY_BEGIN;

{% set offers = get_yaml_data('./offer_configs/offers.yaml') %}

{{ build_offer_model(offers, source_layer='bronze') }}

JINJA_END;
