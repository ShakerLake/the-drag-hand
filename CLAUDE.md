# Claude · The Drag Hand

Read [STATUS.md](STATUS.md) first, then [AGENTS.md](AGENTS.md). Claude and Codex (Astra) share the same project, tests and release record. Chuck sets priorities and approves releases.

- Start from current main. Check open PRs and [assignments](docs/BACKLOG.md). Claim a bounded task with branch, paths and acceptance test. Coordinate shared edits before touching trail.gd or record.gd.
- Read [game design](docs/GAME_DESIGN.md), [world bible](docs/WORLD_BIBLE.md) and [architecture](docs/ARCHITECTURE.md) before changing mechanics or story. The [story document](docs/The-Drag-Hand-v02.md) includes future plans.
- Preserve the search. Tracks lead to areas. Players find cattle, then push them into the herd. Avoid flags, exact distant steer markers and helpers that solve unexplored areas. Keep camp decisions visible in later play.
- Run `bash tools/check.sh` from the repository root before and after changes. Add regression coverage. Report anything you could not test, especially real phone behavior.
- Open a focused PR. Update STATUS.md and the backlog, and include a short handoff for the other developer. Leave publishing to the designated lead.

## Suggested handoff to Astra

Please review PR #… against main. The change affects … . I ran … and observed … . Still unverified … . Save compatibility … . Current deployment remains … . Next action … .
