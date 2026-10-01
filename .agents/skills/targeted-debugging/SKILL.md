---
name: targeted-debugging
description: Pinpointed, hypothesis-driven debugging workflow for Flutter and Dart. Forbids full repository scans, enforces strict call-chain tracing from user interaction to root cause, and uses focused verification.
---

# Targeted Debugging Skill (Zero Full-Repo Scans)

Use this skill whenever investigating, reproducing, or fixing bugs, crashes, state mismatches, or unexpected UI/routing behaviors.

## Core Directives

1. **NEVER Scan the Entire Project**:
   - Do NOT run broad `list_dir` or recursive grep across all folders when debugging a specific bug.
   - Do NOT view files that are not part of the bug's direct execution path.

2. **Follow the User Journey Call-Chain (Trace Causation)**:
   Trace only the direct path:
   ```
   [User Gesture / Event] ➔ [Widget Event Handler] ➔ [Notifier / StateProvider] ➔ [Repository / Router] ➔ [Database / Remote]
   ```
   Stop at the earliest node where state or routing deviates from expected behavior.

3. **Hypothesis-Driven Investigation (Max 2 Hypotheses)**:
   - Before opening any file, state:
     - **Expected Behavior**: What should happen at this step?
     - **Actual Behavior**: What actually happened (symptoms)?
     - **Hypothesis**: Which exact component and function failed to meet the expectation?
   - Open ONLY the file containing that function and inspect ONLY the relevant lines.
   - **Two strikes, rethink**: If two hypotheses fail at the same spot, do not continue guessing or reading random files. Re-read the symptoms and rethink the mental model.

4. **Verify Locally and Specifically**:
   - Run only the target test file (e.g. `flutter test test/features/.../target_test.dart`) instead of the entire project test suite if possible.
   - Use direct state assertions or isolated checks rather than speculative edits.

5. **Strict File Budget Enforcement**:
   - Abide by the workspace safety rule: Never read any single file more than 4 times per task.
   - Once identified, make a clean, atomic edit and verify.
