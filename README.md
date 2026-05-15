# workspace

Reusable rules, templates, and scripts intended to be shared publicly.

## Structure
- `rules/` — reusable rules and standards
- `templates/` — reusable templates
- `scripts/` — optional helper scripts

## Highlights
- `rules/claude-code-native-binary-install.md` — fix for
  `claude native binary not installed` (pnpm ≥ 10, npm, yarn).
- `scripts/install-claude-code-pnpm.sh` — installs
  `@anthropic-ai/claude-code` globally via pnpm and works around the
  pnpm-10 build-script approval gate.

## License
See `LICENSE`.
