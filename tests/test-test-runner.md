# Test-Runner Skill Scenarios

## Scenario 1: Basic Test Execution
**Given** a user invokes the test-runner skill with a valid test file path
**When** the skill executes the tests
**Then** the skill returns a summary of passed/failed tests with exit code 0 on success

## Scenario 2: Test Failure Handling
**Given** a user runs tests that contain failing assertions
**When** the skill executes the tests
**Then** the skill reports which tests failed, provides error messages, and returns non-zero exit code

## Scenario 3: Invalid Test File
**Given** a user provides a path to a non-existent or invalid test file
**When** the skill attempts to execute
**Then** the skill returns an error message and exits gracefully without crashing

## Scenario 4: Multiple Test Files
**Given** a user specifies a directory containing multiple test files
**When** the skill executes all tests in that directory
**Then** the skill aggregates results and reports total counts of passed/failed/skipped tests

## Scenario 5: Test Output Formatting
**Given** tests complete execution
**When** the skill formats the output
**Then** the output is human-readable with clear test names, status indicators, and timing information
