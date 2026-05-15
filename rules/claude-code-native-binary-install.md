# Fix: `claude native binary not installed`

`@anthropic-ai/claude-code` ships a small JS launcher plus a
platform-specific native binary delivered as an **optional dependency**
(e.g. `@anthropic-ai/claude-code-darwin-arm64`). On first install a
`postinstall` script (`install.cjs`) places the binary so `claude` can
exec it. If either step is skipped you get:

```
Error: claude native binary not installed.
Run the postinstall manually (adjust path for local vs global install):
  node node_modules/@anthropic-ai/claude-code/install.cjs
```

## Why it happens

| Cause | Trigger |
| --- | --- |
| Postinstall not run | `npm i --ignore-scripts`, `pnpm` with default build-script gate, `yarn --ignore-scripts` |
| Optional dep not downloaded | `npm i --omit=optional`, `--no-optional`, CI with `NPM_CONFIG_OPTIONAL=false` |
| **pnpm ≥ 10 build-script approval gate** | pnpm now blocks postinstalls by default and prints `Ignored build scripts: @anthropic-ai/claude-code` |

The pnpm-10 case is the most common and is **not** fixed by
`--ignore-scripts=false` alone — pnpm still requires the package to be
on the `onlyBuiltDependencies` allow-list.

## Fix (pnpm ≥ 10, global install)

Pick one:

**A. Approve the build script, then rebuild.**
```sh
pnpm config set onlyBuiltDependencies '["@anthropic-ai/claude-code"]' --global
pnpm config set ignoredBuiltDependencies '[]' --global   # clear prior "No" answer
pnpm rebuild -g @anthropic-ai/claude-code
```

**B. Run the postinstall manually.**
```sh
node "$(pnpm root -g)/@anthropic-ai/claude-code/install.cjs"
```

**C. Reinstall with the allow-list inline.**
```sh
pnpm add -g @anthropic-ai/claude-code \
  --config.onlyBuiltDependencies='["@anthropic-ai/claude-code"]'
pnpm rebuild -g @anthropic-ai/claude-code
```

> `pnpm approve-builds -g` only works if there is a pending approval —
> once you've answered "No" the package is recorded in
> `ignoredBuiltDependencies` and `approve-builds` reports
> "There are no packages awaiting approval". Clear that key first.

## Fix (npm)

```sh
npm i -g @anthropic-ai/claude-code            # no --ignore-scripts, no --omit=optional
# if it errors with ENOTEMPTY on a half-installed dir:
rm -rf "$(npm root -g)/@anthropic-ai/claude-code" \
       "$(npm root -g)/@anthropic-ai/.claude-code-"*
npm i -g @anthropic-ai/claude-code
```

## Fix (yarn classic / berry)

```sh
yarn global add @anthropic-ai/claude-code     # ensure scripts + optional deps are enabled
```

## Verify

```sh
claude --version
```

## Notes

- Don't commit `--ignore-scripts` or `--omit=optional` to project-level
  `.npmrc` / `.pnpmrc` if the project (or its devtools) needs Claude Code.
- In CI use `pnpm install --config.onlyBuiltDependencies='["@anthropic-ai/claude-code"]'`
  or run `node node_modules/@anthropic-ai/claude-code/install.cjs` after install.
- The companion script `scripts/install-claude-code-pnpm.sh` automates
  the pnpm path.
