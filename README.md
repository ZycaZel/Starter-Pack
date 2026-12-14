# Claude starter kit

Installs the useful parts of Anthropic's five public repos into your own Claude Code, through Claude Code's
plugin system, so everything stays updatable (`claude plugin marketplace update`).

```bash
git clone https://github.com/ZycaZel/Starter-Pack.git && cd Starter-Pack
./install.sh            # core + dev (recommended)
./install.sh --all      # + builder + lab
./install.sh --dry-run  # show the commands, change nothing
```

| Pack | What you get | From |
| --- | --- | --- |
| core | docx, pdf, pptx, xlsx skills (the ones behind Claude's file creation), skill-creator, mcp-builder, frontend-design, webapp-testing, and more | anthropics/skills |
| dev | /code-review, /commit, feature-dev, pr-review-toolkit, security-guidance, hookify | anthropics/claude-code marketplace |
| builder | claude-api skill, agent-sdk-dev, plugin-dev | both |
| lab | cookbook, quickstarts and courses cloned to ~/claude-lab, with a CLAUDE.md that tells Claude to use them as reference | the other three repos |

It also installs `templates/CLAUDE.md` as `~/.claude/CLAUDE.md` if you have none (never overwrites).
Re-running is safe. Tested on Claude Code 2.1.346: all 11 plugins installed and enabled.

Needs git and Claude Code (`curl -fsSL https://claude.ai/install.sh | bash`). `guide.html` is the illustrated guide: open it in a browser.
