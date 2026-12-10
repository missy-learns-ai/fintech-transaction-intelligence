# Fintech Transaction Intelligence Platform

## Project Overview

This project is an analytics engineering project built around financial transaction data from the PaySim dataset. The goal is to transform raw transaction data into clean, tested, documented, and analysis-ready data models using Snowflake and dbt.

The project simulates how a fintech company could analyze customer transactions, transaction behavior, fraud patterns, and business performance.

## Tech Stack

- Snowflake: cloud data warehouse
- dbt: data transformation, testing, and documentation
- GitHub: version control and project workflow
- Power BI / Tableau: future dashboarding and visualization
- PaySim: synthetic financial transaction dataset

## Dataset

The project uses the PaySim synthetic mobile money transaction dataset.

Dataset link: https://www.kaggle.com/datasets/ealaxi/paysim1/data

The raw dataset includes transaction details such as:

- transaction step
- transaction type
- transaction amount
- sender account
- recipient account
- sender and recipient balances
- fraud indicator
- flagged fraud indicator

## Project Goals

The main goals of this project are to:

- Load raw PaySim transaction data into Snowflake
- Build a structured dbt project
- Create staging, intermediate, and mart models
- Apply data quality tests
- Document models and business definitions
- Analyze transaction behavior and fraud patterns
- Prepare datasets for BI dashboards

## Planned dbt Layers

Raw Data  
↓  
Staging Models  
↓  
Intermediate Models  
↓  
Core Fact and Dimension Models  
↓  
Analytical Marts  
↓  
BI Dashboards  

## Key Business Questions

This project will help answer questions such as:

- What is the total transaction volume and value?
- Which transaction types are most common?
- Which transaction types have the highest fraud rate?
- What customer behaviors are associated with fraud?
- Are there unusual balance or transaction patterns?
- Which customers or recipients show suspicious activity?

## Guided Portfolio Build

The current goal is an end-to-end analytics engineering and visualisation project for reliable transaction reporting and fraud-review prioritisation.

- [Business scope and metric definitions](docs/project_brief.md)
- [Guided checkpoints and current validation limits](docs/guided_build.md)
- [Read-only source profiling SQL](analyses/profile_paysim_source.sql)

PaySim is synthetic. Findings describe this simulation; transaction value is not company revenue, and fraud-labelled value is not realised loss.

## Current Status

The repository contains 14 SQL models across staging, intermediate, core, and reporting layers, plus YAML tests and four singular SQL tests.

The earlier setup notes report that PaySim was loaded into Snowflake. The warehouse contents, successful dbt execution, and dashboard outputs have not yet been verified in this guided build.

The first checkpoint defines the business contract, profiles the raw source, and corrects the source YAML property-file version.

## Future Work

- Run source profiling and establish record identity and source semantics
- Validate current models, joins, historical windows, and reconciliation rules
- Add raw-to-fact and mart-to-fact reconciliation checks
- Record successful build results and document the runtime environment
- Add repeatable loading, incremental/backfill validation, and CI
- Build a business-facing dashboard with verified metrics
- Publish an analytical case study with measured findings and limitations
