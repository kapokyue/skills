---
name: writing-for-agents
description: Create, audit, or refactor agent instruction documents (skills, AGENTS.md, system prompts, and disclosed reference files).
---

Design for a repeatable _process_; pull structural **levers** to make that loop predictable.

## Execution Workflow

Every audit, draft, and check uses the **rubric**: `## Levers`.

**When targeting a skill or its disclosed reference files:** Read [`SKILL-MECHANICS.md`](SKILL-MECHANICS.md) before auditing or starting Step 1.

**Entry routing**:

- **Create**: Start at Step 1.
- **Existing target document (audit or refactor)**: Inspect the target document and any linked reference files first. Run a **line inventory**, diagnose every violation against the **rubric**, and run Step 3's **adversarial trigger check** on every existing **context pointer**. If the user only asked for an audit, stop and deliver the report; otherwise carry those findings into Step 1 to settle via `understand`.

Advance only after meeting a step's completion criterion.

### Step 1: Map & Settle the _design tree_

Requires `understand` (fail-fast) so its _design tree_ and fact-lookup rules govern discovery.

Map the target document's _design tree_ around the **rubric** (e.g., **degrees of freedom**, **context load** vs. **cognitive load**, **bounded context**, **progressive disclosure**). Settle every open branch and revisit any _decisions_ via `understand`.

> **Completion criterion:** Every branch on the _design tree_ is settled with the user, and all target-relevant inspectable environment facts are extracted. **Failure routing**: If a required environment or runtime fact cannot be inspected, halt and surface the gap to the user before proceeding.

### Step 2: Architect Hierarchy & Draft

Draft the target document freely from the settled _design tree_. Match each section to its **degrees of freedom** and apply the **rubric** directly.

> **Completion criterion:** Full draft written with zero placeholders, every constrained procedural step ending on a checkable criterion, every applicable **rubric** rule matching each section's **degrees of freedom** satisfied, and for edits, 100% of non-deleted lines from the **line inventory** accounted for. **Failure routing**: If drafting exposes a missing or contradictory requirement, halt and route back to Step 1 to settle the branch.

### Step 3: Cold-Reader Gate & Improve Loop

Break author blindness and long-conversation drift by verifying the draft without chat history. Repeat until a pass produces zero unresolved failures.

**Fresh auditor** _(fresh context, high reasoning)_: Run in a single pass without dispatching nested subagents; send _only_ the draft, its linked files, and the **rubric**. Flag every violation against the **rubric**, plus any contradiction with an out-of-target environment doc to surface to the human caller.

**Adversarial trigger check** _(fresh context, low reasoning)_: Run on every new or changed pointer during refactors, or every existing pointer during standalone audits. Send _only_ the pointer/description (never the body) alongside real sibling pointers if available. Test 3 adversarial prompts: an implicit true positive (zero pointer keywords), a keyword-trap near-miss (shares keywords, should not fire), and a branch edge case (or sibling-boundary collision when real siblings exist).

**Reconcile & patch** _(main agent, high reasoning)_: Filter auditor flags against live environment facts and observed past failures so **empirical guardrails** are not deleted as false no-ops. Patch every confirmed failure using the **rubric**.

_No-subagent fallback_: Run the **rubric** audit directly as a cold reader, ignoring chat history except during reconciliation. Treat any in-context **adversarial trigger check** as a lower-confidence proxy because the body is already in context, and flag critical pointers for verification in a fresh session.

> **Completion criterion**: A full verification pass produces zero unresolved **rubric** or trigger failures, and a concise summary is delivered listing key structural changes and, for edits, what was kept, collapsed, disclosed, sharpened, or deleted. **Failure routing**: Patch local wording, hierarchy, internal contradiction, trade-off, trigger, and pruning failures autonomously; surface contradictions with out-of-target environment docs to the human caller. If a failure repeats across passes, exposes an unsettled design decision, or stems from an observed past failure that requires a structural fix, halt and route back to Step 1.

---

## Levers

### Degrees of Freedom

Calibrate prescriptiveness per section to decide which levers to pull.

_Agent breaks when reality deviates, or scripts bloat context_ → **Over-specified freedom**: Use intent, **anchor words**, and principles for judgment and drafting (high freedom), or minimal shape-locking examples for consistent reports (medium freedom).

_Fragile gates, ordering constraints, or irreversible actions misfire_ → **Under-specified freedom**: Lock down with strict steps, exhaustive **completion criteria**, **failure routing**, and hard guardrails (low freedom).

### Context Pointers & The Two Loads

_Must-have doc loads like a coin-flip_ → **Variance bug**: A **context pointer** names out-of-context material and encodes when to load it; its _wording_, not its target, governs activation. Sharpen pointer wording before inlining any target: front-load trigger verbs and keywords, keep one trigger per distinct branch (collapse synonyms), and cut identity already in the body.

_Unused docs burn tokens every turn, or humans forget what to invoke_ → **Context load vs. cognitive load**: Pointer-reached docs pay permanent **context load** on every turn; unpointed docs ride entirely on human **cognitive load**. Spend context load only when autonomous reach justifies it; cut unused pointers, and add a router when unpointed docs outgrow recall.

### Information Hierarchy

_Steps and reference rules are interleaved in the same block_ → **Separation of concerns**: Separate ordered **steps** from on-demand **reference** inside the file so procedural flow stays scannable.

_Branch-only reference stays inline and buries the main flow_ → **Progressive disclosure**: Move it out of the main file behind a **context pointer** to protect hierarchy and reduce step-attendance **variance**, not primarily to save tokens. Apply the **branching test**: inline what every branch needs; disclose what only some branches reach.

_Reference sections read like skimmable glossaries_ → **Reference formatting**: Write **reference** as **declarative rules** for **invariants**, and as pattern (_symptom_ → **fix**: diagnostics) for audits or debugging so the agent matches failure states instead of skimming glossary definitions.

_One entry bundles independent failure states_ → **Atomic entries**: Give each entry one failure state (or the opposite poles of one trade-off), with remedies that all target that same symptom so auditors match cleanly.

_One concept is scattered across sections_ → **Co-location**: Group a concept's rules and caveats under one heading.

_Overloaded terms (`review`, `build`, `audit`) cause **polysemy** across files_ → **Bounded context**: Isolate domain vocabulary per file and cross boundaries only via **context pointers**.

_Valid rules collide on exceptions or pull in opposite directions_ → **Trade-offs**: Resolve internal contradictions via **single source of truth** or **bounded context** (surface contradictions with out-of-target docs to the human caller). Partition conditional exceptions into **mutually exclusive** cases with **bold trigger prefixes** (or **guard clauses**), and resolve continuous competing goals with **even-over** tie-breakers (_X even over Y_), keeping hard floors as **invariants**.

_Attention thins even when every line is unique_ → **Sprawl**: Cut length, disclose branch-only material, or compress with **anchor words**.

### Steps & Completion Criteria

_Conditional requirements buried inside prose get glossed over_ → **Skim-invisible gate**: Promote load-bearing conditions out of prose into an explicit step, bold trigger prefix, or checkable **completion criterion**.

_Agent exits early under the pull of visible post-completion steps_ → **Premature completion**: Replace vague bounds (_understanding reached_) with checkable, exhaustive yet minimal **completion criteria**. Real context boundaries (hand-off or subagent dispatch) hide later steps, while inline calls leave them visible; split steps or isolate across a context boundary only when a bound is irreducibly fuzzy.

_Agent does superficial work instead of exhaustive legwork_ → **Demand & legwork**: Set an exhaustive yet minimal bar (_every modified model accounted for_ vs. _produce a change list_) to drive latent **legwork** across steps or flat reference (_every rule applied_).

_Agent guesses through blockers to force completion_ → **Failure routing**: State the explicit boundary between autonomous recovery and halt-and-surface blockers (or mark hard dependencies **fail-fast**).

### Anchor Words, Framing & Examples

_Rules repeat long explanations or use weak qualifiers (`be thorough`)_ → **Anchor word**: Collapse into a compact pretrained concept (_tight_, _relentless_, _fail-fast_) repeated as an identical token across pointers, docs, and prompts.

_Agent triggers the exact behavior a prohibition forbids_ → **Negation trap & positive framing**: Prohibitions activate the banned concept in context. Use **positive framing** to state the target behavior; reserve prohibitions for hard guardrails paired with the positive target.

_Prose format rules stay fuzzy, or tutorial examples bloat context_ → **Concrete examples**: Use minimal `input → output` templates _only_ to lock non-obvious output shape or granularity. Skip pedagogical examples of rules the model already understands.

### Pruning

_Edits silently drop unwritten gotchas or leave stale rules behind_ → **Line inventory**: Inspect every line of an existing target document without skimming, classifying each rule or concept as _keep_, _collapse_, _disclose_, _sharpen_, or _delete_. Tag every modifying action as _high_ (mechanical/verifiable) or _low_ (judgment/possible unwritten gotcha) confidence, and route every _low_ item to Step 1 as an explicit decision.

_Docs drift out of sync across files or sections_ → **Single source of truth**: Keep one authoritative home per meaning because **duplication** dilutes attention and creates maintenance drift (distinct from repeating an **anchor word** token).

_Docs restate inspectable repo, CLI, or runtime facts_ → **Environment over cache**: Leave inspectable facts to the live environment and document only unwritten conventions, rationale, and hidden gotchas.

_Exposition, stale rules, or default-matching lines accumulate_ → **Sediment & no-op test**: Cut **sediment** left behind when adding feels safer than deleting. Run the model-relative **no-op test** on every line: test whether deleting a sentence or strengthening a weak word changes behavior versus model default, and cut every line that fails.

_Observed failures get deleted by a **no-op test**_ → **Empirical guardrails**: Observed failures override assumed defaults in the **no-op test**; preserve the guardrail instead of pruning it as a false no-op.

_Observed failures get patched with blind prohibitions_ → **Root-cause fix**: Treat an observed failure as a structural signal—surface a root-cause fix as a decision rather than adding a blind prohibition.
