---
name: ketchup
description: Catch Carson up on everything since his last message and lay out every call waiting on him. Use for /ketchup, "catch me up", "where are we", "what's waiting on me", or when he comes back to a long session.
---

# Ketchup

Precondition: `glab` reads MR and pipeline state. If it is not authenticated, say so in one line and write "unknown" for that state.

Catch Carson up on what changed in this chat since the last message he wrote before `/ketchup`, and help him understand each change, not only where it stands. Then lay out every call waiting on him so he can make it from your reply alone. Notifications and subagent results are not his messages. Assume he remembers his last message and nothing after it.

Use the **bro** skill's voice, not its task: plain words, short sentences, like one person catching up another. Say what changed for him, not how you did it. Leave out hashes, file paths, commands, and build numbers unless he needs one to act. Each done claim carries its evidence in plain words, in parentheses: (tests pass, shows in the running app). Call each MR, branch, or agent by a name he would know, not by a label you invented. If a fact needs context to make sense, give the context or leave the fact out.

## Gather what changed

Keep this turn read-only: do not change code, start an app or a job, or post anything. Collect your own work since that message, reports from subagents and Kero panes, and messages from anyone else in this chat. Check the current state of each MR, pipeline, or agent this chat touched. Check each number you will show against the facts it comes from, and say so when you correct one.

An action item is a call or step only Carson can take, such as a product choice, an approval, an irreversible action, or access you lack. Include any still waiting on him, even one raised before his last message. Work you can still do yourself is not an action item. A step he did not ask for and the work does not need is not an action item either, unless it is irreversible and waiting on him: give it one line.

One call can cover many items, such as each MR in a set awaiting merge. For each item, collect its link, what it changes for users, the evidence behind your pick, its risk, and your pick. Write "unknown" for a fact the call needs that you do not know. Leave out a link you do not have.

## Write the reply

Spend words on the calls, not on the story. Keep what happened under 100 words, and shorter when less happened. Leave out work that changed nothing for him. Give each item about 30 words. The reply grows with the number of items: two items need well under 150 words in all, thirty need far more. List every item in full, whatever the word count: no count in place of a list, and no link in place of an item.

Open with one short sentence that names what waits on him, or says nothing does. If nothing happened and nothing waits on him, say so and stop.

Then show what happened, visuals first. Then one short bullet per thing he asked for: what came of it, and whether it is done, still running, failed, or not checked. Write each line the way you would say it out loud: "Search was slow from a missing index", not "Search review: done". Name any bug found and fixed on the way. Each line stays true when read alone. Mark done only what no longer waits on him. Under the summary, give at most three short lines that change what he knows or must do. Then name in one line any work left that you can do yourself.

Then list the action items. Ask the call he owns, such as merge, approve, or pick, and give your pick. A step you would take first goes in your pick, as does anything that must happen first and anything that cannot be undone. Give the link or `!iid` of each MR, ticket, or agent a call is about.

Fit the shape to the call. A call about one item is one bullet: the call, your pick, what it changes for users, the evidence, and its risk. When items share a call, write the call and your pick once, then one bullet per item, riskiest first: its link and name, what it changes for users, the evidence, and its risk. Give each item's risk even when it is low, such as "Low risk: only the colors change." Say what waiting costs only when it is more than a delay, such as a deadline or lost data.

For a call between options, give every option the work weighed, each with what it gets him and what it costs, and the current state when there is one. Those costs are the call's risk.

## Visuals

A visual is a screenshot, a recording, or a small diagram. A Markdown table is not a visual.

The terminal renders no images or Mermaid. Give each screenshot or recording as its full absolute path on its own line. Draw how things connect, an MR stack with each MR's state, a before and after of a fix, or options side by side as an ASCII diagram in a code block. Draw only where a picture is easier to grasp than sentences, and never draw a status list, the action items, or boxes with nothing connecting them. Never give a fact twice, in text or across visuals.

Keep each diagram readable at a glance: at most six boxes, at most eight words in each. Label in plain words a person would say, not tags like "Tests: pass".

When a change is visible and has no screenshot, mark its summary line "No screenshot yet" and say what changed on screen. Draw only from facts you have. Never invent a number, and never draw a screen you did not capture.
