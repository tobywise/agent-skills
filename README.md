# agent-skills

**One set of skills, agents and instructions for Claude Code, Codex, OpenCode and Antigravity.**

![Claude Code](https://img.shields.io/badge/Claude_Code-supported-D97757)
![Codex](https://img.shields.io/badge/Codex-supported-10A37F)
![OpenCode](https://img.shields.io/badge/OpenCode-supported-4B5563)
![Antigravity](https://img.shields.io/badge/Antigravity-supported-4285F4)
![Agent Skills](https://img.shields.io/badge/format-Agent_Skills-2563EB)
![License: MIT](https://img.shields.io/badge/license-MIT-lightgrey)

Everything lives here once and is symlinked into each platform, so an edit is
live in the next session everywhere. Skills use the open
[Agent Skills](https://agentskills.io) format: each is a folder containing a
`SKILL.md`, which a platform loads when a task matches it or when you invoke it.

## Quick start

### Skills only (recommended if you just want the skills)

Install globally across Claude Code, Codex, OpenCode, Antigravity, Cursor, and
other Agent Skills platforms with the open Skills CLI:

```sh
npx skills add tobywise/agent-skills -g
```

To install a single skill or update later:

```sh
npx skills add tobywise/agent-skills@project-status -g
npx skills update
```

This installs the skills only — not the custom agents, OpenCode commands, or
always-on policy.

### Full setup (skills, agents, OpenCode commands, and optional policy)

**One-liner** (clones into `~/.local/share/agent-skills` — override with
`AGENT_SKILLS_DIR` — and runs the installer):

```sh
curl -fsSL https://raw.githubusercontent.com/tobywise/agent-skills/main/scripts/bootstrap.sh | bash
# or include the always-on policy:
curl -fsSL https://raw.githubusercontent.com/tobywise/agent-skills/main/scripts/bootstrap.sh | bash -s -- --with-policy
```

**Manual clone** (if you want the checkout in your own projects folder):

```sh
git clone https://github.com/tobywise/agent-skills.git
cd agent-skills
bash scripts/install.sh               # add --with-policy for the always-on rules
```

Restart each platform afterwards. The installer links a `post-merge` git hook
so future `git pull` runs refresh symlinks automatically; re-run
`bash scripts/install.sh` manually after adding or removing local files. It
only creates, updates or prunes its own symlinks, plus one import line in
`~/.claude/CLAUDE.md` with `--with-policy`.

Needs `bash` and `git`, plus Node.js 20 or later for `plan-review` and the plan overview, and `node` for `langsmith-review`. On macOS, install
GNU `findutils` and a current `bash`.

## Skills

Invoke a skill as `/name` in Claude Code, OpenCode and Antigravity, or ask for
it by name in Codex. Agents also load skills themselves when a task matches.

| Plan and build | |
|---|---|
| `plan-review` | Settle plan decisions over several rounds in a local HTML page |
| `create-plan` | Write an implementation-ready plan, or revise one |
| `create-multiple-plans` | Split large work into ordered, independently useful plans |
| `orchestrate` | Carry a plan through implement → review → verify from the main session |
| `project-status` | Check where the project stands and rank next steps by how much work each unblocks |
| `run-checks` | Run the relevant tests while iterating and the routine suite at the end, locally or on remote workers |

Every finished plan also opens as a read-only HTML overview in your browser. It
shows the review standard, which acceptance items prove each contract, and the
plan itself, with linked `C-` and `AC-` IDs, coloured `diff` examples, and any
SVG diagrams or charts the planning agent drew. Plans written together
appear as tabs on one page. It reloads when a plan changes. When the machine runs Tailscale, you also get an address for your
other devices on the tailnet.

| Review | |
|---|---|
| `review-implementation` | Assess PRs or local changes against their requirements |
| `scientific-risk-review` | Second opinion on whether a finding should really block |
| `github-pr-review` | Publish completed reviews to GitHub with evidence links and ratings |
| `pr-description` | Reviewer-focused PR description with a call-dependency diagram |

For "review this PR and post the findings", use `review-implementation` first,
then `github-pr-review` to publish the assessment. State the diff being reviewed
(PR, branch, uncommitted changes, or changes since a previous review). Reviews
inspect existing test evidence; running tests requires explicit approval for that review.

| Scientific work | |
|---|---|
| `scientific-analysis` | Rules for proportionate single-use analyses that fail loudly |
| `create-scientific-rework-plan` | Audit a scientific codebase and plan a simpler rework |
| `prototype` | One quick, exploratory analysis without production ceremony |

| Other | |
|---|---|
| `github-issue-report` | Draft or post concise GitHub issue reports with decision bullets and Matplotlib figures |
| `planning` | The shared plan format the other plan skills use, and the HTML overview of each finished plan |
| `slide-deck` | A navigable HTML slide deck explaining a topic |
| `langsmith-review`, `debrief` | Inspect or debrief agent runs from LangSmith traces* |

<sub>* These need [LangSmith](https://smith.langchain.com) tracing of OpenCode or
Paseo sessions and `LANGSMITH_API_KEY`. Delete them if you don't use that.</sub>

### A typical workflow

```mermaid
flowchart LR
    B["/create-plan"] --> C["/orchestrate"]
    C --> D["code-implementer"] --> E["code-reviewer"]
    E -- changes needed --> D
    E -- approved --> F["run-checks"]
```

You can also review a plan's implementation on its own with
`/review-implementation`.

## Agents

Agents have their own model and permissions, so you can delegate to them. The
implementer follows the plan directly; the other agents load their skills.

| Agent | Runs | Access |
|---|---|---|
| `code-implementer` | The supplied plan | Edits code, writes tests, runs the plan's targeted checks at most twice |
| `code-reviewer` | `review-implementation` | Read-only (on Claude Code and Antigravity it keeps a shell for `git diff`) |
| `scientific-risk-reviewer` | `scientific-risk-review` | Read-only, no shell |
| `code-prototype` | `prototype` | Unrestricted. It asks you questions, so start it as the session (`claude --agent code-prototype`, `agy --agent code-prototype`, or `/prototype` in OpenCode) rather than delegating to it. There's no Codex version; use the skill there. |

### Which model each agent runs on

No agent file names a dated model version, so the agents move to new models
when they ship, without edits here.

| Platform | `code-implementer` | Other agents | To change it |
|---|---|---|---|
| Claude Code | `sonnet`, the latest Sonnet | `opus`, the latest Opus | Edit the name in `agents/<name>/claude.md`, or see below |
| OpenCode | The session's model | The session's model | Your own config file (below) |
| Codex | The session's model, high effort | The same | `model` in `~/.codex/config.toml` |
| Antigravity | The session's model | The same | `"model"` in `~/.gemini/antigravity-cli/settings.json`, or `agy --model` |

**Claude Code.** To hold every agent on one exact model, for example to try a
new model early or to stay on an old one, set what `sonnet` and `opus` mean in
the `env` block of `~/.claude/settings.json`. This also changes your main
session whenever it uses that name.

```json
{ "env": { "ANTHROPIC_DEFAULT_SONNET_MODEL": "claude-sonnet-5-5",
           "ANTHROPIC_DEFAULT_OPUS_MODEL": "claude-opus-5-5" } }
```

**OpenCode.** With no model set, each agent runs on the model of the session
that started it, at that session's effort. To choose a model and effort per
agent, add them to your own `~/.config/opencode/opencode.json` (or `.jsonc`).
The text after `#` is the reasoning effort. Neither `git pull` nor the
installer touches this file. For example, to keep the implementer cheaper than
the reviewers:

```jsonc
{
  "agents": {
    "code-implementer":         { "model": "openai/gpt-6-sol#medium" },
    "code-reviewer":            { "model": "openai/gpt-6-sol#high" },
    "scientific-risk-reviewer": { "model": "openai/gpt-6-sol#high" },
    "code-prototype":           { "model": "openai/gpt-6-sol#high" }
  }
}
```

Antigravity agents can't name a model; they choose only `inherit`, `flash` or
`pro`. Its agents use `inherit`.

## Always-on policy (optional)

`--with-policy` installs [`policy/execution-policy.md`](policy/execution-policy.md)
as every platform's global instructions. It covers plain language, PR
descriptions, Python conventions, a strict fail-fast rule for scientific
computations, and when work counts as complete. `scientific-analysis` relies on its fail-fast rule.

It's opt-in because it's one person's working rules. The installer won't
overwrite an existing global `AGENTS.md`; for Claude Code it adds one import
line to `~/.claude/CLAUDE.md` and leaves the rest alone.

## Where checks run

`run-checks` works out how to run tests and builds on each machine, so there's
nothing to configure:

1. If the project's `AGENTS.md` or `CLAUDE.md` names a runner, it uses that.
2. Otherwise, if `cbrun` is on `PATH`, it sends checks to remote
   [Crabbox](https://github.com/openclaw/crabbox) workers using
   [`references/crabbox.md`](skills/run-checks/references/crabbox.md).
3. Otherwise it runs them locally in the project's locked environment
   (`uv run --locked`, `make`, …).

To keep one repository local on a Crabbox machine, add this line to its
`AGENTS.md` or `CLAUDE.md`:

```md
Checks in this repository run locally, even where Crabbox is available.
```

## How it's wired

```
skills/<name>/SKILL.md        →  ~/.agents/skills (Codex, OpenCode), ~/.gemini/config/skills
                                 (Antigravity) and ~/.claude/skills/<name>
agents/<name>/claude.md       →  ~/.claude/agents/<name>.md
agents/<name>/opencode.md     →  ~/.config/opencode/agents/<name>.md
agents/<name>/codex.toml      →  ~/.codex/agents/<name>.toml
agents/<name>/antigravity.md  →  ~/.gemini/config/agents/<name>.md
commands/opencode/<name>.md   →  ~/.config/opencode/commands/<name>.md
policy/execution-policy.md    →  each platform's global instructions (--with-policy)
```

> [!NOTE]
> Everything is a symlink into this checkout, so **switching branches switches
> what every platform runs**.

Override install locations with `AGENTS_HOME`, `CLAUDE_HOME`, `CODEX_HOME`,
`OPENCODE_HOME` or `ANTIGRAVITY_HOME`.

## Adding your own

- **Skill:** create `skills/<name>/SKILL.md` with `name` and `description`
  frontmatter, and re-run the installer. Write the description as a trigger
  ("Use when…"), because that's what platforms match tasks against. Refer to
  bundled files as `~/.agents/skills/<name>/…`, not by a platform-specific
  variable.
- **OpenCode command:** add `commands/opencode/<name>.md` whose body loads the
  skill. Claude Code, Codex and Antigravity need nothing extra.
- **Agent:** put its instructions in a skill, then add `agents/<name>/` with
  a file for each platform you want. Copy an existing agent as a template.
  Name a model family such as `opus` or `sonnet`, or leave the model out so
  the agent uses the session's model. Never name a dated version such as
  `claude-sonnet-5-5`: the agent would stay on it after newer models ship.

> [!WARNING]
> In agent frontmatter, a `description` containing `: ` (colon, space) breaks
> the YAML and the agent silently fails to load. Reword it or quote it.

To remove something, delete its directory and re-run the installer.

<details>
<summary><strong>Check that it loaded</strong></summary>

A symlink existing doesn't prove the platform loaded it. Check with the
platform itself:

| | Skills | Agents |
|---|---|---|
| Claude Code | listed at session start | `claude --agent x -p hi` errors with the list |
| Codex | `codex debug prompt-input` | ask which agent types `spawn_agent` accepts |
| OpenCode | `opencode debug skill` | `opencode debug config` |
| Antigravity | `/skills` in a session | `/agents` in a session |

For the policy, `codex debug prompt-input` shows it; on Claude Code, OpenCode
and Antigravity, ask the agent to quote a line of it.

</details>

<details>
<summary><strong>Troubleshooting</strong></summary>

- **A skill is ignored in OpenCode.** A same-named copy in
  `~/.config/opencode/skills` wins over the shared one. `opencode debug skill`
  shows which file loaded; delete the local copy.
- **A skill appears twice.** An older copied install is still in another
  scanned directory, such as `~/.codex/skills` or `~/.claude/skills`. Remove
  the copy.
- **Something doesn't appear.** Restart the platform, then check the link
  resolves (`ls -lL ~/.agents/skills/<name>/SKILL.md`) and the frontmatter
  parses.
- **The installer refuses a path.** A real file is in the way; move it aside
  and re-run.

</details>

<details>
<summary><strong>Uninstall</strong></summary>

```sh
rm ~/.agents/skills ~/.gemini/config/skills
for l in ~/.claude/skills/* ~/.claude/agents/* ~/.codex/agents/* \
         ~/.config/opencode/agents/* ~/.config/opencode/commands/* \
         ~/.gemini/config/agents/* ~/.codex/AGENTS.md \
         ~/.config/opencode/AGENTS.md ~/.gemini/config/AGENTS.md; do
  [ -L "$l" ] && case "$(readlink "$l")" in */agent-skills/*) rm "$l";; esac
done
```

If you used `--with-policy`, also delete the `@…/execution-policy.md` line from
`~/.claude/CLAUDE.md`.

</details>

## Credits

`plan-review` is based on [Fluidplan](https://github.com/morganhub/fluidplan)
by morganhub (MIT licence). Fluidplan's idea of turning a plan into decision
cards that you answer in rounds is the model for the workflow. The page styles
and fonts in
[`skills/plan-review/assets/fluidplan`](skills/plan-review/assets/fluidplan) are
copied from it, with its licence. The CLI, server and review page were written
for this repository and do less than Fluidplan's own app, so try Fluidplan
itself if you want the full version.

## Licence

MIT — see [`LICENSE`](LICENSE). The files in
`skills/plan-review/assets/fluidplan` keep their own licences: MIT for the
styles (© morganhub) and the SIL Open Font License for the Geist fonts.
