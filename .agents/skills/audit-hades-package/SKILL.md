---
name: audit-hades-package
description: Audit an OHDSI HADES R package, pull request, or release against the current official HADES developer, code-style, package-requirement, and release guides. Use for PACKAGE, PR, RELEASE_READINESS, and COMPLETED_RELEASE assessments that need traceable findings, corrections, verification methods, and explicit evidence gaps; do not use it to apply package fixes or publish a release.
---

# Audit a HADES package

Produce an evidence-based assessment, not an official certification. Report every confirmed applicable departure while preserving the source's actual strength. Keep source strength, status, priority, and confidence separate.

Before auditing, read:

- [references/control-register.md](references/control-register.md) for the starting control inventory and audit-time refresh rules.
- [references/report-template.md](references/report-template.md) for the required evidence and report shape.

## Choose the mode

Use `PACKAGE` by default.

- `PACKAGE`: assess the whole current development tree, including uncommitted changes.
- `PR`: compare with a specified base and distinguish introduced findings from pre-existing ones.
- `RELEASE_READINESS`: assess preparation and evidence for an intended release.
- `COMPLETED_RELEASE`: assess evidence that an identified release followed the process.

Do not assume a development checkout is a release candidate. Ask only for information necessary to resolve scope or authorize a consequential action; continue independent checks when evidence is missing.

## Establish the evidence boundary

Record the package root, package name and version, repository URL, branch, commit, tags relevant to the mode, and the exact pre-audit tracked and untracked changes. Record the requested mode, date, platform, R and tool versions, source state used by each check, and any preparation differences.

Read repository instructions before inspecting or running the package. Preserve existing changes. Audit requested source and generated material, but do not edit package code, metadata, tests, documentation, build exclusions, workflows, or release configuration unless the user separately asks for corrections.

## Refresh the policy baseline

At audit time, retrieve all four official pages, unless the maintainer explicitly supplies a frozen baseline:

- <https://ohdsi.github.io/Hades/developerGuidelines.html>
- <https://ohdsi.github.io/Hades/codeStyle.html>
- <https://ohdsi.github.io/Hades/packageRequirements.html>
- <https://ohdsi.github.io/Hades/releaseProcess.html>

Record retrieval dates and any visible revision. Follow primary links only as needed to interpret referenced configurations or tools. Compare the pages with the starting register and add, revise, or retire controls transparently. Do not silently substitute a newer template, linter, package convention, or remembered policy for the written guides. If a source is unavailable, identify the fallback baseline and limitation.

When sources overlap, use one control with every supporting citation. When they differ, preserve both statements and use `NEEDS_INTERPRETATION` only if the difference prevents a defensible assessment. Treat examples as examples unless the prose makes them normative.

## Assess controls

For each control, record its stable ID, source URL and section, concise criterion, original modal strength, applicability condition, evidence needed, assessment method, and status. Use only:

- `PASS`: sufficient evidence supports compliance within the stated scope.
- `GAP`: an applicable departure is observed; include a correction and verification method.
- `UNKNOWN`: necessary evidence or safe execution is unavailable or insufficient.
- `NOT_APPLICABLE`: the condition does not apply; explain why.
- `NOT_DUE`: the action belongs to a later lifecycle stage.
- `NEEDS_INTERPRETATION`: a real ambiguity or source conflict prevents a defensible determination.

Missing evidence is neither a pass nor a violation. A waiver, local convention, permissive lint setting, or cleanup after a prohibited side effect does not turn a departure into compliance. A recommendation departure remains visible as a recommendation; do not promote it into a mandatory release gate. Do not calculate a compliance percentage with arbitrary weights.

## Inspect the package in context

Inventory metadata, namespace, licenses, handwritten and generated R, SQL, tests, manuals, vignettes, NEWS, README, developer extras, editor/linter/build configuration, workflows, relevant history, and mode-specific repository evidence.

Use parsing and contextual inspection where practical:

- Separate executable code from strings, comments, examples, generated files, and third-party material.
- Separate production functions from test bootstrap and test-only helpers.
- Resolve the called function and formal binding before reporting unnamed arguments. Do not automatically name `...` elements in `c()` or `list()`, because that can change results.
- Recognize S3 methods and externally prescribed interfaces.
- Do not report the permitted `tests/testthat.R` package-loading bootstrap as a runtime-function violation.
- Report scoped option setters against an explicit prohibition on setting options even when restoration is reliable.
- Trace file destinations, caller control, ownership, credential lifetime, and cleanup before judging filesystem effects.
- Distinguish an explicit global-state rule from broader inferences such as random-number-generator state changes.

## Validate safely

Inspect tests and maintenance scripts before execution. Use isolated temporary library, home, cache, and output locations when checks may write outside the source tree. A copied source directory alone is not isolation. Disable or omit live credentials and database selectors; never source a combined release script wholesale. Run only individually understood commands.

Prefer parse, lint, documentation drift, unit-test, build, and package-check evidence appropriate to the environment. Do not install system dependencies, download JDBC drivers, connect to live databases, trigger remote workflows, push, tag, publish, submit to CRAN, or announce a release without separate authorization.

For every executed check, record the command, tool versions, platform, source state, result, log location, skipped tests, exclusions, and limitations. A workflow file or badge proves configuration, not execution. Old CI covers only its exact commit and platform; it does not validate current uncommitted changes. Leave unsafe or unavailable execution checks `UNKNOWN` and continue static review.

## Report

Use the report template. Every `GAP` needs observed evidence, expected behavior, a correction, and a verification method. Include the complete control register, including passes, unknowns, nonapplicable controls, and actions not yet due. Prioritize corrections without changing source strength. State questions only when an answer could materially change a status or correction.

Keep package-specific history and results in the audit report, never in this skill or its reusable control inventory. If audit tooling or reports live under the package root, identify whether build exclusion is needed; do not modify the exclusion file as part of an audit.
