-- Checkpoint 1: profile the source before changing transformations.
-- Compile with dbt, then run each SELECT statement in Snowflake.
-- Read-only. No deduplication, record removal, or claim of business impact.
-- The four result sets below are intended for a worksheet, not dbt build.

-- 1. Source scale, coverage, required values, and label validity.
with source_rows as (
    select * from {{ source('paysim', 'transactions') }}
),
typed as (
    select
        *,
        try_to_decimal(step::varchar, 38, 10) as parsed_step,
        try_to_decimal(amount::varchar, 38, 10) as parsed_amount,
        try_to_decimal(isFraud::varchar, 38, 10) as parsed_fraud,
        try_to_decimal(isFlaggedFraud::varchar, 38, 10) as parsed_flag
    from source_rows
)
select
    count(*) as raw_row_count,
    min(parsed_step) as minimum_step,
    max(parsed_step) as maximum_step,
    count(distinct parsed_step) as distinct_steps,
    count(distinct type) as distinct_raw_transaction_types,
    count(distinct nameOrig) as distinct_sender_ids,
    count(distinct nameDest) as distinct_recipient_ids,
    count(case when parsed_step is null then 1 end) as null_or_invalid_steps,
    count(case when parsed_step < 1
        or parsed_step <> trunc(parsed_step) then 1 end) as nonpositive_or_fractional_steps,
    count(case when nullif(trim(type), '') is null then 1 end) as missing_transaction_types,
    count(case when upper(trim(type)) not in
        ('CASH_IN', 'CASH_OUT', 'DEBIT', 'PAYMENT', 'TRANSFER')
        then 1 end) as unexpected_transaction_types,
    count(case when parsed_amount is null then 1 end) as null_or_invalid_amounts,
    count(case when parsed_amount = 0 then 1 end) as zero_amount_rows,
    count(case when parsed_amount < 0 then 1 end) as negative_amount_rows,
    count(case when parsed_amount <> round(parsed_amount, 2)
        then 1 end) as amounts_with_more_than_two_decimal_places,
    count(case when nullif(trim(nameOrig), '') is null then 1 end) as missing_sender_ids,
    count(case when nullif(trim(nameDest), '') is null then 1 end) as missing_recipient_ids,
    count(case when parsed_fraud is null or parsed_fraud not in (0, 1)
        then 1 end) as invalid_fraud_labels,
    count(case when parsed_flag is null or parsed_flag not in (0, 1)
        then 1 end) as invalid_source_flags,
    count(case when oldbalanceOrg is null then 1 end) as null_sender_balance_before,
    count(case when newbalanceOrig is null then 1 end) as null_sender_balance_after,
    count(case when oldbalanceDest is null then 1 end) as null_recipient_balance_before,
    count(case when newbalanceDest is null then 1 end) as null_recipient_balance_after
from typed;

-- 2. Source coverage by raw transaction type.
-- Values are raw transaction amounts, NOT revenue or loss.
-- Fraud rate uses valid binary-labelled rows; invalid labels remain visible.
with typed as (
    select
        type as raw_transaction_type,
        try_to_decimal(amount::varchar, 38, 10) as transaction_amount,
        try_to_decimal(isFraud::varchar, 38, 10) as fraud_label
    from {{ source('paysim', 'transactions') }}
)
select
    raw_transaction_type,
    count(*) as raw_row_count,
    sum(transaction_amount) as parsed_transaction_value,
    count(case when transaction_amount is null then 1 end) as invalid_amount_rows,
    count(case when transaction_amount = 0 then 1 end) as zero_amount_rows,
    count(case when transaction_amount < 0 then 1 end) as negative_amount_rows,
    count(case when fraud_label = 1 then 1 end) as fraud_labelled_rows,
    count(case when fraud_label in (0, 1) then 1 end) as valid_label_rows,
    count(case when fraud_label is null or fraud_label not in (0, 1)
        then 1 end) as invalid_label_rows,
    count(case when fraud_label = 1 then 1 end)::float
        / nullif(count(case when fraud_label in (0, 1) then 1 end), 0)
        as fraud_rate_among_valid_labels
from typed
group by raw_transaction_type
order by raw_row_count desc;

-- 3. Audit the EXACT content-key expression currently used by staging.
-- A content hash is not proof of source-event identity.
-- Null-key rows are counted separately from repeated non-null keys.
with keyed as (
    select
        md5(concat_ws(
            '|', step, type, amount, nameOrig, nameDest,
            oldbalanceOrg, newbalanceOrig, oldbalanceDest, newbalanceDest
        )) as current_transaction_key
    from {{ source('paysim', 'transactions') }}
),
key_counts as (
    select current_transaction_key, count(*) as rows_for_key
    from keyed
    where current_transaction_key is not null
    group by current_transaction_key
)
select
    (select count(*) from keyed) as raw_row_count,
    (select count(*) from keyed where current_transaction_key is null) as null_key_rows,
    count(*) as distinct_nonnull_keys,
    count(case when rows_for_key > 1 then 1 end) as repeated_key_groups,
    coalesce(sum(case when rows_for_key > 1 then rows_for_key - 1 else 0 end), 0)
        as excess_rows_sharing_a_key
from key_counts;

-- 4. Check whether sender-history features have enough repeated observations.
-- This counts identifiers, not verified people; missing/blank IDs are excluded.
with sender_activity as (
    select
        nameOrig as sender_id,
        count(*) as transaction_count
    from {{ source('paysim', 'transactions') }}
    where nullif(trim(nameOrig), '') is not null
    group by nameOrig
)
select
    count(*) as sender_id_count,
    count(case when transaction_count = 1 then 1 end) as single_transaction_sender_ids,
    count(case when transaction_count > 1 then 1 end) as repeat_sender_ids,
    count(case when transaction_count > 1 then 1 end)::float
        / nullif(count(*), 0) as share_of_sender_ids_with_repeat_activity,
    max(transaction_count) as maximum_transactions_for_one_sender_id
from sender_activity;
