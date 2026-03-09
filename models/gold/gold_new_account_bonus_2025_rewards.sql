MODEL (
  name gold.new_account_bonus_2025_rewards,
  kind INCREMENTAL_BY_TIME_RANGE (
    time_column evaluation_date
  ),
  grain (customer_id, offer_id, evaluation_date),
  cron '@daily',
  description 'Gold layer'
);


JINJA_QUERY_BEGIN;

{% set offers         = get_yaml_data('./offer_configs/offers.yaml') %}
{% set offer_config   = offers['offer_config'] %}
{% set offer_start    = offer_config.offer_start_date %}
{% set offer_end      = offer_config.offer_end_date %}
{% set monitoring_end = offer_config.monitoring_end_date %}
{% set reward         = offer_config.reward %}
{% set rules          = offer_config.monitoring_rules %}


SELECT
    s.customer_id,
    s.offer_id,
    s.enrollment_date,
    s.evaluation_date,

    {% for rule in rules %}
        s.{{ rule.rule_id }}_met,
        s.{{ rule.rule_id }}_value,
    {% endfor %}


    s.is_qualified,
    s.payout_amount,
    s.reward_type,


    (s.evaluation_date - s.enrollment_date) AS days_to_qualify,

    CASE
        WHEN s.evaluation_date <= CAST('{{ offer_end }}' AS DATE)
        THEN 'QUALIFIED_IN_OFFER_WINDOW'
        WHEN s.evaluation_date <= CAST('{{ monitoring_end }}' AS DATE)
        THEN 'QUALIFIED_IN_MONITORING_WINDOW'
        ELSE 'OUTSIDE_WINDOW'
    END  AS qualification_window,

    '{{ reward.type }}' AS reward_type_label,
    CAST('{{ offer_start }}' AS DATE)  AS offer_start_date,
    CAST('{{ offer_end }}' AS DATE) AS offer_end_date,
    CAST('{{ monitoring_end }}' AS DATE) AS monitoring_end_date,


    CURRENT_TIMESTAMP   AS _loaded_at

FROM
    silver.new_account_bonus_2025 s

WHERE
    s.is_qualified = TRUE
    AND s.evaluation_date BETWEEN @start_date AND @end_date

JINJA_END;
