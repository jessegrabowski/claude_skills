# Audit record

Every run leaves one note in the vault, including a clean run and a run that applied nothing. The notes are a corpus for finding recurring failures and turning them into `CLAUDE.md` or `AGENTS.md` instructions, so each field is written to be counted across runs. Keep the field names and the listed values exact.

## Location

```
<vault>/Idiom Audits/<repo>/Idiom_Audit_<slug>_<YYYY-MM-DD>.md
```

- `<vault>` is the ancestor of `<review-root>` that contains `.obsidian/`. Take `<review-root>` from `CLAUDE.local.md`. If it isn't set there, ask once.
- `<repo>` is the name of the repository directory, matching the folder names under `<review-root>`.
- `<slug>` is the stem of the file when one file is in scope, otherwise the branch name with `/` replaced by `-`.
- Use the runtime's current date. If the note exists, append `_2`, `_3`, and so on. Never overwrite an earlier record.

The folder sits outside `<review-root>` because `clean-archive` assigns every folder under `<review-root>/<repo>/` to a PR and moves it when the PR closes. These notes stay in place after the work merges.

## Template

Write each paragraph as a single line, because Obsidian soft-wraps notes to the pane width. Each field holds one line.

```markdown
---
repo: <owner/name, or the directory name when there is no remote>
date: <YYYY-MM-DD>
scope: <the scoped files, or the diff range>
commit: <short HEAD sha, with -dirty when the tree has uncommitted changes>
mode: report | apply
exemplars: auto | like
confidence: normal | low
reinvention: <count>
deviation: <count>
tension: <count>
---

# Idiom audit: <slug>

## Exemplars

Per role, the files chosen and one line each on why.

## Idiom profile

| idiom | dimension | strength | codified | citations |
|---|---|---|---|---|

## Findings

### F1 <Reinvention | Deviation | Tension>

- dimension: <helpers | vocabulary | module-shape | signatures | data-errors | documentation | tests>
- location: `path:line`
- departure: how the code departs from the idiom
- evidence: `exemplar:line`, `exemplar:line`, or the config key
- strength: <consistent | majority>
- change: the concrete change
- global-rule: the quoted `~/.claude/CLAUDE.md` rule, Tension findings only
- origin: <agent | unknown>
- level: <repo | global>
- instruction: the instruction that would have prevented this finding
- outcome: <open | applied | declined>
```

## Fields

The profile table lists every consistent and majority idiom observed, including the ones the scope already follows. The chat report trims this table and the record does not, because a followed idiom is still a candidate instruction. `codified` names the config key or document that states the idiom, or `no` when the maintainers only practice it. A consistent idiom marked `no` is what a repo's `AGENTS.md` is missing.

`origin` is `agent` when the scoped code was written in this session, or the user says an agent wrote it. Otherwise it is `unknown`, since `git blame` shows who committed the code and that person may have committed agent output. Only `agent` findings count as evidence about agent behavior.

`level` is `repo` when the lesson depends on this codebase, as with a named helper, and `global` when it would hold in any repo, as with "search `utils` and `conftest.py` before writing a helper". `instruction` is an imperative sentence ready to paste into the matching file. Leave it empty when no instruction would have prevented the finding.

`outcome` starts as `open`. It becomes `applied` when the code changes to match the idiom and `declined` when the user keeps the code as it is, including when a Tension decision goes to the global rule. Findings surfaced as proposals under `--apply` stay `open` until the user decides.

## When to write

Write the note after the report, before offering to apply anything, so the record exists if the session ends there. When the user decides on a finding, update its `outcome` in place. Do this in the same note, and leave every other field as first written. Report the note's path in the line after the closing summary.
