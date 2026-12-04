# Founder Ventures plugins for Claude Code

A Claude Code plugin marketplace with two plugins:

| Plugin | What it does | MCP server |
| --- | --- | --- |
| [`rankwise`](https://github.com/0xrome/rankwise-plugin) | Find out whether AI engines cite your site, and what to publish so they do. | `https://tryrankwise.com/api/mcp` |
| [`debriefing`](plugins/debriefing/README.md) | Know what your competitors changed, with the evidence, and prepare for a deal against one. | `https://debriefing.io/mcp` |

Each plugin is a remote MCP server (OAuth on first use) plus its skills: four for Rankwise, three for Debriefing. Atlas cards: RNK-852 (Rankwise) and DEB-485 (Debriefing).

## Install

Inside Claude Code:

```
/plugin marketplace add 0xrome/claude-plugins
/plugin install rankwise@founder-ventures
/plugin install debriefing@founder-ventures
```

From a shell:

```bash
claude plugin marketplace add 0xrome/claude-plugins
claude plugin install rankwise@founder-ventures
claude plugin install debriefing@founder-ventures
```

To work from a local checkout instead:

```bash
claude plugin marketplace add ~/Dev/fv-claude-plugins
```

Restart Claude Code (or run `/reload-plugins`) after installing. The skills run as `/rankwise:get-started`, `/rankwise:ai-visibility-audit`, `/rankwise:content-plan`, `/rankwise:share-of-voice`, `/debriefing:competitor-brief`, `/debriefing:what-changed` and `/debriefing:deal-battlecard`.

## Layout

```
.claude-plugin/marketplace.json     marketplace "founder-ventures", two entries
                                    rankwise: GitHub source 0xrome/rankwise-plugin, pinned to a commit
plugins/debriefing/
  .claude-plugin/plugin.json
  .mcp.json                         https://debriefing.io/mcp
  skills/{competitor-brief,what-changed,deal-battlecard}/SKILL.md
```

## Test before a release

```bash
export CLAUDE_CONFIG_DIR=$(mktemp -d)        # never your real config
claude plugin validate .
claude plugin validate plugins/debriefing --profile directory
claude plugin marketplace add "$PWD"
claude plugin install rankwise@founder-ventures
claude plugin install debriefing@founder-ventures
claude plugin list
claude plugin details rankwise
claude plugin details debriefing
```

Every tool a skill names must exist in the server's `tools/list`. Check with:

```bash
curl -s -X POST https://tryrankwise.com/api/mcp -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}' | jq -r '.result.tools[].name'
```

(and the same for `https://debriefing.io/mcp`). `tools/list` needs no sign-in on either server.

For Rankwise this is also a unit test: with this repo checked out next to the app (`~/Dev/fv-claude-plugins`) or at `RANKWISE_PLUGIN_DIR`, `npx vitest run lib/mcp/__tests__/claude-plugin.test.ts` in the app fails when a skill names a tool the app does not register.

Bump `version` in a plugin's `plugin.json` for each release. Installed users stay on the old version until it changes.

## Attribution proposal: plugin installs to signups

Nothing below is built in the apps yet. It is a proposal for Rome.

### What the apps can tell today

**Rankwise** (`~/Dev/rankwiseapp`)

- Every tryrankwise.com link an MCP tool returns carries `utm_source=agent-suggested&utm_medium=mcp` (`lib/attribution/agent-link.ts`, DEV-488). That includes the claim link from `score_ai_visibility` (`lib/audit-claims/service.ts`). `channelOf` reports it as `integration:agent-suggested`, and the weekly operator report counts signups whose first touch carries it.
- The server ignores the MCP client name: `initialize` does not read `clientInfo`, and the OAuth client name (`oauth_clients.client_name`) is only used to spot ChatGPT. A plugin connection looks the same as Claude.ai, Cursor or a hand-added `claude mcp add`.

**Debriefing** (`~/Dev/debriefing-app`)

- Every public link a tool returns carries `source=agent-suggested` (`app/services/mcp/links.rb`, DEB-251). Free brief links also carry `utm_source=mcp&utm_medium=ai_assistant&utm_campaign=public_tools&utm_content=<tool>&agent=<connector>`, where the connector is the first token of the HTTP user agent.
- `SignupSourceTracking` stores `?agent=` as `agent_kind: mcp_connector`, and the OAuth consent screen stores the OAuth client name as `agent_kind: oauth_client` (`app/controllers/oauth/authorizations_controller.rb`). So Debriefing can tell "Claude Code" from "Claude.ai", but it cannot tell a plugin install from a hand-added server.

Neither app can count installs. Claude Code has no install callback. The closest proxies are GitHub clones of this repository and the first MCP request that carries the plugin header below.

### What the plugins already send

Both `.mcp.json` files send the header `X-MCP-Source: claude-code-plugin` on every MCP request. Both servers ignore unknown headers today, so this changes nothing until an app reads it. Shipping it now means every install made before the app change is counted once the change lands.

### Smallest change in Rankwise (about 20 lines)

1. `app/api/mcp/route.ts`: read `x-mcp-source`, keep it only if it matches `^[a-z0-9-]{1,40}$`, and put it on `McpRequestContext` as `source`.
2. `lib/attribution/agent-link.ts`: let `agentLink(url, { campaign })` set `utm_campaign` when the link has none. Pass `ctx.source` from `withClaimLink`, the free-audit fallback link and `FIX_URLS`.
3. `lib/mcp/agent-query-log.ts`: log `source` with each call, which gives a count of active plugin connections.

The touch already stores `utm_campaign` (`c` in `lib/attribution/touch.ts`), so signups from plugin links then show up as `integration:agent-suggested` with campaign `claude-code-plugin`, with no change to the report other than a group-by.

### Smallest change in Debriefing (about 15 lines)

1. `McpController#call_tool`: read `request.headers["X-MCP-Source"]`, keep it only if it matches `\A[a-z0-9-]{1,40}\z`, and pass `connector: source || Links.connector_id(request.user_agent)` to `Mcp::PublicTools` in place of the raw user agent.
2. `Mcp::Links`: add the same `agent:` param to `sign_up`, `pricing`, `claim_free_brief` and `mcp_docs`, as `free_brief` already does.
3. `Mcp::Tools` refusals that link pricing or billing get the same `agent:` param.

`SignupSources::Touch` already turns `?agent=claude-code-plugin` into `agent_kind: mcp_connector, agent_id: claude-code-plugin`, so plugin signups and free brief requests are counted with no new column.

### Optional next step

Store the header on the OAuth token row when a plugin connection first signs in. That links one plugin connection to one workspace, which shows trial starts and paid conversions per install source.

## Publishing decisions

1. **GitHub owner and repo name.** Decided 2026-11-12: `0xrome/claude-plugins`. The marketplace name `founder-ventures` becomes the `@founder-ventures` part of each install id, so pick it before anyone installs.
2. **Public or private.** Public (decided 2026-11-12). The plugins only reach people when the repo is public. Nothing in it is secret: two public MCP URLs, skill text and logos.
3. **License.** MIT, copyright Founder Ventures Holdings, LLC (decided 2026-11-12). The plugin directory refuses a plugin with no license.
4. **Listings.** Submit each plugin to Anthropic's plugin directory (`claude plugin validate <plugin> --profile directory` passes), and decide whether to list the marketplace in community catalogs.
5. **The existing Rankwise plugin.** Decided 2026-11-12: this repo is the one home. The older `rankwiseapp/plugins/rankwise` (DEV-490) is removed; what its two skills (`audit-to-briefs`, `read-share-of-voice`) had that these lacked is ported, its OpenAI manifest moved to `plugins/rankwise/.codex-plugin/`, and its tool-name test now reads these skills. Changed 2026-12-04: the Rankwise plugin moved to its own public repo, `0xrome/rankwise-plugin`, with manifests for Claude Code, Codex, Cursor, Grok and Gemini CLI. This marketplace points at that repo, pinned to a commit. To ship a new version, push the plugin repo, then change the `sha` here. The app's tool-name test and the OpenAI ZIP builder read the plugin repo.
6. **The app attribution change** above, one card per app.
