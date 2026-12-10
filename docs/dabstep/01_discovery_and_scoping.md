# Stage 1 — Discovery and Scoping

Status: version 1 scope baseline for the guided portfolio project. Source assessment is next; no profiling results or implemented models are claimed.

## Project context

Payment Operations Analytics Platform uses Adyen DABstep to demonstrate analytics engineering with Databricks, dbt Core, and a business dashboard.

The stakeholder scenario is fictional: a payments operations team supports multiple merchants and has limited capacity for investigations. Its weekly review needs a consistent way to identify material refusal and fraudulent-dispute patterns and explain why a particular merchant or segment deserves attention.

DABstep's authors state that the data and merchant performance are synthetically generated. Findings will describe the benchmark and illustrate decisions; they will not be presented as actual Adyen or merchant performance.

## Stakeholder and decision

| Item | Scope decision |
| --- | --- |
| Primary stakeholder | Head of Payment Operations |
| Supporting stakeholder | Risk Operations lead |
| Decision | Select and assign a small shortlist of merchant/segment investigations |
| Review format | Weekly business review demonstrated retrospectively on the available historical snapshot |
| Expected action | Investigate a payment pattern, request additional evidence, or monitor it |
| Delivery | Reproducible metrics, dashboard drilldowns, and a short investigation brief |
| Data currency | Static snapshot; latest available payment date and extraction date must be visible |

A weekly review is the business scenario, not a promise of weekly new source data. Historical dispute flags may reflect later information; without notification timestamps, the demonstration is retrospective and cannot reproduce what an executive actually knew on each historical date.

## Executive-driven question

> Which merchants and payment segments should Payment Operations investigate first, based on the concentration and persistence of processor refusals and fraudulent-dispute indicators?

The business objective is to direct investigation effort toward material payment friction and risk exposure. The project measures prioritisation evidence; it does not claim that a dashboard itself reduces refusals or losses.

| Supporting question | Decision supported | Required evidence |
| --- | --- | --- |
| Where are processor refusals disproportionately concentrated? | Choose merchants and segments for payment-friction investigation | Refusal counts, known-status denominators, recorded EUR amounts, comparable cohorts, and payment dates |
| Where are fraudulent-dispute indicators concentrated? | Choose merchants and segments for risk review | Flag counts, known-status denominators, associated payment value, and cohort limitations |
| Which patterns warrant attention first? | Assign a shortlist to Payments or Risk Operations | Materiality, rates, persistence where observable, sample size, and data-quality confidence |

An investigation is a request to examine a pattern, not an instruction to weaken fraud rules, reroute payments, or change merchant classification.

## Analytical approach

1. Establish portfolio and merchant baselines for a common observed period.
2. Segment by merchant, channel, card scheme, and separately identified country roles. Device and ACI analysis are secondary, if they add evidence and pass source assessment.
3. Compare rates alongside counts and amounts, accounting for differences in merchant/channel composition.
4. Distinguish isolated spikes from recurring patterns where the available time coverage permits it.
5. Produce a small shortlist supported by the evidence and its limitations.

Rankings must show their selection criteria. Do not invent a composite risk score or a universal refusal threshold before understanding the distributions. Final reporting period, minimum sample size, comparison cohorts, and prioritisation thresholds are open decisions to be resolved after source assessment.

## Candidate metric definitions

These definitions specify the intended business meaning. Stage 2 must establish that their required fields and grains are usable; the final metric contract follows that evidence.

| Metric | Proposed definition |
| --- | --- |
| Payment count | Number of distinct validated payment records at the agreed grain |
| Recorded payment value | Sum of valid EUR payment amounts; not revenue or settled value |
| Processor refusal rate | Records with refusal flag true divided by records with a known refusal flag |
| Fraudulent-dispute flag rate | Records with dispute flag true divided by records with a known dispute flag |
| Associated flagged value | Sum of valid payment amounts on records with the relevant flag true |
| Data coverage | Counts of invalid, unmatched, missing-status, and missing-amount records relevant to each metric |

For the two rates, the intended population is the selected payment cohort with a known corresponding status. The dispute-flag rate is not a network chargeback rate or a rate over confirmed settled payments. Null flags are excluded from that rate's denominator and separately reported; they are not false.

Calculate combined rates from summed numerators and denominators. A mean of merchant rates is a different measure and must not silently replace the portfolio rate.

Payment-date cohorts are available in the documented schema; dispute arrival dates and outcome maturity are not established. The final contract must disclose any unequal observation windows it cannot resolve.

## Scope boundaries

### In scope for version 1

- The DABstep payment file, merchant metadata, and the documentation needed to interpret them.
- Merchant-category enrichment only if the join is supported and helps an executive question.
- Batch processing of a pinned source snapshot.
- Refusal and fraudulent-dispute indicators, with count/value context.
- Merchant, channel, scheme, geography, and observed-period comparisons.
- Visible data-quality limitations and reproducible metrics.

### Outside version 1

- Live transaction processing, streaming alerts, or production integrations.
- Fee optimisation, refunds, retry recovery, settlement, or bank reconciliation.
- Customer identification, individual profiling, or predictive fraud scoring.
- Causal claims about changing authentication or payment routing.
- Financial savings or conversion uplift presented as realised outcomes.

The discovery questions determine the data needed. The earlier Silver/Gold table sketches remain design hypotheses until assessment validates them.

## Success criteria

The finished project should let a reviewer:

1. Identify a merchant/segment worth investigating and explain the supporting numerator, denominator, amount context, and period.
2. Drill from the overview to the contributing segment without inconsistent totals.
3. See missing coverage, exclusions, small samples, and evidence limitations.
4. Trace a displayed metric to documented transformations and the pinned source version.
5. Reproduce the result from the documented pipeline.

These are product acceptance criteria, not fabricated commercial impact targets. Performance targets will be set only after measuring the workload and available compute.

## Completion and handoff

Discovery v1 establishes the stakeholder, decision, main question, analytical approach, scope, and acceptance criteria.

Next is [Stage 2 — Data Source Assessment](02_data_source_assessment.md). Its job is to confirm which questions are fully supported, partly supported, or unsupported. Unsupported questions will be narrowed before the architecture and model are finalised.

No development implementation is part of this discovery checkpoint.

## Sources

- [Adyen DABstep dataset](https://huggingface.co/datasets/adyen/DABstep)
- [Payment field documentation](https://huggingface.co/datasets/adyen/DABstep/blob/main/data/context/payments-readme.md)
- [DABstep announcement, including synthetic-data clarification](https://huggingface.co/blog/dabstep)
