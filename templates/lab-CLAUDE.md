# Claude lab

This folder holds Anthropic's public learning repos. Use them as the reference before writing anything from scratch.

- `anthropic-cookbook/` — ~100 runnable notebooks. `registry.yaml` lists every one with a title. Start there to find a pattern
  (tool use, RAG, agents, prompt caching, extended thinking, Agent SDK, Managed Agents, evals).
- `claude-quickstarts/` — complete apps: customer-support-agent, financial-data-analyst, computer-use-demo,
  browser-use-demo, autonomous-coding, pr-review-crew, managed-agents/*.
- `courses/` — five courses, in order: anthropic_api_fundamentals → prompt_engineering_interactive_tutorial →
  real_world_prompting → prompt_evaluations → tool_use. The notebooks favor old cheap models; swap in a current one.

When I ask "how do I do X with Claude", search these first (grep registry.yaml and READMEs), cite the file you used,
and adapt it rather than inventing a pattern. Model IDs in old notebooks are outdated: use current ones.
