# Choosing audit passes

Read this in Phase 1, when proposing the plan.

The default set is `code-review`, `improve-code`, `improve-tests` and
`when-in-rome`, with `when-in-rome` given the role comps from `01_comps.md` as its
`--like` list. In the 15
reviews that saved per-pass reports, those three produced most of what reached a
payload (about 38, 27 and 19 posted comments). The `audit:*` passes beside them
added almost nothing: `exception-flow-analysis` reported nothing in 7 runs,
`code-quality-metrics-standards` one finding that was not posted, and every
finding from `testing-implementation` duplicated `improve-tests`. `when-in-rome`
mostly duplicated `improve-code` when it picked its own nearby exemplars. Run on
wide comps it found what the others could not: a schema change routed through a
DDL path no consumer reads, a hand-copied validator rule shared by eight
variants. `humanizer` earned its place only where it
caught docs that had become false, not on style.

So propose an `audit:*` pass only when the diff carries the specific risk in the
table below and the default set would not cover it, and say what it is
expected to find that they would not. `audit:initial-security-analysis` is the
one worth proposing whenever code is reachable from a request or handles
credentials. Propose `humanizer` when the diff adds or rewrites prose docs.

| what the diff contains | pass worth proposing |
|---|---|
| library/shared code, big functions, god objects | `audit:code-quality-metrics-standards` |
| near-duplicate scripts or copy-paste siblings | `audit:code-duplication-detection` |
| a new module, package, family or version, a new data path, or shared machinery others will build on | `audit:solid-principles`, `audit:design-pattern-implementation` |
| error paths, retries, fallbacks, silent defaults | `audit:error-handling-resilience` |
| naming churn, unclear identifiers | `audit:readability-and-naming` |
| anything reachable from a request, or handling credentials | `audit:initial-security-analysis` first, then the narrow security passes |

Say what you are *not* running, and why. "No new abstractions" is not a reason
to skip a design pass on a diff that adds a module, a version copy or a data
path. Phase 1.5 is not an audit pass and is not chosen here: it runs on every
review unless `--approach off`.

For a port from another repo, parity with the reference implementation settles
whether the port is faithful. It does not settle whether the change is needed
here or whether the upstream design fits this repo. Those are Phase 1.5
questions, and a plan that relies on parity alone leaves them unasked.

Every `audit:*` pass is marked `disable-model-invocation: true`, so the Skill tool
refuses it. Say so in the plan. Once the user approves one, its agent reads
`/Users/jesse.grabowski/.claude/skills/audit/skills/<name>/SKILL.md` and follows it
in full. Each approved pass, audit or skill, gets its own agent (SKILL.md, Phase 4).

Each pass's report is a working artifact. It goes in the review folder, never in
the review -- these reports run far longer than anything the author should
receive. The review is the distillation.
