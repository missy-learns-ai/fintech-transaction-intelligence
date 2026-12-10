# Stage 2 — Data Source Assessment

Status: assessment plan only. The source files have not been profiled in this project. Every item below is pending unless explicitly described as publisher documentation.

Input: [Discovery and Scoping v1](01_discovery_and_scoping.md).

Outcome: an evidence-backed source assessment, a question-to-field map, and confirmed or revised keys/grains. Architecture and implementation follow this stage.

## 1. Source inventory and provenance

Use the relevant files from [data/context](https://huggingface.co/datasets/adyen/DABstep/tree/main/data/context), not benchmark submissions.

For each selected file, record:

- Publisher, URL, source revision, checksum, licence, and download time.
- File format, byte size, encoding, row/object count, and parse failures.
- Extract/snapshot date if supplied; keep this distinct from our download time and payment dates.
- Documentation version and discrepancies against observed fields or values.
- Intended use and the executive questions it supports.

Start with payments and merchant metadata. Inspect supporting category data only when enrichment is needed. Avoid expanding the scope to all files merely because they are available.

## 2. Profile the data

| Area | Evidence to collect |
| --- | --- |
| Volume | Exact raw and parsed counts; file size; counts by merchant and observed period |
| Nulls | Null and blank counts/percentages per field; distinguish literal null-like strings; inspect co-missingness |
| Duplicates | Exact duplicate rows; repeated candidate keys; conflicting values under the same key |
| Cardinality | Distinct counts; key uniqueness; category frequencies; rare values |
| Distributions | Amount min/max, quantiles, zeros, negatives, precision/scale, and outliers; flag frequencies and cross-tabulations |
| Time | Earliest/latest date; valid day-of-year/hour/minute; leap-year handling; gaps and incomplete periods; timezone evidence |
| Nested structures | JSON object/array shapes, attribute types, missing keys, and flattening implications |

Preserve evidence before cleaning. Do not assert that a field is invalid solely because it differs from an example in the README. Report flags and quality counts without printing identifier values into public outputs.

## 3. Relationships, keys, and grain

| Candidate relationship or key | Validation needed |
| --- | --- |
| Payment grain and `psp_reference` | Non-nullness, uniqueness, repeated-key meaning, and snapshot boundaries |
| Merchant identifier | Actual source field, uniqueness, stable format, and collision checks after normalisation |
| Payments to merchant metadata | Join coverage, unmatched records, fan-out, and before/after count and amount reconciliation |
| Merchant category, if used | Key types, lookup uniqueness, orphan keys, and validity of the interpretation |
| Payment date | Deterministic reconstruction and coverage for a future date dimension |

The documentation's identifier descriptions are hypotheses to test, not database constraints already demonstrated.

Document grain for each selected source and each proposed output. Classify relationships as one-to-one, many-to-one, or many-to-many using evidence. Do not drop payment records simply to make a join look complete.

## 4. Quality and change behaviour

For every finding, record evidence, affected count/percentage, impacted executive question, severity, proposed treatment, and a validation check.

Use four distinct statuses: observed issue, potential risk, not observable from this snapshot, and not applicable with a reason.

| Topic | What to investigate | Limit of a single snapshot |
| --- | --- | --- |
| Late-arriving data | Source event time versus source availability/ingestion time; dispute notification and update timestamps | Old payment dates are not evidence of late arrival. Our download timestamp cannot measure upstream arrival lag |
| Soft deletes | Deletion/status markers, tombstones, extract rules, and revision history | Missing rows or absent deletion columns do not prove that the operational source never deletes data |
| Schema drift | Current columns, types, JSON shapes, optional fields, and category baseline; compare later revisions when available | One version establishes a baseline, not a measured history of drift |
| Corrections | Update timestamps, version fields, or differences between snapshots | Do not assume append-only behaviour without evidence |
| Fraud-label maturity | Notification dates, observation cutoff, and label-update rules | A current flag may not represent what was known at payment time |

Pin the assessed source version. Design any future replay of late arrivals, updates, or deletes as an explicitly labelled simulation, separate from observed source findings.

## 5. Access, security, and compliance assessment

DABstep is publisher-described synthetic data. Record that provenance and inspect the files; do not infer privacy status only from field names or the fact that the files are public.

The payment documentation describes hashed email, IP, and card fields. For real data, hashing or pseudonymisation does not automatically remove GDPR applicability when people remain identifiable. The European Commission explains this distinction; this project must not claim legal compliance merely because a checklist exists.

| Area | Assessment output / proposed project treatment |
| --- | --- |
| Data classification | Field inventory: identifier-like, potentially identifying, financial measure, or ordinary descriptive attribute; record the synthetic provenance |
| Minimisation | Identify fields required by the scoped questions; exclude email/IP/card hashes from reporting marts and public dashboard exports |
| Access | Document who needs source, transformation, and reporting access; propose developer access to raw data and read-only Gold access for BI |
| Credentials | Keep tokens/passwords outside Git and notebook output; confirm the supported secret mechanism during setup |
| Publication | Code, documentation, and suitable aggregate results in GitHub; no raw transaction files or identifier samples |
| Licence | Preserve publisher attribution, source links, licence/version information, and transformation notes |
| GDPR applicability | Record whether any data relates to identifiable individuals and the processing context; if real personal data is found, resolve lawful-use and protection requirements before further use |
| Retention | Define purpose, owner, duration/review date, and deletion process for downloaded files, database copies, exports, logs, and backups; duration remains pending this assessment |
| Deletion design | Include historical table versions/caches and exports in the review; deleting a current table alone may not remove all copies |
| Auditability | Keep source manifests, quality summaries, and transformation lineage without unnecessary identifiers |

Data minimisation and storage limitation are recognised GDPR principles. They inform the review; no universal retention period is being asserted here.

## 6. Required deliverables

1. Source inventory and version/checksum manifest.
2. Profiling report with measured counts, percentages, and distributions.
3. Relationship/grain map with tested candidate keys and join coverage.
4. Issue and change-risk register with evidence and treatment decisions.
5. Access/classification/retention assessment with unresolved items clearly marked.
6. Question-to-field feasibility map.

Feasibility map template:

| Executive question | Required fields | Coverage and limitations | Status |
| --- | --- | --- | --- |
| Refusal concentration | Payment identity, merchant/segment, amount, refusal flag, payment date | Pending assessment | Pending |
| Dispute-flag concentration | Payment identity, merchant/segment, amount, dispute flag, cohort date and observation evidence | Pending assessment | Pending |
| Investigation priority | Supported metrics above, sample sizes, comparable cohorts, and quality indicators | Pending assessment | Pending |

## 7. Exit criteria

Proceed to final architecture and modelling when:

- Every selected source has a documented grain and tested candidate key or an explicit key-resolution plan.
- Required joins have measured coverage and a documented strategy for unmatched/duplicate keys.
- Metric populations, time coverage, and missingness are understood.
- Blocking quality or access issues have a resolution; other risks are explicitly accepted within the project scope.
- Each executive question is classified as fully supported, partly supported, or unsupported.
- The classification, permitted publication fields, access plan, and retention decision are documented.

A failed feasibility check leads to narrowing the question or revising the source scope, rather than inventing fields or outcomes.

## References

- [Dataset and licence metadata](https://huggingface.co/datasets/adyen/DABstep)
- [Payment documentation](https://huggingface.co/datasets/adyen/DABstep/blob/main/data/context/payments-readme.md)
- [Synthetic-data clarification](https://huggingface.co/blog/dabstep)
- [European Commission: data protection explained](https://commission.europa.eu/law/law-topic/data-protection/data-protection-explained_en)
