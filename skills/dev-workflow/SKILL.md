---
name: dev-workflow
description: "Use when starting a structured development task requiring planning, testing, and analysis"
---

# dev-workflow Orchestrator Skill

## Purpose

The dev-workflow skill orchestrates a complete 8-step development workflow for structured tasks. It guides you through understanding requirements, planning implementation, executing code with tests, and analyzing correctness and efficiency.

## Workflow Steps

### Step 1: Understand
Extract and document:
- **Goal**: What is the primary objective?
- **Constraints**: Time, resources, technical limitations?
- **Domain**: What problem space are we in?

Output a brief summary of the task context.

### Step 2: Clarify
Ask clarifying questions one at a time until the task is fully specified:
- Confirm edge cases
- Validate assumptions
- Resolve ambiguities
- Ensure acceptance criteria are clear

Pause after each question and wait for user response before proceeding.

### Step 3: Plan
Write a structured implementation plan containing:
- **Modules**: List of components/functions to implement
- **Testability Statements**: For each module, define what "correct" means
- **Complexity Analysis**: Estimated time/effort for each module
- **Integration Points**: How modules connect

Format as a numbered list with clear dependencies.

### Step 4: Code + Test
Delegate to the `test-runner` skill:
- Implement modules according to plan
- Write tests for each testability statement
- Run tests with complexity detection
- Retry on failures with intelligent backoff

Provide test-runner with the plan and accept its implementation report.

### Step 5: Correctness Report
Delegate to the `report-generator` skill in correctness mode:
- Map test results to testability statements
- Identify gaps or failures
- Verify all acceptance criteria met
- Output correctness assessment

### Step 6: Efficiency Report
Delegate to the `report-generator` skill in efficiency mode:
- Analyze code complexity against plan estimates
- Identify optimization opportunities
- Review resource usage
- Output efficiency assessment

### Step 7: Conclude
Synthesize the full implementation:
- Summarize what was built
- Highlight key decisions
- Note any deviations from plan
- Present both correctness and efficiency findings

### Step 8: Complete
Confirm with user:
- Ask if implementation meets requirements
- Offer to iterate if needed
- Prepare for deployment or next phase

## Error Handling

- **Clarification Loop**: If Step 2 reveals missing information, loop back to gather more details
- **Test Failures**: If Step 4 tests fail, pause and ask user for guidance before retrying
- **Report Issues**: If Step 5 or 6 reports problems, loop back to Step 4 for fixes
- **User Rejection**: If Step 8 user is unsatisfied, return to Step 3 or 4 as appropriate

## Pause/Resume Logic

- Pause after each step to present findings
- Wait for user confirmation before proceeding to next step
- Allow user to request changes or clarifications at any point
- Resume from last completed step if interrupted

## Integration with Other Skills

- **test-runner**: Handles Step 4 (Code + Test)
- **report-generator**: Handles Steps 5 and 6 (Correctness and Efficiency Reports)
- **writing-plans**: Can be used before Step 3 for complex planning
- **systematic-debugging**: Can be invoked if Step 4 encounters unexpected failures
