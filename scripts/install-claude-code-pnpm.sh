#!/usr/bin/env bash
# Install @anthropic-ai/claude-code globally via pnpm, working around
# the pnpm >= 10 build-script approval gate that otherwise leaves the
# native binary unbuilt and prints:
#   Error: claude native binary not installed.
#
# Usage:
#   scripts/install-claude-code-pnpm.sh
#
# Safe to re-run; idempotent.

set -euo pipefail

PKG="@anthropic-ai/claude-code"

if ! command -v pnpm >/dev/null 2>&1; then
  echo "pnpm not found on PATH." >&2
  exit 1
fi

echo "==> Allow-listing $PKG for build scripts (pnpm onlyBuiltDependencies)"
pnpm config set onlyBuiltDependencies "[\"$PKG\"]" --global >/dev/null

# Clear any prior "No" answer recorded by `pnpm approve-builds`,
# otherwise pnpm will keep skipping the postinstall silently.
echo "==> Clearing ignoredBuiltDependencies"
pnpm config set ignoredBuiltDependencies '[]' --global >/dev/null

echo "==> Installing $PKG globally"
pnpm add -g "$PKG"

echo "==> Rebuilding $PKG to trigger the native-binary postinstall"
if ! pnpm rebuild -g "$PKG" 2>/dev/null; then
  # Older pnpm versions do not support `rebuild -g`; fall back to
  # invoking the postinstall directly.
  ROOT="$(pnpm root -g)"
  INSTALL_CJS="$ROOT/$PKG/install.cjs"
  if [ -f "$INSTALL_CJS" ]; then
    echo "==> Running $INSTALL_CJS"
    node "$INSTALL_CJS"
  else
    echo "Could not find $INSTALL_CJS — install may have failed." >&2
    exit 1
  fi
fi

echo "==> Verifying"
claude --version
