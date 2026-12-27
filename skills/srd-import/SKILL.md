---
name: srd-import
description: "Explicit-use only — invoke when the user explicitly names this skill, or when an active explicitly invoked workflow calls it. Imports one monster stat block or spell from the free D&D SRD 5.2.1 PDF into an Obsidian vault as a single linked note with the bundled extraction script: Fantasy Statblocks formatting, basename clashes, shared versus campaign placement, and entries missing from the SRD."
---

# SRD Import

Add one SRD 5.2.1 monster or spell to the vault on demand. The SRD is a two-column PDF; plain text extraction interleaves stat blocks, so use `scripts/srd_extract.py`, which reads font data to keep each entry intact. Import what a session needs, not the whole book: 330 monsters and 339 spells dumped at once bury the notes that matter in search.

## Step 1 — Check the vault first

A direct `dnd` dispatch of a clearly requested SRD import has the same task permissions as a standalone import, within all inherited limits. A `session-prep` or `session-log` offer requires a fresh affirmative instruction for the exact import. Preserve the caller's campaign and audience. Identify the campaign from the request or ask. Treat any router-supplied seat as context and enforce any inherited seat constraint. With authority for the scoped operation, read only the `seat` field of that campaign's `CLAUDE.md` as the first vault operation. If the field is missing, blank or unclear, the read cannot be scoped within the effective limits, or the field conflicts with the caller's stated seat or inherited seat constraint, ask and wait before any further probe. Use the resolved seat for this run. If it conflicts with an inherited seat constraint, stop.

On either seat, intersect local grants with the caller's effective read, metadata and write limits separately. Preserve inherited denials, exact targets and narrower limits for every operation, including the seat check, rule discovery, checkpoints and verification. A later request, local instruction or approval within this run cannot widen those limits.

On a player seat, campaign reads are limited to the user's own sheet and Prep, party-visible notes the character could know, and player-visible Log content in this campaign. Confirm that Prep belongs to the user before reading it. Exclude `module/`, DM-marked notes and other characters' private notes. Scoped reads and searches must exclude private content before returning results. The only other permitted reads are explicitly authorized shared `reference/`, player-visible campaign contract fields, and seat-safe vault instructions, imports and rules. Locate the vault root and reference destinations only through authorized paths. For an authorized clash check, pass each authorized wholly readable folder or individual wholly readable file to `--allow`. Never pass a mixed folder or a file with restricted sections.

After settling the seat, establish authority for each read, including path or metadata discovery, from explicit seat-safe grants in the request, an authorized handoff or already-authorized instructions. Ask when scope is unclear and wait before probing. Skip unauthorized paths without probing, including instruction files, imports and rule roots. Read the authorized vault-level `AGENTS.md` and `CLAUDE.md`, following each authorized import once, and honor their explicit required rule reads within the applicable boundary. No instruction, import, rule, contract or handoff may widen a player's read or write limits. For each required rule, including `layout.md`, use the authorized `.agents/rules/` copy first and the authorized `.claude/rules/` copy only when the first root is unauthorized or the rule is genuinely absent there. Check each rule independently. A broken link, unreadable file, invalid rule or unauthorized link target blocks the run. If a required rule is unavailable, stop the import and name the missing rule. Until every required rule has been read, run no extractor command, including `list` and a preview without `--out`. Restoring the old-only rules therefore works when the new copies are absent.

If a tool cannot restrict a read or edit to the authorized scope, stop that operation and ask for authorized input or access. Apply vault instructions and the selected rules over this skill's defaults. Use the campaign contract for local values, reading only authorized fields on either seat and only player-visible fields on a player seat. Honor the rule-root precedence when both copies differ. Stop and ask about any remaining instruction conflict before proceeding.

`--allow` only governs what clashes the script may name. When a restricted seat writes with `--out`, use both `--allow` and `--allow-write`. A stdout-only preview needs neither. Make the write folder no broader than the authorized destination and verify the exact output note is authorized before invoking the script. For a handoff, intersect the vault's permissions with all inherited limits. Use the layout for destinations and the index.

For an import offered by `session-prep` or `session-log`, on either seat write only the explicitly authorized unmodified public SRD note and, if separately authorized, its reference index. Consent to run the import does not grant either write. A standalone import or direct `dnd` dispatch also requires explicit authorization for each destination it touches. In either of those two modes, a player may write a campaign variant or a note built from user-supplied numbers only in an explicitly authorized location for their own notes, within the effective limits. A player seat never renames or relinks a campaign note. If the required note destination is unavailable, stop and report the gap within the audience boundary.

The extractor's `--vault` clash check enumerates Markdown filenames across the vault, even with `--allow`. The extractor runs the `--vault` clash check only for `monster` or `spell` with `--out`. Without `--out`, it prints the note and returns. Before invoking it, require explicit authorization for the full metadata traversal, including restricted paths that would be enumerated, and for using and disclosing its results. Check both the seat's grants and any caller boundaries. If authorization is missing or unclear, do not run the scan or bypass the clash check to write. Ask when clarification could settle it. Otherwise report that the check is blocked. With the required rules read, `list` and a preview that omit both `--out` and `--vault` do no vault filename scan, so they need no traversal grant. A PDF stored inside the vault still needs its own read grant. Never open a restricted match.

Before any vault write, complete any vault-required pre-write snapshot of existing edits, only within authorized scope. If the required snapshot cannot be completed or verified, stop before editing.

Search the readable notes for one with the entry's name before importing. If the shared note already exists, link to it and stop.

## Step 2 — Get the PDF

Keep one cached copy. On every run the script verifies it and parses a private snapshot, keeping no parsed pages.

```bash
mkdir -p ~/.cache/srd
[ -f ~/.cache/srd/SRD_CC_v5.2.1.pdf ] || curl -sSL -o ~/.cache/srd/SRD_CC_v5.2.1.pdf \
  https://media.dndbeyond.com/compendium-images/srd/5.2/SRD_CC_v5.2.1.pdf
```

The script needs Python 3.9+ and poppler's `pdftohtml` on `PATH`. It refuses any PDF other than the official SRD 5.2.1 file, so nothing else is attributed to the SRD.

## Step 3 — Extract

```bash
S="<this skill's folder>/scripts/srd_extract.py"
PDF=~/.cache/srd/SRD_CC_v5.2.1.pdf

python3 "$S" --pdf "$PDF" list monsters goblin        # find the exact SRD name
python3 "$S" --pdf "$PDF" monster "Goblin Warrior"    # preview on stdout
VAULT="/path/to/vault"

# Unrestricted DM seat only, after Step 1 authorizes vault-wide filename traversal and writes
python3 "$S" --pdf "$PDF" monster "Goblin Warrior" --out "$VAULT/reference/bestiary" --vault "$VAULT"
python3 "$S" --pdf "$PDF" spell "Fireball" --out "$VAULT/reference/spells" --vault "$VAULT"

# Player seat, only after Step 1 authorizes the full filename traversal and exact destination.
# These folders and files are examples. Substitute the authorized paths for this run.
python3 "$S" --pdf "$PDF" monster "Goblin Warrior" --out "$VAULT/reference/bestiary" --vault "$VAULT" \
  --allow "$VAULT/reference" --allow "$VAULT/campaigns/example/party.md" --allow-write "$VAULT/reference"
```

- 2024 names differ from 2014: "Thug" is **Tough**, "Veteran" is **Warrior Veteran**, "Goblin" is **Goblin Warrior**. Use `list` with a fragment when a name is not found.
- `--out` writes `<Name>.md` and refuses to overwrite. `--vault` makes the script exit 3 when any note in the vault already has that basename.
- Monsters come out as a `statblock` code block in Fantasy Statblocks YAML, tagged `[bestiary, srd]`. Initiative and Gear are written as the first traits. Spells come out as a note with `level`, `school`, `classes`, `ritual`, `concentration` in frontmatter, tagged `[spell, srd]`.

## Step 4 — Resolve a basename clash

Wikilinks resolve by filename, so two notes may never share a basename. On exit 3, read the clashing note if it is inside the read boundary. If the script counts a clash outside the read boundary, stop. Report only what the metadata grant and output audience allow. Otherwise:

- **Same SRD entry already imported:** do nothing; link to the existing note.
- **A glossary or other reference note with the same name** (`Darkness`, `Darkvision` are both a rule and a spell): re-run with `--suffix " (Spell)"` so the new note is `Darkness (Spell).md`.
- **A campaign note with the plain name:** the campaign note is the one out of place. Tell the user. For a standalone import or direct `dnd` dispatch, a DM may rename it to `<Name> (<Campaign>).md` and repoint its links only with the user’s go-ahead and within the effective read and write boundaries.

## Step 5 — Keep shared and campaign content apart

The note the script writes is the unmodified SRD entry and belongs in the shared reference folder. Never add campaign prep or edited numbers to it.

For a standalone import or direct `dnd` dispatch, when a campaign changes a creature (different HP, an extra trait, a named NPC built on it) or needs prep notes beside the stat block, create a second note only in the destination allowed by Step 1. For a DM with access to the campaign bestiary, name it `<Monster> (<Campaign>).md` containing:

1. the line `*Campaign version. SRD base: [[<Monster>]].*`
2. a callout: where it appears, scaling for the party size, what is dangerous
3. a full copy of the stat block with the edits applied, and the edits named in `source:`
4. the SRD attribution notice from the base note, unchanged, since the copy still carries SRD text

Update links to the campaign version only in authorized campaign notes and only when the seat may relink them: `[[Troll (Homebrew)|Troll]]`. Inside a markdown table, escape the pipe: `[[Troll (Homebrew)\|Troll]]`.

## Step 6 — Review what was written

Verify the new note within the effective read limits. Report any verification those limits prevent.

- **Warnings on stderr.** `contains a table` means compare that table with the PDF page named in the warning; multi-line cells and prose tables can come out with merged or split cells. `prints a '<X>' stat block with this spell` means the summoned creature's block was left out and any spell text printed after it is missing: extract that text from the PDF page by hand.
- **Hyphens.** Line-end hyphenation is rejoined against the SRD's own vocabulary. Skim for a wrongly joined or split compound.
- **Numbers.** Spot-check AC, HP, the six scores and one attack line against the PDF for anything that will be used at the table.
- **Links.** Add the note to the vault's reference index only when Step 1 authorizes that index edit. Check wikilinks only within the authorized read and metadata scope and report the remaining links as unverified.

## When the entry is not in the SRD

The script says so and exits 1. Many 2025 Monster Manual creatures (kenku, duergar, mind flayer, intellect devourer) and some 2024 spells are not in the SRD. Stop there: tell the user it isn't SRD content, and don't write a note from memory or fetch one from another source. If the user gives you the numbers from their own book, write it only where Step 1 permits user-supplied notes, under its plain name, with `source:` naming what they gave you.

## Gotchas

- **Never parse the PDF with plain `pdftotext`.** Stat blocks continue across columns and pages; the text comes out interleaved with the neighbouring monster and looks plausible. Use the script.
- **The script's text uses typographic apostrophes** (`can’t`, `Thieves’ Cant`). Hand-typed notes usually use straight ones, so a text search for `can't` will miss SRD notes.
- **Stat block text is plain inside YAML.** `desc:` values are double-quoted strings; when editing a campaign copy by hand, keep the quotes or a colon in the text breaks the block.
- **`size:` can read "Medium or Small".** That is the SRD's wording for most humanoid NPCs, not an extraction fault.
- **A `(Rules)`, `(Spell)` or `(<Campaign>)` suffix changes the link target, not the display.** Link as `[[Darkness (Spell)|Darkness]]`.
- **Two stat blocks can be legitimately similar** (Troll and Troll Limb, a dragon's four ages). Confirm the `name:` line is the one asked for.

## Report

State the file written and its path, the suffix used and why (if any), each warning and how it was resolved, and anything left for the user to verify.
