## The loop

Work in **vertical slices**: each test is a **tracer bullet** responding to what the last cycle taught you.

1. **Red:** Write one test at a single **seam** for one user-facing capability. Run it and observe it fail for the missing behavior before writing implementation.
2. **Green:** Write the minimal implementation to make that test pass. Run the suite and observe it pass before starting the next slice.
3. **Repeat:** Let the passing slice inform the next test rather than pre-writing tests in bulk.

## Test design

- **Live at seams:** A **seam** is the public boundary where you observe behavior without reaching into internals or asserting through side channels (e.g., querying the database directly). Write each test to read like a **specification** ("user can checkout with valid cart") so refactors never break it.
- **Independent expected values:** Derive assertions from an independent source of truth — a known-good literal, a worked example, or the spec — never by recomputing the implementation's logic (no tautological tests).

## Mocking

Mock only at **system boundaries**:

- External APIs (payment, email, third-party services)
- Time and randomness
- Databases and file system: prefer a test DB or temp directory; if none is available in the environment, ask the user to confirm before mocking them

Keep every mock stateless and branchless, returning one typed shape per boundary call.
