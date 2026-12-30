---
name: debug-and-fix
description: Debug or fix a reported bug, crash, incorrect result, failing check, or performance regression. Use for concrete reports of broken behavior and requests to diagnose why something fails.
---

## 1. Build a signal

State the expected and observed behavior at the affected boundary. Try to reproduce it locally first through the affected mechanism. Pick the fastest check that distinguishes that symptom from setup errors or nearby failures. Use an existing runner or write a small diagnostic script. Run it before calling the issue reproduced; retain the invocation, inputs, and observed verdict so it can be repeated after a fix.

- **Intermittent**: Script a bounded batch. Vary relevant inputs, state, ordering, or timing; record failures over attempts and the conditions used.
- **Slow**: Measure a baseline against a known-good version, an established limit, or the user's target. Keep the workload and measurement conditions comparable.
- **Original environment unavailable**: Try a representative local case through the affected mechanism, using a sanitized fixture when useful. Treat evidence from the original incident as evidence about that incident, not a local reproduction.
- **Human-only check**: First run what you can yourself. Give exact steps and request the smallest safe observation or permission that unblocks the work. Use a task-specific helper only if repeated trials warrant it.

**Gate**: Observe the symptom in a check or obtain evidence specific enough to test a causal explanation. If neither is available, or if a fix is requested but no repeatable failing check has been observed, report what you tried and request the smallest missing input or a specific user-run check. Continue diagnosing if the evidence supports it; report any supported cause even if reproduction is still blocked.

## 2. Isolate the cause

Make a prediction that would be false if your explanation were wrong. Probe one variable at a time; when the evidence fits multiple explanations, choose the next probe that best distinguishes them. Reduce the case while doing so makes the signal clearer or the check easier to rerun. Keep the original scenario for verification.

Prefer direct inspection or narrow probes to broad logging. Give any temporary log a unique prefix. Use sanitized inputs and share only the relevant, redacted observations.

**Gate**: State the cause and the observation that supports it. If the evidence only supports a candidate, label it as such and report the next discriminating check instead of proceeding to a fix.

## 3. Route the outcome

- **Diagnosis only or fix intent unclear**: Report the findings, what was checked, and what remains uncertain. A bug report alone authorizes investigation, not a fix.
- **Fix requested**: Hand off only with a supported cause and an observed, repeatable failing check, whether run locally or by the user. Prefer a durable regression check that exercises the affected mechanism. If no suitable test seam exists, propose a representative temporary check and note that it will not leave a durable regression test. Invoke `impl` (fail-fast) with the observed failure, supported cause, proposed scope, and acceptance check.

For fix verification, capture the failing result before the change and run the same check afterward. Rerun the original scenario when accessible; otherwise state which environment was verified and that the original scenario was not rerun. Report the before-and-after result and whether a durable regression test was added. Completion follows `impl`'s agreed validation gate.
