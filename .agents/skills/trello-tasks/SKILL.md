---
name: Trello Task Manager
description: Create and manage software tasks for the crushingviz repo in Trello, on the "crushingviz" board, using the Trello MCP server.
---

# Trello Task Manager

Trello is this project's task manager. Tracked software work — features, bugs,
refactors, TODOs, and follow-ups — lives as cards on the **crushingviz** board
via the Trello MCP server. Create a card when the user asks for tracked work
(or when the `code-change-workflow` skill is invoked), update it as you work, and
archive or mark it done when it's finished. Do not create a card for every
routine one-off code change.

## The board

- Name: **crushingviz**
- URL: `https://trello.com/b/YBTDK5BA/crushingviz`
- Workspace: **Personal**

### Current layout

| List  | Purpose                |
| ----- | ---------------------- |
| Tasks | All open software tasks |

Six color-only labels exist (green, yellow, orange, red, purple, blue), all
currently unnamed. No custom fields are defined yet. Do not add structure
(lists, labels, or fields) impulsively; keep the board minimal unless the task
clearly needs it.

### Resolving board/list/card identifiers

Trello objects are addressed by ARIs (e.g.
`ari:cloud:trello::card/workspace/<workspaceId>/<cardId>`). Do not hardcode or
guess them — resolve at runtime:

1. Find the board with `trelloSearch` `action: "search_boards"`, `query: "crushingviz"`.
2. List its lists with `trelloReadList` `action: "list_by_board"` (its `boardId` is the board ARI).
3. Cards always use the `id` (ARI) returned by `trelloReadCard` — never a URL or shortLink.

Known identifiers (verify before relying on them; they can change):

- Board: `ari:cloud:trello::board/workspace/64697a15514a23aacd23e550/6b1f60d3fc110932ed4ec847`
- Tasks list: `ari:cloud:trello::list/workspace/64697a15514a23aacd23e550/6b1f60dcd04785a95004a7a5`

## Conventions

- One card per unit of work. Name it as a concise imperative or noun phrase
  (e.g. "Add rate limiting to API", "Improve agentic setup in codebase").
- Put context, acceptance criteria, and any relevant file paths in the card
  `desc`. Use Markdown.
- Reference the package (`packages/api`, `packages/data`, `packages/types`,
  `packages/web`) when a task is scoped to one.
- Post progress or blockers as comments: `trelloWriteCard` `action: "add_comment"`.
- Break a larger task into sub-steps with a checklist: `trelloWriteChecklist`
  `create` then `add_item`.
- Set a due date only for real deadlines; store it as a UTC ISO 8601 string
  (see Timezones).
- When a task is done, archive or mark it complete. Don't leave stale open cards.
- Do not use the Trello Inbox for repo tasks — it is a separate personal
  quick-capture surface. Software tasks go on the **crushingviz** board.

## Tool reference

| Goal                       | Tool + action                                  |
| -------------------------- | ---------------------------------------------- |
| Find the board             | `trelloSearch` `search_boards`                 |
| Find a card by keyword     | `trelloSearch` `search_cards`                  |
| List the board's lists     | `trelloReadList` `list_by_board`               |
| List cards grouped by list | `trelloReadCard` `list_by_board`               |
| Read one card              | `trelloReadCard` `get`                         |
| Read a card's comments     | `trelloReadCard` `list_comments`               |
| Create a card              | `trelloWriteCard` `create`                     |
| Update a card's fields     | `trelloWriteCard` `update`                     |
| Move a card between lists  | `trelloWriteCard` `move`                       |
| Archive a card             | `trelloWriteCard` `archive`                    |
| Mark a card complete       | `trelloWriteCard` `mark_done`                  |
| Comment on a card          | `trelloWriteCard` `add_comment`                |
| Add a label to a card      | `trelloWriteCard` `attach_label`               |
| Create a list              | `trelloWriteList` `create`                     |
| Add a checklist            | `trelloWriteChecklist` `create`                |
| Add a checklist item       | `trelloWriteChecklist` `add_item`              |
| Check off a checklist item | `trelloWriteChecklist` `update_item` (checked) |

## Timezones

Due dates are stored as UTC ISO 8601 strings. Before setting a due date for a
relative time ("tomorrow", "Friday 5pm"), call `trelloReadMember`
`action: "get_me"` for `prefs.timezone`, convert the time to UTC, and pass the
UTC string. When reporting a date back to the user, convert UTC to their
timezone and name the zone (e.g. "2026-12-14 14:03 (GMT+10)"). Never show a raw
UTC string as a local time.

## Ordering

When creating several cards or lists that must keep a specific order, set `pos`
to sequential integers (1, 2, 3, …) in the intended order. Otherwise use
`"top"` or `"bottom"` to place a single item.

## Workflow

1. `trelloSearch` `search_boards` "crushingviz" to confirm the board and get its ARI.
2. `trelloReadList` `list_by_board` to see the current lists.
3. `trelloReadCard` `list_by_board` to check whether a card for this task already exists.
4. If missing, `trelloWriteCard` `create` on the **Tasks** list; otherwise `update` the existing card.
5. Work, then reflect the outcome: `update`, `add_comment`, `move`, or `archive`.
