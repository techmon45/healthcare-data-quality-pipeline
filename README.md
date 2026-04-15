# Healthcare Data Quality Pipeline

An end-to-end ELT pipeline for healthcare open data, built with **dbt + BigQuery + Airflow + Great Expectations**.  
Designed as a portfolio project demonstrating production-ready data engineering practices.

---

## Overview

This project ingests publicly available healthcare data, applies transformation and data modeling with dbt, orchestrates workflows with Apache Airflow, and validates data quality with Great Expectations.  
The pipeline targets analytics-ready datasets that support business reporting and downstream AI/ML use cases.

```
Raw Data Sources
    │
    ▼
[Ingestion: Python + GCS]
    │
    ▼
[Orchestration: Airflow DAGs]
    │
    ▼
[Transformation & Modeling: dbt + BigQuery]
    │
    ▼
[Data Quality: Great Expectations]
    │
    ▼
[Analytics-Ready: BigQuery Mart Tables]
```

---

## Tech Stack

| Layer | Tool | Reason |
|-------|------|--------|
| Cloud Warehouse | BigQuery (GCP) | Scalable, serverless, SQL-native |
| Transformation | dbt Core | ELT standard, testable, documentable |
| Orchestration | Apache Airflow | Industry-standard pipeline scheduler |
| Data Quality | Great Expectations | Production-grade validation and alerting |
| Language | Python 3.11+ | Pipeline scripts, ingestion, testing |
| Storage | Google Cloud Storage | Raw data landing zone |
| CI/CD | GitHub Actions | Automated dbt test on pull requests |
| Infra (optional) | Terraform | Reproducible GCP resource provisioning |

---

## Data Sources

| Source | Description | Format | Update Frequency |
|--------|-------------|--------|-----------------|
| [厚生労働省 オープンデータ](https://www.mhlw.go.jp/toukei/itiran/) | Japanese public health statistics | CSV | Annual / Monthly |
| [CDC Open Data](https://data.cdc.gov/) | US public health datasets | CSV / JSON | Varies |
| *(Additional sources TBD)* | | | |

> **Design decision:** Public datasets were chosen to keep the project fully reproducible without credentials or data-sharing agreements.

---

## Project Structure

```
healthcare-data-quality-pipeline/
├── .github/
│   └── workflows/
│       └── dbt_ci.yml          # CI: run dbt test on PR
├── airflow/
│   ├── dags/
│   │   ├── ingestion_dag.py    # Raw data fetch → GCS
│   │   └── pipeline_dag.py     # dbt run + GE validation
│   └── plugins/
├── dbt/
│   ├── models/
│   │   ├── staging/            # stg_*: raw → typed, renamed
│   │   ├── intermediate/       # int_*: business logic joins
│   │   └── marts/              # mart_*: analytics-ready tables
│   ├── tests/                  # Custom dbt tests
│   ├── macros/
│   ├── dbt_project.yml
│   └── profiles.yml.example
├── great_expectations/
│   ├── expectations/           # Expectation suites per dataset
│   └── checkpoints/
├── ingestion/
│   ├── fetch_mhlw.py           # Fetch MHLW CSV data
│   ├── fetch_cdc.py            # Fetch CDC API data
│   └── upload_to_gcs.py        # GCS upload utility
├── docs/
│   └── architecture.png        # Pipeline architecture diagram
├── tests/
│   └── test_ingestion.py       # Unit tests for ingestion scripts
├── .env.example
├── docker-compose.yml          # Local Airflow setup
├── pyproject.toml
└── README.md
```

---

## Data Model

```
[staging]                  [intermediate]           [marts]
stg_mhlw_patients    ──►  int_patient_summary  ──► mart_patient_trends
stg_mhlw_facilities  ──►  int_facility_metrics ──► mart_facility_quality
stg_cdc_indicators   ──►  int_health_indicators──► mart_health_comparison
```

**Modeling approach:** Kimball-style star schema.  
Staging layer handles type casting and renaming only. Business logic lives in intermediate models. Marts are the single source of truth for analytics.

---

## Data Quality Checks

Three layers of validation:

1. **dbt tests** (schema-level)
   - `not_null`, `unique`, `accepted_values` on key columns
   - Referential integrity between staging and mart layers

2. **Great Expectations** (dataset-level)
   - Row count thresholds per ingestion run
   - Value range checks on clinical metrics
   - Freshness checks (expect data within N days)

3. **Airflow alerting**
   - DAG failure notifications
   - SLA miss detection on critical tables

---

## Getting Started

### Prerequisites

- Python 3.11+
- Google Cloud account (BigQuery + GCS)
- Docker (for local Airflow)
- dbt Core (`pip install dbt-bigquery`)

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/healthcare-data-quality-pipeline.git
cd healthcare-data-quality-pipeline

# 2. Copy environment variables
cp .env.example .env
# Edit .env with your GCP project ID and credentials

# 3. Install Python dependencies
pip install -r requirements.txt

# 4. Set up dbt profile
cp dbt/profiles.yml.example ~/.dbt/profiles.yml
# Edit with your BigQuery project details

# 5. Start local Airflow
docker-compose up -d

# 6. Run dbt
cd dbt
dbt deps
dbt seed
dbt run
dbt test
```

---

## Design Decisions & Trade-offs

| Decision | Choice | Alternative considered | Reason |
|----------|--------|----------------------|--------|
| Transformation tool | dbt | Spark / raw SQL | Testability, documentation, industry standard |
| Warehouse | BigQuery | Snowflake | Existing expertise, GCP free tier |
| Orchestration | Airflow | Prefect / Cloud Scheduler | Most common in job descriptions |
| Quality framework | Great Expectations | dbt tests only | Demonstrates layered validation strategy |
| Ingestion pattern | ELT (load raw, transform in BQ) | ETL | Modern cloud-native pattern |

---

## Business Value

This pipeline addresses a common challenge in healthcare analytics: **raw data from public sources is inconsistent, incomplete, and not analytics-ready**.

By implementing:
- Automated ingestion with freshness tracking
- Standardized data models with clear lineage
- Multi-layer quality validation

...analysts and data scientists can trust the data and focus on insight generation rather than data cleaning.

**Metrics this pipeline enables:**
- Facility-level quality trend analysis
- Cross-regional health indicator comparison
- Anomaly detection on data freshness and completeness

---

## Roadmap

- [ ] Phase 1: Ingestion + dbt staging models + basic dbt tests
- [ ] Phase 2: Airflow DAGs + scheduling
- [ ] Phase 3: Great Expectations integration
- [ ] Phase 4: GitHub Actions CI/CD
- [ ] Phase 5: Mart models + Looker Studio dashboard
- [ ] Phase 6 (stretch): Terraform for infra-as-code

---

## Author

**Shogo** — Data Engineer  
[LinkedIn](#) · [GitHub](#)

> Built as a portfolio project to demonstrate end-to-end data engineering skills targeting global remote roles.
