# Contributing to Panoptes

Panoptes changes should preserve a small, test-support-focused API. New public
extension points should be driven by at least two consuming HADES packages.

Before opening a pull request:

```r
devtools::document()
devtools::test()
devtools::check()
lintr::lint_package()
```

Do not add real credentials, server names, connection strings, or writable
schemas to fixtures. Adapter tests must inject a connection-details factory and
must not require JDBC downloads or a live database. Error and print tests should
verify that credential values cannot appear in output.

Configuration changes must update all three normative artifacts together:

1. `validateDatabaseTestConfig()`;
2. `inst/schema/hades-database-platforms.schema.json`; and
3. `inst/templates/hades-database-platforms.yml`.

Package-specific behavior, fixtures, and database-object cleanup belong in the
consuming package rather than Panoptes.

## Release preparation

On `develop`, follow [HADES Development Workflow](https://ohdsi.github.io/Hades/developmentWorkflow.html)
and run `preparePackageRelease()` from [extras/PackageMaintenance.R](extras/PackageMaintenance.R).
Review the Windows, macOS, and Linux checks before merging the release to `main`.
Record live database evidence separately using authorized test environments.

For release automation, configure the `hades-release` GitHub environment for
`main` with maintainer review, give its `HADES_DRAT_TOKEN` write access to
`OHDSI/drat`, and set the repository variable `HADES_RELEASE_ENABLED` to
`true` when ready to enable publication. The workflow checks for a new version
and a successful check matrix before it publishes. To rehearse without
publication, run `Rscript --vanilla compare_versions` and run `deploy.sh` with
a source archive and a disposable local drat checkout.

Coverage runs on branch pushes and pull requests. Set the `CODECOV_TOKEN`
repository secret to publish coverage on pushes in the OHDSI repository.
