# Test Scenarios: test-runner

## Scenario 1: Complexity Detection (Simple Task)
**Given** a plan with 1 module, no cross-module state, no external dependencies
**When** test-runner analyzes the plan
**Then** output contains "Classified as: SIMPLE" and "unit tests only"

## Scenario 2: Complexity Detection (Complex Task)
**Given** a plan with 3 modules, cross-module state, and external API dependency
**When** test-runner analyzes the plan
**Then** output contains "Classified as: COMPLEX" and "unit + integration tests"

## Scenario 3: Retry Success (2nd Attempt)
**Given** a module fails on attempt 1 with error "TypeError: x is undefined"
**When** test-runner retries on attempt 2 and the module passes
**Then** output shows:
- "Attempt 1/3: FAIL — TypeError: x is undefined"
- "Attempt 2/3: PASS"
- Moves to next module

## Scenario 4: Stagnation Detection
**Given** a module fails on attempt 1 with error "TypeError: x is undefined"
**When** test-runner retries on attempt 2 with the same error
**Then** output shows:
- "Attempt 1/3: FAIL — TypeError: x is undefined"
- "Attempt 2/3: FAIL — TypeError: x is undefined"
- "STAGNATION DETECTED: Same error in consecutive attempts"
- "STOPPING"
- Pauses and asks user for guidance

## Scenario 5: Exhaustion (3 Attempts)
**Given** a module fails with different errors on each attempt
**When** test-runner completes 3 attempts without success
**Then** output shows:
- "Attempt 1/3: FAIL — Error A"
- "Attempt 2/3: FAIL — Error B"
- "Attempt 3/3: FAIL — Error C"
- "Max retries (3) exhausted"
- Pauses and asks user for guidance
