---
name: debug-and-fix
description: Debug or fix a reported bug, crash, incorrect result, failing check, or performance regression. Use for concrete reports of broken behavior and requests to diagnose why something fails.
---

# Debug and Fix

## 1. Build a signal

State the expected and observed behavior at the affected boundary. Pick the fastest check that distinguishes that symptom from setup errors or nearby failures. Use an existing runner or write a small diagnostic script. Run it before calling the issue reproduced; retain the invocation, inputs, and observed verdict so it can be repeated after a fix.

- **Intermittent:** Script a bounded batch. Vary relevant inputs, state, ordering, or timing; record failures over attempts and the conditions used.
- **Slow:** Measure a baseline against a known-good version, an established limit, or the user's target. Keep the workload and measurement conditions comparable.
- **Original environment unavailable:** Try a representative local case through the affected mechanism, using a sanitized fixture when useful. Treat evidence from the original incident as evidence about that incident, not a local reproduction.
- **Human-only check:** First run what you can yourself. Give exact steps and request the smallest safe observation or permission that unblocks the work. Use a task-specific helper only if repeated trials warrant it.

**Gate:** Observe the reported symptom in an executable check, or obtain evidence specific enough to test a causal explanation. If neither is possible, report what you tried and the missing check or observation.

## 2. Isolate the cause

Make a prediction that would be false if your explanation were wrong. Probe one variable at a time; when the evidence fits multiple explanations, choose the next probe that best distinguishes them. Reduce the case while doing so makes the signal clearer or the check easier to rerun. Keep the original scenario for verification.

Prefer direct inspection or narrow probes to broad logging. Give any temporary log a unique prefix. Use sanitized inputs and share only the relevant, redacted observations.

**Gate:** State the cause and the observation that supports it. If the evidence only supports a candidate, label it as such and report the next discriminating check instead of proceeding to a fix.

## 3. Route the outcome

- **Diagnosis only or fix intent unclear:** Report the findings and any remaining uncertainty. A bug report alone authorizes investigation, not a fix.
- **Fix requested:** Invoke `impl` with the observed failure, supported cause, proposed scope, and acceptance check. Its user-confirmed design and validation tree is required before editing the fix, even for a one-line change. If `impl` is unavailable or confirmation is pending, stop before editing and report the blocker. Keep the repro needed to resume verification.

For the handoff, prefer a durable regression check that exercises the real failing path. If there is no suitable seam, propose the representative temporary check and note that it will not leave a durable regression test. In either case, capture the failing result before the change and run the same check afterward. Rerun the original scenario when accessible; otherwise report local verification only. A check that merely imitates the error without exercising the affected mechanism is not sufficient.

## 4. Close the loop

When diagnosis ends without a fix handoff, or after fix verification, remove the temporary probes and harnesses you added and verify that no tagged debug logs remain. Report the observed cause or unresolved candidate, what was checked, and what remains unverified. For a fix, include the red-to-green result and whether a durable regression test was added; leave completion to `impl`'s agreed validation gate.
