---
name: campaign-setup
description: "Explicit-use only — invoke when the user explicitly names this skill, or when an active explicitly invoked workflow calls it. Plans and creates a minimal D&D / TTRPG campaign scaffold under an existing vault layout, with seat-specific access and explicit approval for writes."
---

# Campaign Setup

## Settle the seat before discovery

Determine whether the request is for a new or existing campaign from the user. Ask if unclear. Treat a router-supplied seat as context and enforce any inherited seat constraint. For a new campaign, confirm the user's explicit DM or player seat before any filesystem probe, even to check whether the proposed path exists. Explicit user confirmation passed through the router is sufficient. For an existing campaign, with authority for the scoped operation, read only the `seat` field of the identified campaign's `CLAUDE.md` as the first vault operation. If the field is missing, blank or unclear, or the read cannot be scoped within the effective limits, ask and wait before any further probe. In either mode, if the proposed or verified seat conflicts with the caller's stated seat or inherited seat constraint, ask and wait before any further probe. Use the resolved seat for this run. If it conflicts with an inherited seat constraint, stop.

On either seat, intersect local grants with the caller's effective read, metadata and write limits separately. Preserve inherited denials, exact targets and narrower limits for every operation, including the seat check, rule discovery, checkpoints and verification. A later request, local instruction or approval within this run cannot widen those limits.

Establish explicit seat-safe grants for each read and metadata probe, including instruction files, rule roots, templates, target paths and their ancestors. Grants may come from the request, an authorized handoff or already-authorized instructions. Ask before probing if scope is unclear. Skip unauthorized paths entirely.

On a player seat, limit reads to the user's own sheet and Prep, party-visible notes the character could know, player-visible Log content, player-visible contract fields, explicitly authorized shared references, explicitly authorized seat-safe templates, and seat-safe vault instructions, imports and rules. Confirm ownership before reading Prep. Exclude module material, DM-marked notes and other characters' private notes, including from metadata probes and search results. Limit writes to new artifacts the player is explicitly authorized to keep, including a personal scaffold or specifically authorized party-visible notes. Never create a DM area or another character's sheet on a player seat. Create a player-visible contract only where the vault authorizes the player to own that contract and the user explicitly grants that exact destination. DM seat also requires explicit scope and write approval.

## Resolve the layout and audience

Read the authorized vault-level `AGENTS.md` and `CLAUDE.md`, following authorized imports once. Apply the existing `layout.md` and every additional explicitly required rule. Resolve each rule independently using the authorized `.agents/rules/` copy first. Use the authorized `.claude/rules/` copy only if the first root is unauthorized or its copy is genuinely absent. A broken link, unreadable or invalid rule, or unauthorized link target blocks the run. If any required rule is unavailable, stop before writes. Old-only rules work when the new copies are absent.

Use the existing campaign contract for local values, reading only authorized fields on either seat and only player-visible fields on a player seat. Follow authorized vault rules and templates. Ask about remaining instruction conflicts before proceeding. Neither local instructions nor approval can widen player boundaries. If the tool cannot enforce a scoped operation, stop that operation and request authorized input or access.

Confirm the audience of each proposed artifact before preview. Use the vault-defined source alone for DM session-file visibility. If it gives no clear answer, ask once and wait. Use the answer for this run and persist it only with permission in a vault-defined destination authorized for this seat. Keep shared notes, previews and reports free of private pointers, secrets, module links and fenced statblocks.

## Preview and approve

Propose only the minimum scaffold justified by the request, the existing layout and any applicable contract. Use user-supplied or authorized local values. Ask about unresolved values that affect the scaffold. Include the confirmed seat in any new campaign contract when it is created. Leave campaign-specific content and optional structures for later requests. Do not invent a fallback layout, create or modify vault rules, capture or import paid material, or invoke another skill. Session zero is a setup session. Leave Prep and Log content and their owned metadata to the corresponding skills on a separate request.

Check only authorized exact planned paths and necessary authorized ancestors for collisions. In new-campaign mode, treat an occupied destination as a collision unless you can independently verify it is the same previously approved scaffold. Use the prior approved plan and check only its planned entries. Verify directories are directories of the required type, and verify existing files are of the required type and match the approved bytes exactly, using authorized reads. Do not follow unsafe links, enumerate a directory without authorization, or inspect unrelated entries. Stop if the prior approval, the destination, or any existing planned entry cannot be verified within scope. Never silently switch to existing-campaign mode.

In existing-campaign mode, leave the contract and every existing file intact. Reuse authorized directories that the layout calls for. An existing file with different or unknown contents, wrong file type, unsafe link, or unverified target blocks the plan. Compare bytes only when authorized to read the file. In either mode, if all planned entries exist and match, report completion without writing. For a verified partial scaffold, preserve the matching entries and obtain fresh approval for a plan containing only the missing entries.

Preview the exact directories and files to create, their intended contents or fields, audiences, and any existing directories or matching entries to reuse. Identify any required checkpoint. Ask for explicit approval of this exact write plan and wait. Changed paths, contents, audience or authorization require a revised preview and approval. Declining or withholding approval leaves the filesystem untouched.

## Create and verify

Before writing, complete and verify any vault-required pre-write checkpoint of existing edits within authorized scope. Stop if the checkpoint fails or lacks authorization. Recheck the approved destinations and ancestors. Use create-only operations that fail if a target appears and prevent redirection outside the approved paths. Stop if the tool cannot enforce those guarantees. On a collision or partial failure, stop, preserve existing and completed entries, and report the approved paths completed and still pending. Require a fresh preview and approval for any remaining writes. Verify only within the authorized scope and report the result for the confirmed audience.
