{% macro render_rule(rule, offer_id, offer_start, offer_end, source_layer='bronze') %}

    {% if rule.rule_type == 'MinimumBalanceMonitoring' %}
        {{ minimum_balance_rule(rule.rule_id, offer_id, rule.rule_parameters, offer_start, offer_end, source_layer) }}
    {% elif rule.rule_type == 'NumberOfTransactionsMonitoring' %}
        {{ debit_card_rule(rule.rule_id, offer_id, rule.rule_parameters, offer_start, offer_end, source_layer) }}
    {% elif rule.rule_type == 'BalanceIncreaseMonitoring' %}
        {{ balance_increase_rule(rule.rule_id, offer_id, rule.rule_parameters, offer_start, offer_end, source_layer) }}
    {% elif rule.rule_type == 'checksIfOfferIsStillEnabled' %}
        {{ is_offer_enabled(rule.rule_id, offer_id, offer_start, offer_end, rule.rule_parameters, source_layer) }}
    {% endif %}

{% endmacro %}