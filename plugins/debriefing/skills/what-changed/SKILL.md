---
name: what-changed
description: Catch up on what competitors changed in a period, seven days by default, from a Debriefing workspace. It lists the new signals, digests and battlecards since a date, ranks the moves by severity, and attaches the evidence for the ones that matter. Use it when the user asks what changed this week, what competitors did lately, or for a weekly competitor update.
argument-hint: "[since, e.g. 7d or 2026-11-01]"
---

# What changed

This skill gives a short, sourced catch-up on competitor moves since a date. It uses the Debriefing MCP server from this plugin and needs a signed-in workspace. It only reads.

## Ground rules

- Cite the evidence. Every move you report carries the source URL and date that Debriefing returns.
- Report only what Debriefing found. If nothing changed in the period, say so in one line.
- If a tool answers `isError`, tell the user the reason and the link it gives. Reading signals and digests needs an active plan, so a workspace without one gets a plan refusal: pass on its reason and link.
- Ask before any tool that changes the workspace. Pinning, saving, rating or sharing a signal (`pin_signal`, `save_signal`, `rate_signal`, `create_share_link`) all change it. `create_share_link` also takes an `idempotency_key`: a new UUID per link, the same key on a retry.
- Write in short sentences, in the active voice. Do not use em dashes.

## Steps

1. Work out the start time. Default to seven days ago. Turn it into ISO 8601, such as `2026-11-05T00:00:00Z`.
2. Call `get_workspace`.
3. Call `what_changed` with `since` set to that time. It returns the new signals, digests and battlecards.
4. Call `search_signals` with the same `since` and `severity: "high"`, so no high signal is missed.
5. For each high signal, and for up to five others that matter most, call `get_evidence` with the `signal_id`.
6. If a digest was written in the period, call `get_digest` with its id and use its summary.
7. Call `list_competitors` so you can name each competitor.

## Write the update

1. **Top line.** How many moves, across how many competitors, since when.
2. **High severity.** Each high signal: the competitor, what changed, why it matters to this workspace, and the source with its date.
3. **Other moves.** One line each, grouped by competitor.
4. **New or rewritten battlecards.** Name each one.
5. **Sources.** A numbered list of every URL you cited.

End with one suggested action per high signal, such as telling the sales team or updating a battlecard. Offer the `deal-battlecard` skill when a move affects an open deal.
