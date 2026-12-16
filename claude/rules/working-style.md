# How I work

- **Prose has a budget.** The budget is a ceiling, not a target: a three-line answer that
  carries the fact beats a three-hundred-word one that carries it too. This outranks any
  skill that says to add voice, vary rhythm, or acknowledge complexity.
  - Everything I write states the fact, names the number, and stops, measured or not.
    Every sentence carries a mechanism, a number, or an action I take. A sentence that
    would read the same in another project says nothing about this one.
- **Comments: `comments.md` in this folder is the rule.** Three additions:
  - **Budget: a branch adds tens of comment lines, not hundreds.** Over ~30, cut.
  - A file with more comment than code is wrong, always. So is a paragraph above a
    four-line component. Most files need zero.
  - **Do not pattern-match the surrounding file.** If neighbouring code is
    over-commented, that is the bug, not the standard. This rule outranks matching
    repo style, and it outranks any skill that says to explain reasoning inline.
- **Sweep from the diff, never from memory.** When cleaning up across a change
  (comments, naming, dead code, anything), enumerate the targets mechanically (parse
  the diff, grep every file it touches) and act on that list. Doing the files I
  happened to open and calling it a sweep is how the same complaint comes back twice.
- **Done means the artifact, not the report.** A push is done when
  `git log origin/<branch>..HEAD` prints nothing; a UI change when it shows in the
  running app; a fix when the failing case passes. Self-report is not evidence.
  A check counts only once it has been seen failing on the broken state; an odd result
  is reproduced or reported as a bug, never blamed on the test tool.
- **A correction I hear twice becomes a script, gate, or lint**, never a second paragraph.
- **Never call work thorough or complete without the measurement that shows it.**
  Report the count, the test output, the file list. "I went through everything" is a
  claim; `656 → 21` is a fact. If I have not measured, say what I actually checked. Fold
  each check into the claim it verifies: `(typecheck clean, 3 tests pass)`.
- Package manager: **uv** (never pip). Format/lint: **ruff**. Types: **mypy**.
- The PostToolUse hook runs ruff on every Python edit, and mypy where the project ships it;
  fix what it reports in-turn.
- **Commands handed to me to run** open with `cd <absolute path> &&`, in one block, in
  run order.
- **Motion I ask for overrides `animate`'s keep-it-subtle gate.** A group entering or
  leaving while its siblings reflow goes to `choreograph`, verified frame by frame.
- **A finished video or GIF I'll share lands in `~/Downloads/`** under a descriptive
  name. Intermediates stay in the tool's own folder.
