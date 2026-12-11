# VNS Parameter Evidence Analysis

A research-data and business analytics project that organizes published evidence on transcutaneous and other forms of vagus nerve stimulation (VNS). The project uses structured datasets, SQL analysis and a Power BI dashboard to examine stimulation parameters, reported outcomes, safety observations and gaps in the available evidence.

The analysis is intended to support evidence exploration and product-research discussions. It does not establish clinical efficacy or prescribe stimulation settings.

## Project objectives

- Organize literature-derived VNS records into analysis-ready tables.
- Explore stimulation frequency, pulse width, intensity, stimulation site and session exposure.
- Compare the volume and reported outcomes of taVNS, invasive VNS and cervical tcVNS evidence.
- Examine reported adverse events and the safety predictors captured in the source data.
- Identify parameter combinations and evidence areas that are underrepresented in the dataset.
- Present the analysis through SQL outputs and an interactive Power BI report.

## Dataset overview

The dataset contains **109 study-arm/outcome records** across four modalities:

| Modality | Records | Records with a known result |
|---|---:|---:|
| taVNS | 90 | 59 |
| Invasive VNS | 13 | 13 |
| Invasive VNS (animal) | 4 | 4 |
| tcVNS (cervical) | 2 | 2 |

The repository's supporting tables include:

| Dataset | Rows | Description |
|---|---:|---|
| `studies.csv` | 109 | Study-arm/outcome records and stimulation parameters |
| `adverse_events.csv` | 35 | Reported adverse-event categories and incidence information |
| `safety_predictors.csv` | 10 | Safety-predictor values extracted from a published analysis |
| `parameter_summary.csv` | 34 | Summary of commonly reported parameter values |
| `parameter_distribution.csv` | 16 | Parameter-use distribution data |
| `devices.csv` | 6 | Commercial or research device information |
| `sources.csv` | 16 | Source references used in the evidence dataset |
| `data_dictionary.csv` | 42 | Field definitions and data notes |

An Excel workbook is also included as a convenient way to inspect the structured tables. The CSV files are intended for database import and analysis.

## Tools and workflow

- **Excel:** inspect and organize the structured evidence tables.
- **PostgreSQL / DBeaver:** import the CSV tables, query the data and generate analytical outputs.
- **SQL:** perform aggregation, comparisons, joins, ranking and data-quality checks.
- **Power BI:** build an interactive report from the SQL outputs and structured data.

### SQL analysis

The SQL analysis addresses questions such as:

1. How many records and reported results are available for each VNS modality?
2. Which frequency and pulse-width bands are most represented in taVNS records?
3. How do reported outcomes vary across condition groups?
4. What stimulation parameter ranges appear in records with positive coded outcomes?
5. Which adverse-event categories are most frequently represented?
6. Which parameters are marked as statistically significant in the imported safety-predictor table?
7. How does evidence vary by stimulation site and modality?
8. Which frequency and pulse-width combinations are sparsely represented?
9. How complete are key fields such as frequency, pulse width, intensity and participant count?

SQL concepts used include filtering, grouping, aggregate functions, `CASE`, subqueries, joins, common table expressions, cross joins, window functions, null handling and data-completeness checks.

## Selected descriptive findings

The following figures are descriptive summaries of the records in this dataset. They should not be interpreted as proof that a parameter causes a better clinical outcome.

- **Frequency:** the 20–30 Hz taVNS band contains 59 records. Of these, 35 have a known result and 28 are coded as positive (80% of records with a known result).
- **Pulse width:** the 200–300 µs taVNS band contains 48 records. Of these, 31 have a known result and 25 are coded as positive (81% of records with a known result).
- **Parameter combinations:** the 20–30 Hz and 200–300 µs combination is the most represented taVNS frequency/pulse-width pairing in the dataset, with 39 records and 19 positive-coded results.
- **Data completeness:** frequency is populated in 82% of the 109 records, pulse width in 71%, intensity in 29%, participant count in 75%, and a known result in 72%.
- **Safety predictors:** in the imported safety-predictor table, session duration of at least 60 minutes, repeated sessions and device type are marked significant at the 0.05 level. These values come from the cited source analysis; they are not coefficients estimated independently in this project.

## Power BI report

The Power BI report is organized into four sections:

- **Evidence Overview:** summarizes the evidence base and modality distribution.
- **Parameter Explorer:** examines frequency, pulse width, intensity and stimulation-site patterns.
- **Safety:** presents adverse-event categories and the available safety-predictor information.
- **Recommendations:** summarizes evidence gaps and cautious product-research considerations.

The report is intended for exploratory analysis. Any product or research recommendation should be checked against the underlying publications and the limitations of the evidence.

## Repository structure

```text
VNS-Parameter-Evidence/
├── README.md
├── Data/
│   ├── studies.csv
│   ├── adverse_events.csv
│   ├── safety_predictors.csv
│   ├── parameter_summary.csv
│   ├── parameter_distribution.csv
│   ├── devices.csv
│   ├── sources.csv
│   ├── data_dictionary.csv
│   └── vns_parameter_evidence.xlsx
├── SQL/
│   └── vns_analysis_postgresql.sql
├── PowerBI/
│   ├── VNS_Parameter_Evidence.pbix
│   └── VNS_Dashboard.pdf
└── Results/
    └── query_results.md
```

Use the actual filenames of the final SQL, Power BI and exported report files when arranging the repository.

## How to reproduce the analysis

1. Import the CSV tables from `Data/` into a PostgreSQL database.
2. Run the SQL analysis script in DBeaver or another PostgreSQL client.
3. Connect Power BI Desktop to the database or load the prepared SQL outputs.
4. Refresh the report and review the visuals alongside the source references.

## Limitations and interpretation

- A record represents a study arm/outcome entry; **109 records should not be described as 109 independent studies**.
- The dataset combines different modalities, conditions, study designs, populations and outcome types.
- A result coded as positive is not necessarily a positive clinical outcome. Some entries represent physiological or cognitive findings.
- Percentages shown for frequency, pulse width and stimulation sites are descriptive and may be based on small groups or incomplete reporting.
- Missing parameter values limit direct comparisons between studies.
- The safety-predictor table contains values from a published analysis; this project does not independently reproduce that statistical model.
- The adverse-event source table contains an internal discrepancy: its 35 rows sum to 170 events, while the source publication's printed total is 167. This discrepancy is retained rather than silently reconciled.
- All findings should be checked against the individual publications listed in `sources.csv` before being used in clinical, regulatory or product claims.

## Sources

The references used to structure the evidence are listed in `Data/sources.csv`. Field-level definitions and data notes are provided in `Data/data_dictionary.csv`.
