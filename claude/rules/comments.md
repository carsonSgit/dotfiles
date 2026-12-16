# Code comments

Default to **no comment**. Code that does what it should needs no explanation.

Write a comment only when a senior engineer familiar with this codebase would be
*surprised* by the code and would otherwise "fix" it. Valid reasons:

- An external constraint forces this shape (API quirk, precedence rule, upstream
  bug, ordering requirement, provider limitation).
- The obvious alternative was tried and does not work.
- The code depends on an invariant that is not visible at this point in the file
  (lock already held, input pre-sorted, caller guarantees non-null).
- The code is deliberately temporary (`TEMPORARY: remove before merge`).

Never comment to:

- Restate what the line does, or name the value it sets.
- Explain the task, the ticket, or how the change came about.
- Describe correct, ordinary code, or teach the language/framework.
- Record architecture, inventories, IDs, or account context — that belongs in
  docs or the PR description.

## Out of scope

These are not prose comments and this rule does not apply to them. Write them
where convention or tooling requires, and never strip them:

- Doc comments on exported/public API where the language convention calls for
  them: godoc on exported Go identifiers, KDoc on public Kotlin API, docstrings
  on public Python functions, JSDoc where the project already uses it. Document
  contract — parameters, returns, errors, invariants — not implementation.
- Machine-readable directives: `//nolint`, `@Suppress`, `# type: ignore`,
  `# noqa`, `eslint-disable`, `//go:generate`, and equivalents.
- License headers and `DO NOT EDIT` / generated-file banners.
- `TODO(TICKET-123):` markers with a real ticket reference. A `TODO` without a
  ticket is not allowed — either fix it or file it.

## Existing comments

Hold *new* comments to this bar. Do not delete or rewrite comments already in
the file unless explicitly asked, or unless the comment is now factually wrong
about code being changed in this diff. Comment cleanup is its own change, not a
side effect of an unrelated one.

## Length

One line. Two if unavoidable. State the constraint, not the story: no history,
no restating surrounding config, no explaining what the reader can see. If it
needs a paragraph, it belongs in the PR description or a doc, not the file.

## Examples

```yaml
# NO: restates the value
retries: 3 # sets the retry count

# NO: teaches the format
# Anchors let the same block be reused with <<.

# YES: non-obvious constraint, reader would otherwise move this into `variables:`
# Exported, not under `variables:`: project-level CI/CD vars would override it.

# YES: deliberately temporary
# TEMPORARY: remove before merge. Pins this branch to the old runner image.
```

```kotlin
// NO: teaches the framework
// @Transactional means the whole method runs in one transaction.

// YES: invariant not visible here
// Caller holds the tenant lock; do not acquire it again or this deadlocks.
```

Apply this when writing new code and when editing existing code. Do not add
comments to a diff just to explain the diff.