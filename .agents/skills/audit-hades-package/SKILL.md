---
name: audit-hades-package
description: Audit an OHDSI HADES R package, pull request, or release against the official Package Requirements, Development Workflow, and Code Style guides. Use for evidence-backed conformance reports that distinguish HADES policy from lintr results.
---

# Audit a HADES package

Review the requested scope without changing the package. Use ordinary repository, Git, R, and document-reading tools where available. Report every confirmed applicable departure with evidence, a correction, and a way to verify it.

## Establish the baseline

Read all three sources for each audit, or use the revision explicitly specified by the user:

- [Package Requirements](https://ohdsi.github.io/Hades/packageRequirements.html) defines package inclusion criteria.
- [Development Workflow](https://ohdsi.github.io/Hades/developmentWorkflow.html) describes how to develop, test, and release a package.
- [Code Style](https://ohdsi.github.io/Hades/codeStyle.html) governs R, SQL, and behavior visible to callers. Compare it with the [HADES lintr configuration](https://github.com/OHDSI/Hades/blob/main/.lintr).

Record retrieval dates and revisions or blob hashes when available. If a rendered page is stale or unavailable, use the corresponding official Rmd in [OHDSI/Hades](https://github.com/OHDSI/Hades/tree/main/Rmd) at an identified revision and disclose the difference. If no authoritative text is accessible, mark affected assessments unknown. Follow linked primary sources for examples or implementation details when they affect a conclusion. Preserve the wording's force and scope. A requirement, an expectation, an approximate target, a recommendation, and an example have different implications.

## Scope the work

- **Package** is the default. Review current development, including relevant uncommitted changes.
- **Pull request**. Review the proposed diff against its actual base and distinguish introduced findings from pre-existing conditions. Use PR and issue evidence for process findings.
- **Release readiness**. Assess the proposed version, commit, and distribution channels before publication.
- **Completed release**. Verify the tagged source, workflow history, and published artifacts for the identified version.

Record the repository, package version, branch, commit, dirty state, and any base, target, or tag. Identify which evidence covers which revision and platform. Release execution is not due during ordinary development. Existing repository and CI setup can still be assessed.

## Assess the package and workflow

Use these review prompts to find evidence. Cite the exact applicable guide sections for conclusions.

- **Functionality and dependencies.** Examine OHDSI best practices, relevant scale and diagnostic evidence, and unnecessary overlap with other HADES packages. Check broad database-platform support when the package connects to a user's server and assess Windows, macOS, and Linux support. Inspect dependency origin, non-CRAN HADES entries in `Remotes`, necessity, and reuse. Assess across the actual supported interfaces. A mock, a template, or a driver list establishes only what it exercises or declares.
- **Organization and documentation.** Inspect standard R package structure, developer-only `extras/PackageMaintenance.R`, Apache 2.0 licensing, and the source-file header guidance. Check roxygen documentation for exported functions and data and the resulting help, usage vignettes, README, pkgdown site, and user-facing NEWS. The updated documentation criterion is about exported functions and data. Treat missing internal-helper documentation as a separate observation only if another applicable rule warrants it. Classify generated and vendored files before assessing headers or style.
- **Development and CI.** Review issue intake and assignment, milestones where applicable, focused PRs with prior issue and maintainer agreement, current `develop` base, tests for new functionality where possible, and clean local checks before submission or push. Check testthat structure and execution, coverage around 80% and the documented covr/Codecov workflow. Verify all-push R checks, the build badge, build exclusions, and the prescribed CI/release setup against the linked template. Distinguish configuration from an actual run. The workflow's template is in [DatabaseConnector](https://github.com/OHDSI/DatabaseConnector/tree/main), identified by the named files if the guide's link is misspelled.
- **Versions and releases.** Check three-part versioning and compatibility, ongoing development on `develop`, and the latest release on `main`. For a release, verify maintainer authorization, DESCRIPTION version/date and appropriate `Remotes`, unused target tag/release, NEWS, regenerated help/PDFs/pkgdown and logo, spellcheck, warning-free local and CI checks, and Windows/macOS/Linux evidence. Apply the Windows-devel, R-hub, and CRAN steps only when releasing to CRAN. Verify the prescribed merge and successful version-triggered tag, GitHub release, drat distribution, and forum announcement when due. Check current tool support where the guide names commands. Treat release operations such as deleting tags, pushing, publishing, and announcing as evidence to inspect unless separately authorized.

## Assess R and SQL in context

- **R layout and conventions.** Check lower camelCase for owned names, package naming, spacing, brace placement and braced branches, line-end pipes, purpose-driven comments, and `<-` assignment. The guide directs authors to always use two-space indentation inside braces and to aim for at most 120 characters per line. Recognize generated code, special syntax, and externally defined interfaces.
- **Calls.** Check explicit package qualification, names for fixed formals in multiargument calls, and explicit `by` in applicable joins and merges. Resolve actual argument binding. Do not suggest naming variadic values where that would change data or dispatch. The testthat bootstrap shown in Development Workflow is expected. Code in a string or comment is not an executed call.
- **Side effects.** Trace runtime attachments, option setting (including scoped setters), global state, and file destinations. Code Style permits temporary files in the OS temp folder when always cleaned up. Check ownership, whether cleanup protects writes that fail partway through, and whether returned objects depend on the file after cleanup. For other writes, establish whether the user specified the destination in the call. Classify a linter's additional side-effect warnings against the prose and actual behavior before reporting a policy departure.
- **SQL.** Review owned SQL files and embedded or generated SQL where the package controls the output. Check lower snake_case identifiers, uppercase keywords, trailing commas, tab indentation, field layout, and conversion between R camelCase and SQL snake_case at the interface. The R two-space rule does not apply to SQL.

## Interpret lintr evidence

Inspect both upstream and package-local settings, including version-dependent defaults and effective exclusions. Use trusted configuration in an isolated environment. Record the version, config revision, invocation, and files or rules skipped. Compare with prose rather than letting either a lint or its absence decide a finding.

The [December 10, 2026 upstream configuration](https://github.com/OHDSI/Hades/blob/0eeeb2bd759c08989f2d791af5c45d357ca783ce/.lintr) aligns with the guide's R naming convention and the 120-character target. Indentation linting is disabled and the undesirable-function checks are name-based. A lintr 3.4.0 fixture detected direct option and attachment calls, but not a scoped option helper, a temp-file write, or misindentation. Check contextual rules, such as named arguments, cleanup, and SQL, separately. The 50-character object-name check and other inherited defaults may have no corresponding written rule.

In the same fixture, the named directory exclusions suppressed **all** lints in `tests/` and `vignettes/`, including assignment and naming lints. The file's structure appears intended to suppress just the undesirable-function linter there. Named exclusions matching individual files restored the other checks in a follow-up fixture. The separate full exclusion of `extras/` worked as configured. Recheck these behaviors for the version under review and record effective coverage. See [lintr exclusion semantics](https://lintr.r-lib.org/reference/exclude.html).

## Verify and report

Inspect scripts, examples, and test setup before running checks. When safe, use an isolated copy with the assessed edits, disposable output and R home/cache/library as needed, and live credentials unavailable. Run applicable parse, lint, tests, R CMD build/check, and documentation checks. Keep skipped or unavailable checks visible. Review maintenance and release scripts without sourcing publication steps. Record commands, versions, logs, exclusions, and source state for each result.

For each confirmed finding give the source section and strength, applicability, file and line or execution evidence, observed departure, practical impact, correction, and verification. Group repeated instances when the same correction applies and give their locations. Report covered criteria as pass, confirmed gap, unknown, not applicable, not due, or requiring interpretation. Explain why evidence is missing or why rules conflict. Finish with the highest-impact corrections and remaining evidence gaps. A partial check does not establish package-wide conformance.
