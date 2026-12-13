#!/usr/bin/env bash
# Seed a complete demo grant on Onyx and walk it to settlement.
# Needs three funded testnet keys (sponsor = deployer, builder, reviewer);
# missing keys are created and their addresses printed so they can be
# fauceted (https://faucet.gno.land, reCAPTCHA per address).
# Demo shape: 2 milestones (2 + 3 GNOT), quorum 1, disputeHours 0 so the
# release can happen in the same session for the video.
set -euo pipefail
cd "$(dirname "$0")/.."

RPC="${RPC:-https://rpc.onyx.testnets.gno.land:443}"
CHAINID="${CHAINID:-onyx-1}"
SPONSOR_KEY="${SPONSOR_KEY:-milestonevault-dev}"
BUILDER_KEY="${BUILDER_KEY:-milestonevault-builder}"
REVIEWER_KEY="${REVIEWER_KEY:-milestonevault-reviewer}"

addr_of() { gnokey list | awk -v k="$1" '$0 ~ k {print $4}'; }
ensure_key() {
  if [ -z "$(addr_of "$1")" ]; then
    echo "Creating key $1 (testnet only)..."
    gnokey add -nobackup "$1"
  fi
  echo "$1 = $(addr_of "$1")"
}
ensure_key "$SPONSOR_KEY"
ensure_key "$BUILDER_KEY"
ensure_key "$REVIEWER_KEY"

SPONSOR="$(addr_of "$SPONSOR_KEY")"
BUILDER="$(addr_of "$BUILDER_KEY")"
REVIEWER="$(addr_of "$REVIEWER_KEY")"
PKG="gno.land/r/$SPONSOR/milestonevault"
echo "Realm: $PKG"
echo "Make sure all three addresses hold test GNOT, then press Enter."
read -r _

call() { # key func args...
  local key="$1" func="$2"; shift 2
  gnokey maketx call -pkgpath "$PKG" -func "$func" "$@" \
    -gas-fee 10000ugnot -gas-wanted 10000000 \
    -broadcast -chainid "$CHAINID" -remote "$RPC" "$key"
}

echo "== Sponsor creates grant (5 GNOT locked) =="
call "$SPONSOR_KEY" CreateGrant \
  -args "$BUILDER" -args "Demo grant: ship MilestoneVault" \
  -args "Live demo for the Gnome Tavern Hackathon" \
  -args "$REVIEWER" -args 1 -args 0 -args 720 \
  -args "Prototype:2000000;Launch:3000000" -send 5000000ugnot

HASH="$(printf 'milestonevault demo deliverable' | sha256sum | cut -d' ' -f1)"
echo "== Builder submits milestone 0 (evidence hash $HASH) =="
call "$BUILDER_KEY" SubmitDeliverable \
  -args 1 -args 0 \
  -args "https://github.com/Sanubari1994/milestonevault" -args "$HASH"

echo "== Reviewer approves at score 80 (partial settlement) =="
call "$REVIEWER_KEY" Vote -args 1 -args 0 -args true -args 80 \
  -args "Works end to end; docs could be deeper"

echo "== Anyone releases after the (zero-length) dispute window =="
sleep 6
call "$SPONSOR_KEY" Release -args 1 -args 0

echo
echo "Done. Open the dashboard and grant page:"
echo "  https://onyx.testnets.gno.land/r/$SPONSOR/milestonevault"
echo "  https://onyx.testnets.gno.land/r/$SPONSOR/milestonevault:grant/1"
echo "Expected: builder +1.6 GNOT, sponsor refunded 0.4 GNOT,"
echo "3 GNOT still locked for milestone 1, builder score 80/100."
