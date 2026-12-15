---
name: github-issue-report
description: Draft or post a concise GitHub issue report summarizing decisions, reasoning, and 1–2 Matplotlib figures for a busy collaborator. Use when asked to write, update, or post a report, decision summary, or quantitative update to a GitHub issue.
---

# GitHub issue report

Write a scannable, self-contained GitHub issue comment that lets a busy
collaborator understand the proposal, its empirical basis, and the next checks
in 1–2 minutes.

## 1. Ground the report

Gather the verified numbers, comparisons, and decisions from the workspace,
analysis outputs, or conversation.

- Follow the project's statistical convention for intervals, point estimates, and
  thresholds.
- Report only verified values; state any unresolved uncertainty directly.

## 2. Draft the comment

Write for a collaborator coming in cold who has been working on other projects:

- **Self-contained plain English:** make every term, condition, and comparison
  clear without prior conversation context. Spell out project-specific terms and
  replace internal variable names or insider shorthand with what they mean in
  the analysis.
- **Zero preamble or sign-off:** start directly with a `##` heading stating the
  headline proposal (or main finding when reporting results without a proposal
  yet). End after `### Next checks` with no conversational closer.
- **Target ~300–400 words of prose** (excluding image links and alt text; keep
  shorter updates shorter rather than padding):
  - Structure the body as a **numbered list of decisions** (or numbered findings
    if no proposal is ready yet).
  - Start each item with a **bold one-line headline** stating *what* the
    decision is (with concrete numbers in inline backticks where helpful),
    followed by **1–2 tight sentences** giving the *why*, anchored in the key
    empirical number or bottleneck it solves.
  - Embed **1–2 inline figures** where they clarify the key quantitative points,
    each with descriptive alt text so the comment still reads cleanly in email
    notifications. Omit figures if the update has no quantitative comparison.
  - End after a `---` divider with a short `### Next checks` list (2–3 one-line
    items).
- **Plain Unicode math:** write `N ≈ 650–700`, `*r* = 0.95`, `−100`, `×`, and
  `≥95%` instead of `$...$` LaTeX blocks so the comment renders cleanly in both
  GitHub web and email notifications.

```markdown
## Headline proposal in one plain-English line

1. **Decision headline with `concrete numbers` where helpful.** One or two tight
   sentences explaining why, anchored in the empirical result or bottleneck it
   solves.

2. **Second decision headline.** Supporting empirical reasoning.

![Concise description of what the figure shows](FIGURE_URL)

---

### Next checks

- One-line next check with concrete criterion.
- Second one-line next check.
```

## 3. Generate and inspect figures

When the report includes figures, read `references/figure-style.md` in this
skill's directory (`~/.agents/skills/github-issue-report/references/figure-style.md`)
and follow its DM Sans typography, palette, layout, and anti-clutter rules.

Before drafting the final comment:

1. Render each figure to PNG at `dpi=220`.
2. **Visually inspect every rendered PNG** by opening it with your image-reading
   tool. Check for overlapping labels, clipped text, legend collisions, and
   confirmed bold rendering on panel titles and focal annotations.
3. Fix any visual defect and re-inspect until clean.

## 4. Upload figures and post

- **Draft first by default:** present the comment text and local figure paths
  for review unless the user explicitly asked to post immediately.
- **Embed figures on a dedicated branch:** when posting to GitHub (including
  private repositories), upload PNGs to a dedicated figures branch (such as
  `figures`) under a collision-free path like `issue-<number>/<slug>.png`, and
  embed them with `?raw=true`:

  ```markdown
  ![Descriptive alt text](https://github.com/<org>/<repo>/blob/<figures-branch>/<path>.png?raw=true)
  ```

  Use `gh api` (see `references/figure-style.md`) or a temporary `git worktree`
  so the current working tree and branch stay untouched.
- **Post safely:** write the comment body to a temporary file and post with
  `gh issue comment <number> --body-file <file>` to preserve Markdown and
  Unicode. Report the posted comment URL.

## Final check

Confirm every item before returning or posting:

- Starts directly with `##`, ends after `### Next checks`, no preamble or
  sign-off.
- Readable in 1–2 minutes by a collaborator with no prior context; no undefined
  acronyms or internal variable names.
- Prose is ~300–400 words (or shorter when appropriate) and uses plain Unicode
  instead of `$...$` math.
- Every figure was visually inspected as a rendered PNG and follows
  `references/figure-style.md`.
- Every number matches verified outputs.
