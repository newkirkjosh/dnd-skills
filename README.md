# D&D skills

Agent skills for running and playing D&D / TTRPG campaigns kept as an Obsidian vault.

## Install

```bash
npx skills add newkirkjosh/dnd-skills -g
```

Add `-s <skill>` to install only some skills.

To edit the skills, clone the repository and run `scripts/install.sh` from the main checkout instead. It links the skills rather than copying them, so every session loads whatever the main checkout has checked out (keep it on `main`): make changes in a worktree, and after they merge, update the main checkout (`git pull`) and re-run the installer there. If you installed with `npx skills` first, remove those copies with `npx skills remove -g <skill>` before running the installer; it refuses to replace an existing skill.

## Skills

| Skill | What it does |
|---|---|
| `dnd` | Routes one explicit request to an installed skill below. It never opens the vault or starts a second task automatically. |
| `campaign-setup` | Previews a new campaign or missing files under an existing vault layout. Creates only approved entries and preserves existing files. |
| `character-sheet` | Creates or updates your own character sheet from supplied facts and authorized campaign records. |
| `session-log` | Turns raw session notes into the Log half of the session file and updates threads, NPCs, places and characters. |
| `session-prep` | Fills the Prep half of the next session file from the last log, threads, the party and, for a DM, the module. |
| `srd-import` | Imports one SRD 5.2.1 monster or spell as a linked vault note. |

## Vault requirements

Invoke a writer by name or ask `dnd` to route the request. For a new campaign, tell `campaign-setup` whether you are the DM or a player before it checks any paths. For an existing campaign, the writer reads the `seat` field in the campaign's `CLAUDE.md` first and asks if the seat is unclear. Specify which instruction files and rule directories the seat may read.

The writers require `layout.md`. They look up each required rule separately in authorized directories, preferring `.agents/rules/` over `.claude/rules/`. A missing rule can fall back to the older location. A broken or unreadable rule stops the operation. If neither authorized location supplies a required rule, the skill stops before writing.

See the [fictional evaluation protocol](evals/README.md) for the distinction between offline checks and instrumented agent runs.
