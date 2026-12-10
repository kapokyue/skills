---
name: grill-me
description: A relentless interview to sharpen a plan or design, which also creates docs (README) as we go.
disable-model-invocation: true
---

Invoke skill `understand` to interview the user until the _design tree_ is settled.

Record the settled _design tree_ to the README in the known feature directory as a _concept graph_ of durable knowledge, accounting for every settled branch: decisions, explicitly rejected alternatives with rationale, trade-offs, constraints, and deferrals. Define each concept once under its own heading as a **single source of truth**, and link related concepts with Markdown heading anchors where they interact. If the feature directory is unknown, run `sh <skill-directory>/scripts/readme-path.sh <feature-slug:[a-z0-9-]>` from the repository root and use its printed path directly.

End only when the user confirms the README.
