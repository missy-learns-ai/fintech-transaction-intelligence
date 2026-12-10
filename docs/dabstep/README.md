# Payment Operations Analytics Platform — DABstep

Status: Discovery and Scoping v1 documented; Data Source Assessment is the next stage. The architecture and models below are provisional reference designs. No DABstep data has been loaded or profiled, and no DABstep SQL models have been implemented.

Working branch: `codex/dabstep-payment-operations`

This branch begins the guided migration from the existing PaySim/Snowflake project to Adyen DABstep, Databricks, and dbt Core. The existing root dbt project still targets the previous dataset. This document describes the new design; it is not a claim that the pipeline already runs.

## Guided stages

The workflow starts with the executive decision and then tests whether the source data can support it. Final architecture and development follow the assessment.

| Stage | What we will do together | Deliverable / status |
| --- | --- | --- |
| 1 — Discovery and Scoping | Define stakeholder, decision, executive questions, scope, and success criteria | [Discovery v1](01_discovery_and_scoping.md) documented |
| 2 — Data Source Assessment | Profile files; validate relationships/grains; assess quality, change behaviour, access, privacy, and retention | [Assessment plan](02_data_source_assessment.md); execution pending |
| 3 — Architecture and modelling | Use assessment evidence to finalise medallion layers, facts/dimensions, and metric contracts | The sketches below are provisional |
| 4 — Development and validation | Implement ingestion, dbt models, tests, and documentation in guided steps | Not started |
| 5 — Analysis and visualisation | Answer the scoped questions, build the dashboard, and explain investigation priorities | Not started |

**Current focus:** Discovery and Scoping. Data assessment must establish which questions and candidate keys are supported before the model is finalised.

The following sections preserve the earlier architecture discussion as a design reference, not as the active development plan.

## 1. Source and scope

Use the downloadable files in [Adyen DABstep's data/context directory](https://huggingface.co/datasets/adyen/DABstep/tree/main/data/context).

DABstep was published by Adyen and Hugging Face. Its authors explicitly describe the data as synthetic, with artificially generated merchant performance and fraud levels. Describe this project as a payments analytics platform using a realistic benchmark dataset, not as analysis of actual merchant performance.

Initial source scope:

- `payments.csv`: payment records and recorded risk indicators.
- `merchant_data.json`: merchant attributes; inspect the actual schema and join key before enrichment.
- `payments-readme.md` and `manual.md`: source documentation and benchmark business definitions.
- `merchant_category_codes.csv`: optional enrichment after verifying key coverage.

Defer `fees.json` and `acquirer_countries.csv` until a fee-analysis extension needs them. Use the context files, not leaderboard submissions or task-score files.

Record the source revision, download URL, file checksum, and download time when ingesting. The dataset card lists CC BY 4.0; retain attribution and document transformations. Do not commit the transaction files to Git.

## 2. Medallion architecture

Medallion layers describe increasing data quality. The star schema describes relationships within the reporting layer; these are complementary design choices.

Proposed Databricks names use an existing writable Unity Catalog catalog, represented here as `<catalog>`. Confirm the actual catalog and permissions at the setup checkpoint.

| Layer | Proposed location | Responsibility | Owner |
| --- | --- | --- | --- |
| Landing files | A Unity Catalog Volume under the Bronze schema | Retain downloaded CSV/JSON and source manifest | Ingestion script or notebook |
| Bronze | `<catalog>.dabstep_bronze` | Preserve source rows/payloads and ingestion metadata | Batch ingestion |
| Silver | `<catalog>.dabstep_silver` | Parse, validate, standardise, and enrich detailed records | dbt staging and intermediate models |
| Gold | `<catalog>.dabstep_gold` | Provide payment facts, dimensions, and approved reporting aggregates | dbt marts |
| Dashboard | Selected BI tool | Present measures and investigation views from Gold | BI layer |

Databricks stores and computes the data. dbt executes SQL transformations and manages tests, documentation, and model dependencies. The ingestion script loads the source files before dbt runs.

```mermaid
flowchart TD
    F["DABstep files and source manifest"] --> B["Bronze: source rows and metadata"]
    B --> S["Silver: typed and validated records"]
    S --> Q["Validation exceptions"]
    S --> D["Gold: merchant and date dimensions"]
    S --> P["Gold: payment fact"]
    D --> P
    P --> M["Gold: reporting aggregates"]
    P --> V["Dashboard detail views"]
    M --> V
```

This is a batch project using a static published dataset. Load a pinned source snapshot once and make reruns reproducible. Initial Silver and Gold tables can be rebuilt in full at this scale. A future exercise may replay dated batches, explicitly labelled as simulation.

## 3. Start modelling with the grain

A table's grain states exactly what one row represents.

**Proposed payment fact grain: one payment record identified by `psp_reference`, within the selected source snapshot.**

The documentation calls this a unique payment identifier. Profiling must verify uniqueness and completeness before we enforce that contract. A payment row is not automatically an order, shopper, retry, refund, or settlement.

| Proposed Gold model | One row represents | Key | Purpose |
| --- | --- | --- | --- |
| `fct_dabstep_payments` | One payment record | `psp_reference` | Detailed amounts, recorded flags, and payment attributes |
| `dim_dabstep_merchants` | One distinct merchant in the selected snapshot | `merchant_key` | Merchant labels and validated descriptive attributes |
| `dim_dabstep_dates` | One calendar date across the observed range | `date_key` | Consistent daily, weekly, and monthly grouping |
| `mart_dabstep_merchant_daily` | One merchant on one payment date | `merchant_key, date_key` | Additive daily counts and amounts for agreed metrics |

The names and grains are provisional, pending source inspection and metric design.

Relationships:

- Many payments relate to one merchant through `merchant_key`.
- Many payments relate to one payment date through `date_key`.
- The daily mart aggregates the payment fact; it is not joined back to individual payments to calculate totals.

Keep card scheme, channel, device, and country codes as attributes on the payment fact initially. Create further dimensions only when they provide useful shared descriptions or hierarchies.

Candidate fact fields:

- Keys: `psp_reference`, `merchant_key`, `date_key`.
- Measure: `eur_amount`, represented as an exact decimal with precision/scale confirmed during profiling.
- Recorded indicators: `is_refused_by_adyen`, `has_fraudulent_dispute`.
- Descriptive attributes: `card_scheme`, `shopper_interaction`, `device_type`, `is_credit`, `aci`, and the separately named shopper-IP, issuer, and acquirer countries.
- Lineage: source revision, file identity, and load identifier.

Source hashes of email, IP, and card are not a verified customer master. They are unnecessary for the initial dashboard and should not be exposed there.

## 4. Rules at each layer

### Bronze: preserve evidence

Store payments with source values preserved, plus `source_file`, `source_revision`, `file_checksum`, `load_id`, and `ingested_at`. Retain the merchant JSON payload before flattening it.

Do not silently remove duplicates, reinterpret categories, or replace missing flags. Track the loaded file identity so rerunning an unchanged snapshot does not accidentally double the dataset. Capture malformed input and reconcile it to the original file.

### Silver: make records trustworthy

- Parse numeric and Boolean values explicitly; preserve unknown flags as null rather than converting them to false.
- Construct a payment date from `year` and `day_of_year`, validating leap years and bounds. Preserve the supplied hour/minute separately. Do not assume a timezone that the source does not document.
- Compare actual categories with the documentation. Do not force source values into an outdated list.
- Separate technical reload duplicates from genuine repeated or conflicting payment IDs. Resolve duplicate rules from evidence; quarantine unresolved conflicts instead of choosing an arbitrary row.
- Retain invalid rows with reasons in an exceptions model. Reconcile accepted, rejected, and documented duplicate records to the source count.
- Validate merchant uniqueness before joining. An enrichment join must not increase the payment row count.
- Retain payments with unmatched merchant attributes using a documented unknown-member policy; report missing enrichment.

### Gold: make business use consistent

Build one payment fact and the two dimensions before introducing aggregates. Use a single static merchant representation for this snapshot; do not invent historical merchant changes.

Store additive counts and amounts in reporting marts. Compute an overall rate from summed numerators and denominators, not an average of merchant percentages. Include the relevant known-status denominators and missing-status counts once metrics are agreed.

The merchant-day mart supports merchant/time analysis. Scheme, channel, device, and country drilldowns can use the payment fact with dimensions; do not expect those filters to work on an aggregate that does not retain those fields.

## 5. Acceptance checks before reporting

- Payment primary key is non-null and unique in the fact.
- Each merchant/date dimension key is unique, with fact relationships covered.
- Payment counts and EUR amounts reconcile across accepted Silver records and the fact.
- Enrichment does not multiply payment records.
- Quarantined and unknown-status records remain visible in quality reporting.
- Rates use the documented denominator and remain within valid bounds.
- Repeating the same load/build does not double counts.

These are planned checks, not tests already run.

## 6. Interpretation boundaries

The available refusal flag describes processor refusals. Its complement does not prove issuer approval or successful settlement. A fraudulent-dispute flag does not identify a final financial loss.

Use payment dates for cohort trends; the documented schema does not establish when a dispute was reported. Without that timestamp, do not claim dispute-arrival trends or equal observation windows for all cohorts.

Refused payment amount is not proven lost revenue. Comparisons reveal associations to investigate, not causal evidence that changing a payment setting will improve performance.

## 7. Repository implementation plan

At the implementation checkpoint, create a self-contained dbt project under `projects/dabstep/`, with its own `dbt_project.yml`, model paths, tests, and dependency configuration. This avoids accidentally running the existing PaySim models while learning the new pipeline.

Planned paths:

- `projects/dabstep/ingestion/`: source acquisition, manifest, and Bronze load.
- `projects/dabstep/models/staging/`: source declarations and typed staging models.
- `projects/dabstep/models/intermediate/`: validation, exceptions, and enrichment.
- `projects/dabstep/models/marts/`: dimensions, payment fact, and reporting aggregates.
- `projects/dabstep/tests/`: project-specific quality and reconciliation checks.
- `docs/dabstep/`: guided design, metric contracts, and analysis notes.

These directories and models have not been created yet. Physical schema naming will be configured explicitly when setting up dbt; folder names alone do not control Databricks schemas. Keep credentials outside Git.

## Architecture learning outcome (Stage 3 reference)

Before writing SQL, be able to explain:

1. Why the original source belongs in Bronze even if it appears clean.
2. Why Silver retains individual payments rather than only daily totals.
3. Why the payment fact and merchant-day mart have different grains.
4. Why joining merchant metadata must not change the payment count.

Current sequence: [Discovery and Scoping](01_discovery_and_scoping.md), then [Data Source Assessment](02_data_source_assessment.md), then finalise this design and the metric contracts. Implementation follows those stages.

## References

- [Adyen DABstep dataset and licence metadata](https://huggingface.co/datasets/adyen/DABstep)
- [Source files](https://huggingface.co/datasets/adyen/DABstep/tree/main/data/context)
- [Payment field documentation](https://huggingface.co/datasets/adyen/DABstep/blob/main/data/context/payments-readme.md)
- [Benchmark business manual](https://huggingface.co/datasets/adyen/DABstep/blob/main/data/context/manual.md)
- [DABstep announcement and synthetic-data clarification](https://huggingface.co/blog/dabstep)
- [Databricks medallion architecture](https://docs.databricks.com/aws/en/lakehouse/medallion)
