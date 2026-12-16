## Agent workflow

<!-- Section for a project's CLAUDE.md, read by /coordinate and its agents. Replace each line;
     delete these comments. Keep it short: the project's rules win over the general setup. -->

<!-- Branch to work on, and what a push does (PR, deploy, nothing). Gate 2 asks before any push. -->
- Work on `<branch>`, <no branches | one branch per change>. A push to `<branch>` <opens a PR | deploys to test | does nothing>; <what reaches production and who approves>.

<!-- The commands the runner uses, and tests that need real systems or are slow and run only when asked. -->
- Lint is `<lint command>`; tests `<test command>`. `<marker or command>` runs only when the user asks.

<!-- What the planner must put under "Needs approval": things the user decides item by item. -->
- Needs the user's approval in the plan: <for example a new data decision, a write to an external system, a change to shared pipeline code>.

<!-- How test-developer writes tests; and how git writes commit messages. -->
- Tests follow <the style of the file they go in | rules in `<path>`>. Commit messages follow `git log`.
