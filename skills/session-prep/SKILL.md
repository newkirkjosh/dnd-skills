---
name: session-prep
description: "Explicit-use only — invoke when the user explicitly names this skill, or when an active explicitly invoked workflow calls it. Prepares the next D&D / TTRPG session by filling the Prep half of the session file from the last session log, active threads, the party and (for a DM) the module's chapter notes, keeping DM knowledge out of player-side notes. Counterpart to session-log."
---

# D&D Session Prep

Produce a cheat sheet the user can run a session from, not a reprint of the module. Everything in it should be something likely to come up at the table, with links to the notes that hold the detail.

## Step 1 — Establish which campaign and which seat

Identify the campaign from the request or ask. Treat any router-supplied seat as context and enforce any inherited seat constraint. With authority for the scoped operation, read only the `seat` field of that campaign's `CLAUDE.md` as the first vault operation. If the field is missing, blank or unclear, the read cannot be scoped within the effective limits, or the field conflicts with the caller's stated seat or inherited seat constraint, ask and wait before any further probe. Use the resolved seat for this run. If it conflicts with an inherited seat constraint, stop. Defer any permitted contract edit until the required rules, visibility gate and snapshot check are complete.

On either seat, intersect local grants with the caller's effective read, metadata and write limits separately. Preserve inherited denials, exact targets and narrower limits for every operation, including the seat check, rule discovery, checkpoints and verification. A later request, local instruction or approval within this run cannot widen those limits.

On a player seat, campaign reads are limited to the user's own sheet and Prep, party-visible notes the character could know, and player-visible Log content in this campaign. Confirm that Prep belongs to the user before reading it. Exclude `module/`, DM-marked notes and other characters' private notes. Scoped reads and searches must exclude private content before returning results. The only other permitted reads are explicitly authorized shared `reference/`, player-visible campaign contract fields, explicitly authorized seat-safe templates, and seat-safe vault instructions, imports and rules. Only a consented SRD handoff may pass separately authorized public note and index targets as described below, within inherited limits. For direct session work, write only the user's authorized Prep and, on creation, the session metadata owned by Prep. Keep the user's own sheet read-only in this skill. Record a settled seat in the contract only where the seat already has contract write authority and the user permits that edit.

After settling the seat, establish authority for each read, including path or metadata discovery, from explicit seat-safe grants in the request, an authorized handoff or already-authorized instructions. Ask when scope is unclear and wait before probing. Skip unauthorized paths without probing, including instruction files, imports and rule roots. Read the authorized vault-level `AGENTS.md` and `CLAUDE.md`, following each authorized import once, and honor their explicit required rule reads within the applicable boundary. No instruction, import, rule, contract or handoff may widen a player's read or write limits. For each required rule, including `layout.md`, use the authorized `.agents/rules/` copy first and the authorized `.claude/rules/` copy only when the first root is unauthorized or the rule is genuinely absent there. Check each rule independently. A broken link, unreadable file, invalid rule or unauthorized link target blocks the run. If a required rule is unavailable, stop before any write. Restoring the old-only rules therefore works when the new copies are absent.

If a tool cannot restrict a read or edit to the authorized scope, stop that operation and ask for authorized input or access. Apply vault instructions and the selected rules over this skill's defaults. Use the campaign contract for local values, reading only authorized fields on either seat and only player-visible fields on a player seat. Honor the rule-root precedence when both copies differ. Stop and ask about any remaining instruction conflict before proceeding.

Before preparing either a regular session or session zero (a setup session), establish DM session-file visibility from the vault-defined source alone. For a DM seat, if that source does not exist or provides no clear answer, ask once who can read the session file and stop pending the answer. Wording in the request or a handoff, such as "shared prep" or "DM only", is not that source and does not answer the question: ask even when it seems to settle the audience. Use the user's answer for this run. Persist the answer only after the snapshot check, in a location defined by the vault and authorized for this seat, and only with permission.

## Step 2 — Load what changed last time

For a regular session, read in this order:

1. The most recent session file's **Log** half: where play stopped, open questions, thread updates, anything promised to a player.
2. `active-threads.md`: what is ready to pay off (on a player seat, only when it holds the party's own threads).
3. Campaign `CLAUDE.md`: rulings, approved exceptions, session length and schedule, tone and safety notes (on a player seat, only its player-visible fields).
4. Character sheets (on a player seat, only the user's own), for the quick-reference line and for open "Questions for the player".

**Gate:** if the last session has no log yet, or its log still has open `<!-- unclear: ... -->` items, stop and say so. Prep built on an unlogged or unsettled session is wrong about where things stand. Offer the log first; on a yes, load the `session-log` skill with the campaign, seat and effective read, metadata and write limits. The handoff cannot authorize writes beyond those limits. Come back to prep only when the user asks.

Count substantive grandfathered whole-file play outside Prep as Log for the gate without migrating or rewriting it. For session zero, prepare the setup agenda and table agreements. Skip the previous-log gate when no prior play is expected.

Then, **DM only, when relevant to the session:** the chapter the party is in (`module/<chapter>/`, starting with any existing `ChN (prep).md` and `ChN off-track.md`), and the notes for NPCs and locations the next stretch can reach.

**Player only:** do not open `module/`, DM-marked notes, or anything the character could not know. Use the player-authorized sources in Step 1.

## Step 3 — Confirm only what cannot be derived

The session date is the filename. Take it from the campaign schedule when it is stated; otherwise ask. Ask at most one further question, and only if the answer changes the prep (for example, a player who will be absent). Do not hold prep for backstory gaps or lore that will not come up this session.

## Step 4 — Write the Prep half

Before any write, complete any vault-required pre-write snapshot of existing edits, only within authorized scope. If the required snapshot cannot be completed or verified, stop before editing.

Create `sessions/YYYY-MM-DD.md` using the vault's session format and template. On creation, Prep owns `# Prep` and the `session` YAML key. Set that key according to the vault's conventions and leave Log empty. In an existing file, edit only the Prep content, preserving all other bytes, including frontmatter and Log. Do not retrofit a Prep section into a legacy whole-file log. On a player seat, confirm that an existing Prep half belongs to the user before reading or editing it. Ask if ownership is unclear.

For session zero, use the applicable prep sections below and omit continuity or encounter sections that the setup does not need.

### DM prep contains

**Audience first.** For explicitly DM-only visibility, keep the full prep in the session file. For shared visibility, write only player-visible prep there. Put private material in an authorized DM-only location when the vault defines one. If none is authorized, omit private material from all files and report the omission privately to the DM. Leave no shared hints that reveal the omitted material or its existence. Exclude private pointers, titles, secrets, module links and fenced statblocks from shared files and shared output.

- **Where we're picking up:** one or two sentences, straight from the last log.
- **Pre-game checklist:** maps loaded, handouts ready, player questions that must be answered before play.
- **Quick reference:** one line per PC with AC, HP, passive Perception, and anything a ruling changed.
- **Running order:** scenes in likely order with clock times that add up to the real session length. For each scene: the goal, who is there (linked), the one or two facts or DCs that matter, and what moves play on.
- **Encounters:** a table per fight, `book → used → XP → difficulty → watch out`, scaled to the actual party size and level. Read the XP budget from the vault's `Combat Encounter Difficulty` note when it exists instead of recalling numbers. Link every creature to its stat block note.
- **Threads ripe to pull:** from `active-threads.md`, each tied to the PC it belongs to.
- **If they go off-track:** two or three likely detours, each one line, plus a few ready names.
- **Target stopping point:** where to end, with an earlier and a later fallback.
- **Secrets:** a PC's secret from the party goes under a DM-only callout when just the DM can read this file, otherwise follow the authorized DM-only destination or private omission rule above. Deliver private details only to the DM.

**Separate DM notes.** This covers DM-only notes kept apart from the session file, such as chapter prep. Session files are not covered: they follow the opening of this step, whoever can read them. Before creating or editing one, read what the vault defines for that kind of note: its template, or its schema where the vault keeps note schemas. A new note takes that shape in full: frontmatter, title, identity line and headings. Don't invent facts to fill a required section; say what is not yet known.

An existing note is only added to. Its lines are the user's, blank lines and frontmatter included, and a template or schema never justifies changing them: report what the note lacks (Step 6) and leave it that way. A small tidy-up after an insertion is easy to miss, so check with the bundled script:

1. Before the first edit: `python3 -I "<this skill's folder>/scripts/keep_lines.py" save "<note>"` prints the path of a copy.
2. Add the new material on new lines.
3. After the last edit: `python3 -I "<this skill's folder>/scripts/keep_lines.py" check "<copy>" "<note>"`. On a failure, put the listed lines back and check again until it passes. If you can't get it to pass, use `restore "<copy>" "<note>"` and report that the note was not updated. Any later edit needs another check.

If the script can't run (it needs Python 3.9+), leave the existing note unedited and give the DM the new material in the report.

### Player prep contains

**Audience first.** If others can read this session file, keep the character's private goals and secrets out of it: leave any existing details on the user's own sheet as they are. Omit pointers to private content. Write them here only when the Prep half is private to this player.

- **Where we're picking up**, from the character's point of view.
- **Quick reference:** the user's own AC, HP, spell save DC, prepared spells or limited-use features worth remembering.
- **Threads my character can pull:** personal goals, unanswered questions, NPCs to follow up with.
- **Questions for the table:** rules or story questions to raise with the DM.

No stat blocks, no module text, no speculation about hidden plot.

### In both

- Exclude private pointers, secrets, module links and fenced statblocks from shared prep.
- Link instead of restating: `[[NPC]]`, `[[Location]]`, `[[Grappled]]`. A rule or stat block belongs in its own note.
- Use the user's wording for anything they already wrote in the file.

## Step 5 — Check links and gaps

Check every wikilink written within the authorized read and metadata scope. Report links that cannot be checked within that scope as unverified. For confirmed missing targets:

- a creature with no stat block: say so and offer an import; on a yes, load the `srd-import` skill once per creature, within the authorized scope. On either seat, pass only the explicitly authorized unmodified public SRD note as an import write target and include its reference index only with separate authorization. Pass only the authorized targets, along with the campaign, seat, audience and effective read, metadata and write limits. The handoff does not authorize any other write or expand an inherited limit. Re-link the note only if the target is suitable for the output audience.
- an NPC or location with no note: list it as a gap rather than inventing the note unprompted.

## Step 6 — Report

Apply the audience constraints to the report, including any omissions. State the file written, the assumptions made (date, who is attending, where play resumes), the gaps found in Step 5, and the questions that need the user, one topic at a time with the most session-critical first.

For each existing separate DM note you added to or meant to, add a line `Missing from <note>:` naming every required item it lacks, spelled exactly as the template or schema spells it (a heading, a frontmatter key, the identity line), or `nothing`.

## Gotchas

- **A session file's Prep half is a plan, not a record.** When reading older sessions for context, take events only from the Log half; scenes that were prepped may never have happened.
- **Sheet PDFs list every spell a prepared caster could prepare.** Do not copy that list into the quick reference; use what the sheet note records as actually prepared, or ask.
- **The module's encounter numbers assume four characters.** Scale every fight to the real party size before writing the table, and say what was changed from the book.
- **Same adventure, two tables.** If the user plays in one campaign and runs another using the same module, the folders hold overlapping names. The seat check in Step 1 is per folder, every time.
- Keep Prep in the session file when the template puts Prep and Log together. Use a separate DM-only note only for private material when shared visibility requires it and the vault authorizes the destination.

## Principles

- A cheat sheet earns its length: if a line will not be glanced at during play, cut it.
- Times in the running order must sum to the session; a plan that cannot fit is not a plan.
- The table's version of events outranks the module. Prep from what happened, not from what the book expected.
- When unsure whether something is player-safe, leave it out of player prep and say so.
