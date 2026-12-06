# Project General Template — AI Agent Working Rules
#
# Place this file in the project root and adapt it before use.
# Replace all {{placeholders}} with actual project values before use.

## Mandatory Local Git Auto-Commit

Every project keeps a **local-only** Git history, maintained automatically by the helper script.

- The script performs `git init` automatically on first run (no remote is ever added),
  then mirrors nothing — it commits directly in the project root.
- After each completed task, finish the edits and verification first, then run:

  `powershell -ExecutionPolicy Bypass -File .\tools\auto-commit.ps1 -Message "<short description of the change>"`

- Run the script even if there are no file changes (safe no-op).
- It stages all changes (`git add -A`) and creates a local commit when needed.
  Commit message format: `chore: <description> (<timestamp>)`, or `chore: auto-commit <timestamp>` when no description is given.
- **Never push to a remote and never add a remote** for this workflow; the history stays local only.
- After source code changes, do not run the auto-commit **before** compilation/testing;
  the repository must receive the final verified state.
- If the commit fails, diagnose the failure before retrying.
- Before reporting the task as complete, ensure the local commit was created or clearly report the reason for the failure.

## Python Code Standards

If the project uses Python, follow these standards:

- Python >= 3.10
- Follow PEP8; use ruff for linting and black for formatting
- All functions must have parameter and return type annotations
- Use dataclasses for complex business data
- Use pathlib for paths consistently
- Do not use empty except blocks, mutable default values, or pinyin naming
- Core logic should have pytest tests

See CLAUDE.md in the project root for detailed standards.

## Git Commit Standards (Recommended)

Use Conventional Commits format:

- `feat:` new feature
- `fix:` bug fix
- `docs:` documentation
- `refactor:` refactoring
- `test:` tests
- `chore:` chores

Example: `feat: add user login API`