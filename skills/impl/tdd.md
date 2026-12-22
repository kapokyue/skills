## TDD loop

Work in **vertical slices**.

1. **Red**: Write one test at a single **seam** for one user-facing capability. Run it and observe it fail for the missing behavior before writing implementation.
2. **Green**: Write the minimal implementation to make that test pass. Run the suite and observe it pass before starting the next slice.
3. **Repeat**: Let the passing slice inform the next test.

## Test design

- **Live at seams**: A **seam** is the public boundary where you observe behavior without reaching into internals or asserting through side channels (e.g., querying the database directly). Write each test as a **specification** of behavior, so refactors never break it.
- **Independent expected values**: Derive assertions from an independent source of truth — a known-good literal, a worked example, or the spec — never by recomputing the implementation's logic (no tautological tests).

## Mocking

Mock only at **system boundaries**:

- External APIs (payment, email, third-party services)
- Time and randomness
- Databases and file system: use a test DB or temp directory when usable; otherwise ask the user to confirm before mocking them.

Keep mocks branchless and isolated per test, with one typed response per boundary call. Predeclare a response sequence when behavior depends on call order.
