---
name: lazy-review
description: >-
  Reviews a large or messy pull request end to end -- surveys it, runs the audit
  passes worth running, then posts a lean GitHub review with validated inline
  comments. Use for "review #210", a pasted PR URL, "can you look at this PR",
  "this PR is a mess", "what's wrong with this branch", "is this mergeable", or
  "help me salvage this".
disable-model-invocation: true
---

# lazy-review

Review a PR the author will actually act on. Same philosophy as `lazy-pr` and
`lazy-issue`: less is more. Every comment names one thing to do. The diff is the
context; the comment is a pointer to the fix.

A big PR tempts you into writing an essay, because you did a lot of work to find
what you found. Resist it. The author does not need your investigation, your
reasoning, or your reassurance -- they need the shortest possible list of things
to change. Work that cleared verification is invisible in the output. That is
what verification is for.

## Input

$ARGUMENTS

Arguments narrow the job. Handle these before planning:

- A PR number, URL, or branch -- the target. With none, use the current branch's PR.
- A named concern ("focus on the numerics", "just the data hygiene", "is it safe
  to merge") -- treat as the review's lens and weight the plan toward it.
- A named audit pass (`--audit code-quality-metrics-standards`) -- run it, skip
  proposing alternatives for that axis.
- `--depth quick` -- blockers only, skip phases 3 and 4, one artifact note.
- `--no-post` -- stop after the payload; do not offer to submit.

### Settings

Four settings decide how hard the review pushes. The user picks them per review,
and with none passed the review runs the `--standard` preset.

| setting | values | effect |
|---|---|---|
| `--approach` | `ask` / `insist` / `off` | how Tier 0 findings are posted. `ask`: as questions or a stated tradeoff, event at most `COMMENT`. `insist`: as the verdict in the body, `REQUEST_CHANGES` when confirmed. `off`: skip Phase 1.5, for trivial diffs |
| `--nits` | `none` / `grouped` / `all` | Tier 4 volume. `none`: only docs that became false and rule breaks that change behavior. `grouped`: one comment per site, except a mechanical convention at more than 10 sites, which becomes one body line. `all`: one comment per site at every count |
| `--claims` | `trust` / `check` | `check` verifies every factual claim in the PR body against the code and asks of every new module, option and helper whether anything calls it |
| `--prior` | `approve` / `neutral` | `approve` turns any event that would be `COMMENT` into `APPROVE` |

A preset flag sets all four. A setting passed alongside a preset overrides it.

| preset | for | approach | nits | claims | prior |
|---|---|---|---|---|---|
| `--engineer` | an author whose code is deliberate: design and bugs only | ask | none | trust | approve |
| `--standard` (default) | | insist | grouped | trust | neutral |
| `--sloppa` | an author whose code is unread model output: verify everything | insist | grouped | check | neutral |

Record the resolved settings at the top of `00_scope.md`. They never appear in
anything posted.

## Phase 0: establish the real scope

Do this before reading a single line of code. It routinely changes the size of
the job.

```bash
gh pr view <n> --json title,body,baseRefName,headRefOid,author,additions,deletions,changedFiles
git merge-base --is-ancestor origin/<other-open-branch> HEAD && echo "STACKED"
```

Check whether another open PR's branch is an ancestor of this one. A PR declaring
`main` as its base while sitting on top of an unmerged branch re-presents that
branch's work as its own, and you will otherwise review thousands of lines twice
and attribute them to the wrong author. When you find it, the real diff is
`origin/<ancestor>..HEAD`, that becomes your scope, and retargeting the base is
the first thing you ask for.

List the open PRs (`gh pr list --state open`) and test the plausible ancestors.
This costs one command and is the highest-value thing in the whole skill. When
several PRs in a stack are up for review, review them bottom-up, and attribute
each finding to the PR whose diff introduced the line, not to the tip that shows
it. Run Phase 1.5 once for the whole stack before any per-PR review starts, so
one review sees the stack's design: two PRs building the same thing, a later PR
undoing an earlier one, or a stack whose premise the repo does not need.

Then look for earlier rounds: any `PR_Review_<n>_*` or `Fresh_Review_<n>_*` folder
for this PR under the review root and the review archive, and the user's own
earlier reviews on the PR (`gh api --method GET repos/<o>/<r>/pulls/<n>/reviews`).
When one exists, this is a re-review, and it runs as described under "Re-reviews"
below.

Then check what the base branch has done since the PR branched off. List the
commits on `origin/<base>` since the merge-base that touch the PR's files
(`git log --oneline $(git merge-base origin/<base> <head>)..origin/<base> -- $(git diff --name-only origin/<base>...<head>)`)
and record them in `00_scope.md`. For each one, ask whether the PR's version of
the code undoes it or conflicts with it. A PR that still carries a value or a
code path the base has since replaced will revert that change when the merge is
resolved in the branch's favor, and nothing in the PR's own diff shows it. A
revert is a Tier 1 finding, and the remedy is a rebase onto the base.

Then record the numbers that matter: real files changed, real insertions, bytes
added to the repo (`git diff --name-only <base>..HEAD | while read f; do [ -f "$f" ] && stat -f%z "$f"; done`),
and the commit log with authors. Commit subjects and authorship are context for
attribution and stacking, and stay in `00_scope.md`. They never became a posted
comment in the reviews this skill learned from, so do not draft them. Large binary or generated files hiding in a diff
are a finding on their own. So is any file that should not be checked in at all:
agent skill files, one-off scripts and notebooks, local config, outputs. Read
every change to a dependency pin or lockfile and ask whether it belongs in this PR
and whether its range matches the other places the same package is pinned.

### Re-reviews

A second round reviews what changed and what the first round asked for. Read the
earlier round's `02_findings.md` and payload, and the threads on the PR. For each
earlier comment, check the code at the new head: an author reply that says "done"
is a claim, and some of those claims turn out false. A thread whose fix was not
made gets a reply in that thread, not a new comment. Replies go in the payload's
`## Thread replies` table with `R` ids, each naming the thread's root comment id,
and this round's new comments take `N` ids so neither collides with round one's
`C` ids.

New comments in a re-review are limited to blockers, regressions the fixes
introduced, earlier findings that turned out wrong, and Tier 0 findings. Run
Phase 1.5 again, because no earlier round may have asked it. A design question the
author asked on the PR that no round has answered is a Tier 0 finding in its own
right. The first round's nits
and taste do not come back in new words. In the reviews this skill learned from,
second-round drafts of 8, 15 and 16 comments were posted as 4, 3 and 1.

A re-review limits what posts, never what gets verified. The comps warmup and
Phases 1.5 and 2 still run, on the code that changed since the earlier round and
on every line a new comment anchors to.

When this round's remedy differs from the one the first round asked for, say so
in the comment ("reverses the earlier ask for `None`: drop the option instead").
An author who followed round one's advice and is told the opposite with no
acknowledgment loses trust in every other comment.

## Phase 1: plan, and get sign-off

Survey the diff enough to propose a plan -- file inventory, what the PR claims to
do, and where the risk concentrates. Then propose which passes to run and why,
and wait.

The point of the plan is that the user knows things you cannot see: which files
are production-adjacent, whose work is genuinely new, what they already distrust.
Two minutes of their input reshapes the next hour.

Read `references/audit-passes.md` for which passes fit what you found. The plan
names every pass whose `SKILL.md` carries `disable-model-invocation: true`, because
those cannot be loaded with the Skill tool and run only as Phase 4 describes. The
plan always includes Phase 1.5 unless `--approach off`, and states the resolved
settings. The plan is written after the comps warmup (below), so the survey and
the choice of passes start from the comps.

When the review runs without sign-off (a batch of PRs, an unattended agent),
Phase 1.5 still runs. It is the step that stands in for what the user would have
said about the PR's purpose.

### The rules file

Before the plan, write `00_rules.md` into the review folder: the conventions this
review holds the diff to, as a numbered checklist with the source of each rule.
Collect it from every place the user's standards live, not only from files checked
into the repo:

- the global and project `CLAUDE.md`, `CLAUDE.local.md`, and every file they import
- the auto-memory `feedback_*.md` notes for the repo under review (its `MEMORY.md`
  index names them), which hold most of the docstring, test-layout and comment rules
- the repo's own `README`, contributor docs, and linter config

The user's conventions are the standard for the review. A rule that lives only in
memory or `CLAUDE.md` is a stated rule, and a finding against it is a convention
finding like any other. Never drop one because the repo does not write it down.

End `00_rules.md` with a `## Standing positions` section: the design positions the
user has stated in memory and `CLAUDE.md`, as opposed to style rules. Which layer
owns data transformations, fixes as defaults over flags, which repo holds business
logic. Each one with its source. The approach agent reads this section and nothing
else of yours, so a position missing here is a position Phase 1.5 cannot apply.

A memory note that tells the review to defer to someone on an area of code is a
standing position too. It never drops a finding. A finding that contradicts it
goes to the Design calls block (Phase 6) with the note named, and the user decides.

### The comps warmup

After the rules file and before the plan, gather the comps: the existing code,
in this repo and its associated repos, that does what each part of the PR does.
Read `references/comps.md` and launch its agents. Sub-agents are authorized for
this step, and the search goes wide by default: consumers, producers, shared
libraries, upstream libraries and git history, not only the PR's own repo. The
agents write `01_comps.md`. Under `--depth quick` the warmup is skipped.

Everything after this step reads `01_comps.md`: the plan, the approach agent,
every explore agent and every pass. The plan names the comps it leans on. A pass
that compares against peers (`when-in-rome`) takes the role comps as its `--like`
list instead of choosing its own.

## Phase 1.5: purpose and approach

Launch one agent with `references/approach-pass.md` as its brief, in the same
batch as the Phase 2 explore agents. It writes a sketch of how the PR's goal
should be met from the PR body, the base branch, `00_rules.md` and the goal comps
before it reads the diff, then compares the diff with the sketch and the role
comps, and writes `01_approach.md`.

Its divergences are leads, each labeled L1 (problem), L2 (approach) or L3
(tools) as the brief defines them. Verify each the same way as any agent's
report. A confirmed L1 or L2 divergence where the PR's choice is worse is a
Tier 0 finding. A confirmed L3 divergence is Tier 0 when it makes most of the
diff unnecessary, and Tier 2 otherwise. An `open` divergence that survives your own
reading is a Tier 0 question (Phase 6).

## Phase 2: explore in parallel

Fan out read-only explore agents, one per coherent area, in a single batch. Give
each agent the real scope from Phase 0, the specific questions you want answered,
and an instruction to cite `file:line` for every claim. Those citations are for
your verification and your notes. They do not go into comments.

Ask each agent for the things you cannot cheaply get yourself:

- Duplication *across* files -- which functions are near-copies, named explicitly
- Data sources: repeatable and queryable, or frozen fixtures with hardcoded paths
- Whether new code reuses the real machinery or reimplements it locally
- For modified files: whether a change alters behavior for existing callers, with
  the callers grepped and named. Callers include the repos that consume this one
  in production, not only callers inside the diff's own repo
- For a new option, flag or mode: whether it should exist at all. A fix shipped
  behind a default-off flag, or a `"refuse"`/`"warn"` switch over a single
  correct behavior, leaves two code paths where one is right. The user has asked
  for "make the fix the default" on more PRs than any other single request
- For code that reads data over time (backtests, panels, history frames, rolling
  windows): whether every value used at date t was knowable at date t, and
  whether the universe at t is the universe that existed then. Look-ahead and
  survivorship read as plausible code and were missed by every pass that was not
  asked about them directly
- For a fix, guard or fallback the PR adds: how many production rows, dates or
  callers reach the state it handles, as a count. A fix for a state that never
  occurs is code the user will delete, the same as a guard the review proposes
- For every new output (a column, table, field, function, option): who reads it
  outside the PR's own tests, in this repo and in the repos that consume it
- For a port from another repo: whether the reason for the upstream change holds
  here. Parity with the reference shows the port is faithful, not that it is needed

Two rules. Agents locate and report; they do not review -- the judgment is yours.
And when an agent reports something load-bearing that it flags as unverified,
verify it yourself before it reaches the review. An agent's "this looks like it
might" becomes your "confirmed" only after you have read the chain.

While they run, do the mechanical work in Phase 3 rather than waiting.

### Briefing any agent

Every brief, for an explore agent or a Phase 4 pass agent, carries the real scope,
the paths to `00_rules.md` and `01_comps.md`, the questions, and how to read the
code at the head ref without a checkout. The comps are existing code, not findings,
so they belong in every brief. It never carries findings so far, a list of "already known"
items, or a hypothesis. An agent handed a list of answers searches only outside
that list and comes back agreeing with it. Merge and deduplicate after the agents
report, not before they start.

A code-search index covers a local checkout, not the PR's head
ref. It is good for finding where a symbol lives and who calls it in the code
around the diff, but the PR's own version of a file is read from the head ref
(`git show <head>:<path>`). Say this in the brief, so an agent neither trusts an
index that predates the PR nor skips the index entirely because it does.

## Phase 3: mechanical passes, attributed to the diff

Run the project's own tools, pinned to the versions the project pins. A finding a
linter would catch is not a review comment, so the value here is establishing
what is *clean* -- which tells you the messiness is elsewhere and stops you
reporting noise.

```bash
git diff --name-only <base>..HEAD | grep '\.py$' > /tmp/scope.txt
cat /tmp/scope.txt | tr '\n' '\0' | xargs -0 uvx ruff@<pinned> check
```

Attribute type-checker output to lines the PR added. A strict checker on a large
legacy file emits hundreds of pre-existing diagnostics; reporting those as
findings against the diff destroys your credibility in one shot. Get the added
line numbers from `git diff -U0` and intersect. "255 errors, 0 on added lines" is
a real and useful result, and the opposite conclusion from "255 errors".

Do the same for anything else the repo enforces: an import smoke test on new
modules, and the test suite for a baseline. Note skipped tests -- a test silently
skipped for a year is a finding.

Run the convention check, which reads the head ref and reports leads on added lines
only:

```bash
python /Users/jesse.grabowski/.claude/skills/lazy-review/scripts/convention_check.py --repo <checkout> --base origin/<base> --head origin/<head>
```

It flags module docstrings outside `__init__.py`, full docstrings with no Returns
section on functions that return a value, Raises and Warns sections, history or
corrective wording in comments, docstrings and yaml comments, section-divider
comments, `__future__` imports, non-ASCII, positional arguments to callables the
repo defines, new source modules with no mirrored test file, and new bool or
string-mode parameters and dataclass fields on functions and classes that already
existed, the shape of a fix shipped behind a default-off switch. Every line it
prints is a lead. Check each against `00_rules.md` and the code, then keep or drop
it in `01_inventory.md`. A rule in `00_rules.md` that the script does not cover
still gets checked, by a pass agent or by hand.

## Phase 4: the chosen passes

Run what the user approved. Feed each pass the real scope, `00_rules.md`,
`01_comps.md`, and the concern from `$ARGUMENTS`.

One agent per pass. Never run two passes in one agent, and never fold a pass into
an explore agent or into the agent reviewing a whole PR. Each skill is built to
drive a full review, and several run back to back in one context come out as
summaries. When reviewing several PRs, each PR gets its own set of pass agents.

How a pass agent runs its pass:

- A skill the Skill tool can load gets loaded with it, in report-only mode.
- A skill marked `disable-model-invocation: true` (every `audit:*` pass) cannot be
  loaded. When the user approved it in Phase 1, the agent reads that `SKILL.md` at
  its path and follows it in full. A pass the user did not approve does not run.
- A pass that did not run is recorded as not run, in `02_findings.md` and in the
  chat summary. Nothing is ever recorded as done "inline from its checklist" under
  the pass's name.

Each pass report opens with three lines: how the skill was invoked (Skill tool or
read from its file), the files it covered, and confirmation that `00_rules.md` was
applied.

A pass that compares the diff with peer files, such as `when-in-rome`, cannot see a
deviation the exemplar shares. Code copied from a sibling that breaks a rule in
`00_rules.md` is still a convention finding. Record "same in `<sibling>`" in the
notes and keep the finding.

Every item in a pass report becomes a finding in `02_findings.md` with a
disposition, the design sections included ("Design smells", "themes",
structural proposals). Those sections are where most L2 material in past reviews
surfaced, and most of it vanished between the pass report and the findings note.

Before Phase 5, check each pass report against what it should have covered. A pass
that returns nothing new on a diff of more than a few hundred lines gets re-read,
not accepted.

## Phase 5: consolidate

Write artifacts as you go; `references/artifacts.md` has the folder, the note
layout, and the payload format the posting script reads.

Tag every finding **confirmed** (you read the chain) or **suspected** (mechanism
plausible, not traced). The chain is recorded in `02_findings.md` and nowhere
else. A comment never demonstrates that you read it. A suspected finding gets
verified before the review, or it gets dropped. It does not get downgraded into a
question -- a question is for what the code cannot answer, not for a hunch you ran
out of time to check.

A finding is confirmed only when two reads are done. First, the chain runs to the
final consumer of the output: the engine that executes a target, the ledger that
books a number, or the downstream repo that reads a field. What a function returns
is not what happens, so stopping at the producer leaves the finding suspected.
Second, the flagged line is traced to the commit that introduced it, with
`git log -L` or that commit's diff. A remedy that reverses a deliberate commit says
so in the comment.

A claim about another repo is checked against the module and version the PR's own
consumer imports. A sibling that shares the interface (another version of the same
model family, another implementation of the same protocol) is not evidence for the
one the PR uses.

This applies to Tiers 1 to 4. A Tier 0 finding that code reading cannot settle,
such as whether a model is identified or whether a consumer will ever exist, is
posted as a question that carries its evidence (Phase 6). Every other suspected
Tier 0 finding is verified or dropped like the rest.

Every finding ends with a disposition: the payload id it became, held for
clearance, or dropped with the reason in one clause. A dropped blocker needs the
reason most, because the event was chosen on its account. "The PR body explains
it" is never a reason to drop a Tier 0 finding, because an explained design
choice is exactly what Tier 0 judges.

A defensive guard is a finding only when some input that reaches the code can
trip it. Proposing a check, a validation or a test for a state no caller can
produce adds code the user will delete. "Can this fire?" applies to the review's
own suggestions as much as to the author's code, including the fix the PR itself
exists for. The rule is about guards. A design hazard in shared machinery
(a binder every later query goes through, a helper the stack builds on, a
protocol other families implement) is a finding before its first caller arrives.

Sort findings by what they cost:

0. **Wrong problem or wrong approach.** The problem does not occur or is already
   solved, the approach conflicts with a contract or standing position of the
   repo, or a different design makes most of the diff unnecessary. These come
   from Phase 1.5 and outrank everything below, because line-level fixes to code
   that should not exist are wasted work for the author.
1. **Changes numbers without crashing.** Silent wrong answers in code someone
   will act on. These are the blockers, and they are why the review exists.
2. **Blocks a fix.** Untestable code, an unimportable module, a 1000-line
   function -- things that make the blockers hard to fix.
3. **Shape.** Files that belong in another PR, committed data, scope creep. Often
   the largest line-count reduction available and the easiest to agree on.
4. **Conventions.** Rules in `00_rules.md` broken, whether the repo writes them
   down or only the user's `CLAUDE.md` and memory do. Count the sites in the notes.
   The comment names the rule and the site it sits on.

Close `02_findings.md` with a coverage table. Its first three rows are always
**problem**, **approach** and **tools**, each marked with how Phase 1.5 settled
it. After them comes one row per rule in `00_rules.md`, marked checked, not
applicable, or not checked, with how it was checked. Show the
not-checked rows to the user with the draft. A rule nobody checked is a gap in the
review, and the user decides whether it matters.

## Phase 6: draft the review

### Which findings become comments

A comment earns its place if it needs a response from the author -- an edit, or
an answer. "Why local import?" earns its place even though it names no edit,
because the author has to say something and the thread stays open until they do.
What does not earn its place is a fact the author cannot act on and does not have
to answer. There is no comment budget.

Resist the urge to add one, because two facts about the medium make a count
ceiling actively harmful. An inline comment is anchored: the author meets it
beside the code while reading that file, not as item 26 of a list, so one more
anchored comment costs them almost nothing. And every comment is a resolvable
thread, which makes the set a tracked worklist -- body prose is not tracked, has
no resolve button, and notifies nobody.

So a finding that names a site goes at that site. Writing "35 stale `Usage:`
lines across six files" into the body instead of posting them where they are
makes the author go find what you already had line numbers for, and nothing
records whether they did. Five stale references are five edits and therefore five
comments; the first carries the explanation and the rest are one line pointing at
it. A six-word comment on the right line is the cheapest useful thing this skill
produces, and thirty of those are a worklist, not a form letter.

What the gate does exclude is a finding whose action is a judgment rather than an
edit. "Split this into five PRs", "move these 3,154 lines to their own PR" and
"reconsider the premise" are asks, and they go in the body. If you find yourself
moving an anchored finding into
the body to shorten the list, you are trading the author's attention for your own
sense of tidiness.

The length problem is real, but it lives inside comments, not in their number.
Thirty comments that each name a line to change is a worklist; ten that each
carry a paragraph of reasoning is an essay.

Finding little on a large PR is still a result. A clean 3,000-line diff earns a
two-comment review, and four phases that turned up nothing is what verification
looks like when the code is good. The pull to justify the machinery by producing
findings is strongest exactly when there is least to report.

### The body

The body is the verdict and nothing else, and the default is no body at all. The
user's stated prior is "0-3 words, with 0 heavily oversampled". An approval with
nits inline needs no body, because the event already says it. A request for
changes gets a few words in the user's register when it gets any:

> Needs a few fixes then ready to merge

> merge when you feel like it

All commentary lives in the inline comments.

No summary of what the PR does, no account of what was checked or what passed, no
statement of what is working, no restatement of any finding. Those read as a
robot narrating its own review, and the inline comments already carry every
finding. If the body names a blocker, it names it by its anchor, in a few words,
so the author knows which thread to open first.

The exceptions are asks that cannot be anchored to a line, stated as the verdict:

- A base branch that needs retargeting, or a split -- "Retarget onto
  `perf/a4-lazy-figi-cache`, this re-presents #574." For a split, a table of PRs
  with line counts follows the one sentence.
- A Tier 0 finding. With `--approach insist`, the body states it in a few
  sentences: what the premise or approach gets wrong, the evidence that shows it,
  and the design to rebuild around. This is the one body that may run to a short
  paragraph, because it replaces the inline comments the author would otherwise
  spend a round on. With `--approach ask`, the same content is a question or a
  stated tradeoff, inline when it has an anchor and in the body when it does not.
- With `--nits grouped`, each mechanical convention found at more than 10 sites:
  one line naming the rule, the count and the files, in place of its inline
  comments.

Nothing else joins them.

Review coverage, skipped tests, and unverified claims go to the user in chat and
to `02_findings.md`. They never go in the body.

### Each comment

A comment is short. In the reviews this skill is modeled on, the median is
fifteen words and a third are under ten. Those are targets, not trivia: if your
drafted set has a median near twenty-five and only one or two fragments in it,
the comments are carrying explanation the author did not ask for, and the set
will read as an essay however many findings are real.

A bare fragment is a complete comment: "remove", "module level", "pass a Mode",
"unc -> unconstrained", "same as `cohorts.py:110`".

Before you show the draft, do a cutting pass. Take each comment and ask what the
shortest version is that still names the edit. Most lose their first clause,
because the first clause usually restates where the reader already is.

The cutting pass shortens comments. It never merges them, and the count only goes
up during it. Rolling five sites into one comment that lists five paths looks like
tightening and is the opposite: the author now has one thread for five edits, four
of the five are not anchored where the work happens, and nothing tracks which ones
got done. When a finding recurs, the first site carries the reason and every other
site gets its own comment of about five words pointing back -- "duplicate
`_file_sha256`, same as `production_contract.py:948`". Those pointers are most of
how a review reaches a third of its comments under ten words, and they are the
cheapest useful thing here.

This holds at every count for findings in Tiers 0 to 3, and for Tier 4 up to
the `--nits` setting. With `--nits all`, forty-six sites get forty-six comments,
never one per file listing line numbers. With `--nits grouped`, a mechanical
convention (keyword arguments, banners, spelling, docstring sections) at more
than 10 sites moves to one body line, and the sites stay in `02_findings.md`. At
10 or fewer it gets one comment per site. With `--nits none`, Tier 4 posts only
docs that became false and rule breaks that change behavior. The base branch
doing the same thing elsewhere does not excuse a site either, because the rule
judges the lines this PR adds.

So the target comes out of the shape of the set, not out of compression. If the
draft has no comments under ten words, the usual cause is repeats that got merged,
not prose that needs trimming. A comment that genuinely resists cutting is either a
real mechanism finding, which is fine and rare, or a teaching comment, which needs
clearance.

Three shapes carry almost everything. In the posted record the edit outnumbers
the question by about fourteen to one, and authors acted on edits and nits more
often than on questions (93% and 98% against 81%), with most pushback landing on
questions.

**The edit.** What to change, plus at most one sentence of reason. The reason
exists only when the author would push back without it.

> slice bounds come back as 0-d mx arrays here, so `x[1:4, idx]` still raises. cast the slice components to int

**The question.** Post it when the author should justify a choice, even when the
diff contains the answer. Three to eight words is normal. No preamble, and no
statement of what turns on the answer unless that is genuinely unobvious.

> Why local import?

> Is this check possible to fail?

> is this a test of pymc?

> Do we need a whole new file for this?

The questions that work are the ones whose honest answer is the edit: "Is this
check possible to fail?" got "No, removed" every time it was posted. When the
finding is confirmed and the edit is known, write the edit. "Why a second name?"
over a duplicate the review has already traced is an edit wearing a question
mark.

Before asking "intended?" about a behavior change, read the PR body and the
commit messages. The questions that drew pushback asked about changes the author
had made on purpose and explained. That rule is about whether a change was
deliberate. Whether a deliberate design is right is a Tier 0 question, and the
explanation in the PR body is the thing it answers.

A question is not a softened instruction and never a finding you failed to
verify. A suspected Tier 1 to 4 finding gets verified or dropped. Turning it into
a question is the single most likely way this skill degrades, because a question
costs nothing to write and looks like diligence.

**The design question.** The Tier 0 exception: a question about the premise or
approach that code reading cannot settle. It carries the evidence that raised it
in one sentence, because without it the author has nothing to answer against.
The edit-to-question ratio above describes Tiers 1 to 4 and does not limit these.

> `h=1` was never backtested and is three quarters of the nightly solve time. Why run it?

> `straights_input.recovery_rate` equals this map on every row since 2020-01-02. What does the map add?

Ask for one remedy. "Make it point-in-time or say so in the runbook" lets the
author take the cheaper branch, and authors did, every time. When documenting
the limitation is genuinely acceptable, ask for that alone.

**The suggestion block.** When the fix is a literal token swap, paste it. Add a
sentence only when the swap does not explain itself.

````
```suggestion
    torch_dtype = getattr(torch, op.dtype)
```
````

Prefix style edits with `nit:`. Mark nothing else: no "not a blocker" label,
which reads as obsequious. The review event and the one-line verdict carry the
rest of the severity.

Defer scope out loud when the fix is real but does not belong in this PR: "leave
for a follow-up PR", "open a TODO", "do it here for this test, new PR for the
rest". Name what the follow-up covers.

One comment names one thing. A second thing wrong on the same line is a second
comment on that line, never a "Separately, ..." tacked onto the first. A finding
that recurs gets one comment carrying the reason and one line at each other site
pointing back by `path:line`: "`edge_sources.py` is gone, same as
`cohorts.py:110`." Never point at another comment by its `C` id, because the
author cannot see those.

A number belongs in a comment only when the number is the edit: the wrong value
next to the right one, or the count of sites the author has to touch. A
complexity score, a row count you verified against, or a percentage that shows
how bad it is stays in the notes.

Cite a location other than the anchored line only when the fix is at that other
location. The one-line pointer above is the case. A path cited to show where the
consequence lands is the chain, and the chain stays out.

What does not belong in a comment:

- Praise, or a preamble crediting the author before the finding. If the code is
  fine, there is no comment.
- Anything you chased and cleared. "Order holds on the pinned version, checked"
  is cleared work. It cost you time; it costs the author nothing to never hear
  about it.
- The story of how you found it.
- Your reasoning about severity, or how many other places you checked.
- An answer to an objection the author has not made. If you are rebutting the
  code comment beside the line, you are arguing in advance. State the edit.
- The rulebook. Say the rule. Never "CLAUDE.md rules this out" or "CLAUDE.md
  mandates American English". The author knows where the rules live.
- Restating what the diff plainly shows.
- Unfalsifiable adjectives dressed as verdicts -- "cleaner", "more robust",
  "better structured". Name the failure, or mark it `nit:` and name the concrete
  alternative.
- Signposting instead of stating -- "worth a look", "keep an eye on", "the
  interesting bit". Name the edit directly. This is not the same as marking
  severity, which is required.

### Comments that need clearance

Two kinds of comment do not get posted without the user reading them first. Draft
them, hold them in a separate block when you show the review, and post only what
comes back approved.

**Teaching comments.** Anything longer than about three sentences that explains a
mechanism to the author rather than naming an edit. These are sometimes exactly
right for a first-time contributor. They are also where a model is most likely to
explain something wrong at length, or explain something the author already knows.
Default to the short form and offer the long one beside it.

**Taste.** A finding whose whole content is that a name or a layout is worse
than an equivalent alternative, with no failure behind it and no rule in
`00_rules.md` behind it. A finding a rule covers is a convention finding, not taste.
An API shape, a data model, a placement, or a duplication with a named way for
the copies to drift is a design finding, judged in Tier 0 or Tier 2, and never
screened here.
State it impersonally and concretely -- "`unc` is too abbreviated,
`unconstrained`" -- and group these together when you show the draft.

Screen each taste item before holding it. Drop it when it rests on the review's
own idea of good practice rather than on a failure or on the user's standards:
rigor the code's purpose does not call for (report scripts, one-off tooling),
a guard for a state no caller produces, or a choice between equivalent options
that no stated rule decides. Every taste comment the user cut in past reviews had one of those
shapes, and the user cleared the rest about twice as often as cutting them. So
show the survivors as posting unless cut: the user strikes the ones that go, and
silence is clearance.

Teaching comments still need an explicit yes. Everything else follows the normal
Phase 7 authorization.

### Design calls

Every Tier 0 finding, every other finding about approach or tool choice that
would not otherwise be posted, and every finding that contradicts a deference
note in `00_rules.md` goes in a `## Design calls` block of the payload, with `D`
ids and its drafted comment or body text. The proposed event assumes they post. Nothing at this depth is routed to the user alone: a "decision for
the user", a "project call" or a "maintainer call" is a Design call with a
draft the user can post. Design calls post unless cut, the same as taste.


### Examples

The shapes, from real reviews.

**Edit with reason:**

> slice bounds come back as 0-d mx arrays here, so `x[1:4, idx]` still raises. cast the slice components to int (AdvancedSubtensor above has the same bug, factor out a helper and use it in both)

**Edit, no reason needed:**

> collapse the four new tests into one parametrized over inc/set and index form, like `test_mlx_AdvancedIncSubtensor1_duplicate_indices` below

**Fragment:**

> drop this comment, it's a changelog. `# mirrors AdvancedIncSubtensor.perform` is plenty

**Question:**

> Why local import?

**Nit:**

> nit: `_set_data` is too close to `pm.set_data`, which changes the actual model data. `_set_data_info`?

**Deferral:**

> this duplicates `pytensor_ml/optim/base.py`. worth a follow-up to use that instead

**Pointer to a repeated finding:**

> `edge_sources.py` is gone, same as `cohorts.py:110`

### Shortening an over-long finding

The work that found a thing is not the comment. These are real first drafts and
what they should have been.

> **Make this opt-in and loud, or restore the real query.** `delta_bp=0.0` here reaches `linprog/result.py:42`, where `eqty_allocation = -allocation_sod / 1000 * delta_bp` becomes identically 0, taking `eqty_pos_pnl` and `gmv_eqty_allocation_sod` with it -- the LP engine's whole equity hedge leg. `long_dur_lp.py`, added in this PR, reaches it via `long_liquid_book.load_universe:78`, so any LP number in the memo has no equity hedge and doesn't disclose it. The comment says "only `backtest/linprog/result.py` reads `delta_bp`" -- that file is the consumer. Fix: `opscore: Literal["query", "disabled"] = "query"`, `RuntimeWarning` on the disabled branch. If `opscore_straights_results` no longer resolves `delta_bp`, that's an upstream schema fix, not a silent literal. Note the table-name fix at `data_utils.py:1739` now has zero live callers, so it's unverified.

> Restore the `delta_bp` query. Stubbing it to zero removes the LP engine's equity hedge, and `long_dur_lp.py` reaches this path.

> Index the multiplier off the `_tenor_bucket` column rather than off `tb`. `tb` was computed at line 163 from the pre-join frame; `w` here is post-join, and polars documents `maintain_order` as defaulting to `'none'`. Order does hold on the pinned 1.42.1 (checked, 0/200,000 rows mismatched), so today's numbers are fine; a polars bump permutes the level correction with nothing raising. `_tenor_bucket` survives the join until line 195, so it's a one-line swap. The test can't catch this either -- `test_liq_tc.py:140` says "only bucket 1 is exercised by this panel". Worth a second test row in another bucket. Separately, `.drop("_mult", strict=False)` on line 187 is a no-op.

That is three comments:

> Index the multiplier off `_tenor_bucket`, not `tb`. `tb` came from the pre-join frame and polars doesn't guarantee join order.

> Add a test row in a second tenor bucket. With one bucket every row shares a multiplier, so a permutation is invisible.

> `.drop("_mult")` is a no-op. `pl.col(out_col) * mult` keeps the left operand's name, so `_mult` is never a column.

> **Extract this block and test it.** 55 lines of new numerical logic, no test, inside a method measured at 1,154 lines and cyclomatic complexity **175** (up from 163; the class went E35 to E38). The PR quotes "+40.5 bps headline" from this path and `git diff --stat -- src/systematic_credit/tests/` for the range is empty. Move it to `mip/sizing.py` as `base_cap_vector(...)`, returning `(None, {})` for `equal_weight`. Diff to `run` becomes three lines, `run` drops back to ~163.

> Move this block to `mip/sizing.py` and test it there. It's 55 lines of new numerics with no test, and it can't be tested inside `run`.


### Voice

Impersonal and direct. The comment states what is true about the code, not what
the reviewer feels about it.

No `I`, `me`, or `my`. No `we` or `our` speaking for the project -- you have no
standing to say what the project can afford, what it is moving away from, or what
it wishes it had done differently. Where a finding turns on a project decision,
say the decision is needed and stop: "this duplicates `pytensor_ml.optim.base`,
needs a call on which one wins."

No humor, no asides, no personality. No praise, no apology, and no commentary on
the review itself beyond stating where it is incomplete.

Sentence case. Terminal periods optional on fragments. Contractions are fine.

Name code by its identifier, in backticks -- about 40% of comments carry one.
Never substitute a description you coined for a name that exists. No figurative
verbs for what code does. Code does not walk into, reach, bite, sit in a state,
or land in a parquet. It calls, reads, returns, drops, and raises.

American English, and ASCII only. A short comment tempts you into a symbol that
saves three characters and costs the author a font -- write `sum`, not the sigma
glyph, and the same for `>=`, `<=`, `!=`, `->`, `x` for multiplication, `alpha`,
`sigma^2`. Quote a non-ASCII identifier only when that is genuinely its spelling
in the code. `--` for an em dash, used sparingly.

Never soften a real consequence, and never hedge a finding you verified. If a
comment is important enough to post, say it straight.


## Phase 7: submit

**Show the full draft and get explicit authorization before posting.** A review
notifies the author immediately and a `REQUEST_CHANGES` blocks their merge. Show
the Design calls first, then the teaching comments and the taste comments, each
as its own block, separate from the rest. On the go-ahead, move every Design call
and taste comment the user did not strike, and every teaching comment the user
cleared, into the inline-comments table or the body, and drop the others. "Post
the review" in the original request is not standing permission -- show the body,
the comment count, and the event, then wait for a clear go-ahead. This holds even
when you are confident the draft is right.

Anchors must be validated before posting, and a 502 from this endpoint does not
mean the review failed -- retrying blind double-posts every comment. Both are
handled by `scripts/review_payload.py`, which also takes the event and the body
from the payload, splits large reviews into chunks, and posts the thread replies
before the review, skipping any already on their thread; `references/posting.md`
has the commands and the traps. Show the replies with the draft, since they notify
the author like the review does. When the user changes the event, the body, the
set of comments or the replies at post time, edit the payload and post it, so the note records
what went out. The commonest validation failure is a path shortened to its
basename somewhere in the notes and copied forward; anchors are repo-relative.

## Choosing the event

`REQUEST_CHANGES` when a confirmed finding changes numbers, loses data, or breaks
a caller, or, with `--approach insist`, when a confirmed Tier 0 finding says the
problem or the approach is wrong. With `--approach ask`, a confirmed Tier 0
finding makes the event `COMMENT`.

`APPROVE`, with no body unless the grouped nits need one, when the findings are
shape, conventions and nits, or when there are none. The author fixes those before merging without a second
round, and the user overrode a drafted `COMMENT` to this about thirty times. A
`COMMENT` review leaves the PR in limbo and the user has to come back to it.

`COMMENT` only when the review cannot decide without an answer from the author,
such as an open question about intent that would turn into a blocker if answered
one way. Say in the draft which answer flips it.

With `--prior approve`, an event that would be `COMMENT` is `APPROVE` instead.
`REQUEST_CHANGES` is unaffected.

Put the event in the payload's `Event:` line. It is a proposal like the rest of
the draft.

Never review your own PR -- GitHub rejects it. Check the author first.
