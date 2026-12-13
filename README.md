 # CreatorPulse: Social Media Content Performance Tracker

**Course:** INSY 8311 – Database Development with PL/SQL  
**Student:** Odile IRIHO  
**Student ID:** 28965  
**Group:** Wednesday Group C  
**Instructor:** Eric Maniraguha  
**Database:** Oracle Database 26ai Free  
**PDB:** `WED_28965_ODILE_CP_DB`  
**Schema:** `ODILE_ADMIN`

**GitHub Repository:** https://github.com/odile5/odile_28965_creatorPulse

---

## 1. Project Overview

CreatorPulse is an academic database project designed to organize and analyse social media post-performance data. It focuses on helping content creators and social media managers review post metrics such as views, likes, comments, shares, reposts and saves.

The project uses an Oracle relational database and PL/SQL to structure the data, apply business logic, support reporting and perform analytics. The initial dataset represents TikTok videos. It is a sample dataset, not a live connection to TikTok or a real-time monitoring service.

## 2. Problem Statement

Creators can receive several performance measures for each post, but these measures are difficult to compare consistently when data is scattered across files or tracked manually. Missing values, inconsistent formats and disconnected records can also make analysis less reliable.

CreatorPulse addresses this academic use case by designing a normalized database, loading and validating a sample dataset, and developing database-side procedures, functions, packages and analytical queries.

## 3. Objectives

- Store post, creator, platform, location and performance information in a structured relational database.
- Apply normalization and integrity constraints to reduce duplication and protect data quality.
- Clean and load the supplied dataset into Oracle.
- Use PL/SQL procedures, functions and packages to implement reusable database operations.
- Use SQL analytics to rank and compare post performance.
- Develop database security, auditing and an interactive interface as later project components.

## 4. Dataset and Data Handling

**Dataset:** DataHive AI, *TikTok Video Analytics Dataset*  
**Source:** https://huggingface.co/datasets/datahiveai/Tiktok-Videos  
**Licence stated in dataset documentation:** Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0). Review the source and licence terms before reuse.

**Raw file:** `data/raw/train.csv`  
**Dataset card:** [data/dataset_card.md](data/dataset_card.md)

The project copy contains **2,060 records and 14 columns**, approximately 419 KB. Each record represents one TikTok video and includes post metadata and performance counts.

The raw CSV is retained as the source file. The dataset card records quality checks, missing values and known limitations. Some metrics and metadata are missing, all non-missing repost counts are zero, and some records have zero timestamps or durations. Missing metrics must not automatically be interpreted as zero engagement.

Creator identifiers are treated as identifying information. Derived database and reporting examples use pseudonymous creator references rather than publishing creator usernames.

## 5. Business Process and Database Design

### Business Process

The business-process documentation is in `docs/business_process/`:

- [CreatorPulse Business Process Diagram (PDF)](docs/business_process/CreatorPulse_Business_Process.drawio.pdf)
- [Business Process Explanation (PDF)](docs/business_process/CreatorPulse_Business_Process_Explanation.pdf)

The PDF diagram is the version currently stored in this repository. An editable draw.io source file is not currently included.

### Database Design

The design documents are in `docs/design/`:

- [Entity Relationship Diagram](docs/design/erd.png)
- [Data Dictionary](docs/design/data_dictionary.md)
- [Normalization Explanation](docs/design/normalization.md)

The relational design separates creator, platform and location reference data from post records and their performance metrics. The data dictionary documents columns, data types, keys and relationships.

## 6. Oracle Database Environment

The project database environment is:

- Oracle Database 26ai Free
- Pluggable database: `WED_28965_ODILE_CP_DB`
- Project schema: `ODILE_ADMIN`
- Data tablespace: `CREATORPULSE_DATA`
- Index tablespace: `CREATORPULSE_IDX`
- Temporary tablespace: `CREATORPULSE_TEMP`

Database setup scripts are in `database/setup/`:

1. `01_create_pdb.sql`
2. `02_create_user.sql`
3. `03_tablespaces.sql`
4. `04_archive_log.sql`
5. `05_verify.sql`

Run the PDB creation script from the appropriate container as a suitably privileged database administrator. Run user and tablespace setup in the correct container, following the comments in each script. Do not commit database passwords or other credentials to GitHub.

## 7. Project Implementation and Script Order

Use the following order when building the database from the repository. Check each script's header and connection requirements before running it. Run scripts in SQL Developer or SQL*Plus while connected to the intended database and schema.

### Phase III: Database Setup

Run the five setup scripts listed in Section 6. The repository also contains Phase III evidence in `screenshots/phase3/`.

### Phase IV: Schema, Constraints, Indexes, Views and Data Loading

Run the scripts in this order:

1. `database/setup/ddl/01_create_tables.sql`
2. `database/setup/ddl/02_constraints.sql`
3. `database/setup/ddl/03_indexes.sql`
4. `database/setup/ddl/04_views.sql`
5. `database/setup/dml/05_staging_load.sql`
6. Import the raw CSV into the staging table using the import method described in the script and project instructions.
7. `database/setup/dml/06_clean.sql`
8. `database/setup/dml/07_load_tables.sql`

Then run the scripts in `database/setup/tests/`:

- `08_constraint_tests.sql`
- `09_cascade_tests.sql`
- `10_validation.sql`

Reporting and analysis queries are in `queries/`.

### Phase V: PL/SQL and Analytics

After the Phase IV tables and data are available, run:

1. `plsql/procedures/01_creatorpulse_procedures.sql`
2. `plsql/functions/02_creatorpulse_functions.sql`
3. `plsql/packages/03_creatorpulse_pkg.sql`
4. `plsql/07_compile_verification.sql`
5. `plsql/analytics/04_bulk_processing.sql`
6. `plsql/analytics/05_window_analytics.sql`
7. `tests/06_plsql_test_suite.sql`

The Phase V design explanations are in `plsql/README.md`. Test cases and their recorded status are in `tests/test_results.md`. A test marked pending must be executed in Oracle before it can be reported as passed.

## 8. PL/SQL Features

The Phase V implementation files in this repository include:

- Standalone procedures for creator registration, post creation and metric logging.
- Functions for engagement-related calculations, share ratios, duration classification and creator lookup.
- A package for grouped post-interaction and play-threshold operations.
- Explicit cursor processing with `BULK COLLECT` and `FORALL`.
- Analytical queries using ranking, `LAG`, `LEAD` and cumulative `SUM OVER`.
- Exception handling and transaction examples using savepoints and rollback.

See `plsql/README.md` for the design explanations and `tests/test_results.md` for the test record. The scripts must be executed in the target Oracle PDB; the presence of source files in GitHub alone does not prove successful compilation or execution.

## 9. Phase VI: Security, Triggers and Auditing

**Status: Not yet documented as implemented in this repository.**

The Phase VI requirement is to enforce restrictions on employee data changes during weekdays and public holidays, record allowed and denied attempts, and demonstrate database security.

The planned work includes:

- A holiday table and audit log.
- A date-checking function.
- Simple and compound triggers to enforce the business rule.
- Tests for allowed and denied operations.
- Access-control and SQL-injection demonstrations.
- SQL Trace and TKPROF analysis.

The repository does not currently contain the Phase VI trigger, audit, holiday, security-test or trace deliverables. These items must be implemented and tested before claiming Phase VI completion.

## 10. Phase VII: Innovation and Final Integration

**Status: In progress; not yet evidenced as complete in this repository.**

The selected innovation direction is a Streamlit user interface connected to the Oracle database. The intended interface is to present post-performance information and provide an accessible way to explore the database. It must use the actual project database and must not bypass PL/SQL business rules.

The repository does not currently contain a completed Streamlit application or its implementation evidence. A conceptual screen or static mock-up is not proof of a working database connection.

The final integration work also requires a data-pipeline diagram, updated presentation, final project documentation and a live demonstration. Add these files when they are created and verified:

- `docs/pipeline/data_pipeline.png`
- `innovation/README.md` and application source files
- Final presentation in `docs/presentation/`
- Phase VI report and supporting test/trace evidence
- Screenshots showing actual execution in the project PDB

## 11. Repository Structure

```text
odile_28965_creatorPulse/
├── README.md
├── data/
│   ├── dataset_card.md
│   └── raw/
│       └── train.csv
├── database/
│   └── setup/
│       ├── 01_create_pdb.sql ... 05_verify.sql
│       ├── ddl/
│       ├── dml/
│       └── tests/
├── docs/
│   ├── business_process/
│   ├── design/
│   ├── proposal/
│   ├── presentation/
│   └── research/
├── plsql/
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   └── analytics/
├── queries/
├── screenshots/
└── tests/
```

This is the current repository layout, not a claim that every final-phase folder or deliverable has already been added.

## 12. Limitations and Future Work

Current dataset limitations include its TikTok-only scope, missing values, lack of a metric collection timestamp and lack of historical metric snapshots. It is therefore not suitable for measuring real-time growth or changes over time without additional data collection.

Future work includes:

- Complete and verify the weekday/holiday trigger and auditing requirements.
- Add role-based access controls and demonstrate safe parameterized database access.
- Build and test the Streamlit interface against the actual Oracle PDB.
- Add a repeatable pipeline for importing and validating new data.
- Collect timestamped metric snapshots to support trend analysis.
- Extend the design to additional platforms only when compatible source data is available.
- Complete the final pipeline diagram, report, presentation and live demonstration evidence.

## 13. References

DataHive AI. (n.d.). *TikTok Video Analytics Dataset* [Data set]. Hugging Face. https://huggingface.co/datasets/datahiveai/Tiktok-Videos

Oracle. (2026). *Oracle AI Database PL/SQL Language Reference, 26ai*. https://docs.oracle.com/en/database/oracle/oracle-database/26/lnpls/

Trunfio, M., & Rossi, S. (2021). Conceptualising and measuring social media engagement: A systematic literature review. *Italian Journal of Marketing, 2021*, 267–292. https://doi.org/10.1007/s43039-021-00035-8

Wahida, R. M., & Gunarto, M. (2022). Factors driving social media engagement on Instagram: Evidence from an emerging market. *Journal of Global Marketing, 35*(2), 169–191. https://doi.org/10.1080/08911762.2021.1956665

Kemp, S. (2025, February 5). *Digital 2025: Global overview report*. DataReportal. https://datareportal.com/reports/digital-2025-global-overview-report

Meta. (n.d.). *View your insights overview in Meta Business Suite on desktop*. Meta Business Help Center. https://www.facebook.com/business/help/4185855074991336
