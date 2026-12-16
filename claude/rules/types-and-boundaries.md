---
paths:
  - "**/*.py"
  - "**/*.ts"
  - "**/*.tsx"
---

# Types, boundaries, and state

- **Illegal states unrepresentable.** Model variants as a discriminated union (a TS `kind` union, a Python `Literal`-tagged model or `enum`), never a bag of optional fields where contradictions type-check. `{done: bool, done_at: datetime | None}` becomes one field, `done_at`, with `done` derived from it.
- **Brand semantic primitives.** Two IDs that are both `str` get distinct types (`NewType` in Python, a branded type in TS) when a swap would compile.
- **Parse at the boundary, trust inside.** Request bodies, LLM output, env vars, DB rows, and webhook payloads go through one parse (a Pydantic model, a zod schema) where they enter. Code past that point takes the typed model and never re-validates. Business logic is pure functions the route or handler calls.
- **Every match is exhaustive.** `assert_never` in Python, a `never` binding in TS, so a new variant fails the type check (`mypy`, `tsc`) at every site that must handle it.
- **A cast is a hazard.** `cast`, `# type: ignore`, and `as` mark a fact the checker cannot prove. Prove it at the boundary instead.
- **Derive from the schema that owns the shape.** A type another source already defines (the OpenAPI spec, an alembic model, a Pydantic response model) is derived or generated from it, never hand-copied.
- **A new branch in an if/elif chain, or a second boolean that must stay in sync with the first, means a missing structure.** Reach for a state machine, a lookup table, or a union.
- **Re-runs converge.** A command, job, migration, or loop reaches the same end state when run twice or restarted after a crash at any point. When the answer depends on leftover state, add the reconcile step.
