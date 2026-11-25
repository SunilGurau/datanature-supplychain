# Northstar Distribution — Supply Chain Analytics Lakehouse

**An end-to-end supply chain analytics engineering project built with DataNature, dbt and Apache Spark.**

> **Project status:** In Progress  
> **Platform:** DataNature  
> **Transformation:** dbt Core + Apache Spark  
> **Architecture:** Medallion (Bronze → Silver → Gold)  
> **Domain:** Supply Chain, Procurement, Inventory & Logistics

---

## 1. Overview

Northstar Distribution is a supply chain analytics project designed to build a unified, trustworthy view of procurement, inventory, order fulfillment and transportation operations.

The project uses a simulated dataset representing a US wholesale distributor operating across four independent operational systems:

- **ERP:** Products, suppliers, customers and purchase orders.
- **OMS:** Sales orders, fulfillment operations and returns.
- **WMS:** Warehouse inventory and stock movements.
- **TMS:** Shipments, carriers and tracking events.

These systems contain different data structures, naming conventions, timestamp formats and operational definitions. They also contain duplicated records and inconsistent values, reflecting common challenges in integrating enterprise data.

The objective is to consolidate these systems into a governed analytical foundation, establish consistent business definitions and ultimately enable both historical performance analysis and real-time operational visibility.

The project is being developed on **DataNature**, using dbt and Apache Spark to implement the transformation layer.

## 2. Business Objectives

The project addresses five major areas of supply chain performance.

| Area                  | Business objectives                                                                     |
| --------------------- | --------------------------------------------------------------------------------------- |
| Procurement           | Evaluate supplier reliability, lead times, short shipments and sourcing costs.          |
| Inventory             | Measure inventory accuracy, stockouts, shrinkage, excess inventory and inventory turns. |
| Order fulfillment     | Analyze fill rates, backorders, cancellations and OTIF performance.                     |
| Transportation        | Evaluate carrier performance, delivery delays, freight costs and shipment exceptions.   |
| Financial performance | Analyze gross margins, landed costs, inventory valuation and return-related losses.     |

An additional objective is to develop a real-time tracking prototype for sales orders, purchase orders and shipments, using historical event replay as a substitute for unavailable live source-system feeds.

## 3. Technology Stack

| Technology   | Responsibility                                                       |
| ------------ | -------------------------------------------------------------------- |
| DataNature   | Data engineering platform and lakehouse environment                  |
| dbt Core     | SQL-based transformations, modular models, testing and documentation |
| Apache Spark | Distributed data processing and transformation execution             |
| SQL          | Data exploration, transformation and analytical queries              |
| Git / GitHub | Version control and project documentation                            |

DataNature provides the environment for developing and executing the transformation pipeline, with Spark-backed dbt execution and integration with the platform's broader data engineering capabilities.

## 4. Architecture

The project follows a medallion architecture, progressively transforming source data into business-ready analytical models.

```mermaid
flowchart TD
    subgraph Sources["Operational Systems"]
        ERP["ERP"]
        OMS["OMS"]
        WMS["WMS"]
        TMS["TMS"]
    end

    subgraph Bronze["Bronze Layer"]
        B["Raw source representations"]
        BM["Ingestion metadata"]
    end

    subgraph Silver["Silver Layer"]
        S1["Standardization"]
        S2["Data quality and deduplication"]
        S3["Historical data management"]
        S4["Conformed entities"]
    end

    subgraph Gold["Gold Layer"]
        G1["Procurement Analytics"]
        G2["Inventory Analytics"]
        G3["Fulfillment Analytics"]
        G4["Transportation Analytics"]
        G5["Financial Analytics"]
    end

    subgraph Consumption["Consumption"]
        BI["Dashboards and Reporting"]
        LIVE["Operational Tracking"]
    end

    ERP --> B
    OMS --> B
    WMS --> B
    TMS --> B

    B --> BM
    BM --> S1
    S1 --> S2
    S2 --> S3
    S3 --> S4

    S4 --> G1
    S4 --> G2
    S4 --> G3
    S4 --> G4
    S4 --> G5

    G1 --> BI
    G2 --> BI
    G3 --> BI
    G4 --> BI
    G5 --> BI

    S4 --> LIVE
```

### Bronze — Source-aligned data

The Bronze layer preserves the source data while adding ingestion metadata.

The initial implementation focuses on:

- Preserving source records.
- Retaining source batch identifiers and ingestion timestamps.
- Recording pipeline ingestion timestamps.
- Maintaining traceability back to the original ingestion batch.

The following metadata columns are standardized across the models:

| Column                  | Description                                                      |
| ----------------------- | ---------------------------------------------------------------- |
| `_batch_id`             | Identifier of the source ingestion batch.                        |
| `_source_ingested_at`   | Timestamp when the record landed in the raw zone.                |
| `_pipeline_ingested_at` | Timestamp when the transformation pipeline processed the record. |

Example Bronze model:

```sql
{{ config(
    alias='shipment_events',
    materialized='table'
) }}

SELECT
    * EXCEPT (batchid, ingestedat),
    batchid AS _batch_id,
    ingestedat AS _source_ingested_at,
    current_timestamp() AS _pipeline_ingested_at

FROM {{ source('supplychain', 'shipment_events') }}
```

The Bronze layer is intentionally kept close to the source representation. Business-level standardization and cleansing belong downstream.

### Silver — Cleaned and standardized data

The Silver layer will establish consistent and reliable representations of the operational entities.

Planned transformations include:

- Column naming standardization.
- Data type normalization and explicit casting.
- Handling inconsistent values, whitespace and formatting.
- Deduplication and record survivorship.
- Referential integrity validation.
- Historical data management using SCD Type 2.
- Standardization of timestamps and time zones.
- Reusable business transformation logic.

The objective is to create reliable, reusable entities that can support multiple analytical use cases.

### Gold — Business-ready analytical models

The Gold layer will organize the cleaned data into analytical models designed around business processes and reporting requirements.

Planned subject areas include:

| Subject area   | Analytical focus                                             |
| -------------- | ------------------------------------------------------------ |
| Procurement    | Supplier performance and purchase order reliability          |
| Inventory      | Stock availability, movements, shrinkage and inventory turns |
| Fulfillment    | Order fill rates, fulfillment efficiency and OTIF            |
| Transportation | Carrier scorecards, delivery performance and freight costs   |
| Finance        | Gross margins, landed costs and inventory valuation          |

The Gold layer will provide consistent metric definitions and reusable analytical datasets.

## 5. Data Sources

The project contains 17 extracts across four operational systems.

| System | Data entities                                                                                                                  |
| ------ | ------------------------------------------------------------------------------------------------------------------------------ |
| ERP    | Warehouse master, supplier master, product master, product sourcing, customer master, purchase orders and purchase order lines |
| OMS    | Sales orders, sales order lines, fulfillments, fulfillment lines and returns                                                   |
| WMS    | Stock movements and inventory snapshots                                                                                        |
| TMS    | Carrier master, shipments and shipment events                                                                                  |

### Dataset characteristics

- Historical coverage: January 2022 – October 2026.
- Approximately 150,000 unique sales orders.
- Approximately 2,750 business customers.
- 250 SKUs across eight product categories.
- 40 suppliers.
- Six distribution centers.
- Approximately 1.15 million transportation tracking events.

The dataset contains intentionally introduced data-quality issues, including duplicated records, inconsistent date formats, non-standard values and numeric fields stored as text.

These issues provide an opportunity to implement and demonstrate practical data engineering techniques.

## 6. Data Engineering Considerations

Several engineering concerns are central to the design.

**Idempotency and incremental processing**

Pipeline executions should be repeatable without introducing duplicate records. Incremental models and appropriate merge strategies will be used where they provide a clear advantage over full refreshes.

**Historical accuracy**

Business attributes such as supplier sourcing, customer warehouse assignments and product costs change over time. Historical reporting must preserve the context that was valid when a transaction occurred.

**Slowly Changing Dimensions**

dbt snapshots will be used where appropriate to capture historical changes using SCD Type 2, with downstream models preserving historical validity.

**Data quality and reconciliation**

Data quality will be measured rather than assumed. Cross-system reconciliation will include:

- OMS shipped quantities against WMS shipment movements.
- ERP purchase order receipts against WMS receipt movements.
- Inventory snapshots against cumulative stock movements.
- TMS shipment statuses against OMS fulfillment statuses.

**Time zone normalization**

The operational systems use different timestamp conventions:

- ERP: Headquarters local time.
- OMS: Headquarters, distribution-center or destination local time, depending on the event.
- WMS: Distribution-center local time.
- TMS: UTC.

A consistent time-handling strategy is required before calculating delivery performance and other time-dependent metrics.

## 7. Real-Time Tracking (Planned)

Beyond historical analytics, the project aims to demonstrate how the same data foundation can support operational tracking.

Since actual real-time feeds are unavailable, historical data will be replayed as business events.

Three entities will be tracked:

1. **Sales orders:** Order lifecycle, fulfillment milestones, backorders, shipment progress and delivery status.
2. **Purchase orders:** Supplier delivery progress, inbound shipments, receipts, rejections and expected delivery dates.
3. **Shipments:** Carrier scans, latest location, delivery estimates and transportation exceptions.

The design will account for:

- Duplicate events.
- Late-arriving events.
- Out-of-order events.
- Event time versus arrival time.
- Idempotent state updates.

The longer-term objective is to make the replay source replaceable with CDC or carrier webhooks without redesigning the downstream business models.

## 8. Repository Structure

The intended project organization is:

```text
datanature-supplychain/
│
├── models/
│   ├── bronze/
│   │   ├── erp/
│   │   ├── oms/
│   │   ├── wms/
│   │   └── tms/
│   │
│   ├── silver/
│   │   ├── erp/
│   │   ├── oms/
│   │   ├── wms/
│   │   └── tms/
│   │
│   └── gold/
│       ├── dimensions/
│       ├── facts/
│       └── marts/
│
├── snapshots/
│
├── seeds/
│
├── tests/
│
├── macros/
│
├── analyses/
│
├── dbt_project.yml
├── packages.yml
├── README.md
└── .gitignore
```

This represents the intended logical organization; the implementation will evolve as the project develops.

## 9. Running the Project

The transformations are developed using dbt and executed against the Spark target configured for the DataNature environment.

### Prerequisites

- Access to a DataNature workspace.
- Access to the project's source datasets.
- A configured dbt profile.
- A working Spark connection.

### Validate the dbt configuration

```bash
dbt debug --target spark
```

### Execute the transformation pipeline

```bash
dbt run --target spark
```

### Execute models and tests

```bash
dbt build --target spark
```

### Run a specific model

```bash
dbt run --select silver_shipment_events --target spark
```

### Generate and serve documentation

```bash
dbt docs generate --target spark
dbt docs serve
```

Execution commands assume the dbt project and Spark target have been configured in the environment.

## 10. Project Roadmap

The implementation is organized into progressive milestones.

- [x] Initialize dbt project on DataNature.
- [x] Establish the Bronze layer transformation pattern.
- [x] Preserve source batch and ingestion metadata.
- [ ] Complete Bronze models for all 17 extracts.
- [ ] Build standardized Silver models.
- [ ] Implement historical tracking and SCD Type 2.
- [ ] Implement data-quality tests and reconciliation checks.
- [ ] Develop Gold dimensions and fact tables.
- [ ] Establish standardized supply chain KPIs.
- [ ] Develop procurement, inventory, fulfillment and transportation analytics.
- [ ] Implement historical event replay.
- [ ] Develop real-time tracking and exception monitoring.
- [ ] Reconcile batch-derived and event-derived states.
- [ ] Publish analytical dashboards and business recommendations.

## 11. Expected Outcomes

The intended outcome is a unified analytical foundation that enables:

- Consistent supply chain performance measurement.
- Reliable cross-system reconciliation.
- Historical analysis of changing business relationships.
- Better visibility into inventory and fulfillment operations.
- Supplier and carrier performance evaluation.
- Identification of operational inefficiencies and financial losses.
- A foundation for near-real-time supply chain monitoring.

---

## 12. References

- [DataNature](https://datanature.ai/)
- [DataNature Documentation](https://docs.datanature.ai/)
- [dbt Documentation](https://docs.getdbt.com/)
- [Apache Spark Documentation](https://spark.apache.org/docs/latest/)

**Note:** Northstar Distribution and its associated operational data represent a fictional business scenario. The project is intended for data engineering practice and portfolio demonstration.
