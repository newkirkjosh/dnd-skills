---
name: character-sheet
description: "Explicit-use only — invoke when the user explicitly names this skill, or when an active explicitly invoked workflow calls it. Creates or updates the user's own D&D / TTRPG character sheet using authorized campaign conventions and supplied evidence."
---

# Character Sheet

Create or update the user's own character sheet as a standalone task. Do not create or edit another person's sheet, even on a DM seat. Do not initiate other skills or write related notes.

## Establish scope and instructions

Identify the campaign from the request or ask. Treat any router-supplied seat as context and enforce any inherited seat constraint. With authority for the scoped operation, read only the `seat` field of that campaign's `CLAUDE.md` as the first vault operation. If the field is missing, blank or unclear, the read cannot be scoped within the effective limits, or the field conflicts with the caller's stated seat or inherited seat constraint, ask and wait before any further probe. Use the resolved seat for this run. If it conflicts with an inherited seat constraint, stop. Do not edit the contract.

On either seat, intersect local grants with the caller's effective read, metadata and write limits separately. Preserve inherited denials, exact targets and narrower limits for every operation, including the seat check, rule discovery, checkpoints and verification. A later request, local instruction or approval within this run cannot widen those limits.

On a player seat, campaign reads are limited to the user's own sheet and Prep, party-visible notes the character could know, and player-visible Log content in this campaign. Confirm that Prep belongs to the user before reading it. Exclude `module/`, DM-marked notes and other characters' private notes. Scoped reads and searches must exclude private content before returning results. The only other permitted reads are explicitly authorized shared `reference/`, player-visible campaign contract fields, explicitly authorized seat-safe templates, and seat-safe vault instructions, imports and rules. This skill writes only the user's authorized own sheet. Confirm ownership and the authorized target before reading, discovering metadata for, creating or editing a sheet; if unclear, ask and wait. A request to work on another person's sheet is refused without probing it.

After settling the seat, establish authority for each read, including path or metadata discovery, from explicit seat-safe grants in the request, an authorized handoff or already-authorized instructions. Ask when scope is unclear and wait before probing. Skip unauthorized paths without probing, including instruction files, imports and rule roots. Read the authorized vault-level `AGENTS.md` and `CLAUDE.md`, following each authorized import once, and honor their explicit required rule reads within the applicable boundary. No instruction, import, rule, contract or handoff may widen a player's read or write limits. For each required rule, including `layout.md`, use the authorized `.agents/rules/` copy first and the authorized `.claude/rules/` copy only when the first root is unauthorized or the rule is genuinely absent there. Check each rule independently. A broken link, unreadable file, invalid rule or unauthorized link target blocks the run. If a required rule is unavailable, stop before any write. Restoring the old-only rules therefore works when the new copies are absent.

If a tool cannot restrict a read or edit to the authorized scope, stop that operation and ask for authorized input or access. Apply vault instructions and the selected rules over this skill's defaults. Use the campaign contract for local values, reading only authorized fields on either seat and only player-visible fields on a player seat. Honor the rule-root precedence when both copies differ. Stop and ask about any remaining instruction conflict before proceeding.

## Prepare the change

Use the authorized layout and local sheet template for a new sheet; establish authority before reading the template or checking the target. If the required template or target authority is unavailable, stop and ask. Check the authorized target for an existing file before creation; never overwrite it. For an existing sheet, read only the authorized sheet and relevant permitted evidence. Make the smallest requested changes in its existing format; preserve unknown fields, prose, formatting and all unrelated bytes. Do not migrate or normalize it. Repeat requests must not duplicate entries or otherwise change an already-correct sheet.

Use the user's supplied facts and authorized campaign evidence for each change. Ask about contradictions, missing values, choices, ownership or uncertain calculations that affect the requested result; do not guess ability scores, modifiers, hit points, level, equipment, features or other stats. Leave unresolved fields as the template specifies or unchanged, and do not present them as known. Calculate a value only when its inputs and applicable authorized rules are clear; otherwise ask. Do not infer a choice from a class or level alone.

Establish the sheet's audience from the vault-defined source; if unclear, ask for this run. Put a private character detail only in an authorized private destination. If the sheet is shared or its privacy is unknown, omit private details and private pointers; do not create another destination under this skill. Preserve any existing content, including private content already in a shared sheet, and tell the user privately without repeating it in shared output. Exclude secrets, private pointers, module links and fenced statblocks from shared writes and shared output. Apply the same audience boundary to previews and reports.

Do not fetch, reproduce or reconstruct paid-source text. Use the user's facts and authorized local templates without copying paid material into the sheet; record a concise user-provided fact where appropriate rather than reproducing protected passages. Do not invent rules text or statblocks.

## Write and report

Before any write, complete any vault-required pre-write snapshot of existing edits, only within authorized scope. If the required snapshot cannot be completed or verified, stop before editing. Verify target ownership, write permission, audience and the proposed changes before writing; if access is denied or cannot be scoped, stop without writing. Write only the authorized sheet, preserving unaffected bytes. Report the change and unresolved questions to the appropriate audience; report omissions privately without revealing them in shared output.
