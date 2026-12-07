---
name: readability-and-naming
description: Reviews readability, naming conventions, and clarity, flagging confusing identifiers and structure.
license: CC0-1.0
metadata:
  category: code-quality
allowed-tools: Read, Grep, Glob, Write
disable-model-invocation: true
argument-hint: "[path or scope]"
---

**Target:** $ARGUMENTS

If no target path is given above, review the entire codebase.

---

Evaluate our code for readability and naming.

Review:

1. NAMING CONVENTIONS
   - Variables: descriptive vs cryptic (e.g., 'u' vs 'user')
   - Functions: verb-based, clear intent
   - Classes: noun-based, single responsibility
   - Constants: UPPER_CASE consistency
   - Private methods: underscore convention

2. NAMING CONSISTENCY
   - camelCase vs snake_case mixing
   - Abbreviation consistency
   - Domain terminology usage
   - British vs American spelling

3. CODE READABILITY
   - Self-documenting code
   - Need for comments (too many = code smell)
   - Magic numbers/strings
   - Complex boolean expressions
   - Ternary operator abuse

4. FUNCTION SIGNATURES
   - Parameter count (>3 is a smell)
   - Boolean parameters (avoid)
   - Optional parameter handling
   - Return type clarity

In the audit report, document a naming convention guide based on findings.

## Provide:

A structured finding report

A scale of 1/10 on how important each finding is

Remediation: precise code-level fix or config change (snippets welcome) if possible

## Constraints & style:

Be concrete and cite exact code locations and identifiers.

Prefer minimal, drop-in fix snippets over prose.

Do not invent files or functions that aren't present; if context is missing, mark as Unable to verify and say what code would prove it.

Write the report as one note in the Obsidian vault at `<review-root>/<repo>/Audit_readability-and-naming_<branch>_<YYYY-MM-DD>.md`, unless the workflow that invoked this pass names another location. `<review-root>` is the machine-local review root in `CLAUDE.local.md`, the same one `fresh-review` uses. `<repo>` is the repository's directory name, `<branch>` is the current branch with `/` replaced by `-`, and the date is today's. If the note exists, append `_2`, `_3`, and so on, and never overwrite an earlier audit. Write each paragraph as a single line, because Obsidian soft-wraps notes to the pane width. Never write the report into the repository.
