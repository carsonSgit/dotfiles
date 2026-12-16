# Lean code

Every line ships to a human reviewer and gets patched later. Write the least
code that fully solves the task, in the shape the codebase already has.

## Before writing

- Grep for where this already lives: a helper, component, service, or pattern.
  Call it or extend it. A new file, module, class, or helper needs a reason you
  can state in one line.
- A bug fix goes in the shared function every caller passes through. Grep the
  callers first; a fix at one call site is a patch the next caller needs again.
- A file with repeated fix commits (`git log -i --grep=fix -- <path>`) takes
  the next fix at its root.

## While writing

- **Guard only inputs that can arrive.** The types, the library's contract, and
  the callers decide which can. `hasattr` on a typed object, `isinstance` on a
  typed parameter, `?.` or `?? []` on a field the API always returns, and
  `except Exception` around code that cannot usefully fail all answer inputs
  that never arrive.
- **Validate once, at the boundary** where data enters: request bodies,
  third-party responses, user input, env, files. Past it, use the typed value.
- **Let unexpected states raise.** A traceback is a one-line fix; a swallowed
  error is data loss found weeks later. Catch only where a side effect
  (logging, metrics, cache) must not fail the real work: the narrow exception,
  logged.
- **A function earns its name with its second caller.** Inline single-use
  helpers and pass-through wrappers.
- Early returns over nesting. A dict or `match` over an `if/elif` chain that
  maps values.
- Options, flags, parameters, and layers exist for a case someone asked for.
- Long functions and long files are fine when every line does work. Code stays
  in the file it belongs in.

Seen in our code: a request logger checked `hasattr(request, "body")` on an
httpx request, whose attribute is `.content`. The guard was always false, so
every logged request payload was `None` and nothing ever raised.
