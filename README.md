# Claude starter kit

Installs the useful parts of Anthropic's five public repos into your own Claude Code, through Claude Code's
plugin system, so everything stays updatable (`claude plugin marketplace update`).

**macOS / Linux**

```bash
git clone https://github.com/ZycaZel/Starter-Pack.git && cd Starter-Pack
./install.sh            # core + dev (recommended)
./install.sh --all      # + builder + lab
./install.sh --dry-run  # show the commands, change nothing
```

**Windows (PowerShell)**, one line at a time:

```powershell
git clone https://github.com/ZycaZel/Starter-Pack.git
cd Starter-Pack
powershell -ExecutionPolicy Bypass -File .\install.ps1          # core + dev
powershell -ExecutionPolicy Bypass -File .\install.ps1 -All     # every pack
```

| Pack | What you get | From |
| --- | --- | --- |
| core | docx, pdf, pptx, xlsx skills (the ones behind Claude's file creation), skill-creator, mcp-builder, frontend-design, webapp-testing, and more | anthropics/skills |
| dev | /code-review, /commit, feature-dev, pr-review-toolkit, security-guidance, hookify | anthropics/claude-code marketplace |
| builder | claude-api skill, agent-sdk-dev, plugin-dev | both |
| lab | cookbook, quickstarts and courses cloned to ~/claude-lab, with a CLAUDE.md that tells Claude to use them as reference | the other three repos |

It also installs `templates/CLAUDE.md` as `~/.claude/CLAUDE.md` if you have none (never overwrites).
Re-running is safe. Tested on Claude Code 2.1.346 with bash and PowerShell 7: all 11 plugins installed and enabled. install.ps1 is plain ASCII and avoids 7-only syntax so Windows PowerShell 5.1 runs it too.

Needs git and Claude Code (macOS/Linux: `curl -fsSL https://claude.ai/install.sh | bash`; Windows: `irm https://claude.ai/install.ps1 | iex`). `guide.html` is the illustrated guide: open it in a browser.
