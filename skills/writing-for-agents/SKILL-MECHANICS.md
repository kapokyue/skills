# Skill Mechanics

## Invocation

- **model-invoked:** Keeps a model-facing `description` (an always-loaded **context pointer**) so the agent can fire it autonomously, other skills can invoke it, and the user can still call it directly. Pays permanent **context load**. _Mechanics_: leave autonomous invocation enabled (verify target harness frontmatter), and write `description` carrying the trigger branches per the **context pointer** lever in [`SKILL.md`](SKILL.md).
- **user-invoked:** Hides `description` from the agent's context window so only explicit user invocation triggers it, and other skills cannot invoke it on harnesses that block user-invoked cross-calls. Pays zero **context load**; rides on **cognitive load**. _Mechanics_: disable model invocation (e.g., `disable-model-invocation: true`; verify target harness), and write `description` as a one-line human summary without trigger lists.

Choose **model-invoked** only when the agent or another skill must reach the skill autonomously; otherwise make it **user-invoked**.

**Shared reference:** When two user-invoked skills share reference and the target harness blocks user-invoked cross-calls, place the shared reference in a plain external file outside the skill system (zero **context load**); use a model-invoked reference skill only when autonomous turns or other skills must discover it on their own.

## Splitting by Invocation

Split off a separate model-invoked skill only when a distinct **anchor word** or workflow needs independent autonomous triggering—or cross-skill invocation—enough to justify another always-loaded `description`.

## Router Skills

When user-invoked skills multiply past what a human can reliably recall, create one user-invoked **router skill** that lists the child skills and when to reach for each. Because user-invoked skills are hidden from model auto-invocation, a router skill maps and recommends targets for the human rather than firing them directly.
