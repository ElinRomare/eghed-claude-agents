# eghed-claude-agents, branch `elin`

This file exists only on `elin`, Elin's branch. Never merge or cherry-pick it into `main`.

## Agent workflow

- Work on `elin`. `~/.claude` links into this working tree, so the checked-out branch is the setup
  Claude runs: after using another branch, switch back to `elin`. A push of `elin` is a backup,
  visible to coworkers on GitHub but used by no one else. Commits and pushes on `elin` need no
  gate: standing approval from the user (2026-12-16). Anything that changes `main`, including
  pushing a `pr/<name>` branch, keeps Gate 2. Pushed `elin` is public: no secrets, private paths,
  customer or project names in commits here. Keep those in `~/.claude/CLAUDE.md` or an untracked
  file.
- General or personal: a change is general when any user of the setup would want it (agents,
  skill, `install.sh`, README, templates, docs); personal when it's only for Elin (this file, her
  projects, her preferences). The plan marks each step general or personal; a commit is never both.
- A general change reaches `main` only by pull request, without personal commits. Switch branches
  only when no other agent is running, and only when `git status --porcelain` is empty (otherwise
  `blocked`). `git` runs `git fetch origin`, `git switch --no-track -c pr/<name> origin/main`,
  `git cherry-pick <commits>`, and lists `git diff --stat origin/main..pr/<name>`: if `CLAUDE.md`
  or any personal file is in it, `blocked`. Gate 2 shows that list with the commits. After the
  yes: `git push -u origin pr/<name>`, the compare link
  `https://github.com/ElinRomare/eghed-claude-agents/compare/main...pr/<name>?expand=1` for the
  user to open the PR (no `gh`), then `git switch elin`. On a conflict: `git cherry-pick --abort`
  (or `git merge --abort`), switch back to `elin`, report the files, `blocked`. Merging the PR
  publishes to everyone. Never merge `elin` into `main`.
- Keep `elin` up to date: on `elin`, `git fetch origin && git merge origin/main` (merge, not
  rebase: `elin` is pushed). A merged PR comes back this way.
- Checks (no tests in this repo), from the repo root: `bash -n install.sh && ./install.sh
  --dry-run`; front matter, which prints nothing when fine: `for f in agents/*.md
  skills/coordinate/SKILL.md; do head -1 "$f" | grep -qx -- '---' && grep -q '^name:' "$f" &&
  grep -q '^description:' "$f" || echo "BAD $f"; done`; and the loading check from another
  folder: `cd "$(mktemp -d)" && claude -p "Without starting any agent: list the names of the
  subagent types available to you, one per line. Then read ~/.claude/skills/coordinate/SKILL.md
  and list its '## ' headings."`, which must list every agent in `agents/` and the skill's
  headings. These checks are routine: `runner` may run them without further approval.
- Needs the user's approval in the plan: a change to `install.sh`, running it without
  `--dry-run` (it changes `~/.claude`), and anything that changes `main`.
- Commit messages follow `git log`.
