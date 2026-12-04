# Rankwise plugin

Rankwise in Claude. Check whether AI answers cite your site. Read your Search Console data, research keywords, plan and write articles, publish them to your CMS, and refresh pages that lose traffic.

The plugin points at the hosted Rankwise server:

```
https://tryrankwise.com/api/mcp
```

Transport: Streamable HTTP. Sign-in: OAuth 2.1 with dynamic client registration and PKCE. You approve access in your browser, so you never paste an API key into a chat.

## Install

| Assistant | How |
| --- | --- |
| Claude Code | `/plugin marketplace add 0xrome/rankwise-plugin`, then `/plugin install rankwise@rankwise` |
| Claude (web and desktop) | Settings, Connectors, Add custom connector. Paste the server URL above, then Connect. |
| Any agent, skills only | `npx skills add 0xrome/rankwise-plugin` |
| Other clients | The server URL above. A client that cannot do OAuth can send `Authorization: Bearer rw_live_...` with a key from Rankwise settings. |

The first call that reads your workspace starts the sign-in. Free checks work at once, with no account.

## What it can do

Without an account, the server checks whether AI crawlers can read a site, scores a domain's AI visibility, scores one page for citation readiness and searches the Rankwise guides. None of these changes anything.

After sign-in, the server lists the tools your plan and your role allow:

- **Search Console:** clicks and impressions over time, the queries each page shows for, URL index status, and pages that compete for the same query.
- **Keywords and planning:** keyword ideas from a seed, volume and difficulty for your own list, competitor keyword gaps, and the Content Planner.
- **Articles:** write an article for a keyword, wait for it, edit it, publish it to your CMS, or update the live post.
- **Improvements:** published pages that lose traffic, queued for a refresh after you agree.
- **AI visibility:** tracked questions, the scorecard, citations per engine and share of voice against competitors.
- **Site settings:** the business profile, writing settings and the business knowledge Rankwise writes from.

The server also offers workflow prompts (`get_started`, `plan_content`, `write_and_publish`, `win_ai_citations`, `improve_declining_articles`, `audit_site`) and a `rankwise://connection` resource that names the workspace, the role and the toolsets of the connection.

## What it never does without asking

The skills tell the assistant to ask before any tool that changes your workspace or spends credits. Tools that spend take an `idempotency_key`, so a retry never spends twice. Nothing publishes unless you ask for that article. The server never deletes a workspace, changes billing or creates API keys. A plan change happens on a Stripe page that you open yourself. The server connects, changes or removes a publishing site only with a credential you give in the chat, and only after you agree.

## Skills

| Skill | What it does |
| --- | --- |
| `ai-visibility-audit` | Free crawler and readiness checks, then the measured scorecard and citations when you are signed in. |
| `content-plan` | Turns Search Console data, uncited questions and opportunities into the next articles. Adds them to the planner only after you agree. |
| `share-of-voice` | Explains your AI share of voice, the competitor leaderboard and the citations won and lost. |

## Plans

A Rankwise workspace starts with a 3-day trial that takes a card. Every plan has a 14-day money-back guarantee. See https://tryrankwise.com/pricing?ref=plugin.

## Network and credentials

The plugin connects only to `https://tryrankwise.com`.

- `https://tryrankwise.com/api/mcp`: the hosted MCP server.
- `https://tryrankwise.com/.well-known/oauth-authorization-server` and `https://tryrankwise.com/.well-known/oauth-protected-resource/api/mcp`: OAuth discovery metadata.
- `https://tryrankwise.com/oauth/authorize` and `https://tryrankwise.com/api/oauth/*`: OAuth 2.1 authorization code with PKCE (S256) and dynamic client registration. Your agent handles this flow.
- `https://tryrankwise.com/.well-known/mcp/server-card.json`: the MCP server card.

Credentials: a Rankwise account. The plugin stores no API key. It runs no local code, has no hooks, and asks for no file system or shell access. Each tool acts only on data the signed-in person can already see in Rankwise.

## Support

- Docs: https://tryrankwise.com/api-docs?ref=plugin#mcp
- Contact: https://tryrankwise.com/contact
- Privacy: https://tryrankwise.com/privacy
- Terms: https://tryrankwise.com/terms
