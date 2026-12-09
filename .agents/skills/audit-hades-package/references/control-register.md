# Starting HADES control register

This is a reusable starting inventory, not a frozen replacement for the official pages. At every audit, retrieve all four sources, record the baseline, and reconcile this register with the current text. Retain IDs when meaning is unchanged; record additions, changed strength, conflicts, and retired controls in the report.

Source abbreviations:

- **DG** — [Developer Guidelines](https://ohdsi.github.io/Hades/developerGuidelines.html)
- **CS** — [Code Style](https://ohdsi.github.io/Hades/codeStyle.html)
- **PR** — [HADES Package Requirements](https://ohdsi.github.io/Hades/packageRequirements.html)
- **RP** — [Release Process](https://ohdsi.github.io/Hades/releaseProcess.html)

The strength column deliberately retains modal language. `Expected practice` describes declarative text such as “we use”; it is not a synonym for `must`.

## Development workflow and repository organization

| ID | Source section | Criterion | Source strength | Applicability and evidence |
|---|---|---|---|---|
| WF-ISSUE-01 | DG / Issues | Use the repository GitHub issue tracker for issues. | Expected practice (“will be collected”) | Repository workflow; issue tracker or history evidence. |
| WF-ISSUE-02 | DG / Issues | Assign an issue to signal that a collaborator is or soon will be working on it. | Instruction (“assign”) | Issue-based work; issue history. |
| WF-MILESTONE-01 | DG / Milestones | Use milestones for future versions and link planned issues; recommended milestone details include version names, useful descriptions, and scoped issues. | `should`; subordinate details are recommendations | Repository planning; milestone evidence. |
| WF-PR-01 | DG / Pull requests | Before a pull request, file an issue and obtain maintainer agreement on the problem and basic proposal. | “should always” | PR mode or assessable contribution history. |
| WF-PR-02 | DG / Pull requests | A pull request adheres to Developer Guidelines and Code Style. | Listed as an “additional requirement” | PR mode; diff plus other controls. |
| WF-PR-03 | DG / Pull requests | Add unit tests for new functionality when possible. | “If possible” | PR adding functionality; diff and rationale if absent. |
| WF-PR-04 | DG / Pull requests | Restrict a pull request to its issue; put unrelated improvements in separate issues. | Imperative prohibition/instruction | PR mode; issue and diff. |
| WF-PR-05 | DG / Pull requests | Pass R check without errors or warnings before submission. | “Make sure” | PR mode; source-matched local evidence. |
| WF-PR-06 | DG / Pull requests | Target `develop` and be current with it. | “Always” | PR mode; base and merge-base evidence. |
| WF-BRANCH-01 | RP / develop branch; PR / Branches and tags | Do development on `develop`; keeping the latest development version there is highly recommended. | RP “should”; PR “highly recommended” | Development repositories; branch/history evidence. |
| WF-BRANCH-02 | RP / main branch; PR / Branches and tags | Keep `main` at the latest released version, do not push changes directly to it, and tag each released version `vX.Y.Z`. | RP “should” + prohibition; PR “should” | Repository history, tags, releases. |
| WF-PUSH-01 | DG / When unit tests are performed; RP / develop branch | Run local R check successfully before pushing development changes. | DG “should only”; RP “make sure” | Push/history claim; commit-matched evidence required. |
| PKG-STRUCTURE-01 | DG / Repo organization; PR / Code style and organization | Follow the basic structure of an R package. | Expected practice / declarative | All packages; package layout and build metadata. |
| PKG-README-01 | DG / README.md | Use the README as the repository main page with the referenced standard structure. | Expected practice (“has a standard structure”) | All packages; README inspection. |
| PKG-EXTRAS-01 | DG and PR / Extras folder | Include `extras/PackageMaintenance.R` with release-maintenance code. | Explicitly “required” | HADES package; file inspection. Do not execute it wholesale. |

## Documentation, testing, functionality, and dependencies

| ID | Source section | Criterion | Source strength | Applicability and evidence |
|---|---|---|---|---|
| DOC-FUNCTION-01 | DG / Documentation; PR / Function documentation | Use roxygen2 at the definition; document every function and every argument, with manual output. | PR says functions “should” use roxygen2 and each function/argument “must” be documented | All package functions, including internal functions unless current source narrows scope; source and generated Rd inspection. |
| DOC-VIGNETTE-01 | DG / Documentation; PR / Vignettes | Provide detailed usage explanations in vignettes. | DG expected practice; PR “highly recommended” | Packages with typical use cases; vignette inspection. |
| DOC-ARTIFACT-01 | DG / Documentation; RP / Creating a release | At release, regenerate manuals, vignette PDFs, and the pkgdown site and make documented materials available through R, repository PDFs, and the website. | DG “should” at release; RP mandatory release step | `RELEASE_READINESS` or `COMPLETED_RELEASE`; artifact and command evidence. |
| DOC-WEBSITE-01 | PR / README.md and website | Follow HADES style/organization for README and site; generate the site with pkgdown. | “should” | All HADES packages; configuration/site evidence. |
| DOC-NEWS-01 | PR / NEWS.md | Maintain user-facing NEWS and avoid developer-oriented issue references. | “should” | All packages; NEWS and release diff. |
| TEST-STRUCTURE-01 | DG and PR / Unit tests | Use the described testthat layout: `tests/testthat.R`, `tests/testthat/`, `test-*.R`, and `test_that` blocks. | Expected practice (“follows”) | Packages with R behavior; file/content inspection. |
| TEST-UNIT-01 | PR / Unit tests | Have unit tests. | “should” | All packages; test inventory and meaningful behavior. |
| TEST-COVERAGE-01 | PR / Unit tests | Keep unit-test coverage around 80%. | “must be around 80%” (approximate target) | When current source-matched coverage can be measured; do not invent an exact cutoff. |
| TEST-PUBLISH-01 | DG / Code coverage | Use `covr` with Codecov to measure/publish coverage. | Expected practice (“we use”) | HADES package CI; workflow and commit-matched Codecov evidence. |
| TEST-DB-01 | DG / Testing functions requiring database access | Make the required database-test environment variables available in applicable local and GitHub Actions runs. | “need” locally; “should” in Actions | Only packages whose tests require database access; configuration and safe execution evidence. |
| FUNC-SCALE-01 | PR / Implement OHDSI best practices | Implement OHDSI best practices, including large-scale application and user diagnostics for result validity. | Package “should”; “ideally” for empirical establishment | Method functionality where relevant; design, docs, tests, empirical evidence. |
| FUNC-OVERLAP-01 | PR / Minimize duplication | Do not duplicate functionality already owned by another HADES package. | “There should be no two” | HADES inclusion/ecosystem review; requires external package evidence. |
| PLATFORM-DB-01 | PR / Cross-database-platform support | If the package communicates with a user's database server, support a wide variety of platforms, principally through DatabaseConnector and SqlRender. | Conditional “must” | Database-communicating packages; implementation and platform test evidence. |
| PLATFORM-OS-01 | PR / Cross-operating system | Run without problems on Windows, macOS, and Linux. | “should” | All packages; source-matched execution on all three systems. |
| DEP-NECESSITY-01 | DG / Avoid unnecessary dependencies; PR / Minimize overall dependencies | Add dependencies only when completely unavoidable; core tidyverse packages are stated as allowed. | “Only ... if completely unavoidable” | Declared and runtime dependencies; design rationale. |
| DEP-SOURCE-01 | PR / HADES or CRAN | Depend only on HADES or CRAN packages; list non-CRAN HADES dependencies in `Remotes`. | “may only”; “should” for Remotes | All dependencies; DESCRIPTION and repository availability. |
| DEP-REUSE-01 | PR / Minimize added dependencies | Where possible reuse packages/technologies already used by HADES and avoid introducing new technology. | “Where possible”; “avoid” | Added/current unusual dependencies; ecosystem comparison. |

## Observable behavior and R source style

| ID | Source section | Criterion | Source strength | Applicability and evidence |
|---|---|---|---|---|
| EFFECT-LIBRARY-01 | DG / Function calls must not have invisible side effects; PR / Packages must not have invisible side effects | Do not call `library()` or `require()` inside a function; use namespace qualification. | Explicit prohibition (“Do not”) | Executable functions; parsed/contextual source inspection. Test bootstrap is not a function violation. |
| EFFECT-OPTION-01 | Same sections | Do not set R options in a function call. | Explicit prohibition (“Do not”) | Executable functions; scoped restoration does not erase the assignment. |
| EFFECT-FILE-01 | Same sections | Do not write files other than destinations specified by the user in the function call. | Explicit prohibition (“Do not”) | File-writing paths; trace caller control and actual writes. |
| EFFECT-GLOBAL-01 | Same sections | Do not use global variables. | Explicit prohibition (“Do not”) | Executable code; distinguish constants, namespaces, test state, and inferred RNG effects. |
| EFFECT-NAMESPACE-01 | DG and PR / Invisible side effects | Always qualify external package functions with their namespace rather than relying on attachment. | “always” | Runtime package code; account for imports, S3 dispatch, operators, and externally fixed interfaces before confirming a departure. |
| R-TOOL-01 | CS / Introduction | Use styler to apply the subset of the guide it supports. | “highly recommended” | Development practice; tool evidence. A clean styler result cannot establish controls it does not implement. |
| R-NAME-01 | CS / Case | Use lower camelCase for R functions and variables; start package names uppercase. | Expected practice (“we use”) | Handwritten R identifiers; recognize prescribed interfaces. |
| R-NAME-02 | CS / Naming conventions | Typically use verbs for functions and nouns for variables; do not encode data types or redundant “data” in names. | “typically”; “do not” | Handwritten identifiers; contextual review. |
| R-SPACE-01 | CS / Spacing | Put spaces around infix operators and `=` in calls and after, never before, commas; exceptions are `:`, `::`, and `:::`. | Imperative | Handwritten R; token/context inspection. |
| R-SPACE-02 | CS / Spacing | Put a space before control-flow parentheses but not function-call parentheses; do not pad parentheses/brackets, apart from comma spacing. | Imperative/prohibition | Handwritten R; token/context inspection. |
| R-BRACE-01 | CS / Curly braces and new line | Keep opening braces on the preceding line followed by a newline; keep closing braces on their own line except before `else` or a closing parenthesis. | “should never” / “should always” | Handwritten R; parsed/contextual inspection. |
| R-BRACE-02 | CS / If-then-else | Use braces for every if/then/else clause, even one-line clauses. | “should always” | Handwritten executable R; parsed/contextual inspection. |
| R-INDENT-01 | CS / Indentation | Indent code inside braces. | “Always” | Handwritten R; whitespace inspection. |
| R-INDENT-02 | CS / Indentation | Use tabs for indentation; never spaces or a mixture. | “use tabs”; “Never” | Handwritten R; raw whitespace inspection. A local editor/linter exception does not override this prose. |
| R-LINE-01 | CS / Indentation | Aim to keep lines at or below 100 characters and consider extraction when they grow longer. | Recommendation (“Strive”) | Handwritten R; line-length scan, reported as recommendation departure. |
| R-ASSIGN-01 | CS / Assignment | Use `<-`, not `=`, for assignment. | Imperative | Handwritten executable R; parsed/token inspection. |
| R-CALL-01 | DG and CS / Use named arguments | DG excepts very simple calls; CS says to name every argument in calls with more than one argument. Preserve both statements when assessing a call. | CS “make sure”; DG expected practice with exception | Resolve formals and semantics. Do not mechanically name `...` elements in `c()`/`list()`. Use `NEEDS_INTERPRETATION` if the different scope is decisive. |
| R-COMMENT-01 | CS / Commenting guidelines | Comment non-obvious intent, use `# ` per comment line, explain why rather than what, and use the shown section style. | Imperative plus example | Handwritten comments; contextual inspection. |
| R-PIPE-01 | CS / Tidyverse pipes | Put pipes at the end of a line. | “should always” | Code using tidyverse pipes. |
| R-JOIN-01 | CS / Dplyr joins and merges | Supply `by` for dplyr joins and merge statements. | “should always” | Applicable join/merge calls; formal/context review. |

## SQL and R/SQL interfaces

| ID | Source section | Criterion | Source strength | Applicability and evidence |
|---|---|---|---|---|
| SQL-CASE-01 | CS / SQL Case | Use lowercase snake_case for identifiers and uppercase reserved words. | Expected practice plus “should” | Handwritten/generated-owned SQL; distinguish vendor/third-party SQL. |
| SQL-COMMA-01 | CS / SQL Commas | Use trailing commas. | “should” | Multiline SQL lists. |
| SQL-LAYOUT-01 | CS / SQL Indentation and new lines | Indent SQL with tabs and put field definitions on new lines. | Declarative expected practice | Multiline SQL. |
| SQL-INTERFACE-01 | CS / Interfacing between R and SQL | Convert camelCase R names and snake_case SQL names at the language boundary. | “must” | Packages moving named data between R and SQL; interface implementation/tests. The named helper calls are examples/shortcuts, not the only permitted implementation. |

## Licensing and package identity

| ID | Source section | Criterion | Source strength | Applicability and evidence |
|---|---|---|---|---|
| LIC-APACHE-01 | PR / License | License the package under Apache 2.0. | “should” | DESCRIPTION, license material, repository presentation. |
| LIC-HEADER-01 | PR / Copyright header | Start each source file with an OHDSI copyright and Apache 2.0 header like the supplied example. | “should” | Package-owned source files; identify generated/third-party exclusions explicitly. |
| VERSION-SEMANTICS-01 | PR / Versioning; RP / Version numbering | Use three-part versions and classify micro/minor/major changes according to the documented compatibility semantics. | Declarative (“has”) | All versions; DESCRIPTION, NEWS, diff/history. |

## Continuous integration and release setup

| ID | Source section | Criterion | Source strength | Applicability and evidence |
|---|---|---|---|---|
| CI-PUSH-01 | RP / Continuous integration; PR / Continuous integration and unit test | Run R CMD check through GitHub Actions for every push/all branches. | RP declarative “all branches”; PR imperative “Use” and “every push” | Repository workflow triggers. A PR trigger does not replace every-push coverage. |
| CI-PLATFORM-01 | PR / Continuous integration and unit test | Released packages pass R check without warnings on Windows, macOS, and Linux. | “must” | Release modes; commit/tag-matched runs on all three systems. |
| CI-SETUP-01 | RP / Continuous integration | Include the referenced HADES check/cleanup workflows and `compare_versions` and `deploy.sh`. | Maintainers “need to” copy listed files | HADES package setup; compare current primary referenced template and report mismatches rather than inventing missing automation. |
| CI-IGNORE-01 | RP / Continuous integration | Exclude `.github`, `deploy.sh`, and `compare_versions` from package builds. | Instruction (“Add ... if not already there”) | Repositories containing/applying setup; `.Rbuildignore`. |
| CI-BADGE-01 | RP / Continuous integration | Add the documented build-status badge to README. | Instruction | All configured HADES repositories; README. Reconcile obsolete badge syntax if needed. |
| CI-EXEC-01 | RP / Continuous integration | Ensure GitHub Actions actually execute. | Instruction | Current repository; commit-matched run evidence, not configuration alone. |
| CI-TAG-01 | PR / Continuous integration and unit test; RP / Creating a release | Configure released-version tagging to occur automatically through the release process. | PR “should”; RP describes triggered automation | Release setup and completed releases; workflows, tags, run evidence. |

## Lifecycle actions

These controls remain in a `PACKAGE` register but are normally `NOT_DUE` until the corresponding lifecycle stage. Missing currently required setup can still be a `GAP` above.

| ID | Source section | Criterion | Source strength | Applicability and evidence |
|---|---|---|---|---|
| REL-AUTH-01 | RP / Creating a release | Only the package maintainer creates a release and prepares it on `develop`. | “Only”; “should” | Intended or completed release; identity and branch evidence. |
| REL-META-01 | RP / Creating a release step 1 | Update DESCRIPTION version/date, restrict Remotes to main branches, and ensure the version tag/release does not already exist. | Listed among mandatory steps | Release readiness/completed release; metadata and remote evidence. Treat deletion of an existing tag/release as destructive and never perform it during audit. |
| REL-DOC-01 | RP / Creating a release step 2 | Regenerate roxygen output, spellcheck, manual PDF, vignette PDFs, and pkgdown site, then apply the HADES-logo fix. | Mandatory release step | Release readiness/completed release; current commands, diffs, artifacts, logs. Reconcile outdated tool examples explicitly. |
| REL-CHECK-01 | RP / Creating a release step 3 | Pass local and GitHub R checks without warnings and fix as many notes as possible. | Mandatory; “as many ... as possible” for notes | Release readiness/completed release; exact source-state evidence. |
| REL-CRAN-01 | RP / Creating a release step 4 | For packages going to CRAN, run the specified Windows-development and R-hub checks and submit with the stated release command. | Conditional mandatory step | Only an intended/completed CRAN release; reconcile legacy commands with current tool behavior without claiming equivalence. |
| REL-PUBLISH-01 | RP / Creating a release steps 5–6 | After preparation is committed to `develop`, merge to `main`; a higher version on `main` triggers tag/release and drat publication. | Mandatory sequence / described automation | Release readiness or completed release; history, workflow, release, and drat evidence. Do not execute publication during audit. |
| REL-ANNOUNCE-01 | RP step 6; PR / Announce new releases | Announce each completed release in the OHDSI forum thread with a short summary and changelog link. | RP mandatory step; PR “should” | `COMPLETED_RELEASE`; forum evidence. `NOT_DUE` in an ordinary development audit. |

## Source/tool interpretation checks

Recheck these against current primary material at audit time:

- The guide's linked HADES `.lintr` has historically used a 120-character line-length setting and disabled indentation linting, while the prose says to strive for 100 characters and requires tabs. A clean linter result does not override or prove those prose controls. Linter-only rules are not automatically policy controls.
- The Code Style page has historically shown `snakeCaseToCamelcase`, while current SqlRender and DatabaseConnector APIs spell `snakeCaseToCamelCase`. Preserve the boundary-conversion requirement and identify stale helper spelling rather than requiring invalid code.
- The database-testing paragraph has historically mixed Jenkins resources with GitHub Actions. Do not infer current infrastructure availability, request live credentials, or expand a package's supported-platform claims from that paragraph alone.
- The Release Process has historically named `nightly_cleanup_Hades.yaml` even when the referenced template repository no longer contains it. Record the mismatch as `NEEDS_INTERPRETATION`; do not recreate obsolete automation or silently substitute a different workflow.
- Release commands for spellcheck, R-hub, and CRAN submission may be obsolete in current tools. Preserve the underlying lifecycle criterion, identify the stale command, and record the provenance of any current substitute.
