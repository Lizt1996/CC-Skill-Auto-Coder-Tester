---
name: report-generator
description: Generates correctness and efficiency reports by mapping test results to plan testability statements and analyzing code complexity
---

# report-generator Skill

## Purpose

The report-generator skill analyzes code modules against their planned testability statements and generates two types of reports:

1. **Correctness Mode**: Maps test results to plan testability statements, identifies gaps between specification and implementation
2. **Efficiency Mode**: Analyzes time/space complexity, identifies optimization bottlenecks, and suggests concrete improvements

## Inputs

- **mode**: `"correctness"` or `"efficiency"` - determines report type
- **plan_testability**: Array of testability statements from the plan (e.g., "Module A correct if test_a passes")
- **test_results**: Object mapping test names to results (PASS/FAIL) or numerical values
- **modules**: Array of module objects with:
  - `name`: Module identifier
  - `complexity`: Time complexity notation (e.g., "O(n)", "O(n²)")
  - `implementation`: Code snippet or description
  - `type`: "math" or "software" - determines analysis approach
- **error_bounds** (optional): For math modules, acceptable error thresholds

## Outputs

### Correctness Mode Output

**correctness.md** file containing:
- Status summary for each module (✓ PASS or ✗ FAIL)
- Match between plan testability and actual test results
- Gap detection: flags where tests fail despite plan expectations
- For math modules: numerical analysis showing whether results fall within acceptable bounds
- Overall correctness assessment

### Efficiency Mode Output

**efficiency.md** file containing:
- Complexity analysis for each module
- Ranked list of bottlenecks (top 1-3 optimization targets)
- For each bottleneck:
  - Current complexity
  - Concrete optimization suggestion
  - Expected improvement
- Implementation notes specific to module type (math vs. software)

## Correctness Mode Logic

1. **Parse Plan Testability**: Extract test conditions from plan statements
   - Pattern: "Module X correct if [test_name] [condition]"
   - For math: "Module X correct if [metric] [operator] [threshold]"

2. **Map to Test Results**: Match plan conditions against actual test outcomes
   - PASS: Test result matches plan expectation
   - FAIL: Test result contradicts plan expectation
   - Gap: Plan statement exists but no corresponding test result

3. **Generate Report**:
   - For each module, output: `[Status] Module [Name]: [Result] ([reason])`
   - Flag gaps with explanation
   - For math modules, include numerical analysis (e.g., "error 0.005 < threshold 0.01")

4. **Context-Aware Analysis**:
   - **Math modules**: Validate numerical bounds, check precision
   - **Software modules**: Validate boolean test pass/fail status

## Efficiency Mode Logic

1. **Analyze Complexity**: Extract or infer time/space complexity for each module
   - Parse complexity notation (O(n), O(n²), O(log n), etc.)
   - Identify worst-case scenarios

2. **Identify Bottlenecks**: Rank modules by complexity
   - Select top 1-3 modules with highest complexity
   - Prioritize O(n²) and worse over linear/logarithmic

3. **Generate Optimization Suggestions**:
   - **For O(n²) nested loops**: Suggest hash map, set, or sorting approach
   - **For O(n log n)**: Suggest if linear alternative exists
   - **For math modules**: Suggest algorithmic improvements (e.g., closed-form solutions, approximations)
   - **For software modules**: Suggest data structure changes, caching, or algorithm swaps

4. **Output Format**:
   - List each bottleneck with current complexity
   - Provide concrete, actionable recommendation
   - Estimate expected complexity after optimization
   - Include implementation notes

## Context-Aware Analysis

### Math Modules
- Validate against numerical bounds and error thresholds
- Check precision and numerical stability
- Report on convergence properties if applicable
- Suggest mathematical optimizations (closed-form solutions, approximations)

### Software Modules
- Analyze algorithmic complexity
- Identify data structure inefficiencies
- Suggest caching, memoization, or parallelization
- Report on space-time tradeoffs
