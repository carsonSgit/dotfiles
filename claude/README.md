# Claude Code config

Role-layered Claude Code settings, merged by `claudeconfig.sh`.

## Layout

| File | Purpose |
|---|---|
| `roles/base.jsonc` | Settings shared by every role: model, status line, env-free defaults, generic permissions, hooks, plugins, marketplaces. |
| `roles/home.jsonc` | Personal role. Personal allow/deny entries. |
| `roles/work.local.example.jsonc` | Template for the work overlay. Copy it to `~/.claude/roles/work.local.jsonc`, fill it in locally, never commit it. |
| `mcp-servers.jsonc` | Personal MCP servers, merged into `~/.claude.json` under `mcpServers`. |
| `rules/*.md` | Personal coding rules. Symlink each into `~/.claude/rules/`. |
| `claudeconfig.sh` | Merges the layers and writes the result. |

## Apply

```sh
claude/claudeconfig.sh                # role home (default)
claude/claudeconfig.sh --role work    # base, then ~/.claude/roles/work.local.jsonc
claude/claudeconfig.sh --dry-run      # print the merge, write nothing
```

Merge order is `roles/base.jsonc`, then `roles/<role>.jsonc`, then
`~/.claude/roles/work.local.jsonc` if it exists. Objects deep-merge.
`permissions.allow`, `permissions.deny`, `permissions.ask` and hook lists are appended
and de-duplicated. Other arrays are replaced by the later layer.

Before writing, the script backs up `~/.claude/settings.json` and `~/.claude.json`
with a `.bak-<timestamp>` suffix. MCP servers are merged into `~/.claude.json`'s
`mcpServers`; servers already there and every other key are left alone. A top-level
`mcpServers` key in the work overlay is merged the same way. A leading `~/` in any
string is expanded to `$HOME`.

There is no `roles/work.jsonc` in the repo. With `--role work`, the work settings come
only from the local overlay.

## Environment variables

Export these from a shell file that is not committed, such as `~/.zshrc.local`:

| Variable | Used by |
|---|---|
| `CONTEXT7_API_KEY` | `context7` MCP server header |
| `GITHUB_MCP_PAT` | `github` MCP server `Authorization: Bearer` header |
| `PENPOT_MCP_TOKEN` | `penpot` MCP server URL |

The work overlay may need more variables, such as `NPM_TOKEN` or `TYPESAFE_API_KEY`,
depending on what goes in it.
