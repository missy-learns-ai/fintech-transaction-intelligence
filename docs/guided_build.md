# Guided build

This is a sequence of learning checkpoints. Complete and understand each checkpoint before adding the next layer.

## Repository baseline reviewed on 10 December 2026

The main branch contains 14 SQL models across staging, intermediate, core, and reporting layers, plus four singular SQL tests and YAML tests. It has no GitHub Actions workflow. The README says PaySim was loaded into Snowflake, but warehouse contents and successful dbt execution have not been independently verified.

The existing architecture is a useful starting point. Model presence does not establish that the models have built successfully or that their outputs are correct.

## Checkpoint 1 — establish the source and business contract

**Why:** A correct SQL query can still produce a misleading metric if the source meaning or row grain is wrong.

Read [the project brief](project_brief.md). Then compile [the source profile](../analyses/profile_paysim_source.sql) in your configured dbt environment and run the compiled SELECT statements in a Snowflake worksheet.

For dbt Core:

```sh
dbt debug
dbt compile
```

The compiled analysis is normally at:

```text
target/compiled/paysim_fintech_transaction_intelligence/analyses/profile_paysim_source.sql
```

In dbt Cloud, use your existing development environment to compile the analysis. Run the resulting SQL against the configured source. The raw reference currently resolves to FINTECH.RAW.PAYSIM_TRANSACTIONS. These queries are read-only and use warehouse compute.

The profile does not run automatically during dbt build. It intentionally retains raw records and reports potential problems rather than cleaning them away.

### What the four outputs teach

1. **Source summary:** Establish observed scale, simulated coverage, missingness, invalid values, and raw identifier counts.
2. **Transaction-type profile:** See concentration, zero/negative amounts, and fraud label coverage by type.
3. **Content-key audit:** Measure null and repeated values of the exact key expression currently used in staging. Repeated keys could represent duplicate ingestion or distinct events with identical attributes; do not automatically delete them.
4. **Sender recurrence:** Determine whether historical per-sender features have enough repeat observations to be meaningful.

Save aggregate results and interpretation in the project documentation. Keep the underlying transaction rows out of Git.

**Exit criterion:** Explain the source grain, time meaning, key strategy, amount semantics, fraud label provenance, and any restrictions these place on the business questions. No statistical findings are claimed until these queries run.

## Checkpoint 2 — establish a trustworthy transformation baseline

**Why:** Every downstream dashboard inherits transformation errors.

- Run source and staging tests, then build the current project in a development schema.
- Review recipient balance semantics in int_balance_validation against PaySim's documentation. Distinguish an unavailable check from a failed check.
- Decide how true source events are identified. The current content hash omits labels and can merge identical-looking events.
- Use one consistent historical window policy. Some existing windows order only by transaction_step and include same-hour peers, while others exclude the current hour. The source does not establish within-hour event order.
- Separate retrospective fraud analysis from deployable signals. Historical fraud labels cannot be assumed available at transaction time without a label-availability timestamp.
- Add assertions for one row per transaction and preserved row counts/totals through joins.

**Exit criterion:** Reconciled counts and amounts, documented exceptions, and successful tests with recorded results.

## Checkpoint 3 — build reusable business marts

**Why:** Stakeholders should share metric definitions rather than duplicate SQL.

Retain a canonical transaction fact and expose the agreed KPIs through focused marts. Document dimensions, grain, filtering, and metric numerators/denominators. Revisit customer_360 only after the recurrence profile supports it.

**Exit criterion:** The same filtered KPI agrees between a mart and an independent fact-table calculation.

## Checkpoint 4 — demonstrate repeatable operations

**Why:** Analytics engineering includes safe updates, not only a one-time transformation.

Make the environment reproducible, establish a CI check, then implement an incremental strategy if useful. Test repeated ingestion, late-arriving rows, and full-refresh parity. Replaying a historical dataset is a simulated ingestion exercise; label it accordingly. Measure runtime before choosing further optimisation.

**Exit criterion:** A documented clean build and replay/backfill exercise produce the intended stable outputs.

## Checkpoint 5 — build the visualisation

**Why:** A reader must be able to use the data product to make a decision.

Choose one BI tool. Use Power BI if you already have a suitable development environment; choose Tableau if that better matches your setup and target roles.

Proposed pages:
- **Overview:** transaction count/value, active sender accounts, trends by simulated day and type.
- **Risk review:** labelled fraud concentration and candidate-rule precision, recall, and review workload.
- **Data quality:** source coverage, applicable versus unavailable balance checks, reconciliation exceptions, and model/test status.

Filters: simulated day and transaction type. Show the data source, last successful build time, metric definitions, and the synthetic-data label. Do not imply the dataset is live.

**Exit criterion:** Every displayed number matches a documented warehouse query.

## Checkpoint 6 — package the case study

**Why:** The portfolio must show your judgment as well as the implementation.

Write a short stakeholder brief, include a dashboard walkthrough and lineage view, and document a challenge you resolved with evidence. Report observations and proposed actions separately from realised impact.

**Exit criterion:** A reviewer can understand the business question, inspect the build, verify a result, and follow your explanation of its limitations.

## First configuration correction

models/staging/_src_transaction.yml used version: 1. Resource property files support version: 2 when the key is specified. This checkpoint corrects that declaration.

Reference: [dbt property file version documentation](https://docs.getdbt.com/reference/project-configs/version).

## Current validation boundary

This checkpoint has been reviewed statically. No Snowflake queries, dbt parse/build, or BI refresh have been executed as part of this checkpoint. The next step requires the configured dbt/Snowflake development environment and the aggregate profile results.
