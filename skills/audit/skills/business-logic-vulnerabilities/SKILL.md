---
name: business-logic-vulnerabilities
description: Analyzes business logic for security flaws such as workflow bypasses, race conditions, and abuse cases.
license: CC0-1.0
metadata:
  category: security
allowed-tools: Read, Grep, Glob, Write
disable-model-invocation: true
argument-hint: "[path or scope]"
---

**Target:** $ARGUMENTS

If no target path is given above, review the entire codebase.

---

## Business Logic Vulnerabilities

Analyze business logic for security flaws:

Check for:
1. Race conditions
   - Concurrent request handling
   - Double-spending prevention
   - Inventory management

2. Price manipulation
   - Client-side price validation only
   - Discount/coupon abuse
   - Currency manipulation

3. Workflow bypass
   - Skipping validation steps
   - Status manipulation
   - Approval process bypass

4. Time-based vulnerabilities
   - TOCTOU (Time of Check, Time of Use)
   - Expiration bypass
   - Timezone manipulation

5. Integer overflow/underflow
   - Calculation errors
   - Negative value handling

In the audit report, document a business logic threat model.

## Provide:

A structured finding report with the following for each issue:

Title, Severity (Critical/High/Medium/Low), CWE (if applicable), Evidence (file, function, line ranges), and a short Why it matters.

Exploitability notes and, where safe, a minimal PoC or reproduction steps (no real secrets).

Remediation: precise code-level fix or config change (snippets welcome), plus defense-in-depth guidance.

A summary risk score (0-10) and top 3-5 prioritized fixes that reduce risk fastest.

A checklist diff: which items from the "Check for" list are Pass/Fail/Not Applicable.

## Constraints & style:

Be concrete and cite exact code locations and identifiers.

Prefer minimal, drop-in fix snippets over prose.

Do not invent files or functions that aren't present; if context is missing, mark as Unable to verify and say what code would prove it.

Write the report as one note in the Obsidian vault at `<review-root>/<repo>/Audit_business-logic-vulnerabilities_<branch>_<YYYY-MM-DD>.md`, unless the workflow that invoked this pass names another location. `<review-root>` is the machine-local review root in `CLAUDE.local.md`, the same one `fresh-review` uses. `<repo>` is the repository's directory name, `<branch>` is the current branch with `/` replaced by `-`, and the date is today's. If the note exists, append `_2`, `_3`, and so on, and never overwrite an earlier audit. Write each paragraph as a single line, because Obsidian soft-wraps notes to the pane width. Never write the report into the repository.
