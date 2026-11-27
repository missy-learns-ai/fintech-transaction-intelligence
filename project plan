# Fintech Transaction Intelligence Project Plan

**IBM TabFormer • Python • Databricks Free Edition • Delta Lake • dbt Core • SQL • Tableau Public • Git/GitHub**  
**Prepared for Aayush | Project Revamp | Updated 27 November 2026 | Version 2**

**Revision:** Confirmed the technology stack, clarified the relationship between Databricks and Delta Lake, and aligned the learning milestones with the agreed architecture.

## 1 Purpose and intended outcome

Build an end-to-end analytics engineering project using IBM TabFormer synthetic credit-card transactions, Python ingestion, Databricks with Delta Lake storage, and dbt Core/SQL transformations. The project will turn source records into tested, documented business datasets and three interactive Tableau Public dashboards, with code and documentation versioned in Git/GitHub.

The learning objective is to understand the full flow: translate a business question into data requirements, inspect the source, ingest it reproducibly, transform it with dbt, model facts and dimensions, define consistent metrics, validate results, and communicate a useful analytical story.

The portfolio objective is to explain both how the solution works and what the analysis reveals. Completion means having a working pipeline, evidence that its numbers are trustworthy, and a concise case study supported by the dashboards.

This document is the planning baseline. Dataset selection and the main architecture are decided. Exact source coverage, row counts, field meanings, and implementation details will be confirmed during profiling. No migration or dashboard implementation is included in this planning stage.

## 2 Business scope

The audience is a hypothetical payments operations and risk team. The central question is:

**Where are recorded payment errors concentrated, how does customer activity vary, and which transaction segments carry disproportionate fraud exposure?**

| Analytical area | Business questions | Intended decisions |
| --- | --- | --- |
| Payment activity and errors | How do transaction counts and positive transaction values change? Which methods and merchant categories have higher recorded error rates? | Prioritize investigation of payment friction in sufficiently large segments. |
| Customer behavior | How often do customers transact? How concentrated is activity? How does participation change across months and payment methods? | Identify behavioral segments and opportunities for further investigation. |
| Fraud patterns | Where are fraud-labelled records concentrated? Are high-volume segments also high-rate segments? | Prioritize review using both absolute exposure and rates. |
| Transaction trends | How do activity, errors, and fraud vary by calendar period and observed hour? | Distinguish recurring patterns from small-sample fluctuations. |

Payment performance will mean recorded activity and errors. An empty error field is not proof of settlement. Fraud-labelled value is not confirmed financial loss.

The initial release will not claim payment approval rates, settlement latency, chargeback rates, revenue, customer lifetime value, or production fraud-detection accuracy. These require additional fields or a different evaluation design. Synthetic results illustrate an analytical method; they do not establish current market behavior.

## 3 Source and data scope

Use the public transaction archive linked by the [IBM TabFormer repository](https://github.com/IBM/TabFormer). IBM describes approximately 24 million records and provides a Git LFS archive plus an alternative download link. We need its data, not its transformer training environment. [1]

Expected fields include customer and card identifiers, calendar components, time, amount, payment method, merchant identifier/location/category, recorded errors, and a fraud label. IBM's data-loading code references these transaction concepts. Confirm the actual header and meanings in the downloaded archive before locking the source contract. [2]

Do not assume separate customer profiles, card-brand attributes, or demographic files are bundled with this archive. The initial dimensions will use information actually available in the transactions. Any later supplementary source must have verified compatible keys and provenance.

### Profiling requirements

Record the source URL, archive/member checksums, version or retrieval date, schema, total rows, minimum and maximum dates, fraud distribution, error vocabulary, missing values, duplicate-looking records, and amount signs. Check customer recurrence, card-key uniqueness within customers, merchant attributes across locations, timestamp precision, and error fields containing multiple labels.

Confirm dataset-specific reuse terms and attribution for the exact download before publishing extracts. A repository's code license should not automatically be treated as the data license.

### Manageable data volume

Use the most recent complete 12 calendar months available in the source for the first portfolio release, subject to profiling. Retain an additional 90 days before that window only for historical features; mark those rows as context and exclude them from dashboard reporting totals.

For development, select a deterministic set of approximately 100 customers and keep their complete histories within the selected period and context window. Store the seed and selected IDs. Avoid taking the first rows of a customer-sorted file or oversampling fraud for business dashboards.

For the final release, aim to use all customers within the chosen reporting window. If compute or workbook performance requires a smaller population, retain a documented customer sample with complete histories and disclose it. Exact scale will be selected after a small performance check, not assumed from the source's total size.

## 4 Architecture and responsibilities

The flow is source acquisition, raw landing, Bronze records, Silver standardization, Gold facts and dimensions, analytical marts, and Tableau extracts.

### Confirmed technology stack

| Technology | Responsibility | What you will learn |
| --- | --- | --- |
| Python | Download or read the archive, inspect the source, select the agreed scope, preserve raw fields, attach stable source identity, and prepare upload files. | Why ingestion is separate from transformation and how to make a rerun reproducible. |
| Databricks Free Edition | Provide the managed workspace and compute for ingestion notebooks, SQL transformations, and analytical queries. Its SQL warehouse executes the SQL submitted by dbt. | How processing, storage, and transformation tooling fit together. |
| Databricks managed volume | Retain source files, prepared files, and export artifacts with a manifest. | How files differ from database tables. |
| Delta Lake | Store materialized Bronze, Silver, and Gold tables as Parquet data files with a transaction log in managed cloud object storage. | Reliable table writes, schema enforcement, table history, and the distinction between files and tables. |
| dbt Core + `dbt-databricks` + SQL | Build Silver standardization models and Gold facts, dimensions, marts, and export models inside Databricks. | Model dependencies, reusable SQL, grain, keys, dimensional modeling, and aggregation. |
| dbt tests and documentation | Validate keys, relationships, accepted values, and business rules; document model dependencies and KPI definitions. | Data quality, reconciliation, and traceable definitions. |
| Tableau Public | Use exported Gold data to publish three interactive dashboards with filters, comparisons, and explanatory annotations. | Visual analysis, correct aggregation, extract refreshes, and storytelling. |
| Git + GitHub | Version code, definitions, documentation, and the implementation history. | Reproducibility and reviewable development. |

IBM TabFormer is the source dataset. Tableau Public is the confirmed visualization tool. The stack uses open-source components, including Python, Delta Lake, and dbt Core, within the proprietary Databricks and Tableau Public products; it is not a fully open-source deployment.

### How Databricks and Delta Lake work together

A lakehouse is the architectural approach. Delta Lake, the open-source storage framework at [delta.io](https://delta.io/), supplies reliable table storage. Databricks provides the managed environment and computing resources that read and write those tables. The physical data files live in cloud object storage. Delta Lake can also be used outside Databricks, but this project uses it within Databricks. [8][9]

For example, a Python notebook runs on Databricks compute and loads source records into a Bronze Delta table. dbt then submits SQL to the Databricks SQL warehouse to produce Silver and Gold models. Each materialized Delta table has Parquet data files and a transaction log that tracks its committed versions. There is no separate Delta Lake account or hosted service to configure for this setup. [3][8][9]

The medallion layers describe the purpose and readiness of the data:

- **Bronze:** Original transaction records with stable source identity and ingestion metadata.
- **Silver:** Cleaned, typed, standardized, and validated transactions, plus normalized error records.
- **Gold:** Transaction facts, dimensions, KPI marts, and dashboard export models.

Physical tables in all three layers use Delta Lake. Lightweight intermediate dbt models may be views where appropriate; views do not create a separate stored copy of the data.

### Environment and namespaces

dbt Core will run locally through the Databricks adapter. It generates and executes SQL in Databricks; it does not perform the initial extraction and loading. Use a separate project environment and pin compatible versions after verifying the connection. [3]

Plan to use the existing `workspace` catalog, subject to confirming access:

| Namespace | Contents |
| --- | --- |
| `workspace.fintech_ops` | Raw and export volumes, source manifest, ingestion run metadata, and quality summaries. |
| `workspace.fintech_bronze` | Raw card-transaction records. |
| `workspace.fintech_silver` | Standardized transactions, normalized error records, historical features, and invalid-record reporting. |
| `workspace.fintech_gold` | Facts, dimensions, analytical marts, and export models. |

Use dbt's normal schema naming deliberately: target schema `fintech` with custom schemas `silver` and `gold` resolves to `fintech_silver` and `fintech_gold`. Separate development targets can add a personal prefix. Verify generated relation names before building. [4]

Databricks Free Edition currently provides quota-limited serverless compute and one small SQL warehouse. Begin with low dbt concurrency, materialize expensive reused transformations, and use bounded data. Local source acquisition is the fallback if workspace outbound access cannot reach the download host. [5]

### File and execution choices

Keep the original source representation for traceability. Parquet may be used for prepared uploads because it preserves types and supports efficient reading. A prepared Parquet file is not yet a Delta table: loading it into a Delta table adds the table's transaction log and management behavior. CSV is the initial exchange format from validated Gold export models to Tableau Public. [8]

The first pipeline will run in an explicit sequence: ingest, build and test with dbt, generate documentation, reconcile outputs, then export. An export is permitted only from a successful validated run. Scheduling and a replay of additional batches are later exercises after the full-refresh baseline works.

## 5 Data model

The core fact grain is **one ingested source transaction record**. The source may not supply a transaction ID. Create a stable record key from the original file identity and parsed-record ordinal before splitting files or filtering data. A content hash can detect identical-looking rows, but should not silently collapse them.

| Model | Grain and key | Purpose |
| --- | --- | --- |
| `fct_card_transactions` | One source transaction record; stable transaction key. | Amounts, timestamp, dimension keys, error indicator, fraud label, and approved historical features. |
| `dim_customer` | One source customer identifier. | Customer identity and documented stable attributes available from the source. |
| `dim_card` | One customer plus source card identifier. | Prevent collisions when card numbers are only unique within a customer. |
| `dim_merchant` | One source merchant identifier. | Merchant identity; treat encoded names as identifiers. |
| `dim_merchant_category` | One merchant category code. | Category grouping, with labels from a documented reference if available. |
| `dim_date` | One calendar date. | Day, month, quarter, year, and calendar comparisons. |
| `dim_payment_method` | One normalized source payment-method value. | Consistent channel or method filtering. |
| `dim_error` | One normalized recorded error label. | Explain error categories. |
| `bridge_transaction_errors` | One unique transaction and error-label pair. | Support transactions containing multiple errors without duplicating the fact. |

Location remains a transaction-level attribute initially. Do not force a merchant with several locations into one arbitrary city. Build a location dimension only if profiling establishes a consistent location key.

Customer spending and activity summaries belong in marts, not as supposedly permanent customer attributes. Describe first and last activity as observed within the available period. Do not label first observed activity as customer acquisition or the observed-period totals as lifetime value.

### Planned analytical marts

- `mart_payment_daily`: one date, payment method, and merchant category; additive transaction, amount, error, and fraud components.
- `mart_customer_monthly`: one customer and calendar month; activity, spending measures, and error/fraud exposure.
- `mart_merchant_monthly`: one merchant and calendar month; activity and rates with explicit denominators.
- `mart_fraud_segments`: one month, payment method, merchant category, and amount band; labelled counts and exposure.
- `export_tableau_transactions`: one reporting-period transaction with the descriptive fields needed by the dashboards.
- `export_tableau_errors`: one transaction and error label, for the error-detail view.

Retain the existing dbt layer pattern while rewriting PaySim-specific logic. Balance reconciliation and sender/recipient models have no direct equivalent in the chosen card dataset.

## 6 KPI contract

All metrics use the selected reporting period and population. Invalid records and context-window rows must be accounted for separately. Unknown labels are reported rather than silently treated as non-fraud.

| KPI | Definition | Interpretation |
| --- | --- | --- |
| Transaction records | Count of valid reporting-period transaction records. | Observed records, not proven settled purchases. |
| Positive transaction value | Sum of amounts greater than zero. | Gross positive recorded value, including records with errors unless filtered. |
| Negative transaction value | Absolute value of the sum of amounts below zero. | Report separately; confirm source meaning before calling these refunds. |
| Average positive amount | Positive transaction value divided by positive-amount record count. | Avoid netting negative records into a purchase average. |
| Recorded error rate | Transactions with at least one recorded error divided by all valid transaction records. | Count a transaction once even if it has several error labels. |
| Error-category share | Distinct transactions with an error label divided by transactions with any error. | Shares can exceed 100% when combined because categories can overlap. |
| Active customers | Distinct customers with a transaction in the selected period. | Not additive across dates, methods, or categories. |
| Transactions per active customer | Transaction records divided by active customers. | Uses the same filters in numerator and denominator. |
| Repeat-active customer rate | Customers with at least two records divided by active customers in the selected period. | Observed activity, not retention or loyalty. |
| Fraud rate by count | Fraud-labelled records divided by records with a known fraud label. | Report label coverage alongside the rate. |
| Fraud positive-value share | Positive value on fraud-labelled records divided by positive value on records with known labels. | Exposure in the data, not realized loss. |
| Month-over-month change | Current complete-month metric divided by prior complete-month metric, minus one. | Return unavailable when the prior value is zero or missing. |

Return null for undefined ratios. In Tableau, calculate rates from sums of their components, never by averaging precomputed group rates. Keep core transformations and component definitions in dbt; Tableau expressions should implement the documented aggregation rules.

Preserve amount signs and use decimal amounts. Confirm currency interpretation before adding currency symbols. Preserve the source's observed timestamp convention; do not invent UTC offsets when the source provides no timezone.

Historical features must use only earlier timestamps. When records tie at the source timestamp precision, exclude the tied timestamp from prior-history calculations unless an actual sequence exists. Do not treat arbitrary file ordering as event ordering. Fraud labels stay as analytical outcomes, not inputs to a predictive risk score.

## 7 Guided milestones

Each milestone follows the same learning cycle: explain the concept, build a small piece, inspect the result, test it, and explain the decision in your own words. Progress follows completion criteria rather than a fixed calendar.

### Milestone 1 Understand the source and finalize the data contract

**Build:** A source inventory, profiling report, data dictionary, reporting-window decision, sampling manifest, and attribution note.

**Learn:** Dataset grain, missing data, realistic scope, synthetic data limitations, and the distinction between an observed field and an assumed business meaning.

**Complete when:** We can explain every field used by a KPI, identify repeated customer histories, and state exactly which records belong in the final analysis.

**Explain back:** Which business questions can this dataset answer, and which claims would go beyond the evidence?

### Milestone 2 Establish the Databricks and dbt environment

**Build:** An isolated Python/dbt Core project environment, the `dbt-databricks` connection, Databricks namespaces and volumes, a secret-free profile example, dependency pins, and a small model materialized as a Delta table.

**Learn:** Catalogs, schemas, volumes, compute, adapters, authentication, development targets, and the different roles of Databricks and Delta Lake.

**Complete when:** dbt can connect to the SQL warehouse, the small model resolves into the intended project schema, and its table metadata confirms the Delta format.

**Explain back:** Where does the SQL run, where do the files live, what does Delta Lake add, and what does dbt manage?

### Milestone 3 Create reproducible Bronze ingestion

**Build:** Source acquisition/preparation, a raw Delta table, stable record IDs, ingestion metadata, and a rerun procedure.

**Learn:** Provenance, raw preservation, manifests, idempotency, and how committed writes appear in Delta table history.

**Complete when:** Source and Bronze counts reconcile for the selected scope; loading the same batch again does not add duplicate records.

**Explain back:** How can another person reproduce the same input population?

### Milestone 4 Build and test the Silver layer

**Build:** dbt Silver models for typed transactions, normalized methods and fraud labels, parsed error records, explicit invalid-record handling, and focused data-quality tests. Materialize stored outputs as Delta tables.

**Learn:** Staging, SQL transformations, null semantics, data contracts, and reusable models.

**Complete when:** Every Bronze row is accounted for as valid or invalid, required types and accepted values are tested, and multiple error labels are parsed correctly.

**Explain back:** Why do standardization and quality checks belong before business aggregation?

### Milestone 5 Build the dimensional Gold layer

**Build:** Gold Delta tables for the transaction fact, dimensions, and error bridge, plus a documented relationship diagram.

**Learn:** Fact grain, composite and surrogate keys, relationships, and one-to-many join risks.

**Complete when:** Fact keys are unique, required foreign keys resolve, and joins to each dimension preserve transaction counts and amounts.

**Explain back:** Why would joining raw error rows to the fact inflate transaction totals?

### Milestone 6 Standardize KPIs and analytical marts

**Build:** The metric dictionary, four marts, export models, dbt documentation, and reconciliation queries.

**Learn:** Additive versus non-additive measures, denominator selection, business tests, and lineage.

**Complete when:** Mart totals reconcile with the fact under identical filters; all blocking tests pass; metric definitions are consistent across datasets.

**Explain back:** Why can daily active customers not be summed to get monthly active customers?

### Milestone 7 Create the Tableau experience

**Build:** Three Tableau Public dashboards covering payment activity and errors, customer behavior, and fraud patterns, with shared definitions, documented filter behavior, and a CSV export/extract refresh procedure from validated Gold models.

**Learn:** Visual selection, dashboard interaction, comparison baselines, and honest annotation.

**Complete when:** Each KPI matches a saved SQL check for the same filters, interactions behave as described, and the workbook performs acceptably on the final data scope.

**Explain back:** Which chart best supports each question, and what could mislead a viewer?

### Milestone 8 Tell the story and package the project

**Build:** A concise case study, three to five supported findings, recommendations, limitations, dashboard screenshots, a reproducible README, and a five-minute walkthrough.

**Learn:** Separating evidence from interpretation, choosing a central narrative, and explaining technical decisions to a nontechnical audience.

**Complete when:** Every finding traces to a query or dashboard view, the project can be rerun using its instructions, and you can explain one transaction from source to dashboard.

**Explain back:** What did the analysis reveal, why should the audience care, and what would you investigate next?

## 8 Dashboard and story design

| Dashboard | Main visual elements | Intended story |
| --- | --- | --- |
| Payment activity and errors | Monthly activity trend, payment-method mix, error rate by category with counts, and error-reason detail. | Establish the baseline and locate concentrated payment friction. |
| Customer behavior | Monthly active customers, transaction-frequency distribution, spending concentration, and method preference. | Show how activity differs across customers without inventing demographics. |
| Fraud patterns | Fraud counts and rates by method/category, amount bands, temporal patterns, and labelled value exposure. | Separate large volumes from elevated rates and identify segments worth reviewing. |

Use date, method, and category filters only where the underlying data supports them. Clearly label source-specific filters that do not apply to every worksheet.

Start Tableau with a lean transaction-grain CSV extract for correct distinct counts and flexible filters. Use the error export as a separate related/detail source with distinct-transaction measures. Use monthly marts for clearly defined period summaries and reconciliation. Do not join aggregate marts back onto transaction rows and sum repeated measures.

Tableau Public uses extracts rather than live connections; CSV refreshes require updating and republishing the workbook. Public content must contain only data appropriate for publication. [6] Display dataset provenance, synthetic-data context, selected period/population, and extract date.

### Story structure

1. **Context:** Explain the business question, synthetic source, and scope.
2. **Baseline:** Establish activity, value, error rate, fraud rate, and denominators.
3. **Investigation:** Compare meaningful segments and follow the strongest patterns.
4. **Evidence:** Support each finding with a chart, count, rate, and reproducible query.
5. **Implication:** Recommend a proportionate next investigation or operational review.
6. **Limitations:** Explain sampling, missing lifecycle data, synthetic behavior, and uncertainty.

Potential hypotheses include differences in recorded errors across payment methods, differences between volume leaders and fraud-rate leaders, and changes in customer activity following recorded errors. These are questions to investigate, not predetermined findings. Any post-error analysis needs an observation window and comparable follow-up coverage; association alone does not establish a causal effect.

## 9 Repository migration plan

The reviewed PaySim repository contains 14 SQL models, model documentation/tests, and four custom SQL tests. Preserve its useful structure and development history while replacing its source-specific assumptions. [7]

| Existing area | Planned change |
| --- | --- |
| README and project documentation | Replace the Snowflake/PaySim architecture, stale status, business definitions, and setup instructions with the agreed IBM/Python/Databricks/Delta Lake/dbt/SQL/Tableau Public stack. |
| dbt project and connection configuration | Use dbt Core with `dbt-databricks`, explicit schema mapping, Delta table materializations, compatible dependencies, and a secret-free profile example. |
| Source definition | Point to the Bronze card-transactions table and validate properties-file syntax. |
| Staging model | Rebuild for card fields, decimal amounts, calendar timestamps, source keys, errors, and fraud labels. |
| Balance validation | Retire; the selected source does not provide the PaySim balance fields. |
| Customer and recipient models | Redesign around customers, cards, merchants, and transaction locations. |
| Velocity and fraud-signal models | Revisit historical windows; keep labels separate and make exploratory signals optional. |
| Fact, dimensions, and marts | Implement the new grains and KPI contract. |
| Tests and dashboard exposures | Replace source-specific assertions; document the actual Tableau assets when created. |
| Ingestion and exports | Add reproducible scripts, manifests, run instructions, and export validation. |

Suggested documentation includes `project_plan`, `architecture`, `source_profile`, `data_dictionary`, `metric_dictionary`, `model_grains`, `runbook`, and `analytical_story`. Keep raw datasets and credentials out of Git.

Use a migration branch during implementation and preserve the PaySim state in repository history. GitHub changes begin in the implementation stage.

## 10 Definition of done

- The chosen population and reporting period are reproducible from the documented source.
- Raw ingestion can be rerun without unintended duplication.
- Bronze, Silver, and Gold responsibilities are visible in the implementation.
- Materialized tables in the three layers use Delta Lake; documentation distinguishes the Databricks platform, compute, managed file storage, and Delta table storage.
- Facts and dimensions have documented grains and tested relationships.
- Invalid records, unknown labels, and negative amounts are handled explicitly.
- dbt builds successfully and all blocking tests pass.
- Fact, mart, and Tableau metrics reconcile under identical filters.
- Three interactive dashboards answer the stated business questions.
- The case study contains three to five evidence-backed findings with appropriate caveats.
- The repository includes setup, execution, testing, export, and refresh instructions.
- A five-minute walkthrough demonstrates the architecture, one data-quality decision, one modeling decision, and the main analytical story.
- You can explain the flow without relying on memorized commands.

The first implementation step is Milestone 1: obtain the IBM archive and produce a source profile. This resolves data-dependent details before the PaySim models are rewritten.

## References

Baseline sources checked on 26 November 2026; Delta Lake and Databricks architecture references added on 27 November 2026. Platform capabilities may change; recheck setup-specific documentation when implementing.

1. [IBM TabFormer repository and dataset instructions](https://github.com/IBM/TabFormer), including the [credit-card archive instructions](https://github.com/IBM/TabFormer/tree/main/data/credit_card).
2. [IBM TabFormer transaction loader](https://github.com/IBM/TabFormer/blob/main/dataset/card.py). Used to identify expected transaction concepts; the archive itself remains authoritative.
3. [Databricks connection to dbt Core](https://docs.databricks.com/aws/en/partners/prep/dbt).
4. [dbt custom schema naming](https://docs.getdbt.com/docs/build/custom-schemas).
5. [Databricks Free Edition limitations](https://docs.databricks.com/aws/en/getting-started/free-edition-limitations).
6. [Tableau Public FAQ](https://help.tableau.com/current/pro/desktop/en-us/public_faq.htm).
7. [Existing fintech project at reviewed commit d0b9598](https://github.com/missy-learns-ai/fintech-transaction-intelligence/tree/d0b9598eb2e6ea858e9d3b8afcfbe39b40ea5f50).
8. [Delta Lake official project](https://delta.io/) and [What is Delta Lake in Databricks?](https://docs.databricks.com/aws/en/delta/).
9. [Databricks lakehouse architecture](https://docs.databricks.com/aws/en/lakehouse/).

