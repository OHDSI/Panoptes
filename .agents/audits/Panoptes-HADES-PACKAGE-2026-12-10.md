# Panoptes HADES PACKAGE audit

Audit date: December 10, 2026 (America/New_York)

## Summary

Panoptes 0.3.0 passed the local Windows source build, vignette rebuild, and ordinary unit tests. Local unit-test coverage was **82.56%**. `R CMD check --no-manual` found **0 errors, 0 warnings, and 1 NOTE** because the source tarball included `.agents/`.

The highest-priority code findings are a scoped R option mutation and an error path that can leave a partially written temporary credential file behind. Release setup and all-branch CI also need attention.

## Scope and baseline

- Repository: [OHDSI/Panoptes](https://github.com/OHDSI/Panoptes). Checkout at `C:\git\ohdsi\panoptes`.
- The audited branch was `develop` at `5533c490f13786676b47bdecdd0852ba5f4f7cc7`, matching local `origin/develop`. The local `main` ref pointed to `076116b5b81d301f2b8929b4a635ad7a1885c27b`, tagged `v0.3.0`.
- The working tree included the modified repo-local skill and deletions of the prior report, logs, and superseded skill references. These were the only uncommitted changes at assessment. The package source and configuration matched the audited commit. This report was saved after assessment.
- This was a development-stage package audit. No target release or PR was selected. Local execution used a disposable copy, with live credentials cleared and `.git/` and the ignored `.venv/` omitted. The copy included the current `.agents/` tree.

The rendered HADES pages were stale or unavailable at retrieval. The audit used the official Rmd sources and lint configuration retrieved December 10, 2026, at HADES revision `0eeeb2bd759c08989f2d791af5c45d357ca783ce`.

| Source | Blob |
|---|---|
| [Package Requirements](https://github.com/OHDSI/Hades/blob/0eeeb2bd759c08989f2d791af5c45d357ca783ce/Rmd/packageRequirements.Rmd) | `c9f5768d0d31f7590d32a9479398a3f2e213281c` |
| [Development Workflow](https://github.com/OHDSI/Hades/blob/0eeeb2bd759c08989f2d791af5c45d357ca783ce/Rmd/developmentWorkflow.Rmd) | `21f145c01e7ef7ddfd2332dd1989b15f98295ece` |
| [Code Style](https://github.com/OHDSI/Hades/blob/0eeeb2bd759c08989f2d791af5c45d357ca783ce/Rmd/codeStyle.Rmd) | `e0b3e4367e135893fc3674765e567c127c6f6187` |
| [Upstream `.lintr`](https://github.com/OHDSI/Hades/blob/0eeeb2bd759c08989f2d791af5c45d357ca783ce/.lintr) | `769b07483e8efff55ef29158f8fa6b4fe112d3eb` |

## Confirmed gaps

| Finding and source rule | Evidence and impact | Correction and verification |
|---|---|---|
| **Scoped R option mutation.** Code Style, *Function calls must not have invisible side effects*, prohibits setting options in a function. | [R/context.R:193](../../R/context.R#L193) sets `sqlRenderTempEmulationSchema` with `withr::local_options()`. The prior value is restored on exit, but the callback runs with the changed option. | Pass the emulation schema explicitly through the context and consuming calls. Verify that a pre-existing option remains unchanged inside the callback and after normal and error returns. |
| **Incomplete temporary-file cleanup.** The same Code Style section permits OS temp files when they are always cleaned up. | [R/adapters.R:21](../../R/adapters.R#L21) writes the key and attempts to set permissions before registering cleanup. A synthetic write that created a partial file and then failed left one file behind. The ordinary cleanup test passed. | Register cleanup before writing and make ownership explicit for direct and wrapped calls. Test normal return, write failure, callback error, and preservation of caller-supplied key files. |
| **Developer tooling bundled in the source tarball.** Package Requirements, *Code organization and style*, and Development Workflow, *Repo organization*, expect standard R package organization and separation of developer-only files. | [.Rbuildignore](../../.Rbuildignore) has no rule for `.agents/`. The tarball contained the audit skill, and R check raised a hidden-directory NOTE. The NOTE confirms the packaging issue independently of lint. | Add `^\.agents$` to `.Rbuildignore`. Inspect a fresh tarball and verify that a check on the resulting archive no longer reports the NOTE. |
| **Maintenance script absent.** Development Workflow, *extras folder*, explicitly requires `extras/PackageMaintenance.R`. | [extras](../../extras/) contains only implementation notes and is correctly excluded from the package build. | Add the maintenance script with the documented preparation steps. Review or test non-publishing steps in isolation and verify that the file stays out of the source archive. |
| **Source headers missing.** Package Requirements, *License*, and Development Workflow, *Copyright header*, say each source file should start with the standard header. | All 10 handwritten [package R files](../../R/) and eight handwritten [test R files](../../tests/) lack it. The count excludes generated namespace, Rd, and vignette output. | Add adapted headers with the appropriate copyright holder and Apache 2.0 terms. Inspect the opening lines of all 18 files. |
| **Unbraced conditionals.** Code Style, *If-then-else*, calls for braces even around single-statement branches. | The parsed inventory found 11 unbraced `if` expressions in package R and three in tests. Ordinary `else if` chains were excluded. Locations are listed below. | Brace the branches while preserving their return values. Reparse and rerun the tests. |
| **Positional arguments to multiargument calls.** Code Style, *Use named arguments*, directs authors to name arguments in these calls. | The formal-binding scan confirmed at least 144 implementation sites and 55 test sites. The count excludes replacement syntax and prescribed test interfaces. The README and vignette also contain illustrative instances. Examples include [R/adapters.R:51](../../R/adapters.R#L51) and [R/context.R:191](../../R/context.R#L191). | Name the resolved fixed formals. Preserve variadic values where adding a name would change behavior. Recheck the binding inventory and run the tests. |
| **R check misses pushes to some branches.** Package Requirements, *Testing and continuous integration*, and Development Workflow, *Continuous integration*, specify checks on every push. | [R-CMD-check.yaml:4](../../.github/workflows/R-CMD-check.yaml#L4) limits pushes to `main` and `develop`. The PR trigger does not cover an otherwise unassociated feature-branch push. | Run checks on all branch pushes. Inspect the workflow configuration and verify a subsequent qualifying feature-branch run. |
| **Prescribed CI and automatic release setup missing.** Development Workflow, *Continuous integration* and *Releasing a new version*, specifies support files, build exclusions, a badge, and version-triggered release automation. Package Requirements, *Versioning and releases*, expects automatic tags. | The three repository workflows contain no version-triggered tag, GitHub release, or drat publication path. `compare_versions` and `deploy.sh` are absent. [.Rbuildignore](../../.Rbuildignore) excludes `.github` but does not list the helpers, and [README.md](../../README.md) lacks the check badge. Existing tags do not establish automation. [DatabaseConnector template](https://github.com/OHDSI/DatabaseConnector/blob/main/.github/workflows/R_CMD_check_Hades.yaml) | Adapt the setup to Panoptes and add the helper exclusions and badge. Rehearse the version comparison and check gating with publication disabled. Confirm the intended tag, release, and drat steps, and verify the badge's destination. |
| **Coverage is measured but not published to Codecov.** Development Workflow, *Code coverage*, identifies `covr` with Codecov as the standard workflow. | [test-coverage.yaml:22](../../.github/workflows/test-coverage.yaml#L22) measures coverage without a publication step. The separate approximate 80% coverage target is met. | Configure Codecov publication for approved events. Verify that a run publishes coverage for the same commit SHA. |

### Style evidence

Unbraced expressions occur in [adapters.R](../../R/adapters.R#L13) at 13, [ci-matrix.R](../../R/ci-matrix.R#L63) at 63, 66, 88, 89, and 90, [config.R](../../R/config.R#L67) at 67 and 201, [environment.R](../../R/environment.R#L81) at 81 and 120, and [utils.R](../../R/utils.R#L66) at 66. The test instances are [helper-config.R:28](../../tests/testthat/helper-config.R#L28), [test-ci-matrix.R:57](../../tests/testthat/test-ci-matrix.R#L57), and [test-context.R:186](../../tests/testthat/test-context.R#L186).

The positional-argument inventory below gives the unique start lines. Some lines contain multiple calls.

| File | Confirmed call sites | Lines |
|---|---:|---|
| [`R/adapters.R`](../../R/adapters.R) | 17 | 2, 10, 13, 19, 21, 22, 23, 24, 25, 30, 51, 52, 63, 64, 66, 67 |
| [`R/ci-matrix.R`](../../R/ci-matrix.R) | 18 | 2, 3, 4, 16, 17, 18, 35, 50, 61, 62, 65, 77, 78, 79, 80, 81, 82, 92 |
| [`R/config.R`](../../R/config.R) | 41 | 42, 44, 59, 60, 68, 69, 90, 93, 97, 100, 111, 113, 124, 127, 131, 132, 134, 138, 142, 143, 144, 146, 159, 166, 169, 173, 176, 184, 189, 190, 194, 198, 205, 211, 214, 221, 224, 227, 248, 254 |
| [`R/context.R`](../../R/context.R) | 25 | 5, 12, 39, 44, 46, 47, 52, 53, 54, 73, 108, 111, 112, 114, 117, 118, 124, 125, 128, 129, 147, 161, 163, 191, 200 |
| [`R/environment.R`](../../R/environment.R) | 18 | 34, 37, 42, 44, 46, 50, 76, 77, 80, 84, 142, 152, 155, 161 |
| [`R/object-names.R`](../../R/object-names.R) | 7 | 33, 34, 35, 39, 43, 46 |
| [`R/platform.R`](../../R/platform.R) | 10 | 10, 12, 19, 21, 22, 39, 45, 47, 48 |
| [`R/skip.R`](../../R/skip.R) | 1 | 8 |
| [`R/utils.R`](../../R/utils.R) | 7 | 34, 53, 61, 65, 67, 72, 82 |
| [`tests/testthat/helper-config.R`](../../tests/testthat/helper-config.R) | 1 | 20 |
| [`tests/testthat/test-ci-matrix.R`](../../tests/testthat/test-ci-matrix.R) | 13 | 5, 10, 27, 32, 33, 39, 40, 41, 56, 61, 62, 68, 69 |
| [`tests/testthat/test-config.R`](../../tests/testthat/test-config.R) | 12 | 8, 13, 14, 21, 25, 33, 34, 35, 42, 46, 133, 153 |
| [`tests/testthat/test-context.R`](../../tests/testthat/test-context.R) | 7 | 6, 110, 111, 128, 129, 167, 178 |
| [`tests/testthat/test-environment.R`](../../tests/testthat/test-environment.R) | 12 | 6, 23, 36, 37, 38, 44, 48, 52, 60, 65 |
| [`tests/testthat/test-object-names.R`](../../tests/testthat/test-object-names.R) | 3 | 2, 3, 7 |
| [`tests/testthat/test-platform.R`](../../tests/testthat/test-platform.R) | 7 | 4, 5, 6, 17, 18, 23, 28 |

## Local lint versus upstream

[Panoptes `.lintr`](../../.lintr) shares upstream's camelCase and 120-character settings. Both disable indentation linting. Panoptes disables object-usage linting and lacks upstream's undesirable-function rules and directory exclusions.

Using lintr 3.4.0, the local configuration reported zero lints. Upstream initially reported 57 object-usage diagnostics, all of which cleared after loading the package namespace. A fresh fixture confirmed that the upstream directory exclusions suppressed every lint under `tests/` and `vignettes/` with this version. The same fixture produced naming, assignment, and undesirable-function lints under `R/`. The current clean lint results do not cover the confirmed named-argument and scoped-option findings.

Manual and parser checks found no leading tabs or lines over the updated 120-character target in the 18 handwritten R and test files. There was no package-owned SQL to assess.

## Verification

| Check | Result and scope |
|---|---|
| R parse and unit tests | Windows, R 4.6.1 UCRT. Parsing covered 18 R files. `testthat::test_local()` with testthat 3.3.2 reported 97 passes across 32 test blocks, with zero failures, errors, warnings, or skips. |
| Coverage | `covr::package_coverage()`, covr 3.6.5, reported 82.56% locally. `R/skip.R` was the lowest-covered implementation file at 14.29%. |
| Documentation | `roxygen2::roxygenise()`, roxygen2 8.1.0 with Rd and namespace roclets, reproduced `NAMESPACE` and 18 Rd files byte-for-byte. Exported-function documentation met the current criterion. |
| Source build and R check | `R CMD build` used Pandoc 3.10 and rebuilt the vignette, replacing the abbreviated checked-in outputs in the tarball. `R CMD check --no-manual` verified vignette rebuilds and tests, with the single `.agents/` NOTE above. The repository-index warnings appeared in the console and did not become R check WARNING findings. |
| Exact-commit CI | Runs for `5533c49` used R 4.6.2 on Windows and Ubuntu. Both reported 97 passes, successful vignette rebuilds, and one hidden-directory NOTE. The Ubuntu coverage job reported 81.53%. [Windows check](https://github.com/OHDSI/Panoptes/actions/runs/48328281737/job/148389316992) · [Ubuntu check](https://github.com/OHDSI/Panoptes/actions/runs/48328281737/job/148389317751) · [Coverage](https://github.com/OHDSI/Panoptes/actions/runs/48328281795/job/148389317256) |
| Dependency and site evidence | Installed metadata identified all seven dependencies and suggestions as CRAN-sourced. A pkgdown-generated site artifact was present on `gh-pages`. |

## Evidence gaps and lifecycle limits

- **Runtime support.** macOS and live DBMS compatibility remain unverified. The ten declared DBMSs, workflow templates, and mock tests establish the intended coverage and exercised logic. They do not establish behavior against the live servers.
- **External and historical evidence.** The local check could not access CRAN repository indexes. The public pkgdown deployment was not verified. Dependency necessity, ecosystem overlap, milestone use, and historical pre-push checks remain unverified.
- **Release work.** No intended or completed release was selected. PDF manual generation, release publication, CRAN submission, and the forum announcement were outside this development check. Repository-level CI and release setup were reviewed.

## Recommended correction order

1. Remove the runtime option mutation and close the temporary credential-file failure path.
2. Exclude `.agents/` and verify the next source tarball and R check.
3. Add the maintenance script and source headers, then address the mechanical R style findings.
4. Enable all-push checks, configure approved coverage publication, and reconcile release automation with the current HADES workflow. Collect macOS and live-platform evidence for the relevant release.
