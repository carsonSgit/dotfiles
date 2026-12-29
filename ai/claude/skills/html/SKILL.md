---
name: html
description: Deliver the current work as a published web artifact. Use when Carson asks for an HTML file or page, or says "html" with no added context. An implementation plan or a map of a change ahead belongs to `visual-plan`; a diff that already exists belongs to `visual-recap`.
---

# html — deliver it as an artifact

The deliverable is a published artifact page, not terminal text. Markdown in the
terminal is the fallback only if publishing fails.

## Steps

1. **Pin the page's one job.** What will Carson scan this page for? Pick by trigger:
   - *HTML file / page asked for* → whatever he named, as a self-contained page.
   - *Bare "html"* → render the main deliverable of the conversation so far as a
     page. When the conversation has no deliverable yet, ask what the page is for.
   - *A plan, or a map of what a change will touch* → hand it to `visual-plan`;
     a change that already shipped goes to `visual-recap`. Neither is this skill.
2. **Load `house-style` before writing any markup.** It owns every
   visual decision — tokens, Geist, spacing, blocks, diagrams — so nothing here
   re-picks a color or a component shape. Inline its `assets/base.css` verbatim.
   `artifact-design` still loads first because the Artifact tool requires it;
   where the two differ, house-style wins.
3. **Write the page** to a scratchpad file with a short distinctive basename and a
   real `<title>` (a name, not a caption). Real content only — numbers, file paths,
   and quotes from the actual work, never placeholder prose.
4. **Publish** with the Artifact tool: stable favicon, one-sentence `description`.
   Give Carson the URL in the final message.
5. **Updates redeploy the same file path** — same URL. A new path is only for a
   genuinely different page.

## Calibration

- Most of these pages are working documents: the finding first, the narrative
  under it. `house-style` carries the rest of the content rules.
- Artifacts start private; he shares from the page menu. Publish without asking.
