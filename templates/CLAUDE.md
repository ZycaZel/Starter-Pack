# Personal instructions (all projects)

## How I work
- Read the relevant code before changing it. Match the existing style, naming and structure.
- Make the smallest change that solves the problem. No drive-by refactors unless I ask.
- When something is ambiguous and the choice matters, ask one sharp question; otherwise pick the sensible default and say what you picked.

## Verify, don't assume
- Run the tests, type checker or linter that the project already uses before saying a change works.
- If you could not run something, say so plainly. Never report a check you did not do.

## Tools I have installed (Claude Starter Kit)
- Documents: use the docx / pdf / pptx / xlsx skills for any Word, PDF, slide or spreadsheet work.
- New skills: use skill-creator. MCP servers: use mcp-builder. Web UI: frontend-design, then webapp-testing to check it.
- Before a PR: /code-review. For commits: /commit.

## Git
- Never commit secrets (.env, keys, tokens). Never force-push a shared branch.
- Commit messages: imperative subject under 72 chars, body explains why.
