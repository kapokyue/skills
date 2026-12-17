---
name: understand
description: Invoke only when the user explicitly requests this skill or another skill requires it; runs a design-tree interview to settle open decisions.
---

Map the problem as a _design tree_: each decision branches into the downstream _decisions_ that hang off it. Interview **relentlessly** until every open branch resolves to a concrete choice and its downstream consequences.

## Interview Loop

Repeat until zero open branches remain. Whenever asking the user, _ask_ **one question at a time**, then wait.

1. **Resolve the next open branch**:
   - **Inspectable facts**: Look up, measure, or test facts yourself before _ask_ the user anything.
   - **Uninspectable facts**: When a needed fact is private to the user or blocked from external verification, state any blocked check and _ask_ the user to supply the fact or approve an explicit working assumption.
   - **Decisions**: Put open _decisions_ to the user with concrete options and a marked recommendation.
2. **Probe and propagate**: After every answer, probe weak spots, test assumptions with concrete scenarios, and reopen earlier _decisions_ whenever a new answer alters their downstream consequences.

## Exit Gate

> **Completion criterion**: Zero open branches remain, a compact summary of the settled _design tree_ (each branch's concrete choice and downstream consequences) has been presented, and the user has explicitly confirmed it before exiting or handing back to a calling skill. **Failure routing**: If the user revises a choice or surfaces an unresolved branch, reopen that branch and every downstream branch it affects, return to `## Interview Loop`, and re-confirm.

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
