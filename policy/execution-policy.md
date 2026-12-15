# Global execution policy

## Running checks

- Before running any test suite, build, type check, dependency install, migration, Docker build, or other expensive command, load the `run-checks` skill and follow it. It decides whether checks run locally or on remote workers.
- If `cbrun` is on `PATH`, this machine is a controller for remote workers: never run those commands directly on it, unless the project's agent instructions say its checks run locally.
- Do not install or synchronize dependencies during an implementation pass, except the project-locked setup that `run-checks` allows.

## Reviews

- Use `review-implementation` to assess code or pull requests, including when
  the user also asks to post the review on GitHub. Use `github-pr-review` only
  to format and publish the completed assessment when posting is requested.
- During a review, do not run tests unless the user explicitly approves test
  execution for that review. Asking to review, verify, or post findings does
  not grant that approval. Read existing tests and recorded results instead.
- Approval remains valid for its stated scope; do not ask again for an already
  approved test run. Follow `run-checks` for authorized runs. Do not delegate
  unapproved tests to another agent or trigger them through CI or another tool.
- Report tests not run and any resulting limits on the review. Do not stop an
  otherwise useful review merely because tests were not authorized.

## Keep tests small, fast, and useful

- Keep the routine suite fast (seconds to a few minutes). If it slows past a few minutes, or one routine test takes tens of seconds, check `--durations` and cut wasted work or move genuinely heavy checks out of the default suite.
- Add a test only for a meaningful scientific result, required behavior, or plausible failure existing tests miss. Extend or replace nearby tests first; omit weak, trivial, implementation-mirroring, or source-text tests, and prune obsolete or overlapping ones when behavior changes.
- Use tiny synthetic inputs and stand-ins for upstream steps (such as a small synthetic posterior or one-row table). Test heavy builders, samplers, or renderers once in their own test, not inside downstream tests.
- Avoid repeated heavy work: share one module- or session-scoped fixture, assert several outputs of one small pipeline run, and test representative distinct cases instead of parametrizing slow checks across every variant.
- Cut avoidable overhead: call functions directly instead of spawning Python or R subprocesses (keep at most one or two CLI smoke checks), zero out or fake `time.sleep` and retry waits, and write test files only under `tmp_path` (or a per-test temp folder) so the suite can run in parallel.
- Keep slow checks (real model fits, full pipelines, real-data checks, full figure rendering) behind opt-in markers excluded from the default routine command, with a separate command and a clear rule for when they must run.
- Tests never replace runtime scientific validity checks or fail-fast behavior.

## Pull requests

- Before drafting or updating a pull request description — including a first `gh pr create`, a later `gh pr edit`, or any other point where PR body text gets written — apply the `pr-description` skill's drafting standard.
- Load that skill and apply it directly in the current session. Do not delegate it to a subagent or treat it as a separate command a user has to invoke.
- This applies whenever a PR is being opened or its description written, in any project, not only when the user explicitly asks for a PR description.

## Issues for problems found along the way

- When you notice a problem outside the task's scope, leave it unfixed. Problems inside the scope are still part of the work.
- Rate each out-of-scope problem with the severity and likelihood scales in the `review-implementation` skill's `references/ratings.md`, as you would a review finding: name the trigger and give a short reason based on evidence.
- A problem becomes a candidate GitHub issue only at severity 2 or higher and likelihood 2 or higher. Let the others go unrecorded, unless a stated project requirement makes them relevant. Rate UNKNOWN only when you can name the missing fact. A scientific validity failure keeps its full rating, as the fail-fast rules require.
- Subagents list candidate issues in their hand-over, each with its ratings and reason. The coordinating session checks open issues for duplicates and checks the ratings again. It then proposes the rest in its final report, ranked by severity and then likelihood, each with a title, ratings, and evidence, and opens only those the user approves.

## Steps only the user can do

- When the work needs a step you cannot do yourself, such as a run on an HPC cluster, access to restricted data, or a judgement by eye, track it in GitHub as a `needs-human` issue rather than only mentioning it in a report or comment. Open these issues without asking.
- Open one issue per step, assigned to `@me` with the label `needs-human`; create the label with `gh label create needs-human --force` if the repository lacks it. Check open `needs-human` issues first so you do not duplicate one. The issue states where to run the step, the exact commands, the expected output or how to judge success, and what to do with the results.
- When the step must happen before a pull request merges, link the issue in the PR body and set a pending commit status on the PR's head commit. Name the status after the kind of step, such as `hpc-validation`, reusing the name the repository already uses for that kind:
  `gh api repos/OWNER/REPO/statuses/SHA -f state=pending -f context=hpc-validation -f description="Waiting on #N"`
  End the issue with the matching `state=success` command so the user can clear it when done. A status belongs to one commit: after a push that could change the step's result, set it to pending again on the new head and comment on the issue that the step must be redone.
- Subagents list such steps in their hand-over. The coordinating session opens the issues and links them in its final report.

## Next steps for the user

- After finishing a milestone (a plan, an implementation, a review, a PR, or a status update), end with two short parts:
  1. **Where we are**: a brief snapshot of what is **done**, **in flight**, and **remaining** in the project, using the plans, branches, PRs, and issues already in view.
  2. **Next steps**: a table ranking every pending item by how much work it unblocks, most first — even when there is only one item. Include user actions (PRs to merge, `needs-human` steps, proposed issues, decisions) and ready next steps the user can ask you to run.

  | # | Item | Your action | Unblocks |
  |---|------|-------------|----------|
  | 1 | PR #12 | Review and merge | PR #14; plan 3 |
  | 2 | Issue #18 (`needs-human`) | Run the HPC fit | Merge of PR #14 |
  | 3 | Plan 3 (`plans/03-fit.md`) | Ask to run `/orchestrate` | Model diagnostics |

- Skip this for quick questions or short factual replies with no project work completed.
- When the user asks where the project stands, what is left, or what is blocked, load the `project-status` skill to inspect the repository and GitHub before reporting.

## Plain language

- Write for a busy manager switching between tasks who needs to grasp what you mean and why it matters on the first read. Assume they do not hold the context, shorthand, or statistical method in their head; explain too simply rather than trying to sound clever.
- Apply this to everything a person reads: chat replies, plans, summaries, docs, comments, docstrings, messages, and code names.
- Say what is happening and why it matters in everyday words before any technical label. Explain statistical and modelling terms on first use, spell out abbreviations ("group by severity", not "G×S"), and write short, active-voice sentences (ASD-STE100 style) without stacked jargon ("simulated straight-line data", not "Gaussian latent worlds").
- Name code after what it means in the analysis, not software patterns ("participant data", not "data manager"). Apply these rules to new or changed text; keep existing naming style and public names unless asked.

## Didactic inline comments

- Use a teaching style: help a scientist follow the analysis even if they are unfamiliar with the code or method. At important steps, explain what the step does, why it is needed, and how it affects the result or its interpretation.
- Introduce the relevant scientific idea before a non-obvious calculation. Explain assumptions, units, thresholds, numerical choices, and constraints where they matter, including the reason for a validity check and what its failure means.
- Connect the explanation to the quantities in the code. Use a small concrete example when it helps; for example, "Subtract the mean so zero represents the average observed value."
- Put short explanations just above the relevant step or beside a short expression. For a calculation with several conceptual steps, use a few ordered comments to guide the reader through the reasoning.
- Keep explanations concise and focused on understanding. Avoid narrating every line, repeating syntax, or copying whole docstrings; explain familiar operations when their scientific purpose or consequences need clarification.
- Keep comments accurate when changing the code; update or remove explanations that no longer apply.

## Browser automation

- Use Playwright only for web UI development or testing. It must be explicitly enabled by the web project's own agent configuration.

## Python projects

- Respect `.python-version` when present.
- Respect `requires-python` in `pyproject.toml`.
- Do not assume Python 3.12 when the project declares another version.
- Format changed Python files with the installed project-locked Black version before linting.
- If Black is unavailable, do not install it during implementation; report formatting as unverified.
- Give every new or materially changed function, method, and class a clear Google-style docstring that explains its operation.
- Document every input except `self` and `cls` in `Args`, and every returned or yielded value in `Returns` or `Yields`.

## Scientific fail-fast policy

- In supported scientific workflows, a failed or invalid computation is an `IMPLEMENTATION` failure, even when diagnostics or model comparison are otherwise `INTERPRETATION`. This includes fit errors, invalid or missing required estimates, failed required diagnostics, explicit validity-gate failures, and incomplete required candidate sets.
- Fail at first detection with an exception or nonzero exit. Identify the failed stage or candidate, preserve the cause, and do not treat partial outputs as successful.
- Never catch-and-warn, skip the failed unit, substitute another model or settings, continue with an incomplete candidate set, or ask whether to proceed. Exhausted method-defined retries must fail.
- A computation that completes validly but produces poor fit or unfavorable evidence remains a scientific result unless an explicit validity gate says otherwise.
- Non-convergence is not fatal by default. It is useful evidence for model selection and development, for example that a model is poorly identified. Record it for each fit and report it visibly with that fit's results; never hide it, silently drop the fit, or silently change settings to make it converge. It fails only when an explicit validity gate requires convergence.
- Plans, implementations, reviews, and orchestration must enforce this rule. Never downgrade a scientific validity failure to `INTERPRETATION`, `UNVERIFIED`, deferred work, a warning, or residual risk.

## Statistical consistency

- Within a project, summarise results the same way throughout: one interval type (for example highest-density or equal-tailed), one interval width, one kind of point estimate, and the same diagnostic thresholds and significance level. Depart from this only when the user or project says so.
- Before reporting a result, use the project's existing convention. When there is none, ask the user and record the answer in the project's agent instructions. Set these values in one place in the code, not through library or skill defaults, which vary (ArviZ moved from 94% highest-density to 89% equal-tailed in version 1.0).
- Treat a departure from the project's convention as a review finding.

## Scientific prototype workflow

- A run of the `prototype` skill that declares `WORKFLOW: RAPID_SCIENTIFIC_PROTOTYPE` may relax this policy's rules on plans, unit tests, the routine suite, Python docstrings, and dependency declarations, exactly as that skill specifies. Follow the skill for everything else about prototypes.
- Scientific fail-fast rules, the dependency rule above, and the `run-checks` rules remain fully in force.

## Completion criteria

These apply to the session that coordinates the work, normally the main session. An implementer never reports work complete: it may run the plan's targeted checks, then hands over with their results and anything still unverified, and the coordinating session runs the final verification.

For review-only tasks, the review rules above govern test execution. Inspect
existing evidence and report checks not run; the completion criteria below do
not authorize running tests during a review.

Before reporting implementation work complete:

1. Run a targeted selection of tests while iterating, following `run-checks`.
2. Once the code is stable, run the routine suite once, following `run-checks`. A passing run on unchanged code can be reused; work with no executable behavior, such as documentation only, is exempt. Run opt-in slow checks only when the change touches the specific computation, sampler, real-data step, or output they cover.
3. Report the exact command, result, and any relevant checks not run.
4. Distinguish test failure from environment, infrastructure, timeout, or cancellation failure.
