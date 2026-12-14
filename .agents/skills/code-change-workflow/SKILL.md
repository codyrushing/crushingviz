---
name: Code Change Workflow
description: How to structure code changes in the crushingviz repo — work on feature branches (never main), one branch per Trello task, stack dependent branches with gh stack, keep PRs small, and add each PR link to its Trello card.
---

# Code Change Workflow

How to organize work in this repo: plan it against a Trello task, isolate it on a
feature branch, keep it small, and land it through a pull request. This applies
to all non-trivial changes. Only trivial, chore-level requests may bypass it.

## The rules

- **Never commit to `main` without explicit user authorization.** `main` is the trunk; all work happens on feature branches by default.
- **All work on a feature branch**, unless the user explicitly authorizes otherwise.
- **One branch per Trello task.** This is a 1:1 relationship: a branch exists to
  resolve exactly one card.
- **Keep PRs small.** Break large or complex changes into several manageable
  tasks, each with its own branch and PR.
- **Link the PR to the Trello card.** Every branch's PR URL goes on its card.
- **Start from a Trello task.** Before beginning a scope of work, check Trello and
  create a card if none exists.
- **Only trivial chores may skip the workflow.** Typo fixes, comment-only edits,
  version bumps, and the like may skip the Trello card and PR (see Trivial
  changes). Everything else goes through a branch and PR.

## 1. Find or create the Trello task

Follow the `trello-tasks` skill. Before writing code:

1. Search the **crushingviz** board for an existing card: `trelloSearch` `action: "search_cards"`.
2. If nothing matches the scope, create one on the **Tasks** list: `trelloWriteCard` `action: "create"`.
3. Read the card's description for context and acceptance criteria.

If the requested change is large or complex, split it into several cards up
front, each sized for a single, reviewable PR.

## 2. Create a feature branch

Branch from an up-to-date `main`, named after the task:

```sh
git switch main && git pull
git switch -c <type>/<short-slug>
```

- Use a conventional prefix: `feat/`, `fix/`, `refactor/`, `docs/`, `chore/`,
  `test/`, or `perf/`.
- Keep the slug short and tied to the card (e.g. `feat/api-rate-limiting`).
- Do not branch off another feature branch unless you are deliberately building a
  stack (next section).

## 3. Stack dependent branches with `gh stack`

When changes are genuinely dependent, use `gh stack` to arrange them into a
logical stack — rather than one oversized branch or unrelated branches all based
on `main`.

- `gh stack init <branch> [more...]` — start a stack; each branch builds on the
  previous one, with the bottom branch based on `main`. Existing branches are
  adopted if present.
- `gh stack add <branch>` — add the next layer on top of the current stack
  (`-A` stages all changes, `-m` sets the commit message).
- `gh stack submit` — push every branch and open or update the stacked PRs at once.
- `gh stack sync` — fetch, rebase the stack onto updated parents, and push.
- `gh stack view`, `gh stack checkout`, `gh stack down` / `gh stack up` — inspect
  and navigate the stack.

Each branch in a stack still maps 1:1 to its own Trello card, and each card still
gets its own PR link.

## 4. Commit and open the PR

- Commit in logical, reviewable chunks with clear messages.
- Push the branch and open a PR against `main`:

```sh
gh pr create --base main --title "<task title>" --body "<summary + Trello card link>"
```

- Reference the Trello card's URL in the PR body.

## 5. Link the PR back to the Trello card

Required for every non-trivial change. Using the `trello-tasks` skill:

- `trelloWriteCard` `action: "add_comment"` with the PR URL, or
- `trelloWriteCard` `action: "update"` to append the PR link to the description.

After the PR merges, archive the card or `mark_done` it.

## Trivial changes

A trivial, chore-level request — a typo, a comment-only fix, a one-line config
bump, formatting — may skip the Trello card and PR-link tracking. It may also be
committed directly to `main` only when *both* hold:

1. the change is genuinely trivial and self-contained, and
2. the user has explicitly authorized committing directly to `main`.

Without that explicit authorization, use a feature branch as usual (and a PR if
branch protection or CI requires one). When in doubt, treat the change as a real
task and follow the full flow.

## Checklist

- [ ] Trello card exists (or was created) on the **crushingviz** board
- [ ] Feature branch created from an up-to-date `main` (not `main` itself)
- [ ] Branch ↔ card is 1:1
- [ ] Dependent work split into a `gh stack` with one card per branch
- [ ] PR opened against `main`, small and focused
- [ ] PR URL added to the Trello card
- [ ] Card archived / `mark_done` after merge
