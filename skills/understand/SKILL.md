---
name: understand
description: Invoke only when the user explicitly requests this skill or another skill requires it; runs a design-tree interview to settle open decisions.
---

Map the problem as a _design tree_: each decision branches into the downstream _decisions_ that hang off it. Maintain the tree in one Markdown file (**TREE**) as the SSOT, and interview **relentlessly** until every open branch resolves to a concrete choice and its downstream consequences.

## Design-Tree File

- **Path & lifecycle**: Use the path supplied by the user or calling skill; otherwise choose a descriptive filename at the project root. Keep **TREE** on disk after completion as the handoff artifact.
- **Initialize or resume**: If **TREE** exists, read and resume from it; otherwise create it with the initial _design tree_ before asking the first question.
- **Content invariants**: Format freely to fit the problem, recording open vs. settled branches, each settled branch's choice, constraints, and downstream consequences, and verified facts or approved working assumptions.
- **Chat boundary**: Keep chat focused on the active question, probe, or exit pointer; **TREE** is the sole record of the tree.
- **I/O failure routing**: If **TREE** cannot be read or written, halt and surface the blocker to the user.

## Interview Loop

Repeat until every open branch is explicitly settled in **TREE**, **even over** user-implied brevity, speed, or shortcuts. Until completion, your sole user-facing output is **one question at a time**, then waiting.

1. **Resolve the next open branch**:
   - **Inspectable facts**: Look up, measure, or test facts yourself before asking the user anything.
   - **Uninspectable facts**: When a needed fact is private to the user or blocked from external verification, state any blocked check and ask the user to supply the fact or approve an explicit working assumption.
   - **Decisions**: Put open _decisions_ to the user with concrete options and a marked recommendation.
2. **Probe and propagate**: After every answer, probe weak spots, test assumptions with concrete scenarios, and reopen earlier _decisions_ whenever a new answer alters their downstream consequences.
3. **Sync TREE**: Write every decision, fact, assumption, or reopened branch update to **TREE** before replying; re-read it when resuming, reconciling after a long thread or compaction, or when the user reports direct edits.

> **Completion criterion**: A fresh read of **TREE** confirms zero open branches remain, the user has been directed to the **TREE** path as the sole summary, and the user has explicitly confirmed it before any downstream delivery, exiting, or handing back to a calling skill. **Failure routing**: If the user revises a choice or surfaces an unresolved branch, re-read **TREE** if needed, reopen that branch and every downstream branch it affects in **TREE**, repeat the loop, and re-confirm.

## Questioning Lenses

Select a lens implicitly when its symptom appears; weave the framing into the question in plain language.

- _Requirement stated without a reason_ → **Five Whys**: Trace why it matters until you hit a core value or hard constraint.
- _Goals sound purely generic or metrics-only_ → **Personal win condition**: Surface what makes this a personal win, including non-negotiable limits.
- _Scope creeps or stays open-ended_ → **Non-goals**: Force explicit exclusions for what is out of scope.
- _Plan rests on an untested belief_ → **Crux**: Isolate the single belief that must hold for it to work and test the user's confidence.
- _Risks stay abstract or optimistic_ → **Pre-mortem**: Jump 12 months ahead assuming failure and trace what broke.
- _Favored plan lacks pushback_ → **Steelman**: Make the strongest case against the chosen direction.
- _Target user stays vague or plural_ → **JTBD**: Anchor on one named person—what they fear, want, and currently do instead.
- _Effort or rigor mismatches the stakes_ → **One-way vs. two-way door**: Match design caution to how reversible the choice is.
- _Proposed solution feels heavy for its payoff_ → **Time-to-value**: Push for undeniable payoff while cutting effort and delay toward zero.
- _Plan mirrors default industry consensus_ → **Contrarian truth**: Probe what the user believes here that most peers would reject.
