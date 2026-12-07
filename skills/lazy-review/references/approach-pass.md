# The approach pass

Read this in Phase 1.5, to brief the approach agent. The agent gets this file's
path, the real scope from Phase 0, the path to `00_rules.md`, and the settings.
Do not give it findings, a hypothesis, or your reading of the diff.

Line-level review takes the PR's framing as given: the goal it states, the
design it picked, the tools it reached for. The approach pass is the one place
in the review that does not. Its value comes from forming a view of how the goal
should be met **before** reading the code that meets it, so the diff is judged
against that view and not the other way round.

## Stage 1: the sketch, before the diff

Read only these:

- the PR title, body, linked issue and commit messages
- the base branch: the area the PR body and commit messages say they change,
  its sibling families and versions, and the modules that define the repo's
  contracts (schemas, protocols, registries, base classes, shared helpers) and
  the docs that describe them
- the consumers of the touched code, in this repo and the repos that consume it
- the **Standing positions** section of `00_rules.md`
- the `## Goal comps` section of `01_comps.md`, which was built without the diff

Do not open the diff, `git show <head>:<path>`, or the PR's file list in this
stage. Answer each question in `01_approach.md` under `## Sketch`:

1. **Goal.** What changes for whoever consumes this work, in one sentence. If
   the PR body states a different goal than the one the code serves, record
   both.
2. **Does the problem occur?** For a fix, a guard, a fallback or a new handling
   path: how often the triggering state occurs in production data or among real
   callers, as a count with its source. Zero is a finding.
3. **Existing tools.** What already does all or part of this: in the repo, in a
   pinned dependency, in an upstream repo the team owns. Name each with
   `file:line` or the package and symbol.
4. **Missing tools.** What has to be built because nothing exists.
5. **Placement.** Where each missing tool belongs, judged by the repo's
   contracts and the standing positions: which repo, which package, which layer
   (data, transform, model, runner, asset).
6. **Shape.** What the production path should look like when this lands: data
   flow, the objects involved, what is configured and what is code.

Each answer ends with its evidence (`file:line`, a query and its count, a doc
section) or with `unknown` and the one check that would settle it. The stage is
done when all six have one or the other. Write the sketch to the file before
starting Stage 2.

## Stage 2: compare

Now read the diff at the head ref and the `## Role comps` section of
`01_comps.md`. Under `## Divergences`, list every place where the PR differs from
the sketch or from a consistent or majority comp, with:

- the level: **L1** (the problem does not need solving here, or is already
  solved), **L2** (the approach, placement, data model or API shape), or **L3**
  (the tool, library, algorithm or numerical method, including reimplementing
  something that exists)
- the PR's choice and the sketch's, in a sentence each
- the verdict: PR better, equivalent, or worse, with the evidence
- `confirmed` when the evidence settles it, `open` when it turns on something
  code reading cannot settle (an identifiability question, a production
  frequency nobody can query, a consumer that does not exist yet)

A divergence where the PR is better or equivalent is recorded and goes no
further. Disclosure is not a verdict: a choice the PR body explains is judged on
its merits like any other.

Also check every claim the PR body makes about its own design ("replaces X",
"none of them used Y", "covariance from the risk model") against the code, and
list each mismatch. With `--claims check`, extend this to every factual claim in
the body, and add, for every new module, option, parameter and public helper,
whether anything outside its own tests calls it.

## Stacks

For a stack, run Stage 1 once for the stack's combined goal, reading every PR
body in it. In Stage 2, read the diffs bottom-up and attribute each divergence
to the PR whose diff introduced it. Divergences that only appear across PRs
(two PRs building the same thing, a later PR undoing an earlier one, a whole
stack whose premise the repo does not need) are attributed to the lowest PR
involved and marked `stack`.

## Report

Return the path to `01_approach.md` and the divergences in one table, worst
first. The divergences are leads like any agent's report: the main review
verifies each before it becomes a Tier 0 finding.
