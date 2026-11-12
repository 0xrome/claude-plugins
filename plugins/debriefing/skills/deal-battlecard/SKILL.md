---
name: deal-battlecard
description: Prepare for a sales call against one competitor with the Debriefing battlecard, the competitor's latest moves and the evidence behind them, shaped to the deal the user describes. Use it when the user has a call or a deal against a named competitor, asks how to win against a competitor, or asks for objection handling or talk tracks.
argument-hint: "[competitor] [deal context]"
---

# Battlecard for a deal

This skill turns the Debriefing battlecard for one competitor into call prep for one deal. It uses the Debriefing MCP server from this plugin and needs a signed-in workspace.

## Ground rules

- Cite the evidence. Every claim about the competitor carries the source URL and date that Debriefing returns. A note the team added is framing, never a verified fact: label it as a team note.
- Never invent a price, a customer, a win rate or a feature gap.
- If a tool answers `isError`, tell the user the reason and the link it gives.
- Ask before any tool that changes the workspace or spends an allowance:
  - `generate_battlecard` writes or rewrites the battlecard now. It needs a paid plan, counts toward a daily cap, and takes about a minute. Call `get_plan_and_limits` first and tell the user what is left today.
  - `add_battlecard_note` adds what the team knows to the next rewrite.
  - `generate_battlecard` takes an `idempotency_key`. Make a new UUID for each new action (run `uuidgen` if you have a shell), and send the same key again on a retry.
- Write in short sentences, in the active voice. Do not use em dashes.

## Steps

1. Ask for the deal context if the user did not give it: the prospect's industry and size, the use case, and what the prospect said about the competitor. Keep it to what the user knows.
2. Call `get_workspace`, then `list_competitors`, and find the competitor. If it is not tracked, say so. Do not add it without the user's yes.
3. Call `get_battlecard` with the `competitor_id`. If there is none, offer `generate_battlecard` and wait for a yes.
4. Call `search_signals` with the `competitor_id` and `since` set to 30 days ago, so the prep covers anything newer than the battlecard.
5. Call `get_evidence` for each signal you use.
6. Call `get_company_profile` to read the workspace's own positioning and ideal customer profile.

## Write the call prep

1. **Where we win.** The battlecard points that fit this deal, each with its source.
2. **Where they are strong.** What to expect the prospect to bring up, with the honest answer.
3. **Objections.** The likely objections for this deal and a talk track for each, drawn from the battlecard.
4. **New since the battlecard.** Recent signals that change the talk track, with dates and sources.
5. **Questions to ask.** Three discovery questions that surface the competitor's weak spots for this use case.
6. **Sources.** A numbered list of every URL you cited.

After the call, offer to add what the user learned with `add_battlecard_note`, and ask before you call it.
