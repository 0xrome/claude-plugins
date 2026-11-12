---
name: competitor-brief
description: Write a sourced brief on one competitor from Debriefing. With a workspace, it reads the competitor dossier, its recent signals and the evidence behind them. Without one, it searches the competitive briefs Debriefing publishes on debriefing.io. Use it when the user asks what a competitor does, how it prices, what it launched, or how big a threat it is.
argument-hint: "[competitor name or domain]"
---

# Competitor brief

This skill writes a short brief on one competitor, and every claim in it cites a source. It uses the Debriefing MCP server from this plugin.

## Ground rules

- Cite the evidence. Every claim about the competitor carries the source URL and date that Debriefing returns. If Debriefing has no source for a claim, leave the claim out.
- Never invent a price, a customer, a funding round or a metric.
- If a tool answers `isError`, tell the user the reason and the link it gives.
- The user picks the competitors. Never add, remove or rename a competitor unless the user asks for that change by name. Then ask once more before you call `add_competitor`, `remove_competitor` or `rename_competitor`.
- Ask before any tool that changes the workspace or spends an allowance. In this skill that means `research_competitor`, `request_free_brief` and `add_signal_note`. A tool that takes an `idempotency_key` gets a new UUID for each new action (run `uuidgen` if you have a shell), and the same key again on a retry.
- Write in short sentences, in the active voice. Do not use em dashes.

## With a workspace (signed in)

The first workspace tool call starts sign-in.

1. Call `get_workspace`. Note the user's role and the plan.
2. Call `list_competitors` and find the competitor the user named. If it is not on the list, say so and ask whether they want to add it. Do not add it without a yes.
3. Call `get_competitor` with its `competitor_id`. Keep the company facts, the risk and opportunity it poses, and the reads on positioning, product, pricing and funding.
4. Call `search_signals` with the `competitor_id` and `limit: 10`. Keep the newest and the high-severity signals.
5. For the three signals that matter most, call `get_evidence` with the `signal_id` and keep each excerpt's URL and date.
6. If the dossier shows no finished research, tell the user. `research_competitor` starts it and uses one update from the weekly research allowance. Call `get_plan_and_limits` first, then ask before you call it.

## Without a workspace

1. Call `search_public_briefs` with `company` set to the competitor's name or domain.
2. If there is a match, call `get_public_brief` and use its findings and numbered sources.
3. If there is no match, say so. Offer `get_free_brief_link`, which returns the debriefing.io page where the person requests a free brief about their own company and competitors. `request_free_brief` sends a request for them and emails the brief to them. Call it only after the person agrees, with `person_consented: true`, their work email and their company website.

## Write the brief

1. **Who they are.** One or two lines: what they sell and to whom.
2. **What changed.** The recent signals, newest first, each with its date and source.
3. **Pricing and packaging.** Only what a source shows, with its date.
4. **Risk to us.** The risk and opportunity Debriefing recorded for this workspace.
5. **Sources.** A numbered list of every URL you cited.

If the user prepares a sales call, offer the `deal-battlecard` skill next.
