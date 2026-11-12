# Debriefing for Claude Code

Know what your competitors changed and how to answer it on your next sales call. This plugin connects Claude Code to the Debriefing MCP server and adds three skills. Every signal Debriefing reports comes with its source evidence, and the skills cite it.

## What you get

| Skill | Run it as | What it does |
| --- | --- | --- |
| Competitor brief | `/debriefing:competitor-brief Acme` | A sourced brief on one competitor: who they are, what changed, pricing that a source shows, and the risk to you. Without an account, it searches the briefs Debriefing publishes on debriefing.io. |
| What changed | `/debriefing:what-changed 7d` | Every new signal, digest and battlecard since a date, high severity first, each with its evidence. |
| Deal battlecard | `/debriefing:deal-battlecard Acme enterprise renewal` | Call prep for one deal: where you win, objections and talk tracks, and anything newer than the battlecard. |

Claude also picks a skill on its own when your question matches it, such as "What did our competitors change this week?"

## Setup

1. Install the plugin. On Claude Code 2.1.275 or later, one line does it:

   ```
   /plugin install debriefing --marketplace <owner>/<repo>
   ```

   Or add the marketplace first: `/plugin marketplace add <owner>/<repo>`, then `/plugin install debriefing@founder-ventures`.
2. Claude Code asks you to sign in to Debriefing the first time a skill reads your workspace. You can also run `/mcp`, pick `plugin:debriefing:debriefing` and choose Authenticate.

The MCP server is `https://debriefing.io/mcp` (remote HTTP, OAuth 2.1 with the scopes `read`, `write` and `spend`). Without sign-in, five tools work: `search_public_briefs`, `get_public_brief`, `search_guides`, `get_free_brief_link` and `request_free_brief`.

A Debriefing workspace starts with a 3-day free trial that takes a card, and plans carry a 14-day money-back guarantee.

## What the skills will not do without asking

You pick your competitors. The skills never add, remove or rename one unless you ask. They also tell Claude to ask you before any tool that changes your workspace or uses an allowance, such as `research_competitor`, `generate_battlecard`, `add_battlecard_note`, `create_share_link` or `request_free_brief`. Tools that take an `idempotency_key` get a new key per action and the same key on a retry, so a retry never runs a job twice.

If you already connected Debriefing as a claude.ai connector, Claude Code may show the same tools twice. Keep one connection.

## Support

- Docs: https://debriefing.io/developers?tab=mcp
- Contact: https://debriefing.io/contact
- Privacy: https://debriefing.io/privacy_policy
- Terms: https://debriefing.io/terms
