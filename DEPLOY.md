# Deploy runbook — Onyx testnet

Status at handoff (13 Dec 2026): realm code complete, tests 13/13 green,
lint clean, deployer key created. **Not yet deployed** — two blockers, both
need a browser/human step. Nothing below is fabricated; fill in the tx hash
and live link after deploying.

## Facts

- Network: Onyx testnet, chain ID `onyx-1`,
  RPC `https://rpc.onyx.testnets.gno.land:443`,
  gnoweb `https://onyx.testnets.gno.land`, faucet `https://faucet.gno.land`
- Deployer key: `milestonevault-dev` in the local gnokey keybase
  (`~/.config/gno`), address
  `g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk` (testnet-only key; passphrase
  in `~/.config/gno/milestonevault-dev.password`, mode 600 — never commit
  or share it)
- Realm path after deploy:
  `gno.land/r/g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk/milestonevault`
- Balance checked 13 Dec 2026 via RPC `abci_query bank/balances/<addr>`:
  **0 ugnot** (account unfunded)

## Blocker 1 — faucet needs a human (reCAPTCHA)

`https://faucet.gno.land` serves a reCAPTCHA. Exact browser steps:

1. Open https://faucet.gno.land in a browser.
2. Paste `g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk`, select the Onyx
   testnet in the network dropdown, solve the reCAPTCHA, submit.
3. One claim (test GNOT) is enough for deploy + demo calls.
4. Verify: `gnokey query bank/balances/g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk -remote https://rpc.onyx.testnets.gno.land:443`
   (or the same `abci_query` over curl) shows a non-zero ugnot balance.

For the full demo flow, also faucet the builder and reviewer demo keys
created by `scripts/demo.sh` (it prints their addresses; each needs its
own captcha claim — quorum-1 demo needs sponsor + builder + 1 reviewer).

## Blocker 2 — gnokey cannot reach Onyx RPC from this sandbox

From this VM, `gnokey query/maketx -remote https://rpc.onyx...` fails with
`tls: first record does not look like a TLS handshake`: egress goes through
an MITM proxy that gnokey's transport doesn't handle, direct egress is
blocked, and gnokey ignores proxy env vars. (Plain `curl` through the
home-exit SOCKS proxy at `127.0.0.1:18080` *does* reach the RPC — that's
how the balance was checked.)

Options, in order of preference:

1. **Run `scripts/deploy.sh` on any normal network** (user's machine, or a
   browser-agent environment with direct egress) with the
   `milestonevault-dev` key imported there. Do not paste the mnemonic into
   chat; move the keybase file or re-create + re-faucet a fresh key and
   update the realm path in README/SUBMISSION accordingly.
2. **Deploy via browser**: Gno Playground (https://play.gno.land) + Adena
   wallet on Onyx, pasting `milestonevault.gno` + `render.gno` with module
   path `gno.land/r/<adena-g1-address>/milestonevault`. Then update the
   realm path everywhere.
3. Sign offline and broadcast the signed tx via curl JSON-RPC
   (`broadcast_tx_commit`) through the home-exit proxy — possible but
   fiddly (account number/sequence must be fetched via `abci_query`
   `auth/accounts/<addr>` first); only if 1–2 are unavailable.

## Deploy steps (once funded + reachable)

```bash
export PATH="$HOME/.gno/bin:$PATH" GNOROOT=~/gno-src   # gno v1.8.0
cd ~/workspace/hackathon-gnome-tavern
./scripts/deploy.sh        # rewrites gnomod.toml to the deployer namespace,
                           # addpkg, restores placeholder, prints live URL
./scripts/demo.sh          # seeds a demo grant end-to-end (see DEMO.md)
```

`deploy.sh` does, explicitly:

```bash
ADDR=$(gnokey list | awk '/milestonevault-dev/{print $4}')  # g1...
# module path must live under the deployer's own address namespace
sed -i "s|gno.land/r/sanubari1994/milestonevault|gno.land/r/$ADDR/milestonevault|" milestonevault/gnomod.toml
gnokey maketx addpkg \
  -pkgpath "gno.land/r/$ADDR/milestonevault" \
  -pkgdir ./milestonevault \
  -gas-fee 10000ugnot -gas-wanted 20000000 -max-deposit 5000000ugnot \
  -broadcast -chainid onyx-1 \
  -remote https://rpc.onyx.testnets.gno.land:443 \
  milestonevault-dev
# restore placeholder in the repo copy afterwards
git checkout milestonevault/gnomod.toml
```

Wait a few seconds for package activation; if calls fail right after
deploy, check `https://gpas.latest.testnets.gno.land` by exact package
path, then retry. Verify live at
`https://onyx.testnets.gno.land/r/<addr>/milestonevault` — Render must show
the MilestoneVault dashboard with 0 grants. Then run `scripts/demo.sh`,
record the demo video per DEMO.md, push the public repo, and submit on
DoraHacks with SUBMISSION.md (replace the deployment placeholders).
