# Fintech Transaction Intelligence — project brief

Status: proposed business scope; data profiling and warehouse validation are pending.

## Portfolio objective

Demonstrate analytics engineering from source assessment through reliable dbt models to a business-facing dashboard. Build on this repository's Snowflake and dbt implementation.

Use PaySim for the first version because a representative simulation is acceptable for this project and the existing models already use it. Describe the data as synthetic mobile-money transactions throughout the README, dashboard, and case study. A later real-data extension would need its own source definitions and business rules.

## Business scenario

A simulated mobile-money provider needs a weekly transaction and risk review. Finance, operations, and risk analysts need consistent metrics and an auditable path from each dashboard number to its underlying records.

The proposed data product is a tested transaction fact table, reusable reporting marts, a quality report, and one dashboard with business and data-quality views.

### Decisions and questions

| Stakeholder | Question | Decision supported |
| --- | --- | --- |
| Operations lead | Which transaction types and simulated time periods account for changes in activity and transaction value? | Prioritise investigation of workload changes and unusual concentrations. |
| Risk lead | Which candidate review rules capture labelled fraud, and how much legitimate activity would they flag? | Compare review rules under an explicit hypothetical review capacity. |
| Analytics lead | Which quality or reconciliation issues materially change reported KPIs? | Decide whether a report is usable, needs a caveat, or requires a source/model correction. |

These are portfolio stakeholder scenarios, not claims of company adoption.

## Metric contract — first draft

Every rate must be recomputed from its numerator and denominator when filters change.

| Metric | Definition | Interpretation boundary |
| --- | --- | --- |
| Transaction count | Count of source transaction records admitted to the canonical fact after an explicitly documented duplicate policy | A content hash alone does not establish a true event ID. |
| Transaction value | Sum of transaction amount within the selected population | Transaction value is not company revenue. |
| Active sender accounts | Distinct sender identifiers with transactions in the selected simulated period | Do not assume these identifiers establish unique people or meaningful long-term retention. |
| Labelled fraud rate | Fraud-labelled transaction count / transaction count | A simulated dataset label, not a measured live fraud rate. |
| Fraud-labelled value share | Fraud-labelled transaction amount / total transaction amount | Not realised financial loss or preventable loss. |
| Review rate | Transactions satisfying a defined candidate rule / transaction count | Measures potential review workload. |
| Review precision | Fraud-labelled and rule-flagged transactions / all rule-flagged transactions | Evaluate on a later held-out time period if thresholds are tuned. |
| Review recall | Fraud-labelled and rule-flagged transactions / all fraud-labelled transactions | Report alongside precision and review workload. |
| Reconciliation exception rate | Failed applicable checks / transactions with an applicable check | Unknown or unavailable balances must be reported separately. |

Return null for a rate with a zero denominator. Show its numerator and denominator in supporting tables. Keep the existing source flag, proposed rule flags, and fraud labels separate.

## Scope of the first release

1. Verify the source, record count, time coverage, data types, missing values, transaction grain, and repeat-account coverage.
2. Establish staging and transaction-level models with stable identities and documented source semantics.
3. Produce a small set of reusable transaction and review-rule marts.
4. Add meaningful tests: keys, relationships, grain preservation, raw-to-fact totals, and mart-to-fact reconciliation.
5. Demonstrate repeatable builds; then add incremental loading with replay/backfill checks.
6. Build one BI dashboard with overview, risk review, and data-quality pages.
7. Publish a concise case study with measured findings, limitations, and an explanation of engineering decisions.

### Out of scope for the first release

- A production fraud detection service or automated customer decisions.
- Profitability, fee revenue, or chargeback metrics without source evidence.
- Causal claims that a dashboard or rule reduced fraud.
- Customer retention or lifecycle claims before account recurrence is profiled.
- Real-world calendar dates inferred from simulated hours.
- Streaming infrastructure or additional tools without a demonstrated requirement.

## Applying the two videos

The videos address analyst portfolios. The analytics engineering implementation below is our adaptation.

| Video guideline | Evidence this project will produce |
| --- | --- |
| Representative data | A source assessment with actual volume, coverage, missingness, and simulation limitations. |
| Executive-driven questions | Three named stakeholder decisions above. |
| Analytical frameworks | A repeatable path from source profiling to validated metrics and explanation of drivers. |
| Data best practices | Modular SQL, defined grain, tested joins, lineage, and reproducible execution. |
| Insights and impact | An evidence-based review brief with recommended investigations and explicit limitations. |
| Define scope and connect tools | A bounded release using Snowflake, dbt, GitHub, and one BI tool. |

Sources:
- [Christine Jiang, Portfolio Playbook Ep. 1, framework at 3:11](https://www.youtube.com/watch?v=-E7nMqPVmyQ&t=191s)
- [Christine Jiang, Portfolio Playbook Ep. 2, data selection at 3:09 and scope at 7:29](https://www.youtube.com/watch?v=HfPPuSGkRK0&t=189s)
- [PaySim creator's description](https://github.com/EdgarLopezPhD/PaySim)

## Definition of done

A reviewer can reproduce the build in a configured environment, trace a dashboard metric to the source, see tests demonstrate that totals are preserved, and understand one useful finding plus its limitations. Record observed run times and test outcomes; do not claim improvements or business savings without a measured baseline.
