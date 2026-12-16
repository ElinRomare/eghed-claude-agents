# eghed-claude-agents

A set of Claude Code agents and one skill, `/coordinate`, that turn Claude into a coordinator: it
hands planning, code, commands and writing to cheaper or specialised agents, checks the results,
and stops at approval points before tests are written, committed or pushed. It can also explain
code and write handovers, messages and diagrams.

## Install

```bash
git clone <this repo> && cd eghed-claude-agents
./install.sh
```

This links the agents into `~/.claude/agents/` and the skill into `~/.claude/skills/coordinate`.
It never overwrites a file of yours with the same name: it warns, skips it, and lists what it
skipped at the end (rename or remove yours, run it again).

- **No Fable on your plan?** `./install.sh --reviewer-b-model sonnet` installs `reviewer-b` as a
  copy on that model. A copy doesn't follow `git pull`: run the same command again to update it.
  A plain `./install.sh` keeps such a copy ("reviewer-b is your copy on <model>; kept"); remove it
  to go back to the link.
- **See what it would do:** `./install.sh --dry-run`
- **Uninstall:** `./install.sh --uninstall` (removes only what it installed)
- **Update:** `git pull`; if agents were added or renamed, run `./install.sh` again (safe to re-run;
  it also removes links to agents that no longer exist). The links point into this folder, so
  everyone gets the new version.

## Use

Start each task in a new conversation with `/coordinate <task>`. The coordinator re-reads the
whole conversation every time an agent reports back, so a long conversation is what costs the
most; when a task is done, it ends with a short summary you can paste into the next one. Within the
task you talk to the coordinator and it talks to the agents. For a quick question, say so ("no
coordinator for this one").

The coordinator is a skill, not an agent, because subagents can't start other subagents: your own
session has to be the one that routes the work.

The coordinator itself only looks up a few files and keeps its notes. Commands go to `runner`,
file changes to `developer`, git to `git`, plans to `planner` (light changes: the coordinator), texts and diagrams to `writer`.
That keeps its context, the one that lasts the whole conversation, small.

At any approval you can answer "yes, and ...", for example "yes, and change the commit message to
...": small changes are made and the work goes on; bigger ones come back to you at the same point. Before a push, only a commit message you dictate
counts as small.

Overview as a diagram (in Swedish): [docs/flow.png](docs/flow.png)

### Change path

For code, docs or configuration changes.

1. `planner` writes a plan, with a risk level and a "Needs approval" list. **You approve the plan**
   and each item on that list.
2. `developer` implements; `runner` runs lint and tests; `reviewer-a` reviews (and `reviewer-b` for
   risky or large changes).
3. **Gate 1:** you see the summary, the diff and the commit message. Writing tests, committing and
   pushing wait for your approval.
4. `test-developer` writes tests; `runner` runs the full suite; `git` commits.
5. **Gate 2:** you see the commits and what a push does here. Nothing is pushed before you say yes.

A small, low-risk change can go **light**: the coordinator writes a short plan itself instead of
`planner`, and `reviewer-a` reviews it only if it goes to a branch others use. Anything that needs
a design choice or your approval, or touches security, auth, deployment or outside systems, takes
the full path. The coordinator says which it picked; you can always ask for full.

### Describe path

For "how does this work", state descriptions, handovers, messages and diagrams, of code or of
Claude conversations. You can say who reads it and how it should sound; the default is concise, to
a friendly coworker.

- **Quick:** a short answer in chat.
- **Explanation:** `researcher` gathers facts (unless the coordinator already has them), `writer`
  writes for the reader. A diagram too: `writer` writes it, `runner` renders and checks it.
- **State / handover:** you approve an outline first; `researcher` and `session-reader` gather
  facts from the code and from conversations; `writer` drafts; `doc-reviewer` checks each claim;
  **you approve the draft** and say where it goes.

### Agents

| Agent | Model | What it does | May change |
|-------|-------|--------------|------------|
| `planner` | Opus | Plans every change except light ones | The plan and the fact sheet |
| `developer` | Sonnet | Implements production code and docs | Code and docs, no tests, no git |
| `test-developer` | Sonnet | Writes and runs tests, after Gate 1 | Tests only |
| `git` | Haiku | Branches, commits, pushes with your approval | Git state only |
| `runner` | Haiku | Runs every command (checks, tests, rendering, scans), returns a short summary | Only the output files it's told to write, or what a command you approved changes |
| `fact-checker` | Haiku | One lookup in code or docs | The fact sheet |
| `fact-checker-deep` | Sonnet | Questions across repos, history, PRs, CI | The fact sheet |
| `reviewer-a` | Opus | Reviews a diff against the plan | Nothing |
| `reviewer-b` | Fable | Second review on another model | Nothing |
| `researcher` | Sonnet | Maps how code works and where a repo stands | The fact sheet |
| `session-reader` | Sonnet | Extracts decisions and open items from conversations | The fact sheet |
| `writer` | Opus | Writes the explanation, handover, message or diagram | The output file |
| `doc-reviewer` | Sonnet | Checks a draft against code and facts | Nothing |

The fact sheet is a shared notes file per task in the session's scratchpad, where agents append what
they found, so nobody researches the same thing twice.

## Per project

Add a `## Agent workflow` section to the project's `CLAUDE.md`: branch, what a push does, lint
and test commands, what needs your approval, test and commit style. Start from
[`templates/agent-workflow.md`](templates/agent-workflow.md). Where it differs from the general
setup, the project wins. Without it, the coordinator asks once and offers to write it for you.

## Changing the setup

Edit the files in this repo, commit, and let your coworkers `git pull`. Don't edit the agents only
in `~/.claude`: those are links, so you'd be editing the repo anyway, and a copy you make there
won't be shared.
