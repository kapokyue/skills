---
name: impl
description: Implement the discussed deliverable with validation.
disable-model-invocation: true
---

**Lock validation criteria:** Invoke skill `understand` to build a _design tree_ for concrete, checkable validation criteria for the deliverable. Wait for explicit user sign-off before implementing the deliverable.

**Build a tight feedback loop:** Build or experiment with commands, helper scripts, or debug harnesses starting while building the _design tree_, so the criteria are grounded in what the tools can actually verify.

**Implement and verify:** Iterate until every agreed criterion passes with observed evidence.

## Validation methods

Combine from these—or propose your own—to fit the deliverable:

- [TDD](tdd.md) — when behaviour can be specified as automated tests.
- Open the browser or application and guide the user to verify the UI.
- Screenshot comparison.
- Peer review with the user.
