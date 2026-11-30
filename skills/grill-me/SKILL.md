---
name: grill-me
description: A relentless interview to sharpen a plan or design, which also creates docs (README) as we go..
disable-model-invocation: true
---

depends skills: `understand`

Record shared understanding as it is settled at the end for review (summarize the agreed direction, rejected options and their rationale, accepted trade-offs, any deferrals, etc.) to the README in the known feature directory. If the feature directory is unknown, run `sh <skill-directory>/scripts/readme-path.sh <feature-slug:[a-z0-9-]>` from the repository root and use its printed path directly.

End when **design tree** is settled, and the user confirms the shared understanding in the README.
