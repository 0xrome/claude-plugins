# Rankwise for Claude Code

Find out whether ChatGPT, Perplexity, Claude and Google AI cite your site, and what to publish so they do. This plugin connects Claude Code to the Rankwise MCP server and adds three skills that use it.

## What you get

| Skill | Run it as | What it does |
| --- | --- | --- |
| AI visibility audit | `/rankwise:ai-visibility-audit example.com` | Checks AI crawler access, scores on-page readiness and checks key pages for citation readiness. Needs no account. With a workspace, it adds the measured scorecard and the questions AI engines do not cite you for. |
| Content plan | `/rankwise:content-plan` | Reads Search Console, content opportunities, uncited questions and the Content Planner, then proposes the next articles. It adds them to the planner only after you agree. |
| Share of voice | `/rankwise:share-of-voice` | Explains your AI share of voice, the competitor leaderboard, per-engine citations, and the citations won and lost in the last 30 days. |

Claude also picks a skill on its own when your question matches it, such as "Can AI crawlers read my site?"

## Setup

1. Install the plugin. On Claude Code 2.1.275 or later, one line does it:

   ```
   /plugin install rankwise --marketplace 0xrome/claude-plugins
   ```

   Or add the marketplace first: `/plugin marketplace add 0xrome/claude-plugins`, then `/plugin install rankwise@founder-ventures`.
2. Ask a question. The free checks work at once.
3. For workspace data, Claude Code asks you to sign in to Rankwise the first time a skill reads your workspace. You can also run `/mcp`, pick `plugin:rankwise:rankwise` and choose Authenticate.

The MCP server is `https://tryrankwise.com/api/mcp` (remote HTTP, OAuth 2.1). Without sign-in, six tools work: `check_ai_crawler_access`, `score_ai_visibility`, `check_citation_readiness`, `get_free_ai_audit_link`, `search_rankwise_content` and `list_rankwise_sitemaps`. After sign-in, the server lists only the toolsets your plan and role allow.

A Rankwise workspace starts with a 3-day free trial that takes a card, and every plan has a 14-day money-back guarantee.

## What the skills will not do without asking

The skills tell Claude to ask you before any tool that changes your workspace or spends credits or a plan allowance, such as `add_keywords`, `approve_brief`, `generate_article`, `run_citation_check` or `refresh_share_of_voice`. Tools that spend take an `idempotency_key`, so a retry never spends twice. No skill publishes an article. Publishing is one explicit `publish_article` call that you ask for.

If you already connected Rankwise as a claude.ai connector, Claude Code may show the same tools twice. Keep one connection.

## Support

- Docs: https://tryrankwise.com/api-docs
- Contact: https://tryrankwise.com/contact
- Privacy: https://tryrankwise.com/privacy
- Terms: https://tryrankwise.com/terms

## OpenAI (Codex) build

`.codex-plugin/` holds the manifest for the OpenAI plugin portal, with the same skills and icons. Its `mcp.json` takes no `type`, so it lives there and the build puts it at the ZIP root. Build the ZIP from the Rankwise app repo with `npm run openai:package` (it reads this folder from `RANKWISE_PLUGIN_DIR`, or from `../fv-claude-plugins` next to the app).
