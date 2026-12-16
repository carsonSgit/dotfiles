---
paths:
  - "**/test_*.py"
  - "**/*_test.py"
  - "**/tests/**"
  - "**/*.test.ts"
  - "**/*.test.tsx"
  - "**/*.spec.ts"
---

# Tests assert behaviour

A test calls the code the way its users do and asserts a literal expected value. Before keeping a test, ask: would it still pass if every function it imports returned `None`? If yes, rewrite the assertion or delete the test.

Five shapes that fail that check:

- **Weak assertion**: `is not None`, `toBeDefined`, `isinstance`, `> 0`, "does not raise".
- **Mock-only**: `assert_called`, `toHaveBeenCalled`. Assert the payload the mock received, or the state after the call.
- **Self-referential**: the expected value is computed by the code under test.
- **Constant pin**: the test restates a config default, prompt string, or table row. Test the code that reads the constant instead, with one input.
- **Fixture asserts fixture**: the subject never runs inside the test body.

The fix is one concrete input and its literal output: `assert slugify("Hello, World!") == "hello-world"`. To test an absence, assert its presence for the other input in the same test.
