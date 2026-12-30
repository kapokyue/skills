---
name: impl
description: Implement a coding deliverable on direct /impl invocation, on a handoff for a requested implementation, or after the user confirms its grill-me design and requests implementation.
---

## Step 1: Agree on validation

Requires `grill-me` (fail-fast). Use its _design tree_ and **Grill Loop**:

- **No confirmed design for this deliverable**: Start or resume the _design tree_. Settle the design and its validation branch together before asking for confirmation.
- **Confirmed design, validation missing or open**: Resume the same tree. Add or settle the validation branch, then reconfirm the tree.
- **Confirmed design and validation**: Reuse the confirmed tree.

For each criterion, record an observable pass condition and the method that checks it (see **Validation Methods**). Specify who verifies it and what counts as evidence when either is unclear. Verify available tools _firsthand_ before proposing methods; identify any checks that depend on the user's access.

**Gate**: Start implementation only once `grill-me`'s completion criterion is met.

## Step 2: Implement and verify

Implement the agreed deliverable and run its checks.

- **Check fails**: Iterate on the implementation and rerun the affected checks.
- **Check awaits the user**: Ask for the agreed observation and leave the check unverified until the user confirms the result.
- **Check is blocked or no longer measures the criterion**: Surface the gap and leave the check unverified. If the agreed check needs to change, reopen its branch and reconfirm through Step 1 before using a replacement.

**Completion criterion**: Every agreed criterion passes with observed evidence.

## Validation Methods

Choose methods that fit the deliverable. Name a concrete runner or tool when it helps the user evaluate the choice; prefer an existing runner when it can perform the check.

- **TDD selected**: Load [tdd.md](tdd.md) for the test-first implementation loop.
- **Helper script**: Automate a custom or repeated check when an existing runner isn't sufficient. Use the script's observed result as evidence.
- **Manual UI check**: Inspect the browser or application, or guide the user through the check when they are the verifier. Specify what the verifier should observe.
- **Screenshot comparison**: Agree on a reference and what differences are acceptable before comparing.
