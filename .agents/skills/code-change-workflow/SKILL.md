---
name: Code Change Workflow
description: Opt-in workflow for tracked work in the crushingviz repo — one branch per Trello card or checklist item, dependent branches stacked with gh stack, small PRs, and each PR link added back to its card. Load only when the user explicitly asks for this workflow; ordinary one-off code changes do not use it.
metadata:
  opencode/autoinvoke: false
---

# Code Change Workflow

How to organize a change the user has asked to track: plan it against a Trello
task, isolate it on a feature branch, keep it small, and land it through a pull
request.

## When this applies

This workflow is **opt-in**. Use it only when the user asks for it, for example:

- they name it (`@code-change-workflow`) or ask for
  "the full workflow", a tracked change, a stacked branch, or a PR;
- they point at an existing Trello card and ask you to work it through to a PR.

For an ordinary request — "fix this bug", "add this endpoint", "refactor this
file" — do **not** create a Trello card, a feature branch, or a PR unless the
user asks. Make the change with normal agent judgment, following the coding
conventions in `AGENTS.md`.

If a request looks like it should be tracked but the user did not ask for this
workflow, ask before starting it rather than assuming.

Once invoked, the rules below apply to the work in scope. If the user asked for
only part of the flow — say, a branch and a PR but no Trello card — do that part
and skip the rest.

## The rules

- **Never commit to `main` without explicit user authorization.** `main` is the trunk; this workflow's work happens on feature branches by default.
- **All work on a feature branch**, unless the user explicitly authorizes otherwise.
- **One branch per unit of work.** Each branch resolves exactly one Trello card,
  or one checklist item on that card when the task is big enough to decompose
  (see [Compose large tasks with a checklist](#2-compose-large-tasks-with-a-checklist)).
  A card may span several branches and PRs; a branch never exists without a card.
- **Keep PRs small.** Break large or complex changes into several manageable
  pieces, each with its own branch and PR. Prefer checklist items on one card
  over a swarm of near-identical cards.
- **Link every PR to the Trello card.** Each PR URL goes on the card it serves,
  naming the checklist item it resolves when there is one.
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

If the requested change is large or complex, do not open a card per PR — keep
one card and break the work into checklist items (next section).

## 2. Compose large tasks with a checklist

A card is a unit of intent; a PR is a unit of review. They are not the same size.
When a task is too large for one reviewable PR, keep the card and split the work
into a Trello checklist on it:

1. Add the checklist: `trelloWriteChecklist` `action: "create"`.
2. Add one item per piece with `trelloWriteChecklist` `action: "add_item"`, in
   the order you intend to land them. Size each item for a single branch and a
   single PR.
3. As each item lands, check it off with `trelloWriteChecklist`
   `action: "update_item"` (checked) and post the PR link as a card comment.

Checklist items are for sequencing one task. Open a separate card when the work
is a genuinely separate task — different scope, deliverable, or something that
could be dropped without affecting the rest.

Each item maps to exactly one branch and one PR. When the pieces depend on each
other, that is the same order you build the `gh stack` in (next-next section).
If an item grows its own acceptance criteria or starts stalling independently,
promote it to its own card and cross-link the two.

## 3. Create a feature branch

Branch from an up-to-date `main`, named after the task:

```sh
git switch main && git pull
git switch -c <type>/<short-slug>
```

- Use a conventional prefix: `feat/`, `fix/`, `refactor/`, `docs/`, `chore/`,
  `test/`, or `perf/`.
- Keep the slug short and tied to the card (e.g. `feat/api-rate-limiting`). When
  the card has a checklist, suffix the item (e.g. `feat/api-rate-limiting-migrations`).
- Do not branch off another feature branch unless you are deliberately building a
  stack (next section).

## 4. Stack dependent branches with `gh stack`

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

Each branch in a stack still maps 1:1 to its own card or checklist item, and each
one still gets its own PR link.

## 5. Commit and open the PR

- Commit in logical, reviewable chunks with clear messages.
- Push the branch and open a PR against `main`:

```sh
gh pr create --base main --title "<task title>" --body "<summary + Trello card link>"
```

- Reference the Trello card's URL in the PR body, and name the checklist item
  when the PR resolves one.

## 6. Link the PR back to the Trello card

Required for every non-trivial change. Using the `trello-tasks` skill:

- `trelloWriteCard` `action: "add_comment"` with the PR URL, or
- `trelloWriteCard` `action: "update"` to append the PR link to the description.

When the PR resolves a checklist item, say which one in the comment and check the
item off. A card is only ready to archive or `mark_done` once every PR it needs
has merged and its checklist is complete — one merged PR does not finish a card
that still has open items.

## Trivial changes

A trivial, chore-level request — a typo, a comment-only fix, a one-line config
bump, formatting — may skip the Trello card and PR-link tracking. It may also be
committed directly to `main` only when *both* hold:

1. the change is genuinely trivial and self-contained, and
2. the user has explicitly authorized committing directly to `main`.

Without that explicit authorization, use a feature branch as usual (and a PR if
branch protection or CI requires one). Within an invoked workflow, when in doubt,
treat the change as a real task and follow the full flow.

## Checklist

- [ ] Trello card exists (or was created) on the **crushingviz** board
- [ ] A task too large for one PR was decomposed into checklist items on that card
- [ ] Feature branch created from an up-to-date `main` (not `main` itself)
- [ ] Each branch maps to exactly one card or checklist item
- [ ] Dependent work split into a `gh stack`, one card or checklist item per branch
- [ ] PR opened against `main`, small and focused
- [ ] PR URL added to the Trello card (naming the checklist item, if any)
- [ ] Checklist item checked off; card archived / `mark_done` once all items are done
