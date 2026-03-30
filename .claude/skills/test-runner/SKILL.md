---
name: test-runner
description: Use when executing tests with complexity detection, module-by-module implementation, and intelligent retry logic
---

# Test-Runner Skill

## Purpose

The test-runner skill automates test execution with intelligent complexity detection and failure handling. It:
- Detects task complexity (simple = unit tests only, complex = unit + integration tests)
- Implements modules one at a time with focused test execution
- Retries on failure with transparent reasoning
- Stops on stagnation (same error twice) or exhaustion (3 attempts max)

## Inputs

- **test_file_path**: Path to test file or directory containing tests
- **complexity_hint** (optional): Explicit complexity level ("simple" or "complex") to override auto-detection
- **max_retries** (optional): Maximum retry attempts (default: 3)

## Outputs

- **test_summary**: Human-readable report with passed/failed/skipped counts
- **exit_code**: 0 on success, non-zero on failure
- **error_details**: Detailed error messages for failed tests
- **timing_info**: Execution time for each test module

## Complexity Detection Logic

1. **Scan test file** for test markers:
   - Unit test indicators: `test_`, `_test.js`, `_test.py`, `describe()` blocks
   - Integration test indicators: `integration`, `e2e`, `end-to-end`, database/API calls

2. **Classify as:**
   - **Simple**: Only unit tests detected → run all tests in single pass
   - **Complex**: Integration tests detected → run unit tests first, then integration tests separately

3. **If complexity_hint provided**: Use hint instead of auto-detection

## Module Implementation Loop Logic

### For Simple Tasks:
1. Execute all tests in single pass
2. Report results
3. If all pass → DONE
4. If failures → proceed to Retry/Termination logic

### For Complex Tasks:
1. **Phase 1 - Unit Tests**: Execute unit tests only
   - If failures → proceed to Retry/Termination logic
   - If pass → continue to Phase 2

2. **Phase 2 - Integration Tests**: Execute integration tests
   - If failures → proceed to Retry/Termination logic
   - If pass → DONE

3. **Module Focus**: When retrying, focus on the failing module (unit or integration) rather than re-running all tests

## Retry/Termination Logic

### Retry Conditions:
- **Attempt 1**: Initial execution fails
- **Attempt 2**: Retry with same error → check for stagnation
- **Attempt 3**: Final attempt if error changed

### Termination Conditions:

**STOP on Stagnation:**
- Same error appears in Attempt 1 and Attempt 2
- Report: "Test stagnated with repeated error: [error message]"
- Exit with non-zero code

**STOP on Exhaustion:**
- 3 attempts completed without success
- Report: "Max retries (3) exhausted"
- Exit with non-zero code

**STOP on Success:**
- All tests pass in current phase
- Report: "All tests passed"
- Exit with code 0

### Transparent Reasoning:
- Log each attempt number and phase
- Show error message from previous attempt
- Explain why retry is happening or why stopping
- Include timing for each attempt

## Example Execution Flow

**Input:** `test_file_path: "tests/app.test.js"`

**Execution:**
```
[Complexity Detection] Scanning tests/app.test.js...
→ Found: 15 unit tests, 3 integration tests
→ Classified as: COMPLEX

[Phase 1 - Unit Tests] Attempt 1/3
→ Running: tests/app.test.js (unit tests only)
→ Result: 12 passed, 3 failed
→ Error: "TypeError: Cannot read property 'config' of undefined"

[Phase 1 - Unit Tests] Attempt 2/3
→ Previous error: "TypeError: Cannot read property 'config' of undefined"
→ Running: tests/app.test.js (unit tests only)
→ Result: 12 passed, 3 failed
→ Error: "TypeError: Cannot read property 'config' of undefined"
→ STAGNATION DETECTED: Same error in consecutive attempts
→ STOPPING

[Summary]
Status: FAILED
Phase: Unit Tests
Attempts: 2/3
Exit Code: 1
```

## Notes

- Test output must be human-readable with clear test names and status indicators
- Timing information should be included for performance analysis
- Invalid or non-existent test files should exit gracefully with descriptive error
- Multiple test files in a directory are aggregated into a single report
- Skipped tests are tracked separately from passed/failed counts
