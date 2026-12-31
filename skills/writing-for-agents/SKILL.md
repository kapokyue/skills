---
name: writing-for-agents
description: Create, audit, or refactor agent instruction documents (skills, AGENTS.md, system prompts, and disclosed reference files).
---

Design for a repeatable _process_; pull structural **levers** to make that loop predictable.

## Execution Loop

Every audit, draft, and check uses the **rubric**: `## Levers`.

**When targeting a skill or its disclosed reference files:** Read [`SKILL-MECHANICS.md`](SKILL-MECHANICS.md) before auditing or starting Step 1.

Advance only after clearing a step's `assert`:

```clojure
(defn execution-loop [mode target]
  (loop [step :entry, ctx {}]
    (case step
      :entry
      (if (= mode :create)
        (recur :step-1 ctx)
        (let [_    (inspect target "and any linked reference files")
              inv  (run "line inventory")
              diag (diagnose inv "every violation against rubric and (for skills) SKILL-MECHANICS.md")
              next (assoc ctx :inventory inv :diagnostics diag)]
          (if (= mode :audit-only)
            (deliver-report next)
            (recur :step-1 next))))

      :step-1 ;; map-and-settle
      ;; WHY: Unsettled branches and guessed env facts turn drafting into rework.
      (let [_       (require-fail-fast :grill-me)
            tree    (map-design-tree "around rubric"
                      ["degrees of freedom" "context load vs. cognitive load"
                       "bounded context" "progressive disclosure"])
            settled (settle-via-grill-me tree ctx)]
        (if "required env or runtime fact uninspectable"
          (halt "surface gap to user")
          (do (assert (and "all design-tree branches settled with user"
                           "all target-relevant inspectable env facts extracted"))
              (recur :step-2 (assoc ctx :settled settled)))))

      :step-2 ;; architect-and-draft
      (let [draft (draft-freely "from settled design tree; match degrees of freedom; apply rubric")]
        (if "missing or contradictory requirement"
          (recur :step-1 (assoc ctx :draft draft :gap "missing or contradictory requirement"))
          (do (assert (and "full draft with zero unfinished placeholders"
                           "checkable criteria on every constrained procedural step"
                           "all applicable rubric rules satisfied"
                           (or (= mode :create)
                               "100% of non-deleted line inventory accounted for")))
              (recur :step-3 (assoc ctx :draft draft)))))

      :step-3 ;; cold-reader-loop
      ;; WHY: Author blindness and long-conversation drift hide defects until verified without chat history.
      (let [raw    (if "subagents available"
                     (run "Fresh auditor")
                     (run "No-subagent fallback"))
            issues (run "Reconcile" raw)]
        (when "out-of-target env doc contradiction"
          (surface-to-human-caller))
        (cond
          (or "repeating failure across passes"
              "unsettled decision"
              "observed past failure needing a structural fix")
          (recur :step-1 (assoc ctx :issues issues))

          "any other first-occurrence local rubric or trigger failure"
          (do (patch-autonomously "using rubric, preserving Step 2 gate")
              (recur :step-3 (assoc ctx :issues issues)))

          :else
          (do (assert "full verification pass yields 0 unresolved rubric or trigger failures")
              (deliver-summary "key structural changes; for edits: kept, collapsed, disclosed, sharpened, deleted")))))))
```

### Step 3 Mechanics

- **Fresh auditor** _(subagent, high reasoning)_: Run in a single pass with a subagent; send _only_ the draft, its linked files, the **rubric**, and (for skills) [`SKILL-MECHANICS.md`](SKILL-MECHANICS.md). Flag every **rubric** or trigger violation.
- **No-subagent fallback**: Run the **rubric** audit directly as a lower-confidence proxy cold reader, ignoring chat history.
- **Reconcile** _(main agent)_: Filter auditor flags against live environment facts and observed past failures so **empirical guardrails** are not deleted as false no-ops, and check for contradictions with out-of-target environment docs before routing in `:step-3`.

---

## Levers

### Degrees of Freedom

Calibrate prescriptiveness per section to decide which levers to pull.

_Agent breaks when reality deviates, or scripts bloat context_ → **Over-specified freedom**: Use intent, **anchor words**, and principles for judgment and drafting (high freedom), or minimal shape-locking examples for consistent reports (medium freedom).

_Fragile gates, ordering constraints, or irreversible actions misfire_ → **Under-specified freedom**: Lock down with strict steps (or **control-flow notation**), exhaustive **completion criteria**, **failure routing**, **causal why**, and hard guardrails (low freedom).

### Context Pointers & The Two Loads

_Must-have doc loads like a coin-flip_ → **Variance bug**: A **context pointer** names out-of-context material and encodes when to load it; its _wording_, not its target, governs activation. Sharpen pointer wording before inlining any target: front-load trigger verbs and keywords, keep one trigger per distinct branch (collapse synonyms), and cut identity already in the body.

_Unused docs burn tokens every turn, or humans forget what to invoke_ → **Context load vs. cognitive load**: Pointer-reached docs pay permanent **context load** on every turn; unpointed docs ride entirely on human **cognitive load**. Spend context load only when autonomous reach justifies it; cut unused pointers, and add a router when unpointed docs outgrow recall.

### Information Hierarchy

_Steps and reference rules are interleaved, or step details bury transitions_ → **Partitioning**: Separate the control plane (ordered **steps** or a compact flow overview) from the data plane (step mechanics and on-demand **reference**) using exact matching **anchor words** and strict **SSOT** so flow stays scannable; skip a separate overview layer when steps are already short.

_Branch-only reference stays inline and buries the main flow_ → **Progressive disclosure**: Move it out of the main file behind a **context pointer** to protect hierarchy and reduce step-attendance **variance**, not primarily to save tokens. Apply the **branching test**: inline what every branch needs; disclose what only some branches reach.

_Reference sections read like skimmable glossaries_ → **Reference formatting**: Write **reference** as **declarative rules** for **invariants**, and as pattern (_symptom_ → **fix**: diagnostics) for audits or debugging so the agent matches failure states instead of skimming glossary definitions.

_One entry bundles independent failure states_ → **Atomic entries**: Give each entry one failure state (or the opposite poles of one trade-off), with remedies that all target that same symptom so auditors match cleanly.

_One concept is scattered across sections_ → **Colocating test**: Group a concept's rules and caveats under one heading.

_Overloaded terms (`review`, `build`, `audit`) cause **polysemy** across files_ → **Bounded context**: Isolate domain vocabulary per file and cross boundaries only via **context pointers**.

_Valid rules collide on exceptions or pull in opposite directions_ → **Trade-offs**: Resolve internal contradictions via **SSOT** or **bounded context** (surface contradictions with out-of-target docs to the human caller). Partition conditional exceptions into **mutually exclusive** cases with **bold trigger prefixes** (or **guard clauses**), and resolve continuous competing goals with **even-over** tie-breakers (_X even over Y_), keeping hard floors as **invariants**.

_Attention thins even when every line is unique_ → **Sprawl**: Cut length, disclose branch-only material, or compress with **anchor words**.

### Steps & Completion Criteria

_Conditional requirements buried inside prose get glossed over_ → **Skim-invisible gate**: Promote load-bearing conditions out of prose into an explicit step, bold trigger prefix, or checkable **completion criterion**.

_Agent exits early under the pull of visible post-completion steps_ → **Premature completion**: Replace vague bounds (_understanding reached_) with checkable, exhaustive yet minimal **completion criteria**. Real context boundaries (hand-off or subagent dispatch) hide later steps, while inline calls leave them visible; split steps or isolate across a context boundary only when a bound is irreducibly fuzzy.

_Agent does superficial work instead of exhaustive legwork_ → **Demand & legwork**: Set an exhaustive yet minimal bar (_every modified model accounted for_ vs. _produce a change list_) to drive latent **legwork** across steps or flat reference (_every rule applied_).

_Agent guesses through blockers to force completion_ → **Failure routing**: State the halt-and-surface boundary (or mark hard dependencies _fail-fast_) wherever default behavior would recover when you want a halt, or halt when you want recovery. Skip routing for routine retries already gated by **completion criteria**.

_Multi-step branches, retries, or back-edges stay hard to track in prose_ → **Control-flow notation**: Express non-trivial low-freedom flow in a pretrained stylized notation matching the topology—prefer **Clojure** (with plain quoted strings for prose clauses) for gated linear-plus-retry loops, decision tables for multi-branch routing, Mermaid for cyclic multi-state graphs, or executable scripts for deterministic mechanics. Never invent a custom DSL or echo the same gates in prose (**SSOT**).

### Anchor Words, Framing & Examples

_Rules repeat long explanations or use weak qualifiers (`be thorough`)_ → **Anchor word**: Collapse into a compact pretrained concept (_tight_, _relentless_, _fail-fast_) repeated as an identical token across pointers, docs, and prompts.

_Agent triggers the exact behavior a prohibition forbids_ → **Action & payoff**: Bare prohibitions lose attention against strong defaults and leave no replacement path. Name the preferred action and the concrete payoff for choosing it; if the forbidden default's cost isn't obvious, name it too. For hard guardrails, pair the preferred action with an explicit prohibition.

_Bare rules decay under drift or mis-generalize on edge cases, or principle-framed gates invite rationalization_ → **Causal why**: Pair non-obvious constraints and low-freedom gates with a 1-clause failure mode or payoff—stated as rationale, never as an escape condition the agent can argue it already met. Cut obvious rationale via the **no-op test**.

_Prose format rules stay fuzzy, or tutorial examples bloat context_ → **Concrete examples**: Use minimal `input → output` templates _only_ to lock non-obvious output shape or granularity. Skip pedagogical examples of rules the model already understands.

### Pruning

_Edits silently drop unwritten gotchas or leave stale rules behind_ → **Line inventory**: Inspect every line of an existing target document without skimming, classifying each rule or concept as _keep_, _delete_, _collapse_, _split_, _move_, _sharpen_. Tag every action as _high_ (mechanical/verifiable) or _low_ (judgment/possible unwritten gotcha) confidence, and route every _low_ item to Step 1 as an explicit decision (or report it as an open decision in audit-only mode).

_Docs drift out of sync across files or sections_ → **SSOT**: Keep one authoritative home per meaning because **duplication** dilutes attention and creates maintenance drift (distinct from repeating an **anchor word** token).

_Docs restate inspectable repo, CLI, or runtime facts_ → **Environment over cache**: Leave inspectable facts to the live environment and document only unwritten conventions, rationale, and hidden gotchas.

_Exposition, stale rules, or default-matching lines accumulate_ → **Sediment & no-op test**: Cut **sediment** left behind when adding feels safer than deleting. Run the model-relative **no-op test** on every line: test whether deleting a sentence or strengthening a weak word changes behavior versus model default, and cut every line that fails.

_Observed failures get deleted by a **no-op test**_ → **Empirical guardrails**: Observed failures override assumed defaults in the **no-op test**; preserve the guardrail instead of pruning it as a false no-op.

_Observed failures get patched with blind prohibitions_ → **Root-cause fix**: Treat an observed failure as a structural signal—surface a root-cause fix as a decision rather than adding a blind prohibition.
