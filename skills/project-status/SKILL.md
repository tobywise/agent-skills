---
name: project-status
description: Check where the project stands and what unblocks the most work next. Use when the user asks for project progress, remaining work, blockers, or next steps, or invokes /project-status.
---

# Project status

Give the user a clear, grounded picture of where the project stands and what to
do next. Keep this read-only: make no edits, commits, or GitHub changes.

## Gather live state

Inspect all three sources before reporting:

1. **Local repository**: check the current branch, uncommitted changes, recent
   commits (`git status`, `git log -n 5 --oneline`), and any local branches not
   yet merged into the default branch.
2. **Plans and local trackers**: find plan files in the repository (for example
   under `plans/`, `docs/plans/`, or the project's plan folder) and determine
   from the repo and git history which slices are done, in flight, or not yet
   started.
3. **GitHub** (when `gh` is available and the repository has a GitHub remote):
   list open pull requests (review state, check status, and any pending commit
   statuses), open `needs-human` issues, and relevant open issues or
   milestones. If `gh` is unavailable or unauthenticated, state that GitHub
   could not be checked rather than guessing.

Account for every open PR, open `needs-human` issue, and plan file you find; if
a source is empty or inaccessible, note that briefly.

## Report

Write a concise plain-English update with two sections, following the format in
the execution policy (`Next steps for the user`):

1. **Where we are**: three short bullet groups — **Done**, **In flight**, and
   **Remaining** — citing exact PR numbers, issue numbers, branch names, and
   plan paths.
2. **Next steps**: a table (`# | Item | Your action | Unblocks`) ranking every
   actionable item by how much work it unblocks, most first. Include both
   user-only steps (PR reviews/merges, `needs-human` runs, decisions) and ready
   next steps the user can ask an agent to run (such as `/orchestrate` on the
   next plan). Note when an item is waiting on an earlier row.
