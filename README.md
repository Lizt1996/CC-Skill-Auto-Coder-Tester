# CC-Skill-Auto-Coder-Tester

A collection of Claude Code skills implementing an 8-step automated development workflow: understand → clarify → plan → code+test → correctness report → efficiency report → conclude → complete.

## Skills

| Skill | Description |
|---|---|
| `dev-workflow` | Orchestrator: drives all 8 steps, delegates to helper skills |
| `test-runner` | Adaptive testing with complexity detection and retry logic |
| `report-generator` | Correctness and efficiency analysis reports |

## Install

Clone the repo, then run the install script.

### Mac / Linux

```bash
git clone https://github.com/Lizt1996/CC-Skill-Auto-Coder-Tester.git
cd CC-Skill-Auto-Coder-Tester

# Project-level (only available in current project)
./install.sh

# Global (available in all projects)
./install.sh --global
```

### Windows (PowerShell)

```powershell
git clone https://github.com/Lizt1996/CC-Skill-Auto-Coder-Tester.git
cd CC-Skill-Auto-Coder-Tester

# Project-level
.\install.ps1

# Global
.\install.ps1 --global
```

## Usage

In Claude Code, invoke the main skill:

```
/dev-workflow
```

Claude will guide you through all 8 steps interactively.

## Examples

See [examples/sort_demo/](examples/sort_demo/) for a complete end-to-end run implementing a merge sort for floats, including the generated [correctness](examples/sort_demo/reports/correctness.md) and [efficiency](examples/sort_demo/reports/efficiency.md) reports.

## Docs

See [docs/](docs/) for design documents and implementation notes.
