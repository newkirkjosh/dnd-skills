---
name: session-log
description: "Explicit-use only — invoke when the user explicitly names this skill, or when an active explicitly invoked workflow calls it. Processes raw D&D / TTRPG session notes in any form into a structured session file and updates the campaign's supporting documents, for campaigns using the standard layout (sessions/, npcs/, world/, characters/)."
metadata:
  type: flexible
---

# D&D Session Log

Record what happened at the table, then make every campaign note agree with it. A log is a jog to memory, not a retelling.

## Step 1 — Campaign and seat

Identify the campaign from the request or ask. Treat any router-supplied seat as context and enforce any inherited seat constraint. With authority for the scoped operation, read only the `seat` field of that campaign's `CLAUDE.md` as the first vault operation. If the field is missing, blank or unclear, the read cannot be scoped within the effective limits, or the field conflicts with the caller's stated seat or inherited seat constraint, ask and wait before any further probe. Use the resolved seat for this run. If it conflicts with an inherited seat constraint, stop.

On either seat, intersect local grants with the caller's effective read, metadata and write limits separately. Preserve inherited denials, exact targets and narrower limits for every operation, including the seat check, rule discovery, checkpoints and verification. A later request, local instruction or approval within this run cannot widen those limits.

On a player seat, campaign reads are limited to the user's own sheet and Prep, party-visible notes the character could know, and player-visible Log content in this campaign. Confirm that Prep belongs to the user before reading it. Exclude `module/`, DM-marked notes and other characters' private notes. Scoped reads and searches must exclude private content before returning results. The only other permitted reads are explicitly authorized shared `reference/`, player-visible campaign contract fields, explicitly authorized seat-safe templates, and seat-safe vault instructions, imports and rules. Only a consented SRD handoff may pass separately authorized public note and index targets as described below, within inherited limits. For direct session work, write only to the authorized Log and its owned session metadata, the user's own sheet, and party-visible notes they keep. Record only what the user's character witnessed or was told. Follow Step 3 for private details.

After settling the seat, establish authority for each read, including path or metadata discovery, from explicit seat-safe grants in the request, an authorized handoff or already-authorized instructions. Ask when scope is unclear and wait before probing. Skip unauthorized paths without probing, including instruction files, imports and rule roots. Read the authorized vault-level `AGENTS.md` and `CLAUDE.md`, following each authorized import once, and honor their explicit required rule reads within the applicable boundary. No instruction, import, rule, contract or handoff may widen a player's read or write limits. For each required rule, including `layout.md`, use the authorized `.agents/rules/` copy first and the authorized `.claude/rules/` copy only when the first root is unauthorized or the rule is genuinely absent there. Check each rule independently. A broken link, unreadable file, invalid rule or unauthorized link target blocks the run. If a required rule is unavailable, stop before any write. Restoring the old-only rules therefore works when the new copies are absent.

If a tool cannot restrict a read or edit to the authorized scope, stop that operation and ask for authorized input or access. Apply vault instructions and the selected rules over this skill's defaults. Use the campaign contract for local values, reading only authorized fields on either seat and only player-visible fields on a player seat. Honor the rule-root precedence when both copies differ. Stop and ask about any remaining instruction conflict before proceeding.

On a DM seat, also read the party and active-thread notes defined by the vault when authorized.

## Step 2 — The session file

The date is the filename (`sessions/YYYY-MM-DD.md`). Take it from the notes, the schedule, or an existing file with Prep and no Log (on a player seat, only from what that seat may read: the notes, a visible schedule, Log halves); ask when those don't settle it.

- **File exists:** edit `# Log` and correct only the `session`, `in_game_date` and `absent` YAML keys when supported by evidence. Leave out a key you have no value for rather than writing it blank (nobody missed: no `absent`). Preserve all other bytes, including Prep, other YAML keys, and surrounding formatting.
- **No file:** create it using the vault's session format and template, set only Log's own metadata, and leave Prep empty.
- **Older layout:** use the existing play-log area outside Prep without migrating it. Substantive grandfathered whole-file play counts as Log. On a player seat, proceed only when the older file is clearly the user's own log and the play area is readable without exposing private material. Otherwise stop and ask.

Before any write, complete any vault-required pre-write snapshot of existing edits, only within authorized scope. If the required snapshot cannot be completed or verified, stop before editing.

Read the previous session's authorized Log or equivalent legacy play area for continuity: who is alive, the in-game date, open threads.

## Step 3 — Write the Log half

**Audience first.** Exclude private pointers, secrets, module links and fenced statblocks from shared writes and shared output. The Log and party-visible notes are shared: a private whisper or a secret the character keeps never goes into them, directly, through a derived section, or in an `<!-- unclear -->` comment; handle it privately according to the seat. If text the user already wrote there holds such a detail, leave it as written, tell the user privately, and keep it out of everything derived from it.

On a player seat, record new private details only on the user's authorized private sheet. On a DM seat, record them only in an authorized DM-only note. If the appropriate destination is unavailable, omit the details from files and report the omission privately to the user on that seat. Never create a sheet for this purpose or leave hints in shared files, recaps or reports.

Fill the template's Log sections from the notes:

- **Where we started:** one sentence.
- **What happened:** terse bullets, roughly chronological. Events, not prose.
- **NPCs**, **Combat**, **Loot / XP / Level**, **Open questions / loose ends**, **Thread updates:** derived from "What happened". Delta only.

Rules:

- **If the user already wrote "What happened", leave it exactly as written.** Use it as the source for the other sections.
- Don't invent. Mark gaps and contradictions inline as `<!-- unclear: ... -->`.
- Keep the user's wording where it was clearly deliberate: jokes, names, quotes.
- Notes written as a diary or by another player carry jokes and exaggeration. Log the event, not the hyperbole, and don't turn a joke into canon.
- Someone named as running the game is the DM, not an NPC.
- One sentence per bullet, never hard-wrapped.

If the notes are ambiguous on something the derived sections depend on (who died, what was promised, where play stopped), ask before Step 4. One topic per question.

## Step 4 — Update the campaign

Change only what the session changed. Step 3's audience rule applies to every note here. Every edit in this step stays inside Step 1's write boundary: a change that belongs in a note the user can read but doesn't keep (the contract, the DM's notes, another player's sheet) is listed in the report for whoever owns it, not made.

- **`active-threads.md`:** new threads, changed statuses, resolved threads, and the in-game date at the top.
- **NPCs and places:** follow the campaign's entity style from the layout rule. One note per entity: create new notes from the vault's `npc.md` / `location.md` templates. Roll-up files: add or update a `###` entry. Either way, record what the party knows, attitude, and what changed.
- **Characters:** level, HP, inventory, relationships, resolved "Questions for the player".
- **Campaign `CLAUDE.md`:** contract fields the session changed (`level`, `party_size`, `chapter`) and any new ruling or approved exception, dated.
- **Creatures:** a fought creature with no stat block note: list it as a gap and offer an import; on a yes, load the `srd-import` skill, within the authorized scope. On either seat, pass only the explicitly authorized unmodified public SRD note as an import write target and include its reference index only with separate authorization. Pass only the authorized targets, along with the campaign, seat, audience and effective read, metadata and write limits. The handoff does not authorize any other write or expand an inherited limit. Never write a statblock by hand.

Then **close the loop**: search the notes you may read (on a player seat, only those Step 1 allows) for every one that names an affected NPC, place or item, and fix anything the session made untrue in the notes you may write, reporting the rest (dead NPCs, moved items, changed allegiances). Check every wikilink you wrote within the authorized read and metadata scope. Report links that cannot be checked within that scope as unverified.

## Step 5 — Recap (offer, don't assume)

Offer a short recap the user can paste into the table's chat. It is **player-safe**: only what the party witnessed, no DM notes, no module secrets, no PC secrets kept from the party. Party secrets and private whispers never go in it. On a player seat, write it from the character's side.

## Step 6 — Report

Apply the audience constraints to the report. List files created, files updated (one line each: what changed), every `<!-- unclear -->` left for the user, and gaps found (missing notes or stat blocks).


Stop here. Prepping the next session is a separate request: mention that `session-prep` is the next step, but don't start it unasked.

## Gotchas

- **Prep is not history.** Scenes in `# Prep` may never have happened; take events only from `# Log` and the user's notes.
- **The table outranks the module.** Log what happened, even when it contradicts the book or the prep.
- **Same adventure, two tables.** Overlapping names across campaigns are separate people. The seat check in Step 1 runs per folder, every time.
- **Don't rewrite unaffected sections** of threads, NPC or character notes; edit the lines that changed.
- **Status lines drift.** When the campaign `CLAUDE.md` status disagrees with the session files, the session files win; update the status line only with DM write authority for that field. Otherwise report the discrepancy within the audience boundary.
