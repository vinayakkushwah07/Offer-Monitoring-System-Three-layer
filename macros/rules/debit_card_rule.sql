{% macro 
    debit_card_rule(rule_id, offer_id, params, offer_start, offer_end, source_layer='bronze') 
%}

{% set transaction_codes = params.transaction_codes %}
{% set operator = params.operator %}
{% set threshold = params.threshold %}
{% set monitoring_days = params.monitoring_period_days %}

SELECT 
    e.customer_id,
    e.offer_id,
    '{{rule_id}}'                   AS rule_id,
    e.enrollment_date,
    @end_date                       AS evaluation_date,
    COUNT(tr.transaction_id)        AS measured_value,
    CASE 
        WHEN COUNT(tr.transaction_id) {{operator}} {{threshold}} THEN TRUE ELSE FALSE
    END                             AS meets_condition
FROM 
    {{source_layer}}.transactions tr
JOIN 
    {{source_layer}}.offer_enrollments e
    ON  e.customer_id = tr.customer_id
    AND tr.created_at BETWEEN e.enrollment_date
        AND e.enrollment_date + {{monitoring_days}}
    AND tr.transaction_codes IN (
        {% for code in transaction_codes %}
            '{{code}}'{% if not loop.last %},{% endif %}
        {% endfor %}
    )
WHERE
    e.offer_id = '{{offer_id}}'
    AND e.enrollment_date >= '{{offer_start}}'
    AND e.enrollment_date <= '{{offer_end}}'
    AND e.enrollment_date + {{monitoring_days}} <= @end_date
GROUP BY 
    e.customer_id,
    e.offer_id, 
    e.enrollment_date

{% endmacro %}
