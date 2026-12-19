# SQL Assignments

A collection of SQL Server assignment scripts covering database design, querying, transactions, views, functions, triggers, and concurrency behavior.

## Repository Structure

| Folder | Main topic |
| --- | --- |
| `Day 5` | Hospital patient records and database administration exercises |
| `Day 6` | Telecom usage and billing queries |
| `Day 7` | Retail returns and refunds schema and exercises |
| `Day 8` | Retail inventory reservations, transactions, isolation, and concurrency |
| `Day 9` | Telecom prepaid subscriber views and functions |
| `Day 10` | Hospital ward capacity control and triggers |

## Topics Covered

- Database and table creation
- Primary, foreign, unique, default, and check constraints
- Inserts and analytical queries
- Database backup and restore concepts
- Transaction commits and rollbacks
- Stock reservation and insufficient-stock handling
- SQL Server isolation and concurrency demonstrations
- Views for filtering and hiding sensitive data
- Scalar and table-valued functions
- `INSTEAD OF` triggers
- Admission and capacity validation

## Folder Notes

### Day 5

Includes a hospital patient-record database, system database checks, database file discovery, user-defined database operations, and backup/restore exercises. The telecom billing script also contains subscriber, plan, call, and invoice exercises.

### Day 7

Contains retail categories, products, customers, stores, employees, and returns/refunds-related exercises.

### Day 8

Contains inventory reservation transactions and supporting scripts for session/concurrency demonstrations. The `SQLQuery1.sql` and `SQLQuery2.sql` files are intended to be used as paired session scripts.

### Day 9

Demonstrates views and functions for prepaid telecom subscribers, recharge summaries, validity calculations, and recharge history.

### Day 10

Demonstrates ward capacity checks using an `INSTEAD OF INSERT` trigger and audit-related objects.

## Notes and Caution

- These are learning/assignment scripts; some scripts contain hard-coded dates, database names, identifiers, sample credentials, or destructive database operations.
- Review scripts before execution, especially `DROP`, rename, backup, restore, transaction, and trigger exercises.
- Do not use sample passwords or credentials for production systems.
- Several scripts may need to be executed in a specific order.
- Some files include duplicate or partial exercises; run the intended section when a file contains work from more than one part.

