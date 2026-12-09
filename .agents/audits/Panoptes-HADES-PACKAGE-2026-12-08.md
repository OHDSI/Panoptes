# Panoptes HADES package audit

## Assessment context

| Field | Assessed state |
|---|---|
| Mode and date | PACKAGE, development assessment on December 8, 2026 (America/New_York) |
| Package | Panoptes 0.3.0 at `C:\git\ohdsi\panoptes`, with [OHDSI/Panoptes](https://github.com/OHDSI/Panoptes) as origin |
| Revision | `develop` and local `origin/develop` at `1a0e39a688755acdbf5156215e095328e5a1b2c9`. The commit is titled “Updating to comply with CRAN.” No target release was specified. |
| Baseline working tree | No tracked changes or staged changes. The only untracked file at the initial inventory was the zero-byte `.agents/skills/audit-hades-package/SKILL.md`. No applicable AGENTS.md or .codex instructions were found. CONTRIBUTING.md and project settings were reviewed. |
| Current tooling changes | This audit filled the pre-existing skill file and added its two references, this report and local evidence logs. The maintainer subsequently supplied `.venv/` and authorized applicable exclusions. The top-level `.gitignore` and `.Rbuildignore` changes cover that environment. Package R source, tests, generated docs, metadata, and release workflows are unchanged. |
| Local environment | Windows 11 x64 (build 26300), PowerShell 5.1, Git 2.53.0.windows.1, R 4.6.1 UCRT, Codex CLI 0.171.0-alpha.13.2, Python 3.14.3 |

The local branch inventory places `main` and local `origin/main` at `076116b5b81d301f2b8929b4a635ad7a1885c27b`, tagged `v0.3.0`. Tags `v0.1.0` and `v0.2.0` are also present. The audit inspected metadata, namespace, license declarations, 10 implementation R files, 8 handwritten test R files, test fixtures, the 18 Rd files, vignette source and bundled outputs, schema and template files, NEWS, README, extras, workflows, package settings, and local history. The package has no owned SQL queries or SQL source files.

Codex discovery was confirmed by the installed host's `codex debug prompt-input '$audit-hades-package'`. An explicit, ephemeral read-only `codex exec` invocation loaded `C:\git\ohdsi\panoptes\.agents\skills\audit-hades-package\SKILL.md` and read both referenced files. This PACKAGE pilot applied that workflow to the working tree. The discovery and activation tests used the same repo-local skill.

## Primary guidance

All four rendered guides were retrieved December 8, 2026. None displays a page revision. The source revisions below identify the latest file commits located in the Hades source repository, independently of the rendered pages.

| Key | Guide | Revision evidence |
|---|---|---|
| DG | [Developer Guidelines](https://ohdsi.github.io/Hades/developerGuidelines.html) | Live page retrieved. No displayed revision recorded. |
| CS | [Code Style](https://ohdsi.github.io/Hades/codeStyle.html) | Live page retrieved. No displayed revision recorded. |
| PR | [Package Requirements](https://ohdsi.github.io/Hades/packageRequirements.html) | Live page retrieved. Source file commit [c054936](https://github.com/OHDSI/Hades/commit/c05493629d2d8167ad44bd56a210b42efac7afb0), February 21, 2022. |
| RP | [Release Process](https://ohdsi.github.io/Hades/releaseProcess.html) | Live page retrieved. Source file commit [a83fb22](https://github.com/OHDSI/Hades/commit/a83fb226ae8f8ffd91567a18768d30c541ff3c55), January 21, 2022. |

- The linked HADES linter allows 120 characters and disables indentation linting. The prose calls for tabs and recommends aiming for 100 characters. The Code Style page also has inconsistent wording on one-line braced bodies and stricter named-argument wording than the Developer Guidelines' very-simple-call exception. [HADES linter](https://github.com/OHDSI/Hades/blob/main/.lintr), [Code Style](https://ohdsi.github.io/Hades/codeStyle.html), [Developer Guidelines](https://ohdsi.github.io/Hades/developerGuidelines.html)
- The release guide names a cleanup workflow that is absent from the current EvidenceSynthesis workflow directory. The check workflow is present with all-branch triggers, three platforms, coverage publication and release automation. The weekly main check has a different purpose from the named cleanup workflow. [EvidenceSynthesis workflows](https://github.com/OHDSI/EvidenceSynthesis/tree/main/.github/workflows), [HADES check workflow](https://github.com/OHDSI/EvidenceSynthesis/blob/main/.github/workflows/R_CMD_check_Hades.yaml)
- The spellcheck example uses an outdated function spelling and the R-hub example refers to deprecated R-hub v1 tooling. Current devtools also lists its release helper under deprecated functions. Release checks and publication criteria still apply at the appropriate stage. No substitute remote service was invoked. [devtools spell check](https://devtools.r-lib.org/reference/spell_check.html), [devtools R-hub](https://devtools.r-lib.org/reference/check_rhub.html), [devtools reference](https://devtools.r-lib.org/reference/index.html)
- The R/SQL examples use old capitalization for `snakeCaseToCamelCase`. The boundary naming rule still applies where tables are transferred. The DG mentions Jenkins database resources alongside GitHub Actions. Current resource availability was not assumed. [DatabaseConnector querySql](https://ohdsi.github.io/DatabaseConnector/reference/querySql.html), [SqlRender reference](https://ohdsi.github.io/SqlRender/reference/index.html)

## Conclusion

The current package passes ordinary tests and the limited Windows check when audit tooling is excluded. Current local coverage is **82.56%**. Windows and Ubuntu CI at the exact committed SHA also passed and rebuilt the vignette. The working tree has confirmed HADES gaps in function side effects, source and function documentation, development conventions, and CI and release setup. The release-only actions are assessed as NOT_DUE. MacOS execution, live database support claims, ecosystem overlap, and parts of the historical development process still need evidence.

## Confirmed findings

Each row is a GAP. Priority expresses correction order and does not change the guide's strength. Confidence is high for directly observed behavior and file configuration unless stated otherwise.

| Control | Applicable criterion and strength | Current evidence and departure | Priority / confidence | Correction and verification |
|---|---|---|---|---|
| EFFECT-OPTION-01 | DG and PR, invisible effects. Explicit prohibition on setting options from functions. | `R/context.R:183–196` sets `sqlRenderTempEmulationSchema` with `withr::local_options()`. `tests/testthat/test-context.R:108–121` exercises the set-and-restore behavior. Restoration preserves caller state after return but the setting still occurs during the call. | High / high | Pass the context's emulation schema explicitly to consuming APIs. Verify inside the callback and after error/normal return that the pre-existing R option stays untouched and that emulation still receives the schema. |
| EFFECT-FILE-01 | DG and PR, invisible effects. Explicit prohibition on writes to unspecified destinations. | `R/adapters.R:17–25,50–57` writes raw key contents to a path chosen by `tempfile()` when the input is not an existing file. The public signatures at `R/context.R:30–33,183–188` have no destination parameter. The vignette describes the write and cleanup, but the caller still cannot choose the output. | High / high | Prefer accepting a caller-provisioned key file or require an explicit destination with clear ownership for materialization. Verify with synthetic key material, checking the chosen path exclusively and cleanup on success, failure and caller-supplied-file paths. |
| DOC-FUNCTION-01 | PR, function documentation. Each function and argument must be documented. DG expects roxygen at definitions. | 18 helpers lack function/formal docs at `R/adapters.R:1,9,17,28`, `R/ci-matrix.R:1,24`, `R/config.R:157,253`, `R/context.R:1`, `R/environment.R:13,32`, and `R/utils.R:24,39,44,48,52,60,79`. Two registered S3 print methods have only export tags at `R/context.R:84–85` and `R/environment.R:115–116`. | Medium / high | Document these helpers and the methods' `x` and `...`, using internal or shared topics where appropriate. Compare the inventory of functions and formals to roxygen topics after regeneration and rerun R check. |
| LIC-HEADER-01 | PR, copyright header. Each source file should start with an adapted copyright and license header. | Missing from line 1 of all 10 `R/*.R` files and all eight handwritten test R files (`tests/testthat.R`, `helper-config.R` and the six `test-*.R` files). Generated `inst/doc/using-panoptes.R`, HTML, Rd and NAMESPACE are outside this handwritten-source finding. | Medium / high | Add headers with correct copyright ownership and license wording. Verify the first block of all 18 files and rerun parsing and roxygen generation. |
| PKG-EXTRAS-01 | DG and PR, extras. `extras/PackageMaintenance.R` is required. | `extras/` contains only `implementation-notes.md`. The maintenance file is a present-day repository requirement. | Medium / high | Add the maintenance file with the current release-preparation commands and distinct publish steps. Verify the file exists, is excluded from the tarball under the existing extras rule and can be reviewed command by command. |
| R-INDENT-02 | CS, indentation. Use tabs and never use spaces or mixed indentation. | All 1,223 indented lines in the 18 handwritten R/test files use leading spaces. `Panoptes.Rproj:8–9` selects two spaces and `.lintr:7` disables indentation linting. | Low / high | Adopt tabs in scoped formatting work and align editor/linter settings with the prose. Rerun a raw-whitespace scan on R and test source, check multiline literals separately and rerun tests. |
| R-BRACE-02 | CS, if-then-else. Clauses should always use braces. | 11 implementation instances at `R/adapters.R:13`, `R/ci-matrix.R:63,66,88–90`, `R/config.R:67,201`, `R/environment.R:81,120`, `R/utils.R:66`. Three test instances at `tests/testthat/helper-config.R:28`, `test-ci-matrix.R:57`, `test-context.R:186` under `tests/testthat/`. | Low / high | Brace each executable conditional branch while preserving expression return values and else binding. Parse the expressions, verify branch operands are blocks and rerun tests. |
| R-LINE-01 | CS, indentation. Recommendation to aim for 100 characters. | Eleven handwritten implementation lines exceed the target: `R/adapters.R:10`, `R/ci-matrix.R:90,93`, `R/config.R:184,198`, `R/environment.R:34,44,46,50,76,77`. | Low / high | Wrap calls and messages or extract readable helpers where useful. Rescan handwritten R/test source at 100 characters and verify any restructured strings produce the same output. |
| R-CALL-01 | DG and CS, named arguments. CS directs naming multiargument calls. DG permits very simple calls. | Confirmed positional bindings are listed in the named-argument evidence below. Calls where names would label elements or change dispatch require contextual review. | Low / high for listed bindings | Name stable fixed formals using the resolved signature for each call, then recheck argument matching and run the ordinary tests. Preserve intentionally unnamed variadic elements and prescribed signatures. |
| CI-PUSH-01 | RP and PR, CI. R check runs on pushes to every branch. | `.github/workflows/R-CMD-check.yaml:3–6` restricts push to main/develop. Pull requests also trigger checks, but a branch push without a PR can be missed. The coverage workflow at lines 3–6 has the same branch filter. | Medium / high | Configure check triggers for all branch pushes. Keep any credentialed jobs separately scoped. Verify YAML and a subsequent maintainer-approved qualifying feature-branch push. |
| CI-SETUP-01 and CI-TAG-01 | RP, CI setup and release. Maintainers are directed to install the prescribed setup. PR expects automatic tagging. | Only R-CMD-check, test coverage and pkgdown workflows exist. No `compare_versions` or `deploy.sh`, or equivalent version-triggered tag/release/drat workflow. The pkgdown deployment at `.github/workflows/pkgdown.yaml:41–47` serves site files and does not provide this automation. Local version tags alone establish neither automatic creation nor distribution. The missing upstream cleanup workflow is assessed separately as NEEDS_INTERPRETATION. | Medium / high | With the maintainer, adapt current HADES check and release setup to the repo and approved publication permissions. Verify version comparison, check gating, intended events and tag/release/drat steps in an isolated rehearsal with publication disabled. |
| CI-IGNORE-01 | RP, CI setup. Add build exclusions for the named workflow and helper assets. | `.Rbuildignore:1–17` excludes `.github` but omits `deploy.sh` and `compare_versions`. Both helpers are also absent, so there is no observed inclusion of those files. | Medium / high | Add anchored exclusions with the release helpers. Inspect the resulting source tarball for their absence. |
| CI-BADGE-01 | RP, CI setup. Add a build-status badge to README. | `README.md:1–143` has no R-CMD-check badge. | Low / high | Add a badge for the actual check workflow. Verify that its image and click-through resolve to the intended workflow. |
| TEST-PUBLISH-01 | DG, coverage. Codecov with covr is a stated practice. | `.github/workflows/test-coverage.yaml:19–24` computes covr coverage. No workflow publishes to Codecov. | Medium / high | Configure Codecov publication for approved events. Verify that a permitted run publishes coverage for the same commit SHA, without exposing credentials to untrusted jobs. |
| TOOLING-BUILD-01 | DG and PR, package organization. Developer-only tooling belongs outside the built package. This consequence was introduced by skill setup. | The fallback tarball includes `.agents/skills/` and the limited check emits one hidden-directory NOTE. The complete `.agents` tree now also contains this report and logs, which were omitted from the test copy. | High / high | Add `^\\.agents$` to `.Rbuildignore` as a package correction, then verify a whole-tree source build has no `Panoptes/.agents/` entries or hidden-directory NOTE. |

### Named-argument evidence

A separate read-only pass applied the skill's contextual binding rules. It confirmed 207 sites across implementation (144), tests (53) and disabled vignette examples (10). The Code Style criterion supports the finding even where the Developer Guidelines' exception for very simple calls could apply, such as calls to `identical` or `inherits`. The tables give call-start lines. Paths in each table are relative to its stated directory.

In `R/`, these 26 calls bind package-owned fixed formals positionally:

| File | Call lines |
|---|---|
| `R/adapters.R` | 51 (`prepareKeyFile`), 66 (`panoptesError`) |
| `R/ci-matrix.R` | 2 (`getConfiguredDatabasePlatforms`), 92 (`panoptesError`) |
| `R/config.R` | 42 (`findPackageRoot(start)`), 44 and 59 (`panoptesError(message, class)`), 68 (`validateDatabaseTestConfig(config)`), 132 (`validatePlatformConfig(platform, index)`) |
| `R/context.R` | 12, 39, 46, 117, 128 and 163 (`panoptesError(message, class)`), 44 (`getDatabasePlatformConfig(config, dbms)`), 52 (`resolveDatabaseTestEnvironment(platform)`), 53 (`validateDatabaseTestEnvironment(platform, environment)`), 54 (`createPlatformConnectionDetails(platform, environment)`), 73 (`createUniqueDatabaseObjectName(prefix, maxLength)`), 191 (`createDatabaseTestContext(config, dbms, legacyAliases)`) |
| `R/environment.R` | 161 (`panoptesError`) |
| `R/platform.R` | 12 (`isScalarCharacter(x)`), 19 (`getDatabasePlatformConfig(config, dbms)`), 21 and 47 (`panoptesError(message, class)`) |

The other 118 implementation calls bind fixed base or external formals positionally:

| Called functions | Evidence under `R/` |
|---|---|
| `Sys.getenv`, `getOption` | `adapters.R:2,30`, `environment.R:80,84`, `platform.R:10,39`, `skip.R:8`, `context.R:111,112` |
| `grepl`, `gsub`, `substr` | `adapters.R:10,13,52`, `config.R:189,224`, `object-names.R:33,34,35,46` |
| `normalizePath` | `adapters.R:19,25`, `config.R:69`, `utils.R:61` |
| `tempfile`, `writeLines`, `Sys.chmod`, `withr::defer`, `unlink`, `do.call` | `adapters.R:21,22,23,24` (two calls), `64` |
| `tryCatch`, `on.exit`, `eval` | `adapters.R:63`, `context.R:114,124,125,200`, `utils.R:65` |
| `Filter`, `vapply`, `lapply` | `ci-matrix.R:3,16,17,18,35,61,62,65,81`, `config.R:131,134,248`, `environment.R:37,152`, `platform.R:45` |
| `setdiff`, `intersect`, `setequal` | `ci-matrix.R:78,79,80`, `config.R:90,97,143,144,166,173`, `environment.R:42` |
| `stats::setNames`, `vector`, `rep` | `environment.R:34,46,76,77` (two calls per line) |
| `format`, `sample.int`, `structure` | `object-names.R:39,43`, `utils.R:53` |
| `identical`, `inherits` | `ci-matrix.R:4,77,82`, `config.R:111,124,127,142,248,254`, `context.R:108,147`, `environment.R:142`, `platform.R:45`, `utils.R:67,72,82` |
| `sprintf` (fixed `fmt` only) | `adapters.R:67`, `ci-matrix.R:50`, `config.R:60,93,100,113,138,146,159,169,176,184,190,194,198,205,211,214,221,227`, `context.R:5,47,118,129,161`, `environment.R:44,50,155`, `object-names.R:43`, `platform.R:22,48`, `utils.R:34` |

The ordinary tests include these 53 additional sites:

| File under `tests/testthat/` | Package-owned | Base or external |
|---|---|---|
| `helper-config.R` | None | 20 (`gsub`) |
| `test-ci-matrix.R` | 5, 10, 27 (`validateDatabaseTestWorkflow`) | 32, 39, 40, 56 (`vapply`), 33, 41, 61 (`Filter`), 62 (`identical`), 68 (`readLines`), 69 (`grepl`) |
| `test-config.R` | 153 (`getConfiguredDatabasePlatforms`) | 13, 33, 34 (`dir.create`), 14, 35 (`writeLines`), 21, 42 (`file.copy`), 25, 46 (`unlink`) |
| `test-context.R` | 110 (`withDatabaseTestContext`) | 6 (`structure`), 111 (`sub`), 128, 129, 167, 178 (`grepl`) |
| `test-environment.R` | 6, 23 (`resolveDatabaseTestEnvironment`), 48, 52, 65 (`validateDatabaseTestEnvironment`) | 36, 37, 38 (`grepl`), 44, 60 (each `setNames` and `rep`) |
| `test-object-names.R` | 2, 3 (`createUniqueDatabaseObjectName`) | 7 (`identical`) |
| `test-platform.R` | 4, 6, 17, 23, 28 (`getSelectedTestDbms`), 5, 18 (`getDatabasePlatformConfig`) | None |

Disabled `vignettes/using-panoptes.Rmd` examples also bind fixed formals positionally at 65, 255, 327 (`dir.create`), 66, 328 (`file.copy`), 131 (`validateDatabaseTestConfig`), 152 (`vapply`), 175 (`withDatabaseTestContext`), 178 (`on.exit`) and 368 (`validateDatabaseTestWorkflow`). The README snippets repeat the pattern at 42, 43, 60 and 61. They are documentation examples, separate from runtime code.

Name only the verified fixed formals. For instance, `vapply` binds `X`, `FUN` and `FUN.VALUE`; collection elements and variadic formatting values keep their semantics. This review excluded syntactic and replacement interfaces, prescribed assertion and scoped test wrappers, and unresolved dynamically dispatched signatures. A code-like string at `tests/testthat/test-ci-matrix.R:66` checks for a driver-download command and does not invoke it. The top-level test bootstrap loads the two packages as prescribed.

## Complete control register

The [reusable control definitions](../skills/audit-hades-package/references/control-register.md) supply the full source section, criterion, strength, and applicability for each ID. This table records their assessment against Panoptes. Additional rows split outcomes that would otherwise obscure missing evidence.

| ID | Criterion and strength | Applicability and evidence / method | Status |
|---|---|---|---|
| WF-ISSUE-01 | DG expects GitHub issue tracking | Repository tracker in use. `DESCRIPTION:20`, `README.md:118–121`, [Panoptes issue #1](https://github.com/OHDSI/Panoptes/issues/1). | PASS |
| WF-ISSUE-02 | DG instructs assignment when someone is working or about to work | Issue #1 was unassigned. No independent evidence that a collaborator had started or was about to start it. | UNKNOWN |
| WF-MILESTONE-01 | DG expects milestones for planned versions and recommends useful descriptions and scope | Issue #1 has no milestone. Upcoming release plans and their milestone assignments were not established. | UNKNOWN |
| WF-PR-01 | DG expects issue and maintainer agreement before PR | No PR requested. Prior agreement/history was not established. | UNKNOWN |
| WF-PR-02 | DG requires guideline/style adherence in PR | No PR or base selected in PACKAGE mode. | NOT_APPLICABLE |
| WF-PR-03 | DG expects tests for new PR functionality where possible | No feature PR selected. Current whole-package tests assessed independently. | NOT_APPLICABLE |
| WF-PR-04 | DG directs restricting PR to its issue | No PR or linked issue selected for diff assessment. | NOT_APPLICABLE |
| WF-PR-05 | DG requires clean pre-submission R check | No PR selected. Local checks run now do not establish historical pre-submission checks. | NOT_APPLICABLE |
| WF-PR-06 | DG requires PRs to target and be current with develop | No PR selected. | NOT_APPLICABLE |
| WF-BRANCH-01 | RP says develop on develop. PR highly recommends keeping latest development there. | Branch/tag history and current checkout put post-tag work on develop. | PASS |
| WF-BRANCH-02 | RP and PR expect main at latest release and version tags | Local main and local origin/main at v0.3.0. All three known versions have v-prefixed tags. Scope is the observed local refs. | PASS |
| WF-MAIN-PUSH-01 | RP says no direct pushes to main | History identifies the v0.3.0 merge commit. Protection settings and historical push events were not verified. | UNKNOWN |
| WF-PUSH-01 | DG and RP expect a successful local check before pushing | Current CI and local checks cannot establish earlier pre-push activity. | UNKNOWN |
| PKG-STRUCTURE-01 | DG and PR expect standard R structure | DESCRIPTION, NAMESPACE, R, tests, man, inst and vignette reviewed. Package-only build/check passed. See separate tooling integration finding. | PASS |
| PKG-README-01 | DG expects a standard README | README includes purpose, features, examples, platform requirements, use, support, development and license. Badge assessed separately. | PASS |
| PKG-EXTRAS-01 | DG and PR require maintenance file | Missing in extras. Build excludes extras as intended. | GAP |
| DOC-FUNCTION-01 | PR requires every function and formal documented. DG expects roxygen. | Missing helpers and method docs in findings. Generated Rd/NAMESPACE otherwise matched roxygen run. No package dataset needs a topic. | GAP |
| DOC-VIGNETTE-01 | DG expects detailed vignettes. PR highly recommends them. | The complete 408-line source vignette covers a representative adoption workflow. | PASS |
| DOC-VIGNETTE-OUTPUT-01 | DG expects manual/vignettes to be accessible through R and published artifacts | Tracked HTML is only a 48-line overview. Its lines 39–42 point to the full source. Extracted R is two comments. Exact-commit CI rebuilt successfully, but no artifact comparison or current deployed-content check establishes what is served to users. | UNKNOWN |
| DOC-ARTIFACT-01 | DG should and RP requires generation of release docs | Full release artifact generation and publication belong to release modes. | NOT_DUE |
| DOC-WEBSITE-01 | PR expects HADES-style README/site generated by pkgdown | README structure, `_pkgdown.yml` and workflow establish setup. Local gh-pages ref shows deployment from v0.3.0. Current rendered site content and full stylistic conformance were not independently confirmed. | UNKNOWN |
| DOC-NEWS-01 | PR expects user-facing NEWS and advises avoiding issue references | `NEWS.md:1–34` records user-facing changes without issue references. | PASS |
| TEST-STRUCTURE-01 | DG and PR expect testthat structure | Bootstrap matches the prescribed loading and test_check pattern. Six test files and helper present. | PASS |
| TEST-UNIT-01 | PR expects unit tests | Tests cover config, platform selection, environment, context, object names and matrix drift. Local and exact-commit CI ordinary tests passed. | PASS |
| TEST-COVERAGE-01 | PR requires approximate 80% | 82.56% Windows local, 81.53% Ubuntu CI. Local `R/skip.R` coverage was 14.29%, which remains a useful test-improvement target. | PASS |
| TEST-PUBLISH-01 | DG states Codecov with covr practice | Coverage measured but no publication workflow. | GAP |
| TEST-DB-01 | DG conditionally expects environment variables for DB-requiring tests | Panoptes's own inspected ordinary suite uses mocks and fixtures. The bundled consumer template and vignette document protected variables for live jobs, outside execution scope here. | NOT_APPLICABLE |
| FUNC-SCALE-01 | PR expects OHDSI best practices and ideally empirical evaluation for method packages | Panoptes is test infrastructure, not an analytic estimator. It offers validator, drift and connection-attempt diagnostics. Estimator accuracy, empirical methodology and exposure/outcome-scale criteria have no direct subject here. | NOT_APPLICABLE |
| FUNC-OVERLAP-01 | PR expects no HADES duplication | Panoptes provides adapter orchestration and delegates connections to DatabaseConnector. A complete comparison to other HADES testing infrastructure is missing. | UNKNOWN |
| PLATFORM-DB-01 | PR conditionally requires broad database support | Direct connection verification applies. Ten DBMS are advertised and templated. Static breadth and mocks provide no server compatibility proof. | UNKNOWN |
| PLATFORM-OS-01 | PR expects Windows, macOS and Linux support | Windows local and exact-SHA Windows/Ubuntu CI. No current macOS result. | UNKNOWN |
| DEP-NECESSITY-01 | DG and PR limit new deps to unavoidable ones | Dependencies have identifiable roles. A design comparison to lighter or existing approaches is missing. | UNKNOWN |
| DEP-SOURCE-01 | PR allows only CRAN or HADES dependencies and expects Remotes for non-CRAN HADES entries | All seven declared package dependencies/suggestions report CRAN origin in installed metadata. No non-CRAN Remote required for these entries. | PASS |
| DEP-REUSE-01 | PR advises reusing HADES technologies and deps where possible | R and JDBC via DatabaseConnector align with ecosystem mechanisms. No exhaustive package-reuse comparison. | UNKNOWN |
| EFFECT-LIBRARY-01 | DG and PR prohibit attachment inside functions | No `library` or `require` invocation in runtime functions. Top-level test bootstrap is prescribed. | PASS |
| EFFECT-OPTION-01 | DG and PR prohibit setting options | Scoped mutation in context wrapper. | GAP |
| EFFECT-FILE-01 | DG and PR prohibit writes to unspecified destinations | Raw key file materialization uses an internal path. Prior home-directory creation is gone. | GAP |
| EFFECT-GLOBAL-01 | DG and PR prohibit global variables | Namespace constant tables and RNG side effects are real, but scope of the guide's global-variable prohibition is unclear for them. See interpretation below. | NEEDS_INTERPRETATION |
| EFFECT-NAMESPACE-01 | DG and PR instruct explicit external qualification | Runtime non-base calls use namespace qualification. NAMESPACE has exports and S3 registrations, rather than hidden imports. | PASS |
| R-TOOL-01 | CS highly recommends styler | No reliable evidence of historical use. | UNKNOWN |
| R-NAME-01 | CS specifies lower camelCase and initial-cap package names | Panoptes and inspected owned source follow convention. Registered S3 methods use prescribed generic/class interfaces. | PASS |
| R-NAME-02 | CS typically uses verb-led functions/noun variables and prohibits type-coded names | Most functions are verb-led. A few predicate and noun-style internal names fit the non-universal convention. No confirmed type-coded naming departure. | PASS |
| R-SPACE-01 | CS directs operator/comma spacing | Contextual R source review and clean configured lint. | PASS |
| R-SPACE-02 | CS directs parenthesis/bracket spacing | Contextual R source review and clean configured lint. | PASS |
| R-BRACE-01 | CS directs brace placement | Inspected braced blocks use the shown layout. The separate missing-braces rule is a GAP. | PASS |
| R-BRACE-02 | CS expects braces for every conditional branch | See 14 current source/test instances. | GAP |
| R-INDENT-01 | CS directs indenting inside braces | Blocks are indented. Whitespace type assessed separately. | PASS |
| R-INDENT-02 | CS requires tabs | 18 handwritten files use space indentation. | GAP |
| R-LINE-01 | CS recommends striving for 100 characters | 11 implementation lines exceed 100. | GAP |
| R-ASSIGN-01 | CS directs use of left-arrow assignment | Contextual review distinguishes assignment from named argument syntax. | PASS |
| R-CALL-01 | CS directs naming fixed arguments in multiargument calls. DG excepts very simple calls. | Confirmed positional bindings in named-argument evidence. Variadic semantics and unresolved calls are bounded there. | GAP |
| R-COMMENT-01 | CS expects reason-focused comments and comment formatting | R source primarily uses roxygen syntax. No confirmed ordinary comment departure in inspected code. | PASS |
| R-PIPE-01 | CS expects tidyverse pipes at line ends | No tidyverse pipelines. | NOT_APPLICABLE |
| R-JOIN-01 | CS expects explicit join keys | No applicable joins/merges. | NOT_APPLICABLE |
| SQL-CASE-01 | CS expects SQL naming/case convention | No owned SQL query source. JDBC connection strings are not SQL. | NOT_APPLICABLE |
| SQL-COMMA-01 | CS expects trailing SQL commas | No applicable SQL. | NOT_APPLICABLE |
| SQL-LAYOUT-01 | CS expects SQL tabs/field layout | No applicable SQL. | NOT_APPLICABLE |
| SQL-INTERFACE-01 | CS requires names converted at R/SQL tabular boundary | Panoptes passes connection details and schema names. It does not transfer named tables or data frames. | NOT_APPLICABLE |
| LIC-APACHE-01 | PR expects Apache 2.0 | `DESCRIPTION:17` declares Apache License (>= 2). README identifies Apache 2.0 and DESCRIPTION identifies OHDSI copyright role. | PASS |
| LIC-HEADER-01 | PR expects each source file to have a header | Missing from all 18 handwritten R files. | GAP |
| VERSION-SEMANTICS-01 | PR and RP specify three parts and compatibility by release type | Three parts confirmed. README permits breaking beta changes, without naming the version increment that would carry them. The v0.2.0..v0.3.0 diff removes the Spark connection-string mutation. Its effect on previously supported consumers is not established. | NEEDS_INTERPRETATION |
| CI-PUSH-01 | PR and RP direct R check on every branch push | Branch-filtered workflow. | GAP |
| CI-PLATFORM-01 | PR requires warning-free checks on three OSs for releases | No planned release in this audit. MacOS absent from current workflow, and no external macOS result was found. | NOT_DUE |
| CI-SETUP-01 | RP directs current required setup | Check workflow exists. Version comparison and drat release assets or their functional equivalent are missing. | GAP |
| CI-CLEANUP-01 | RP explicitly names the cleanup workflow in setup | The named file is absent upstream. The periodic main check is not a cleanup substitute. | NEEDS_INTERPRETATION |
| CI-IGNORE-01 | RP directs adding exclusions for named setup artifacts | Existing .github exclusion. Helper patterns are absent, as are the helper files. | GAP |
| CI-BADGE-01 | RP directs adding a build-status badge | Missing in current README. | GAP |
| CI-EXEC-01 | RP directs verifying Actions execute | Exact-SHA successful checks and coverage jobs, linked below. | PASS |
| CI-TAG-01 | PR expects automatic release tagging. RP describes trigger and delivery. | No tagging workflow in current tree. | GAP |
| REL-AUTH-01 | RP reserves creation to maintainer and expects develop prep | No release in scope. | NOT_DUE |
| REL-META-01 | RP mandates release metadata and tag/release checks | No intended version. Present DESCRIPTION Date absence is not a late release-preparation step. | NOT_DUE |
| REL-DOC-01 | RP mandates release regeneration and spellcheck | No release in scope. Roxygen drift checked locally for ordinary development. | NOT_DUE |
| REL-CHECK-01 | RP requires warning-free local and Actions release checks, with notes minimized | Development-only check results are recorded below. | NOT_DUE |
| REL-CRAN-01 | RP mandates checks/submission when going to CRAN | Commit title mentions CRAN. No submission or target release was specified. | NOT_DUE |
| REL-PUBLISH-01 | RP prescribes checked develop-to-main release merge and distribution | No release planned here. Setup gaps appear separately. | NOT_DUE |
| REL-ANNOUNCE-01 | RP release step, PR expects forum summary and changelog | Future announcement belongs after release. | NOT_DUE |
| TOOLING-BUILD-01 | DG/PR package organization, additional audit integration check | Tar inspection and limited check establish developer files bundled unintentionally. | GAP |

## Validation record

The local runs reused installed dependencies and installed the package into temporary check or coverage storage. Copies were made from the working tree. `.git`, the temporary check runner and audit output were omitted. The first build copied the skill files. The separate package-only check omitted all of `.agents` and was repeated after the Python environment and its exclusions arrived. The checks used redirected R user, cache and temp locations, cleared live database and JDBC selectors and credentials, and used mocks for connection behavior. The final check runs removed inherited `C.UTF-8` locale settings that triggered Windows R startup warnings during an earlier attempt. Incoming CRAN remote checks, the PDF manual, and requiring all suggested dependencies were outside local check scope.

| Check | Command / tool | Result and scope | Evidence |
|---|---|---|---|
| Baseline and final inventory | `git rev-parse HEAD`, `git status --short --untracked-files=all`, `git show-ref --heads --tags`, `git diff --check` | Current SHA, recorded dirty files and local tag topology. | Assessment context and Git diff. |
| Skill validation | `$env:PYTHONUTF8='1'` then `.venv\Scripts\python.exe <skill-creator>/scripts/quick_validate.py .agents/skills/audit-hades-package` | Python 3.14.3, PyYAML 6.0.4. `Skill is valid!` | Local validator output. |
| Skill discovery/activation | `codex debug prompt-input '$audit-hades-package'`, then `codex -a never exec --ephemeral -s read-only -C C:\git\ohdsi\panoptes <explicit skill invocation>` | CLI listed the repo skill. Read-only invocation opened the exact entrypoint and both references. | Host output, assessed path above. |
| Parse | `Rscript --vanilla`, `lapply(files, parse)` over R and test files | 18 parsed, exit 0. | [parse.log](logs/parse.log) |
| Unit suite | `Rscript --vanilla -e "devtools::test('.', reporter='summary', stop_on_failure=TRUE)"` | devtools 2.5.2 and testthat 3.3.2. Six files completed, 97 expectations, no failures, warnings or reported skips. No live DB execution. | [tests.log](logs/tests.log) |
| Configured lint | `Rscript --vanilla`, `lintr::lint_package('.')` | lintr 3.4.0 reported no lints. Local config does not establish tab or 100-column adherence. | [lintr.log](logs/lintr.log) |
| Coverage | `Rscript --vanilla`, `covr::package_coverage('.', quiet=FALSE, clean=TRUE)` | covr 3.6.5 measured 82.558140%, ordinary unit tests only. | [coverage.log](logs/coverage.log) |
| Roxygen drift | `Rscript --vanilla`, `roxygen2::roxygenise('.', roclets=c('rd','namespace'))` and SHA-256 comparison of man/NAMESPACE | roxygen2 8.1.0. Zero changed docs or NAMESPACE. Regeneration happened in a separate disposable copy without .agents. | [roxygen.log](logs/roxygen.log), [summary](logs/validation-summary.log) |
| Full source build | `R CMD build <assessment source>` | Exit 1. rmarkdown 2.32 could not find a usable Pandoc to rebuild the vignette in this subprocess. The diagnosis is a local tool constraint. | [build.log](logs/build.log) |
| Fallback build/check with skill | `R CMD build --no-build-vignettes <assessment source>`, `tar -tf <tarball>`, `R CMD check --no-manual --ignore-vignettes --timings --output=<check-dir> <tarball>` | Both R commands exit 0. Tests run successfully. Zero errors/warnings, one NOTE for .agents. Vignette check skipped, manual disabled. | [tar entries](logs/tar-contents.log), [00check.log](logs/00check.log) |
| Package-only fallback and Python exclusion | Same no-vignette build/check with .agents excluded from the source copy, plus `tar -tf` and `git check-ignore -v .venv/pyvenv.cfg` | Both R commands exit 0. `Status: OK`, tests pass. Vignette check skipped, manual disabled. The copied `.venv` was absent from the tarball and Git identifies the new ignore rule. | [00check-package-only.log](logs/00check-package-only.log), [tar exclusion](logs/venv-build-exclusion.log) |
| Exact-commit CI | GitHub Actions runs filtered to SHA `1a0e39a688755acdbf5156215e095328e5a1b2c9` and push event, then downloaded job logs | R 4.6.2 on Windows Server 2022 and Ubuntu 26.04.1. Both report `Status: OK`, vignette rebuilding OK and FAIL 0 / WARN 0 / SKIP 0 / PASS 97. Ubuntu coverage job reports 81.53%. Does not include local scaffolding. | [Windows check](https://github.com/OHDSI/Panoptes/actions/runs/48193360659/job/147926650959), [Ubuntu check](https://github.com/OHDSI/Panoptes/actions/runs/48193360659/job/147926651421), [coverage](https://github.com/OHDSI/Panoptes/actions/runs/48193360525/job/147926650517) |

## Recheck of prior observations and remaining uncertainty

- The earlier home JDBC-directory write is resolved. `R/adapters.R:1–7` reads a configured path or derives the default path without creating it. `NEWS.md:6–8` describes the change. Current raw-key materialization is still a distinct GAP. The scoped mock test confirms cleanup for normal wrapper return. Direct construction defers cleanup into its caller frame at `R/context.R:54–58`. A context returned out of that frame or a caller at top level may have different resource lifetime. Synthetic scope and error-path tests would establish whether cleanup happens too early or too late. No credential material was exposed or used.
- `R/object-names.R:38–46` uses `sample.int()`, advancing R RNG state. Document or isolate the effect if callers expect reproducibility. The guide lists specific global-state prohibitions but does not explicitly classify RNG draws. Literal binding tables in `R/environment.R:1–11`, `R/object-names.R:1–12` and `R/utils.R:1–22` are namespace bindings. The guide does not define whether immutable namespace constants count as globals. These are interpretation questions beside the confirmed option setter.
- Current origin and metadata point to OHDSI/Panoptes. Exact-SHA CI and the issue tracker establish that repository's existence. The prior future-repository concern is resolved. The rendered site and shipped summary vignette still merit comparison with a full regeneration. Local full vignette and manual/PDF checks, current pkgdown reproduction, macOS and live database tests were unavailable or not executed. CI supplies committed-source vignette evidence, but does not establish that the checked-in summary equals the rebuilt artifact.
- The beta notice can be read as applying only to development snapshots. Clarify the release promise against HADES's minor-version rule. To assess actual breaks, compare the last releases' API/schema and previously supported behavior using old consumer fixtures or CI evidence.
- Historical PR agreement, branch protection, milestone plans, full ecosystem overlap and current live database support remain open. No prior pilot execution was used as current evidence. No remote workflow, release or publication step was triggered.

## Prioritized corrections for separate work

1. Resolve the scoped option and implicit credential-file departures. Cover error paths and returned-context lifetime with synthetic credentials and mock connections.
2. Exclude `.agents` from R source builds and verify the tarball and check result. Keep reports private if future runs contain environment-sensitive logs.
3. Add the maintenance script, document internals and S3 formals, and add adapted copyright headers. Verify documentation drift and the expanded inventory.
4. Restore all-push R checks, publish approved coverage, add the badge and reconcile release automation with HADES maintainers. Add a macOS check before a supported release, gather claimed DBMS evidence, and confirm the intended CRAN and publication paths.
5. Make the mechanical style changes separately. Clarify the beta release compatibility contract, and regenerate and compare documentation with Pandoc and release tooling available.
