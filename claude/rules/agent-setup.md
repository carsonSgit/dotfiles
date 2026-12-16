# My agent setup (`~/.claude`, `~/.agents`)

This is config I read every session, so it pays rent or it goes.

## Adding an MCP server

Every server depends on something that can be absent: a locally built bundle, an installed
app, a key that expires. When it is absent the server just fails to mount and its tools
vanish, with no error and no explanation, and I conclude the capability does not exist.

- **`bash ~/.claude/mcp-preflight.sh` proves every server can mount**: stdio targets exist,
  HTTP endpoints accept the credential. Run it after editing MCP config, and whenever a tool
  I expect is missing. A server present in the config is not a server that works.
- **Credentials go in the environment, never inline in `~/.claude.json`.** Use `${VAR}`
  expansion in headers. A key pasted into config outlives its rotation and travels
  wherever the file gets shared.
- **When a tool I expect is missing, say so and name the integration** rather than working
  around it silently or declaring the task impossible. A missing tool is usually a
  disconnected account, which is fixable in seconds, but only if I say which one.
- **A sign-in URL from an MCP `authenticate` call gets `open "<url>"` at once.** A link
  printed in a reply gets folded out of sight.
- **From a skill pack, install only the skills I named.** A whole pack overflows the
  listing's description budget, and a skill listed without its description never routes.

## Writing a skill

- **`SKILL.md` under ~150 lines, the whole directory under ~300.** Past that it is a
  reference document with a skill stapled to it.
- **Write what to do.** No "what this skill does not do", no non-goals, no out-of-scope
  section, no anti-pattern gallery. The only legitimate negative routes somewhere else:
  "for a scheduled job use X instead".
- **The `description` says when to reach for it, in my own phrasing**, not what it does,
  not how comprehensive it is, and never "use this before any response".
- **A skill that shells out states its precondition first.** Name the command it needs
  (`gh`, `npm`, ...) and the check and failure route in the opening lines, before the steps.
- **References open at the step that needs them**, not front-loaded.
- **Siblings sharing one procedure are one skill and a table.** Diff before writing another.
