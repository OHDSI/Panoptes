# HADES audit report template

Use this structure, adapting headings without dropping required evidence.

## 1. Assessment context

Record:

- mode and audit date;
- package root, package name/version, repository URL;
- branch, commit, relevant tag/base, and whether the assessed tree is dirty;
- the exact pre-audit changes and any audit-created files, kept distinct;
- platform, R version, available tools, and validation scope;
- whether this is a development checkout or an intended/identified release.

## 2. Policy baseline

For each official guide, give its URL, retrieval date, visible revision or `none shown`, and retrieval result. Describe any frozen fallback, primary linked material consulted, source conflict, outdated command, or template mismatch.

## 3. Scoped conclusion

State what the available evidence establishes. Summarize confirmed gaps by source strength and the material unknowns. Do not claim official HADES certification, maintainer approval, or whole-package compliance from limited checks.

## 4. Findings

Give every confirmed applicable departure its own entry:

### `<control ID>` — `<short title>`

- **Criterion / source / strength:** link the exact guide section and preserve its modal wording.
- **Status / applicability:** normally `GAP`, with the applicable condition.
- **Evidence:** current file and line, diff, history, or execution evidence. Distinguish generated and handwritten material.
- **Expected / observed:** concise comparison.
- **Priority / confidence:** separate operational ordering from evidentiary confidence and policy strength.
- **Correction:** a concrete change that addresses the observed departure without expanding scope.
- **Verification:** a reproducible inspection or command and its expected result.

Group identical mechanical instances only when every location is enumerated and one correction/verification applies. Do not hide lower-strength findings in prose outside this section.

## 5. Complete control register

Include every applicable starting control plus audit-time additions or retired controls. Recommended columns:

| ID | Criterion and source | Strength | Applicability | Evidence / method | Status | Notes |
|---|---|---|---|---|---|---|

Use only `PASS`, `GAP`, `UNKNOWN`, `NOT_APPLICABLE`, `NOT_DUE`, and `NEEDS_INTERPRETATION`. Explain every status except self-evident passes backed by cited evidence. Preserve all sources when one control is deduplicated.

## 6. Validation record

For each check record:

| Check / exact command | Tool and environment | Assessed source state | Result | Log or evidence | Skips / exclusions / limitation |
|---|---|---|---|---|---|

Identify commands not run and why. Treat workflow configuration, current local runs, and commit-matched remote CI as different evidence classes.

## 7. Evidence limitations and interpretation notes

List unavailable platforms, database tests, remote history or CI, coverage, generated-artifact comparisons, source ambiguities, and isolation constraints. Explain how each limitation affects status.

## 8. Prioritized correction sequence

Order suggested corrections by risk and dependency while preserving policy strength. Keep release-stage actions separate from development corrections. End with only questions that could materially alter the assessment.
