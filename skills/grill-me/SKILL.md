---
name: grill-me
description: A relentless interview to sharpen a plan or design, which also creates docs (README) as we go.
disable-model-invocation: true
---

Invoke skill `understand` to interview the user until the _design tree_ is settled.

Locate the feature README in the known feature directory; if unknown, run `sh <skill-directory>/scripts/readme-path.sh <feature-slug:[a-z0-9-]>` from the repository root and use its printed path directly.

Record the settled _design tree_ to that README as a _concept graph_ of durable knowledge, accounting for every settled branch:

- Open with a brief summary of the agreed direction linking to the primary concepts.
- Define each concept once under its own `##` heading as a **single source of truth**, co-locating its decisions, explicitly rejected alternatives with rationale, trade-offs, constraints, and deferrals.
- Link related concepts inline with Markdown heading anchors explaining how they interact.
- Link to existing repo docs instead of restating them.

End only when the user confirms the README.
