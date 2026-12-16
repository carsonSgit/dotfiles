# Cross-repo contracts

Two repos sharing a generated artifact (OpenAPI, event names, schemas): publish one copy
from the default branch, consume it explicitly.

- **Never commit a generated artifact to keep repos in sync.** It goes stale, it needs a
  hook to stay fresh, and it conflicts on every rebase.
- **Never auto-discover the other repo.** No sibling-path guessing, no "first source that
  exists wins". The consumer names its source and prints what it read, every run.
- **Publish on merge to the default branch, never per commit**, so the contract describes
  what is deployed rather than what is merely proposed.
- **The consumer's check blocks.** Advisory is what lets a call to a nonexistent route ship.
