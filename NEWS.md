# Panoptes (development version)

- Pass `context$tempEmulationSchema` explicitly to consumer APIs that need it.
  Panoptes no longer sets the SqlRender option during a test.
- Use `withDatabaseTestContext()` for raw BigQuery key contents. Direct
  `createDatabaseTestContext()` calls accept caller-owned key files. Scoped
  temporary keys are cleaned up even if a write or callback fails.

# Panoptes 0.3.0

- Removed the obsolete automatic `EnableArrow=0` mutation from Spark/Databricks
  connection strings. Panoptes now passes the supplied connection string
  through unchanged.
- Stopped creating the default JDBC driver directory in the user's home
  directory. Maintainers provision the driver directory explicitly before a
  live database test.

# Panoptes 0.2.0

- Added DuckDB as a supported local, credential-free database platform. DuckDB
  declarations use a database file path and do not require JDBC provisioning or
  an external-database workflow row.

# Panoptes 0.1.0

- Added a validated, authoritative database-platform declaration.
- Added canonical DBMS selection and enabled/required semantics.
- Added normalized `HADES_*` environment resolution with explicit legacy
  aliases and redacted printing.
- Added DatabaseConnector adapters for SQLite, PostgreSQL, SQL Server, Oracle,
  Redshift, Spark, BigQuery, Snowflake, and IRIS.
- Added a stable `panoptes_database_test_context`, scoped temporary BigQuery key
  files and SqlRender options, and explicit live connection verification.
- Added collision-resistant object names and static workflow drift validation.
- Simplified live CI to one complete pull-request/manual matrix; Panoptes has no
  scheduled tier or matrix-derivation API. The prototype `ci` declaration field
  is rejected as unknown.
- Added package templates, JSON Schema, unit tests, vignettes, and maintainer
  documentation.
- Expanded the consumer vignette into an end-to-end maintainer guide covering
  declaration, behavior tests, local execution, protected environments, CI,
  rollout, and troubleshooting.
