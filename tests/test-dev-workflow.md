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

- Verify: All 8 steps execute in order, context flows between steps

### Scenario 2: Pause on Ambiguity
- User request: "Build a data pipeline"
- Expected: Step 2 (Clarify) asks "What data format?" and waits for answer
- Verify: Workflow pauses, resumes after user input

### Scenario 3: Pause on Test Failure (Exhausted)
- Module implementation fails all 3 attempts
- Expected: Step 4 pauses, asks user "Module stuck. What next?"
- Verify: Workflow pauses, resumes after user input
