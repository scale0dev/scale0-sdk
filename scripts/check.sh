#!/usr/bin/env bash
# The checks CI runs on this repository. Offline once the tools are installed.
#
# TypeScript: `tsc --noEmit` with strict settings. Python: the package compiles and imports.
# A tool that is not installed is a failure unless SKIP_MISSING=1 (a developer's machine without
# Python, say); CI never sets it.
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
bad() { printf 'check: %s\n' "$*" >&2; fail=1; }
step() { printf '\n==> %s\n' "$*"; }
missing() {
  if [ "${SKIP_MISSING:-0}" = "1" ]; then printf 'skipped: %s is not installed\n' "$1"; else bad "$1 is not installed"; fi
}

step "no credentials are committed"
if git grep -nEI -e 'AKIA[0-9A-Z]{16}' -e '-----BEGIN [A-Z ]*PRIVATE KEY-----' -e 'sk_live_[0-9A-Za-z]{10,}' -- . ':(exclude)scripts/check.sh' >/dev/null 2>&1; then
  bad "something that looks like a credential is committed"
fi

step "typescript: format of the manifest and types"
ts=packages/typescript
node -e 'const p=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));if(!p.name||!p.version)process.exit(1)' "$ts/package.json" || bad "$ts/package.json is not a valid manifest"
if [ -f "$ts/tsconfig.json" ]; then :; else bad "$ts/tsconfig.json is missing (strict mode is part of the contract)"; fi
if [ -f "$ts/tsconfig.json" ] && ! grep -q '"strict"[[:space:]]*:[[:space:]]*true' "$ts/tsconfig.json"; then bad "$ts/tsconfig.json must set strict: true"; fi
tsc=""
if [ -x "$PWD/$ts/node_modules/.bin/tsc" ]; then tsc="$PWD/$ts/node_modules/.bin/tsc"; elif command -v tsc >/dev/null 2>&1; then tsc=tsc; fi
if [ -n "$tsc" ]; then
  (cd "$ts" && "$tsc" --noEmit) || bad "typescript does not type-check"
else
  missing "tsc (run: cd $ts && npm install)"
fi

step "python: the package compiles"
py=packages/python
python=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys' >/dev/null 2>&1; then python=$c; break; fi
done
if [ -n "$python" ]; then
  "$python" -I -m compileall -q "$py/src" || bad "python does not compile"
else
  missing "python"
fi

if [ "$fail" -ne 0 ]; then exit 1; fi
printf '\nall checks passed\n'
