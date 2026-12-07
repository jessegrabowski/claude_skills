# The comps warmup

Read this in Phase 1, to brief the comps agents. Every later agent in the review
(the approach agent, the explore agents, every pass) is briefed with the
`01_comps.md` they produce. The review then judges the diff against how the repo
and its neighbors already do the same thing, instead of against the reviewer's
idea of good code.

A **comp** is existing code that does the job some part of the PR does: a sibling
model version, a transformer step, an engine, an asset, a DDL, a loader, a test
module, or the same idea in an upstream library. Each comp has a path at a stated
ref, a line on what it shows, and its strength:

- **consistent**: every comp that has occasion to show the idiom shows it the
  same way
- **majority**: most do, with an exception that has no visible reason
- **split**: no dominant pattern, so nothing here is a yardstick

## Two sections, two inputs

`01_comps.md` has two sections, built from different inputs so the approach agent
can stay blind to the diff in its Stage 1.

**`## Goal comps`** is built from the PR title, body, linked issue and commit
messages only. Its question is how the repo and its neighbors already meet goals
like this one: what does the same job today, where it lives, and which contract
or doc governs it. The agents for this section do not open the diff or the PR's
file list.

**`## Role comps`** is built from the PR's file list. Classify each changed or
added file by role. For each role, list two to four comps, nearest first:

1. siblings in the same package
2. the same role elsewhere in the repo
3. the same role in an associated repo
4. the same idea in an upstream library

## Go wide

Associated repos are part of the search, not an optional extra. Searching only
the PR's own repo misses reimplementations of upstream machinery, consumers that
will break, and the idiom the team actually converged on. For each section,
search:

- **The repo itself, at the base SHA.** `git show <base>:<path>` and
  `git grep <pattern> <base>`.
- **The repos that consume this one, and the repos it consumes.** Producers of
  its input tables, assets that read its outputs, and shared libraries it
  imports (data access, pricing, curve building). Find them through the
  cross-repo code-search index and the import graph. Read them at their current
  state, and say so in the comp.
- **Upstream libraries.** For library code, the library the PR's idea comes
  from (pymc and pytensor for model and graph code, for example) often already
  holds the canonical version.
- **History.** `git log --format='%h %an %as %s' -- <comp>` for each strong comp,
  and `gh pr list --search` for the PRs that introduced or migrated an idiom.
  When newer code does X and older code does Y, the repo is migrating toward X,
  and the comp says so.

The code-search index covers local checkouts, not the PR's head ref, and it may
predate the base SHA. Use it to locate candidates, then read each comp with
`git show` at the stated ref.

## Fan-out

Use sub-agents. Launch one comps agent per area in a single batch, and every
agent may launch its own sub-agents to cover an associated repo or an upstream
library:

- one agent for Goal comps
- one Role comps agent per cluster of related roles (model package, data path,
  tests, assets and DDL)

Each agent writes its section of `01_comps.md` and reports. Merge the sections,
dedupe, and keep each role's comps ordered nearest first.

## Done

Each role in the file list, and the goal, has at least two comps or a stated
shortfall, with the radius that was searched. Each comp has a ref, a one-line
description and a strength. A role with no comps anywhere is a finding for
Phase 1.5, because a one-of-a-kind module is either new ground or a missed
reuse.
