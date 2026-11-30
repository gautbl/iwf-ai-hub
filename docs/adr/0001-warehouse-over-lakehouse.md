# 0001 — Warehouse over lakehouse

- **Status:** accepted
- **Date:** 2026-11-30
- **Scope:** the analytical store behind competition, finance and operations reporting

## Context

IWF data is structured and the questions are known. Competition results arrive as CSV with a stable schema. The consumers are reports, dashboards and the RAG agent.

Two stacks compete in the 2026 job market. Spark + Databricks + Delta Lake on one side, dbt + Airflow + Snowflake on the other. Only 119 postings name both Databricks and Snowflake, which is 27% of the Databricks postings ([getdataengineeringjobs.com, October 2026](https://getdataengineeringjobs.com/blog/data-engineering-stack-october-2026/)). This profile already shows Spark, PySpark and dbt. So the warehouse stack adds one platform, Snowflake, and no relearning of Spark.

The role split agrees. Analytics engineering postings ask for dbt in 46% of cases. Core data engineering postings ask for Spark at 39% and Databricks at 23%. The target profile is Data Engineer, so modelling and orchestration weigh more than the Spark runtime.

## Decision

Use the warehouse class for analytical storage. Snowflake is the cloud platform. DuckDB is the local target, and it keeps the sovereign workflow.

This project keeps dbt as the only modelling layer, so one SQL codebase serves both targets.

The test for a new dataset: multi-table ACID transactions and governed, modelled data point to the warehouse. Unstructured data on one open table format points to the lakehouse ([Microsoft Fabric decision guide](https://learn.microsoft.com/en-us/fabric/fundamentals/decision-guide-lakehouse-warehouse)). The second case is the RAG layer, and it stays in DuckDB VSS.

## Consequences

Gains:

- Transaction safety on a ledger-like domain. A failed statement cannot leave a half-written result table.
- Access control and governance in one place, which a French public-facing operator must show.
- Portable models. One dbt project, two targets, no rewrite.
- Snowflake joins the CV as the single new platform this year.

Costs:

- Credit cost per warehouse, plus a second SQL dialect to test.
- No open table format for machine learning reads. The RAG layer owns its storage, so the cost stays local.
- Spark stays exercised by the streaming path only.

Follow-ups:

- Add the `cloud` target to `dbt/profiles.yml` beside the DuckDB `dev` target.
- Keep ADLS Gen2 to storage and identity only.
- Show the boundary in the recorded demo: the warehouse serves modelled reporting, DuckDB VSS serves embeddings.

## Alternatives considered

- **Databricks + Delta Lake.** Stronger for unstructured data and one open format. The data does not need it, and the move costs a full relearn of the IDE.
- **DuckDB only.** Enough locally, and not a shared warehouse.
- **Microsoft Fabric and Synapse.** Outside the mission scope.
