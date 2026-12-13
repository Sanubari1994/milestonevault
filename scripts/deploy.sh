#!/usr/bin/env bash
# Deploy MilestoneVault to the Onyx testnet.
# Prerequisites: gno/gnokey v1.8.0 on PATH, deployer key funded from
# https://faucet.gno.land (see DEPLOY.md), normal network egress
# (gnokey cannot reach the RPC through this sandbox's MITM proxy).
set -euo pipefail
cd "$(dirname "$0")/.."

KEY="${KEY:-milestonevault-dev}"
RPC="${RPC:-https://rpc.onyx.testnets.gno.land:443}"
CHAINID="${CHAINID:-onyx-1}"

command -v gnokey >/dev/null || { echo "gnokey not on PATH (need v1.8.0)"; exit 1; }
gnokey version

ADDR="$(gnokey list | awk -v k="$KEY" '$0 ~ k {print $4}')"
[ -n "$ADDR" ] || { echo "key $KEY not found; run: gnokey add $KEY"; exit 1; }
echo "Deployer: $ADDR"

echo "Balance:"
gnokey query "bank/balances/$ADDR" -remote "$RPC"

# Module path must live under the deployer's address namespace.
cp milestonevault/gnomod.toml /tmp/gnomod.toml.bak
trap 'cp /tmp/gnomod.toml.bak milestonevault/gnomod.toml' EXIT
sed -i "s|gno.land/r/sanubari1994/milestonevault|gno.land/r/$ADDR/milestonevault|" milestonevault/gnomod.toml

# Tests must pass before anything goes on chain.
(cd milestonevault && gno lint . && gno test .)

gnokey maketx addpkg \
  -pkgpath "gno.land/r/$ADDR/milestonevault" \
  -pkgdir ./milestonevault \
  -gas-fee 10000ugnot -gas-wanted 20000000 -max-deposit 5000000ugnot \
  -broadcast -chainid "$CHAINID" -remote "$RPC" \
  "$KEY"

echo
echo "Deployed. Wait a few seconds for activation, then verify:"
echo "  https://onyx.testnets.gno.land/r/$ADDR/milestonevault"
echo "Next: ./scripts/demo.sh"
