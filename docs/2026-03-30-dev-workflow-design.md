---
name: dev-workflow-design
description: Multi-step AI-assisted development workflow with planning, testing, and analysis
type: design
---

# Dev Workflow Skill Design

## Overview

A structured, multi-step AI-assisted development workflow that guides Claude Code through understanding a task, planning its solution, implementing with testing, and generating correctness and efficiency reports. Designed for both pure software engineering and math-heavy computing tasks.

**Entry point:** `/dev-workflow` or automatic trigger on coding task descriptions.

**Architecture:** One orchestrator skill + two helper skills (test-runner, report-generator).

---

## Architecture

```
.claude/skills/
├── dev-workflow/
│   └── SKILL.md          # Orchestrator — drives all 8 steps
├── test-runner/
│   └── SKILL.md          # Helper — adaptive testing + retry loop
└── report-generator/
    └── SKILL.md          # Helper — correctness + efficiency reports
```

**Context passing:** Skills share the same conversation context. Information flows implicitly — the plan written in step 3 is available when `test-runner` executes in step 4.

**File outputs:**
- `reports/correctness.md` — test results mapped to plan testability statements
- `reports/efficiency.md` — complexity analysis and optimization targets

Both are also summarized inline in terminal output.

---

## The 8-Step Workflow

### Step 1: Understand
Claude reads the user's request and extracts:
- Goal and success criteria
- Constraints (performance, compatibility, scope)
- Inputs and outputs
- Domain classification: math-heavy (30%+) vs. pure software (70%+)

**Output:** Documented understanding, ready for clarification.

---

### Step 2: Clarify
For each ambiguous element, ask one targeted question at a time. Continue until the task is fully specified.

**Output:** All assumptions documented explicitly. User confirms readiness to proceed.

---

### Step 3: Plan
Produce a structured plan with:

**Module breakdown:**
- What each component does
- Its interface (inputs, outputs, contracts)
- Its dependencies on other modules

**For math-heavy modules:**
- Equations and invariants
- Expected numerical behavior (convergence, error bounds, stability)
- Complexity (time, space, numerical)

**For each module: testability statement**
- "This module is correct if test X passes"
- Concrete, verifiable condition

**Complexity estimates:**
- Big-O analysis for algorithms
- Profiling hints for I/O-bound code
- Numerical stability notes where relevant

**Output:** Written plan, user confirms before proceeding.

---

### Step 4: Code + Test
*Delegates to `test-runner` skill.*

Implement module by module. After each module:
1. Run its tests (unit-only for simple tasks, unit+integration for complex)
2. On failure: show attempt number + reasoning, retry
3. Termination: stop if (a) 3 attempts exhausted OR (b) same error repeats twice consecutively
4. If stuck: pause and ask user for guidance

**Output:** Pass/fail result per module, stored in context for step 5.

---

### Step 5: Correctness Report
*Delegates to `report-generator` skill in correctness mode.*

Analyze test results against the plan's testability statements:
- For each module: does its test result match the plan's specification?
- Flag any gaps between spec and implementation
- For math-heavy modules: check numerical error bounds, convergence behavior
- For software modules: verify edge cases and contract violations

**Output:**
- `reports/correctness.md` — detailed analysis
- Terminal summary — key findings and any failures

---

### Step 6: Efficiency Report
*Delegates to `report-generator` skill in efficiency mode.*

Reason about complexity and performance:
- Time/space complexity per module (Big-O for algorithms, profiling for I/O)
- Identify top 1–3 highest-leverage optimization targets
- For math modules: numerical efficiency (convergence rate, stability)
- For software modules: algorithmic improvements, caching opportunities

**Output:**
- `reports/efficiency.md` — detailed analysis with recommendations
- Terminal summary — key bottlenecks and next steps

---

### Step 7: Conclude
Synthesize the full implementation:
- What was built and why
- Key design decisions and trade-offs
- Equations, algorithms, or architectural patterns used
- Known limitations and future work

**Output:** Written conclusion, user confirms completion.

---

## Helper Skill: `test-runner`

**Purpose:** Implement modules with adaptive testing and transparent retry logic.

**Inputs (from context):**
- Plan's module list and testability statements
- Task complexity classification (math-heavy vs. software)

**Behavior:**

1. **Complexity detection:** Analyze the plan to determine if unit tests alone suffice or if integration tests are needed
   - Simple tasks (single module, no cross-module state): unit-only
   - Complex tasks (multiple modules, state sharing, external dependencies): unit + integration

2. **Module-by-module implementation:**
   - Implement one module
   - Write tests matching the plan's testability statement
   - Run tests immediately

3. **Failure handling:**
   - On test failure: show attempt number, error message, and reasoning for the retry
   - Retry with a fix attempt
   - Track consecutive identical errors

4. **Termination conditions:**
   - **Success:** all tests pass → move to next module
   - **Exhausted retries:** 3 attempts reached → pause and ask user
   - **Stagnation:** same error appears in two consecutive attempts → pause and ask user
   - **User guidance:** if paused, wait for user input before resuming

**Outputs:**
- Per-module pass/fail status (stored in context)
- Attempt logs with reasoning (shown to user)
- Final implementation code

---

## Helper Skill: `report-generator`

**Purpose:** Generate correctness and efficiency reports, with context-aware analysis.

**Inputs (from context):**
- Plan's testability statements and complexity estimates
- Module test results from `test-runner`
- Task domain classification (math-heavy vs. software)
- Implementation code

**Correctness Mode:**

1. **Map test results to plan:**
   - For each module: does its test result satisfy the plan's testability statement?
   - Flag any mismatches

2. **Context-aware analysis:**
   - **Math-heavy modules:** check numerical error bounds, convergence behavior, stability
   - **Software modules:** verify edge cases, contract violations, boundary conditions

3. **Output:**
   - `reports/correctness.md` — detailed analysis with pass/fail per module
   - Terminal summary — key findings, any failures, confidence level

**Efficiency Mode:**

1. **Complexity analysis:**
   - **Algorithms:** Big-O time/space complexity per module
   - **I/O-bound code:** profiling hints and bottleneck identification
   - **Math modules:** convergence rate, numerical efficiency

2. **Optimization targets:**
   - Identify top 1–3 highest-leverage improvements
   - Explain why each is high-impact
   - Suggest concrete next steps

3. **Output:**
   - `reports/efficiency.md` — detailed analysis with recommendations
   - Terminal summary — key bottlenecks and priority order

---

## Data Flow

```
User Request
    ↓
[Step 1: Understand] → documented understanding
    ↓
[Step 2: Clarify] → clarified assumptions
    ↓
[Step 3: Plan] → written plan (modules, testability, complexity)
    ↓
[Step 4: Code + Test] → test-runner → pass/fail per module
    ↓
[Step 5: Correctness Report] → report-generator (correctness mode) → correctness.md + terminal
    ↓
[Step 6: Efficiency Report] → report-generator (efficiency mode) → efficiency.md + terminal
    ↓
[Step 7: Conclude] → written conclusion
    ↓
Complete
```

---

## Testing Strategy

Each skill is tested independently:

**`dev-workflow` orchestrator:**
- Test that steps execute in order
- Test that context flows correctly between steps
- Test that helper skills are invoked at the right points

**`test-runner`:**
- Test unit-only detection (simple task)
- Test unit+integration detection (complex task)
- Test retry logic: success on first attempt, success on retry, stagnation detection, exhaustion
- Test pause-and-ask behavior when stuck

**`report-generator`:**
- Test correctness mode: map test results to testability statements, flag mismatches
- Test efficiency mode: identify bottlenecks, suggest optimizations
- Test context-aware analysis: math vs. software module handling
- Test file output: verify `reports/correctness.md` and `reports/efficiency.md` are created

---

## Error Handling

**In `test-runner`:**
- Retry with transparency: show each attempt's reasoning
- Stagnation detection: stop if same error repeats twice
- Exhaustion: stop after 3 attempts
- Pause and ask: wait for user guidance before resuming

**In `report-generator`:**
- Missing testability statements: flag as incomplete plan
- Test result mismatches: report as correctness gap
- Unanalyzable complexity: note as "requires profiling" and suggest next steps

**In orchestrator:**
- If any step fails: pause and ask user before continuing
- If helper skill fails: report error and offer to retry or skip

---

## Success Criteria

- All 8 steps execute in order without user intervention (except clarifications and pauses)
- Correctness report accurately maps test results to plan testability statements
- Efficiency report identifies real bottlenecks with actionable recommendations
- Both reports are written to files and summarized in terminal
- Retry logic with transparency works as specified (3 attempts max, stagnation detection)
- User can pause at any step and resume without losing context

---

## Known Limitations & Future Work

- **No cross-module refactoring:** if a module's test passes but a later integration test fails, the skill pauses rather than attempting cross-module fixes
- **No performance profiling:** efficiency analysis is based on code reasoning, not runtime profiling (could be added later)
- **No rollback:** if a module implementation breaks earlier tests, the skill pauses rather than auto-reverting
- **Math module detection:** currently manual (user specifies in task description); could be automated with keyword detection

