# Review artifacts

Write these as you go, one numbered note per phase, into

```
<review-root>/<repo>/PR_Review_<num>_<YYYY-MM-DD>/
```

`<review-root>` is machine-local. Take it from `CLAUDE.local.md`; if it isn't set
there, ask once and use the answer for the rest of the session. Use the
`currentDate` from the runtime for the folder name.

```
00_scope.md           Phase 0 -- resolved settings, real diff, base-branch finding, size,
                      commit hygiene
00_rules.md           Phase 1 -- numbered convention checklist, each rule with its source,
                      ending with the Standing positions section
01_comps.md           Phase 1 -- goal comps and role comps, each with ref, description and
                      strength
01_approach.md        Phase 1.5 -- the sketch, written before the diff was read, and the
                      divergences between it and the PR
01_inventory.md       Phase 2 + 3 -- what was added, mechanical results, agent findings,
                      convention_check.py leads kept or dropped
02_findings.md        Phase 4 + 5 -- consolidated findings, severity, confidence, and the
                      rule coverage table
03_review_payload.md  Phase 6 -- the event, the review body and the anchor table
04_pass_<name>.md     Phase 4 -- one report per pass, opening with how it was invoked, the
                      files covered, and confirmation that 00_rules.md was applied
```

Never leave these in the repo, in `/tmp`, or in a scratchpad. The user will not
find them there.

## Archiving older reviews

Before writing the new folder, move the repo's finished reviews out of the way.
Move every folder in `<review-root>/<repo>/` whose PR is `MERGED` or `CLOSED`
to `<review-archive>/<repo>/`, and never overwrite a folder already there.
Leave a folder in place when its PR is open or when no PR exists. Find each
folder's PR this way:

- `PR_Review_<num>_...` and `Fresh_Review_<num>_...` belong to PR `<num>`.
  Check its state with `gh pr view <num> --repo <owner/name> --json state`.
- `Fresh_Review_<branch>_<date>` belongs to the PR that merged the reviewed
  work, which a branch name alone cannot identify. Branch names get reused, and
  a review of uncommitted work on the default branch names a branch that every
  PR in the repo's history may share. List the PRs merged on or after the
  review date with `gh pr list --repo <owner/name> --state merged --search
  "merged:>=<date>" --json number,headRefName,createdAt,files`. Keep those
  created on or after the review date whose changed files include the files the
  folder's `00_brief.md` puts in scope. When the brief names a feature branch,
  also require that branch as `headRefName`. Exactly one PR left means it is
  the folder's PR. None or several means the folder stays where it is, and the
  report names it as unresolved.

A `Fresh_Review_<branch>_...` folder that resolves to a merged or closed PR
moves under the name `Fresh_Review_<num>_<date>`. Then grep the vault for
wikilinks to the old folder name, skipping `.obsidian/`, and rewrite them to
the new name.

`<review-archive>` is machine-local, set next to `<review-root>` in
`CLAUDE.local.md`. If it isn't set, skip this step and say so. Wikilinks into a
folder that moves without a rename keep resolving, because Obsidian matches
`Reviews/<repo>/...` against the end of the full path. Report what moved and
what was renamed in one line.

`03_review_payload.md` is the file `review_payload.py` reads, so its shape is
fixed:

```
Event: APPROVE

## Review body

> one line, or nothing

---

## Inline comments

| id | path | line | comment |
|---|---|---|---|
| C01 | `path/to/file.py` | 581 | what to do ... |

## Thread replies

| id | in_reply_to | comment |
|---|---|---|
| R01 | 4829693866 (file.py:70, C17) | re-review reply in an earlier thread ... |

## Design calls

| D01 | body | - | premise ask, posts unless cut ... |
| D02 | `path/to/file.py` | 140 | approach question, posts unless cut ... |

## Held for clearance

| H01 | `path/to/file.py` | 90 | taste comment awaiting the user ... |
```

Only rows under `## Inline comments` and `## Thread replies` are posted, and the
body is only what sits in the `## Review body` blockquote. In a re-review, new
comments take `N` ids in place of `C`, and replies take `R` ids. A reply's second
cell starts with the id of the thread's root comment, from the earlier round's
threads on the PR. Text after that id is a note for the user and is not read.
Design calls take `D` ids and held comments
take `H` ids, each in their own section. A Design call whose path is `body` is
review-body text. When the user clears a row or does not cut it, move it into
the inline-comments table with the next `C` (or `N`) id, or into the body blockquote. Ids run without gaps, and every
finding in `02_findings.md` ends with a disposition: the `C`, `N`, `R` or `H` id it became,
or `dropped` with a reason. A finding that disappears between the findings note
and the payload with no disposition is a bookkeeping failure, and a blocker
dropped that way leaves the event arguing for a change nobody asked for.

The path is repo-relative, exactly as GitHub spells it in the diff --
`src/pkg/pkg/data_utils.py`, never the bare `data_utils.py`. Findings notes tend
to shorten paths once a file is under discussion, and copying that shortened form
into the payload makes every anchor on that file invalid. Take the path from the
diff, not from the prose around the finding.

What you validate is what you post, so edit the payload rather than the API call.

## The findings note

`02_findings.md` uses the same headings every time, so rounds and PRs can be
compared:

```
## Tier 0: wrong problem or approach
## Tier 1: changes numbers
## Tier 2: blocks a fix
## Tier 3: shape
## Tier 4: conventions
## Design calls
## Held for clearance
## Dropped
## Not verified
## Coverage
```

A tier with nothing in it says "None." under its heading. Each finding opens with
`confirmed` or `suspected` and closes with its disposition. `## Dropped` lists
each dropped finding with the reason in one clause. `## Not verified` holds what
the review could not check, such as production numbers, suites that could not run
and downstream repos not read, and `## Coverage` is the coverage table: problem, approach and tools first, then
one row per rule.
