{% macro  
    minimum_balance_rule(rule_id, offer_id, params, offer_start, offer_end, source_layer='bronze') 
%}

{% set account_types = params.account_types %}
{% set operator = params.operator %}
{% set threshold = params.threshold %}
{% set monitoring_days = params.monitoring_period_days %}

SELECT 
    e.customer_id,
    e.offer_id,
    '{{rule_id}}'           AS rule_id,
    e.enrollment_date,
    @end_date               AS evaluation_date,
    MIN(b.balance)          AS measured_value,
    CASE 
        WHEN MIN(b.balance) {{operator}} {{threshold}} THEN TRUE ELSE FALSE
    END                     AS meets_condition
FROM 
    {{source_layer}}.offer_enrollments e
JOIN 
    {{source_layer}}.daily_balances b
    ON  e.customer_id = b.customer_id
    AND b.balance_date BETWEEN e.enrollment_date
        AND e.enrollment_date + {{monitoring_days}}
    AND b.account_type IN (
        {% for type in account_types %}
            '{{type}}'{% if not loop.last %},{% endif %}
        {% endfor %}
    )
WHERE
    e.offer_id = '{{offer_id}}'
    AND e.enrollment_date >= '{{offer_start}}'
    AND e.enrollment_date <= '{{offer_end}}'
    AND e.enrollment_date + {{monitoring_days}} <= @end_date
GROUP BY
    e.customer_id, e.offer_id, e.enrollment_date

{% endmacro %}
