# Dev Workflow Skills Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build three Claude Code skills that implement a structured 8-step development workflow with planning, adaptive testing, and correctness/efficiency reporting.

**Architecture:** Orchestrator skill (`dev-workflow`) drives all 8 steps; two helper skills (`test-runner`, `report-generator`) handle complex phases. Skills communicate via shared conversation context.

**Tech Stack:** Claude Code skills (SKILL.md format), markdown-based test scenarios, no external dependencies.

---

## Phase 1: Test Harness Design

### Task 1: Design test scenarios for `test-runner`

**Files:**
- Create: `tests/test-test-runner.md`

- [ ] **Step 1: Write test scenario — complexity detection**

```markdown
# Test Scenarios: test-runner

## Scenario 1: Complexity Detection (Simple Task)
- Plan: 1 module, no cross-module state
- Expected: "unit-only" mode
- Verify: Output contains "unit tests only"

## Scenario 2: Complexity Detection (Complex Task)
- Plan: 3 modules, cross-module state, external dependency
- Expected: "unit + integration" mode
- Verify: Output contains "unit + integration tests"

## Scenario 3: Retry Success (2nd Attempt)
- Module fails on attempt 1, passes on attempt 2
- Expected: Shows "Attempt 1: FAIL", then "Attempt 2: PASS"
- Verify: Moves to next module after success

## Scenario 4: Stagnation Detection
- Same error on attempts 1 and 2
- Expected: Stops at attempt 2, asks user
- Verify: Output contains "Stagnation detected"

## Scenario 5: Exhaustion (3 Attempts)
- Different errors on each attempt (no stagnation)
- Expected: Stops after attempt 3, asks user
- Verify: Output contains "3 attempts exhausted"
```

- [ ] **Step 2: Commit test scenarios**

```bash
git add tests/test-test-runner.md
git commit -m "test: add test-runner scenarios"
```

---

### Task 2: Design test scenarios for `report-generator`

**Files:**
- Create: `tests/test-report-generator.md`

- [ ] **Step 1: Write test scenario — correctness mode**

```markdown
# Test Scenarios: report-generator

## Correctness Mode

### Scenario 1: All Tests Pass
- Plan testability: "Module A correct if test_a passes"
- Test result: test_a PASS
- Expected: Report shows "✓ Module A: PASS (matches plan)"
- Verify: correctness.md created, terminal summary shown

### Scenario 2: Test Fails (Gap)
- Plan testability: "Module B correct if test_b passes"
- Test result: test_b FAIL
- Expected: Report shows "✗ Module B: FAIL (gap detected)"
- Verify: correctness.md flags the gap

### Scenario 3: Math Module (Numerical Bounds)
- Plan: "Module C correct if error < 0.01"
- Test result: error = 0.005
- Expected: Report shows "✓ Module C: PASS (within bounds)"
- Verify: Numerical analysis included in report

## Efficiency Mode

### Scenario 4: Identify Bottleneck
- Module A: O(n), Module B: O(n²), Module C: O(n)
- Expected: Report identifies Module B as bottleneck
- Verify: efficiency.md shows "Top optimization target: Module B (O(n²))"

### Scenario 5: Suggest Optimization
- Module B uses nested loop (O(n²))
- Expected: Report suggests "Use hash map to reduce to O(n)"
- Verify: Concrete recommendation in efficiency.md
```

- [ ] **Step 2: Commit test scenarios**

```bash
git add tests/test-report-generator.md
git commit -m "test: add report-generator scenarios"
```

---

### Task 3: Design test scenarios for `dev-workflow` orchestrator

**Files:**
- Create: `tests/test-dev-workflow.md`

- [ ] **Step 1: Write test scenario — full workflow**

```markdown
# Test Scenarios: dev-workflow

## End-to-End Workflow

### Scenario 1: Simple Task (All Steps)
- User request: "Build a function that sorts an array"
- Expected flow:
  1. Understand: extracts goal, constraints, domain (pure software)
  2. Clarify: asks if sorting algorithm matters (user says "no")
  3. Plan: writes plan with 1 module, testability statement
  4. Code+Test: test-runner implements and tests
  5. Correctness: report-generator maps test to plan
  6. Efficiency: report-generator analyzes O(n log n)
  7. Conclude: summarizes implementation
  8. Complete

- Verify: All 7 steps execute in order, context flows between steps

### Scenario 2: Pause on Ambiguity
- User request: "Build a data pipeline"
- Expected: Step 2 (Clarify) asks "What data format?" and waits for answer
- Verify: Workflow pauses, resumes after user input

### Scenario 3: Pause on Test Failure (Exhausted)
- Module implementation fails all 3 attempts
- Expected: Step 4 pauses, asks user "Module stuck. What next?"
- Verify: Workflow pauses, resumes after user input
```

- [ ] **Step 2: Commit test scenarios**

```bash
git add tests/test-dev-workflow.md
git commit -m "test: add dev-workflow scenarios"
```

---

## Phase 2: Implement Skills

### Task 4: Implement `test-runner` skill

**Files:**
- Create: `.claude/skills/test-runner/SKILL.md`

- [ ] **Step 1: Write SKILL.md header and purpose**

```markdown
---
name: test-runner
description: Use when implementing modules with adaptive testing and transparent retry logic
---

# Test Runner

## Purpose
Implement modules one at a time with adaptive testing (unit-only or unit+integration based on complexity). On test failure, retry with transparent reasoning. Stop on stagnation (same error twice) or exhaustion (3 attempts).

## Inputs (from context)
- Plan's module list and testability statements
- Task complexity classification (math-heavy vs. software)

## Outputs
- Per-module pass/fail status
- Attempt logs with reasoning
- Final implementation code
```

- [ ] **Step 2: Write complexity detection logic**

```markdown
## Complexity Detection

1. Analyze the plan:
   - Count modules: 1 = simple, 2+ = complex
   - Check for cross-module state: yes = complex
   - Check for external dependencies: yes = complex

2. Decision:
   - Simple (1 module, no state, no deps): unit-only
   - Complex (2+ modules OR state OR deps): unit + integration

3. Output: "Detected [simple/complex] task — [unit-only/unit + integration] tests"
```

- [ ] **Step 3: Write module implementation loop**

```markdown
## Module Implementation Loop

For each module in the plan:

1. Extract testability statement: "Module X correct if test Y passes"
2. Write test code matching the statement
3. Run test (expect FAIL on first attempt)
4. Implement minimal code to pass test
5. Run test (expect PASS)
6. Move to next module

On test failure:
- Show: "Attempt N: FAIL — [error message]"
- Compare to previous attempt's error
- If same error: "Stagnation detected — pausing"
- If different error: "Retrying with fix..."
- If 3 attempts reached: "Exhausted retries — pausing"
```

- [ ] **Step 4: Commit**

```bash
git add .claude/skills/test-runner/SKILL.md
git commit -m "feat: implement test-runner skill"
```

---

### Task 5: Implement `report-generator` skill

**Files:**
- Create: `.claude/skills/report-generator/SKILL.md`

- [ ] **Step 1: Write SKILL.md header and purpose**

```markdown
---
name: report-generator
description: Use when generating correctness and efficiency reports with context-aware analysis
---

# Report Generator

## Purpose
Generate two types of reports:
- **Correctness:** Map test results to plan testability statements, flag gaps
- **Efficiency:** Analyze complexity, identify bottlenecks, suggest optimizations

## Inputs (from context)
- Plan's testability statements and complexity estimates
- Module test results from test-runner
- Task domain classification (math-heavy vs. software)
- Implementation code

## Outputs
- `reports/correctness.md` — detailed analysis
- `reports/efficiency.md` — detailed analysis with recommendations
- Terminal summaries for both
```

- [ ] **Step 2: Write correctness mode logic**

```markdown
## Correctness Mode

For each module:
1. Extract testability statement from plan
2. Check test result (PASS or FAIL)
3. Compare: does result match statement?
   - PASS + statement expects PASS: "✓ Module X: PASS"
   - FAIL + statement expects PASS: "✗ Module X: FAIL (gap)"
4. For math modules: check numerical bounds
5. For software modules: check edge cases

Output to `reports/correctness.md`:
- Per-module status
- Any gaps between spec and implementation
- Confidence level

Terminal summary:
- Key findings
- Any failures
```

- [ ] **Step 3: Write efficiency mode logic**

```markdown
## Efficiency Mode

For each module:
1. Extract complexity estimate from plan (Big-O or profiling hint)
2. Analyze implementation code
3. Identify time/space complexity
4. Compare to plan estimate

Identify bottlenecks:
- Find modules with highest complexity
- Rank by impact (e.g., O(n²) in hot path > O(n²) in cold path)
- Suggest concrete optimizations

Output to `reports/efficiency.md`:
- Per-module complexity analysis
- Top 1-3 optimization targets with reasoning
- Concrete next steps

Terminal summary:
- Key bottlenecks
- Priority order
```

- [ ] **Step 4: Commit**

```bash
git add .claude/skills/report-generator/SKILL.md
git commit -m "feat: implement report-generator skill"
```

---

### Task 6: Implement `dev-workflow` orchestrator skill

**Files:**
- Create: `.claude/skills/dev-workflow/SKILL.md`

- [ ] **Step 1: Write SKILL.md header and 8-step overview**

```markdown
---
name: dev-workflow
description: Use when starting a structured development task requiring planning, testing, and analysis
---

# Dev Workflow

## Purpose
Guide Claude Code through 8 steps: understand, clarify, plan, code+test, correctness report, efficiency report, conclude.

## The 8 Steps

### Step 1: Understand
Extract: goal, constraints, inputs/outputs, domain classification (math-heavy vs. software)

### Step 2: Clarify
Ask one question at a time until task is fully specified. Document all assumptions.

### Step 3: Plan
Write structured plan with modules, testability statements, complexity estimates.

### Step 4: Code + Test
Delegate to test-runner. Implement modules with adaptive testing and retry logic.

### Step 5: Correctness Report
Delegate to report-generator (correctness mode). Map test results to plan.

### Step 6: Efficiency Report
Delegate to report-generator (efficiency mode). Analyze complexity and bottlenecks.

### Step 7: Conclude
Synthesize full implementation: what was built, key decisions, equations/algorithms, limitations.

### Step 8: Complete
Confirm with user that workflow is done.
```

- [ ] **Step 2: Write step-by-step instructions**

```markdown
## Execution

1. **Understand:** Read user request. Extract goal, constraints, domain.
   - Output: "I understand you want to [goal]. Constraints: [list]. Domain: [classification]."

2. **Clarify:** For each ambiguous element, ask one question.
   - Output: "All assumptions documented. Ready to plan?"

3. **Plan:** Write plan with modules, testability, complexity.
   - Output: "Plan written. Ready to code?"

4. **Code + Test:** Invoke test-runner.
   - Output: "test-runner completed. Results: [pass/fail per module]"

5. **Correctness Report:** Invoke report-generator (correctness mode).
   - Output: "Correctness report written to reports/correctness.md"

6. **Efficiency Report:** Invoke report-generator (efficiency mode).
   - Output: "Efficiency report written to reports/efficiency.md"

7. **Conclude:** Synthesize implementation.
   - Output: "Implementation complete. [Summary]"

8. **Complete:** Confirm with user.
   - Output: "Workflow complete. All reports saved."
```

- [ ] **Step 3: Commit**

```bash
git add .claude/skills/dev-workflow/SKILL.md
git commit -m "feat: implement dev-workflow orchestrator skill"
```

---

## Phase 3: Verification

### Task 7: Verify test-runner against scenarios

**Files:**
- Test: `tests/test-test-runner.md`

- [ ] **Step 1: Run scenario 1 (complexity detection — simple)**

Invoke test-runner with a simple 1-module plan. Verify output contains "unit tests only".

- [ ] **Step 2: Run scenario 2 (complexity detection — complex)**

Invoke test-runner with a 3-module plan with cross-module state. Verify output contains "unit + integration tests".

- [ ] **Step 3: Run scenario 3 (retry success)**

Invoke test-runner with a module that fails once, then passes. Verify output shows "Attempt 1: FAIL" then "Attempt 2: PASS".

- [ ] **Step 4: Run scenario 4 (stagnation)**

Invoke test-runner with a module that fails with the same error twice. Verify output shows "Stagnation detected".

- [ ] **Step 5: Run scenario 5 (exhaustion)**

Invoke test-runner with a module that fails 3 times with different errors. Verify output shows "3 attempts exhausted".

- [ ] **Step 6: Commit verification results**

```bash
git add tests/test-test-runner.md
git commit -m "test: verify test-runner against scenarios"
```

---

### Task 8: Verify report-generator against scenarios

**Files:**
- Test: `tests/test-report-generator.md`

- [ ] **Step 1: Run scenario 1 (correctness — all pass)**

Invoke report-generator (correctness mode) with all tests passing. Verify correctness.md shows "✓ Module X: PASS".

- [ ] **Step 2: Run scenario 2 (correctness — gap)**

Invoke report-generator (correctness mode) with a failing test. Verify correctness.md shows "✗ Module X: FAIL (gap)".

- [ ] **Step 3: Run scenario 3 (correctness — math bounds)**

Invoke report-generator (correctness mode) with a math module. Verify numerical bounds are checked.

- [ ] **Step 4: Run scenario 4 (efficiency — bottleneck)**

Invoke report-generator (efficiency mode) with modules of varying complexity. Verify efficiency.md identifies O(n²) as bottleneck.

- [ ] **Step 5: Run scenario 5 (efficiency — optimization)**

Invoke report-generator (efficiency mode). Verify efficiency.md suggests concrete optimizations.

- [ ] **Step 6: Commit verification results**

```bash
git add tests/test-report-generator.md
git commit -m "test: verify report-generator against scenarios"
```

---

### Task 9: Verify dev-workflow end-to-end

**Files:**
- Test: `tests/test-dev-workflow.md`

- [ ] **Step 1: Run scenario 1 (simple task, all steps)**

Invoke dev-workflow with a simple task. Verify all 8 steps execute in order.

- [ ] **Step 2: Run scenario 2 (pause on ambiguity)**

Invoke dev-workflow with an ambiguous task. Verify step 2 pauses and asks for clarification.

- [ ] **Step 3: Run scenario 3 (pause on test failure)**

Invoke dev-workflow with a task that fails all retries. Verify step 4 pauses and asks user.

- [ ] **Step 4: Commit verification results**

```bash
git add tests/test-dev-workflow.md
git commit -m "test: verify dev-workflow end-to-end"
```

---

## Summary

**Files created:**
- `.claude/skills/dev-workflow/SKILL.md`
- `.claude/skills/test-runner/SKILL.md`
- `.claude/skills/report-generator/SKILL.md`
- `tests/test-dev-workflow.md`
- `tests/test-test-runner.md`
- `tests/test-report-generator.md`

**Total commits:** 9 (one per task)

**Next steps after implementation:**
1. Test each skill manually with real tasks
2. Refine based on feedback
3. Document usage examples
4. Deploy to global skills directory

