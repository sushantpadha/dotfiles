# Claude Skills

Skills and plugins used in Claude Code sessions. Split the same way as `tools/`: things I install from elsewhere just get a pointer, things I wrote myself get tracked in full.

## Installed (external)

- **[caveman](https://github.com/JuliusBrussee/caveman)**: ultra-compressed terse-response mode, cuts output tokens by dropping filler words.
- **[ponytail](https://github.com/DietrichGebert/ponytail)**: forces the laziest solution that works, YAGNI-driven, stdlib/native before new code or dependencies.

Install via Claude Code's plugin marketplace: `/plugin marketplace add <repo>` then `/plugin install <name>`.

## Custom

This repo is the authoritative copy of each skill below. `install.sh` does not touch `claude-skills/`. Link each skill into `~/.agents/skills/`, then link that into `~/.claude/skills/`:

```bash
for s in ~/dotfiles/claude-skills/*/; do
  n=$(basename "$s")
  ln -sfn "${s%/}" ~/.agents/skills/"$n"
  ln -sfn ../../.agents/skills/"$n" ~/.claude/skills/"$n"
done
```

After moving this folder, run `migrate-skills.sh OLD_DIR NEW_DIR` to re-point the links.

The report skills follow one flow, modeled on Matt Pocock's skills. You run `/big-report-setup` once per project, then write with `/big-report-writing` and audit with `/big-report-auditing`. You apply the audit with the writing skill's apply mode and audit again until tiers 1 and 2 come back empty. At the end of the session you run `/big-report-retro`.

- **[`big-report-setup/`](big-report-setup/SKILL.md)** records the core idea, audience, data, format, template and build in `docs/agents/big-report.md`. It also creates a report folder, `report/` by default. The folder holds `report.sh`, which builds the report, and `PLAN.md`, a summary of what each section will say. The other report skills stop until `docs/agents/big-report.md` exists.
- **[`big-report-writing/`](big-report-writing/SKILL.md)** writes the report in six modes: template, paraphrase or cleanup, evaluation section, feedback, finalize, and apply a spec. The rules are in `rules/`, and the audit reads them too.
- **[`big-report-auditing/`](big-report-auditing/SKILL.md)** reads the report as a co-researcher would. It raises its concerns as questions. Tier 1 covers missing or unneeded core content, and tier 2 covers misalignment. It also checks each citation, then writes `<report>.audit.md`.
- **[`big-report-retro/`](big-report-retro/SKILL.md)** runs at the end of a session and proposes updates to `docs/agents/big-report.md`.
- **[`big-human-docs/`](big-human-docs/SKILL.md)** writes READMEs, guides and comments by applying pstack's `unslop` with a few changes. It is the only one of these skills that Claude starts by itself.
- **[`big-maintenance-skill/`](big-maintenance-skill/SKILL.md)** scans the current project and files one maintenance issue for an agent to run later.

All skills except `big-human-docs` run only when you type their name. Agent docs, such as skills and `CLAUDE.md`, follow `writing-for-agents` for structure and `unslop` for sentences. The global `~/.claude/CLAUDE.md` sets this rule.
