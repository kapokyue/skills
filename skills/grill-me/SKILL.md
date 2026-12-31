---
name: grill-me
description: Grill a problem as a design tree to settle open decisions. Invoke only when the user explicitly requests grill-me or another skill requires it.
---

Map the problem as a _design tree_: each decision branches into the downstream _decisions_ that hang off it.

Before asking the first question, bind and initialize or resume _TREE_ as the Markdown SSOT (see `## TREE Artifact`).

## Grill Loop

Grill **relentlessly**, **one question at a time**, repeating until the **Completion criterion** clears.

1. **Resolve the next open branch**:
   - _facts_: Look up, measure, or test _firsthand_ before asking. When a check is blocked or yields nothing, state the situation and ask the user to supply or approve an explicit _secondhand_ assumption.
   - _decisions_: Put open _decisions_ to the user with concrete options and a marked recommendation.
2. **Probe and propagate**: After every answer, probe weak spots and contradictions with settled _decisions_, and stress-test assumptions behind that answer against concrete scenarios; when one exposes a gap, reopen the affected subtrees or open independent branches for new findings.
3. **Commit TREE**: Write every (1) settled _decisions_ and its notable colocating information (like brief chronology, rationale, critical references, pruned branches summary) in compact form, (2) reopened subtrees, or (3) new opened branches to _TREE_ before replying.

> **Completion criterion**: Before exiting or handing back to a calling skill: (1) inspect _TREE_ and reconcile the design branches against the conversation history to confirm every settled choice is recorded and every branch is settled with a concrete choice; (2) point the user to _TREE_'s file path as the sole summary, keeping chat to the confirmation prompt; and (3) wait for explicit user confirmation of the design. Confirmation settles the design regardless of verification status. On any design gap, revision, or newly surfaced branch, reopen the affected subtree in _TREE_, repeat the loop, and re-confirm.

## TREE Artifact

**Binding**: Bind _TREE_ to an agent-maintained Markdown handoff for the user and agents. Use the user- or caller-supplied path; defaulting to a descriptive `.md` filename in the project root for reuse; otherwise follow **I/O failure routing**.

**Lifecycle**: If _TREE_ is absent, create it with the initial _design tree_; read an existing _TREE_ from disk when its state is missing from context (like resuming or after compaction).

**Design branches**: Use flat Markdown sections with hierarchical dotted IDs (`1`, `1.1`, `1.2`) encoding parent→child dependencies. Mark each branch `open` or `settled`.

**Completion gates**: Before design confirmation, record each applicable gate once under the design branch it verifies, or use its own branch for a deliverable-wide gate. Reference the rule that defines it or record the user-agreed pass condition. A gate established by an applicable rule is a `settled` decision; use the **Grill Loop** for open decisions about what must pass.

**Verification**: Track verification alongside the decision. Start at `pending` unless there is current passing evidence. Record passing evidence or blockers; if evidence becomes stale, return verification to `pending` and leave unchanged design decisions settled. Return to the **Grill Loop** if verification exposes an unsettled design decision.

**Delivery gate**: Before claiming the deliverable is complete, reread the completion gates in _TREE_. Claim completion only when every applicable gate has current passing evidence; otherwise report what's outstanding.

**I/O failure routing**: If _TREE_ cannot be read or written, halt and surface the blocker to the user. Proceed with degraded in-chat _TREE_ tracking only after explicit user approval.

## Questioning Lenses

Select a lens implicitly when its symptom appears; weave the framing into the question.

_Requirement stated without a reason_ → **Five Whys**: Trace why it matters until you hit a core value or hard constraint.

_Goals sound purely generic or metrics-only_ → **Personal win condition**: Surface what makes this a personal win, including non-negotiable limits.

_Scope creeps or stays open-ended_ → **Non-goals**: Force explicit exclusions for what is out of scope.

_Plan rests on an untested belief_ → **Crux**: Isolate the single belief that must hold for it to work and test the user's confidence.

_Risks stay abstract or optimistic_ → **Pre-mortem**: Jump 12 months ahead assuming failure and trace what broke.

_Favored plan lacks pushback_ → **Steelman**: Make the strongest case against the chosen direction.

_Target user stays vague or plural_ → **JTBD**: Anchor on one named person—what they fear, want, and currently do instead.

_Effort or rigor mismatches the stakes_ → **One-way vs. two-way door**: Match design caution to how reversible the choice is.

_Proposed solution feels heavy for its payoff_ → **Time-to-value**: Push for undeniable payoff while cutting effort and delay toward zero.

_Plan mirrors default industry consensus_ → **Contrarian truth**: Probe what the user believes here that most peers would reject.
