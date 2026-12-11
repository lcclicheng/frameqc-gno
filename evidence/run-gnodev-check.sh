#!/usr/bin/env bash
# Local-only gnodev verification: deploy frameqc to an in-memory dev chain,
# fetch the gnoweb Render page, and query Render("") via RPC. No wallet is
# created and nothing touches any testnet.
set -u
export PATH="$HOME/.gno/bin:$PATH"
export GNOROOT="$HOME/workspace/gnome-tavern/toolchain/gno-src"
cd "$HOME/workspace/gnome-tavern/frameqc" || exit 1

gnodev local -no-examples -root "$GNOROOT" \
  -web-listener 127.0.0.1:18888 -node-rpc-listener 127.0.0.1:26657 . \
  > evidence/gnodev.log 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null' EXIT

for i in $(seq 1 30); do
  if curl -s -m 2 -o /dev/null http://127.0.0.1:18888/r/frameqc; then break; fi
  sleep 1
done

{
  echo "# gnodev local Render check — $(date -u +%FT%TZ)"
  echo
  echo "## HTTP status"
  curl -s -m 5 -o evidence/render-page.html -w 'GET http://127.0.0.1:18888/r/frameqc -> %{http_code}\n' http://127.0.0.1:18888/r/frameqc
  echo
  echo "## Page title"
  grep -o '<title>[^<]*</title>' evidence/render-page.html | head -1
  echo
  echo "## Render(\"\") via gnokey query vm/qeval (local dev chain, no key)"
  gnokey query vm/qeval -remote http://127.0.0.1:26657 \
    -data 'gno.land/r/frameqc.Render("")' 2>&1
  echo
  echo "## WorkCount() via qeval"
  gnokey query vm/qeval -remote http://127.0.0.1:26657 \
    -data 'gno.land/r/frameqc.WorkCount()' 2>&1
} | tee evidence/render-local.txt
