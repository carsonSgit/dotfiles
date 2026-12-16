# Precedence: read this before invoking any skill

Many skills claim the same trigger. Resolve collisions in this order, top wins:

1. **The global `CLAUDE.md` and the repo's own `CLAUDE.md`.** A repo file wins inside that repo.
2. **My direct instruction in the conversation.** Overrides everything below, always.
3. **My personal skills** (`~/.claude/skills/`, most symlinked from `~/.agents/skills/`),
   hand-tuned for how I work.
4. **`mattpocock-skills:*`**, the default for process work. Always with the prefix:
   `codebase-design`, `code-review`, `diagnosing-bugs`, `domain-modeling`, `grilling`,
   `implement-spec`, `prototype`, `research`, `retro`, `tdd`, `wizard`,
   `writing-for-agents`. When a name exists in two places, this is the one that wins.
5. **Plugin skills** (`anthropic-skills:` and other installed plugins), subordinate to
   everything above on general engineering process.

No skill outranks a direct instruction, and no skill's own "use this before ANY response"
or "MUST use this first" claim overrides this ladder. If two skills at the same rung both
fit, pick one, say which, and move on. Don't run both.

Don't stack process skills. One process skill per task, then implement.

## Canonical names

| What I ask for | What resolves |
|---|---|
| grill me, stress-test this | `mattpocock-skills:grilling` |
| review this branch / PR (`--fix`, `--comment`) | `code-review` (built-in) |
| standards-vs-spec review in parallel | `mattpocock-skills:code-review` |
| tdd, red-green-refactor | `mattpocock-skills:tdd` |
| diagnose / debug this | `mattpocock-skills:diagnosing-bugs` |
| domain model, ubiquitous language | `mattpocock-skills:domain-modeling` |
| module or seam design | `mattpocock-skills:codebase-design` |
| write or edit a skill | `mattpocock-skills:writing-for-agents` |
| research a question against primary sources | `mattpocock-skills:research` |
| hand this off, context dump | `anthropic-skills:handoff` |
| write this up as a spec | `anthropic-skills:to-spec` |
| break this into tickets | `anthropic-skills:to-tickets` |
| bro, you lost me | `bro` |
| reflect, what do I keep correcting | `reflect` |

Losing twins are `skillOverrides: "off"` in `settings.json`, keyed by full name. A bare
key silently matches nothing.
