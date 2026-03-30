# Test Scenarios: report-generator

## Correctness Mode

### Scenario 1: All Tests Pass
- Plan testability: "Module A correct if test_a passes"
- Test result: test_a PASS
- Expected: Report shows "✓ Module A: PASS (matches plan)"
- Verify: correctness.md created, terminal summary shown

### Scenario 2: Test Fails (Contradiction)
- Plan testability: "Module B correct if test_b passes"
- Test result: test_b FAIL
- Expected: Report shows "✗ Module B: FAIL (contradicts plan)"
- Verify: correctness.md flags the contradiction between plan and implementation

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
