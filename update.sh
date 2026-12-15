#!/bin/sh

CUR=$(pwd)

CURRENT=$(cd "$(dirname "$0")" || exit;pwd)
echo "${CURRENT}"

cd "${CURRENT}" || exit
git pull --prune
result=$?
if [ $result -ne 0 ]; then
  cd "${CUR}" || exit
  exit $result
fi

cd "${CURRENT}" || exit
result=$?
if [ $result -ne 0 ]; then
  cd "${CUR}" || exit
  exit $result
fi
echo ""
pwd
if ! (disable-checkout-persist-credentials && pnx pnpm@latest self-update && pnpm clean --lockfile && pnpm install -r && pnpm up -r --include-github-actions -L && pnpm audit --fix override && pnpm up -r && pnpm lint-fix && pnpm build && pnpm install -r --no-frozen-lockfile); then
  cd "${CUR}" || exit
  exit 1
fi

if ! (cd "${CURRENT}"/src-tauri || exit && cargo update && cargo fmt && cargo clippy && cargo build); then
  cd "${CUR}" || exit
  exit $result
fi
echo ""
pwd

if ! (cd "${CURRENT}" || exit && pnpm build && pnpm tauri build --ci && git commit -am "Bumps node modules" && git push); then
  cd "${CUR}" || exit
  exit 1
fi

if ! (rm -rf "${CURRENT}"/src-tauri/target); then
  cd "${CUR}" || exit
  exit 1
fi

cd "${CUR}" || exit
