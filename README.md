# Innovatech — RevOps Analytics Assessment

## Overview

This project analyzes Innovatech's sales pipeline and bookings performance to address three questions from the CRO:

1. What contributed to the Q1 bookings miss?
2. Where are opportunities spending time in the sales process?
3. What does the available pipeline indicate about the following quarter?

The assessment uses four supplied CSV datasets, dbt, and DuckDB to transform source data into reusable analytical models and business-facing analysis.

### Reporting assumptions

- **Q1:** Q1 2025.
- **Following quarter:** Q2 2025.
- The assignment does not specify a year; Q1 2025 was selected because the snapshot data includes observations after that quarter.
- Q2 pipeline analysis uses the latest available observation for each deal with an expected close date in Q2 2025. These observations are not necessarily synchronized to one common snapshot date.

## Project structure

The project uses a layered dbt structure:

| Layer | Schema | Purpose |
|---|---|---|
| Seeds | `seed_data` | Loads the supplied CSV datasets |
| Staging | `staging` | Renames and standardizes source fields; derives basic snapshot attributes |
| Intermediate | `intermediate` | Enriches snapshots and derives historical deal progression and stage durations |
| Marts | `marts_sales` | Produces business-facing bookings and stage-duration analyses |

### Source datasets

| Dataset | Grain | Description |
|---|---|---|
| `deals.csv` | One row per deal | Deal attributes, account dimensions, amount, and close date |
| `deals_snapshot.csv` | One row per deal per snapshot date | Historical stage, forecast category, amount, close date, and owner |
| `owners.csv` | One row per owner | Owner role, manager, segment, and role effective dates |
| `targets.csv` | One row per owner per quarter | Quarterly bookings targets by owner and segment |

## Data models

### Staging

- `stg_deals`: Renames and standardizes deal attributes.
- `stg_deals_snapshot`: Standardizes snapshot fields, assigns a numeric stage order, and identifies each deal's latest available snapshot using `is_current`.
- `stg_owners`: Standardizes owner and role attributes.
- `stg_targets`: Converts quarter labels into quarter-start dates.

### Intermediate

**`int_deal_snapshot_enriched`**

- **Grain:** One row per deal per snapshot date.
- Enriches historical snapshot records with deal metadata and owner attributes.
- Uses the owner ID recorded on each snapshot to retain the ownership context associated with that observation.

**`int_deal_snapshot_history`**

- **Grain:** One row per deal per snapshot date.
- Uses `LAG()` window functions to compare each snapshot with the preceding observation for the same deal.
- Identifies changes in stage, forecast category, amount, and close date.
- Derives progression classifications, stage-entry dates, and days in the observed stage.

**`int_stage_durations`**

- **Grain:** One row per deal-stage entry.
- Identifies stage-entry events and uses the next observed stage entry to calculate completed stage duration.
- Separates completed, open, and terminal stage records. Open-stage duration is based on the last available observation and is subject to snapshot completeness limitations.

### Marts

**`mart_quarterly_bookings`**

- **Grain:** One row per quarter, owner, and segment.
- Aggregates closed-won bookings and joins them to quarterly targets.
- Calculates attainment percentage and the difference between actual bookings and target.

**`mart_pipeline_stage_analysis`**

- **Grain:** One row per sales stage.
- Summarizes completed stage-duration counts, average and median completed duration, and observed open-stage counts and duration where available.

## Key findings

### 1. Q1 forecast composition presented conversion risk

The Q1 2025 opening forecast contained **85 opportunities worth approximately $4.86M**. Approximately **71% of the opening forecast value** was concentrated in Prospecting and Qualification. Eight opportunities closed during Q1.

This composition indicates that a substantial share of forecast value depended on opportunities that had not yet progressed through the sales process.

**Recommended focus:** Apply greater scrutiny to early-stage forecast commitments, close dates, forecast categories, and evidence of buying intent.

### 2. Prospecting had the longest completed stage duration

Prospecting had the longest average completed stage duration at approximately **41 days**, with a **28-day median**.

This may delay qualification and reduce the time available for downstream stages to convert before quarter-end.

**Recommended focus:** Review aging opportunities for common blockers, clarify qualification expectations, and prioritize follow-up based on buying signals.

The 129 opportunities last observed in Prospecting should not be interpreted as 129 confirmed stalled deals; the available snapshots do not consistently show how long open opportunities remain in a stage.

### 3. Q2 pipeline included meaningful later-stage value, but forecast confidence was limited

The latest-known observations identified **87 open opportunities** with expected close dates in Q2 2025, representing approximately **$5.01M** in pipeline. Approximately **$3.96M** was in Qualification, Proposal, or Negotiation.

This is a view of latest-known Q2 expected-close pipeline, not a synchronized point-in-time forecast. The data limitations described below also prevent a reliable conclusion about target attainment or whether the business is on track.

## Data quality findings and limitations

### Quarterly target anomaly

Beginning in Q3 2024, quarterly targets increase by approximately **6.15x quarter over quarter** across owner records. The consistency of this pattern indicates a systematic anomaly in the supplied target data.

The source values were preserved rather than altered without confirmation of the intended business logic. Target attainment and pipeline coverage should therefore be treated as unreliable until the target-generation logic is reconciled.

**Next fix:** Work with RevOps to reconcile the target-generation process, then add validation to flag unexpected quarter-over-quarter changes before targets are used in reporting.

### Incomplete snapshot observations

The source contains weekly snapshots, but many open opportunities have no subsequent observations after entering their latest recorded stage. In the supplied data, open opportunities last observed in Qualification, Proposal, and Negotiation had their last snapshot on the date they entered that stage.

As a result, their actual current time in stage cannot be reliably calculated from the available observations.

**Next fix:** Establish consistent snapshot capture for open opportunities so that pipeline aging and stage-duration reporting can be measured reliably.

### Latest-known records are not a common point in time

The `is_current` flag identifies the latest available snapshot **for each deal individually**. It does not mean every deal is represented as of the same date. Aggregating these records can therefore combine observations from different dates.

**Next fix:** Build point-in-time pipeline reporting around a common snapshot date and explicitly account for missing observations.

### Interpretation of stage duration

Completed stage durations are calculated from observed transitions between stages. Open-stage duration is only as reliable as the last available snapshot. The analysis distinguishes completed stage duration from the age of currently open opportunities and avoids treating incomplete observations as confirmed stage aging.

## Running the project

The project is configured for dbt and DuckDB. Configure a local dbt profile named `lean_layer_case_study` with a DuckDB target before running the project.

From the repository root:

```bash
dbt deps
dbt seed
dbt run
dbt test
```

- `dbt deps` installs the packages declared in `packages.yml`.
- `dbt seed` loads the supplied CSV seed data.
- `dbt run` builds the staging, intermediate, and mart models.
- `dbt test` runs the configured data tests.

## Conclusion

The project provides a reusable foundation for analyzing bookings performance, opportunity progression, and pipeline composition. It also documents where source-data limitations constrain the conclusions that can responsibly be drawn. The intent is to make the analysis useful to RevOps while keeping assumptions, transformations, and unresolved data-quality issues transparent.
