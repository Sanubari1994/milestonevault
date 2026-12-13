# 🏦 MilestoneVault

**Milestone grant escrow with independent reviewer quorum, scored partial
settlement, a dispute window, and on-chain reputation — as a single
[Gno.land](https://gno.land) realm. No frontend, no backend: the realm's
`Render()` page on gnoweb *is* the product.**

Built for the **Gnome Tavern Hackathon** (Gno.land × DoraHacks, submissions
close 18 Dec 2026 01:00 UTC). Target network: **Onyx testnet** (`onyx-1`).

> **Deployment status:** LIVE on Onyx testnet (`onyx-1`), deployed
> 13 Dec 2026, tx `hUdJn9Al2Og4u40FMNq7AjThb4e2zWfxDZ6bH+Yualo=`
> (height 1823233). Realm:
> `gno.land/r/g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk/milestonevault` —
> https://onyx.testnets.gno.land/r/g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk/milestonevault
> `gno test` 13/13 passing (gno v1.8.0).

## The problem

Grant and bounty programs usually pay in one lump sum, on one person's
say-so. That is exactly how sponsors get ghosted after paying up front, and
how builders get stiffed after delivering. The usual fixes — multisigs,
escrow agents, "trust the committee" — move the trust problem instead of
removing it, and none of them leave a public record the next sponsor can
check.

## What MilestoneVault does differently

1. **Milestone tranches, locked up front.** A sponsor creates a grant split
   into up to 12 milestones and locks the *full* amount in the realm in the
   same transaction. The builder can see the money is real before starting;
   the sponsor cannot claw back a tranche that has been delivered against.
2. **Independent reviewer quorum.** Each grant names 1–9 reviewers and a
   quorum. Reviewers must be independent — the realm rejects the sponsor or
   builder as a reviewer, duplicates, and impossible quorums at creation.
3. **Scored, partial settlement.** Reviewers don't just vote yes/no; an
   approval carries a completion score (1–100). When quorum approves, the
   tranche settles at the *mean* score: 80% done pays 80% and refunds 20%.
   No all-or-nothing deadlock over "mostly finished" work.
4. **Hash-pinned evidence.** The builder submits an evidence URL plus the
   sha256 of the deliverable, so what reviewers scored cannot quietly
   change afterwards.
5. **Dispute window + final vote.** After approval, either party can dispute
   inside the window, freezing the tranche for a final reviewer round that
   settles immediately. No dispute → anyone can `Release` after the window;
   the split was fixed by the reviewers, so release needs no trust.
6. **Failure paths that return money.** Reject quorum sends work back for
   resubmission (max 3 attempts, reviewer notes stay on record); exhausted
   attempts, passed deadlines, and sponsor cancellation of untouched
   tranches all refund automatically. Funds cannot lock forever.
7. **Reputation that is earned, not declared.** Every settlement updates a
   public per-address record (funded/earned, released/refunded, disputes,
   mean score). Builder score = mean settled score − 5 per refunded
   milestone. The dashboard renders a leaderboard; `who/<address>` renders
   anyone's record and grants.

This is deliberately *not* another bounty board: single-task escrow boards
already exist in this hackathon. MilestoneVault is the multi-tranche,
multi-reviewer grant primitive those boards would need underneath.

## Flow

```
CreateGrant (sponsor locks ugnot, names builder + reviewers + quorum)
  -> SubmitDeliverable (builder pins evidence URL + sha256)
  -> Vote (reviewers, scored) --quorum approve--> settling (dispute window)
  |                                                  |-> Release (anyone)
  |                                                  |-> Dispute -> final vote
  --reject majority--> resubmit (max 3) or sponsor refunded
CancelGrant / ExpireMilestone -> sponsor reclaims untouched tranches
```

## Try it

Prerequisites: Gno toolchain **v1.8.0**
([install guide](https://docs.gno.land/builders/install/)):

```bash
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh -s -- --version v1.8.0
export PATH="$HOME/.gno/bin:$PATH"
# If `gno test` cannot find the standard library, point GNOROOT at a
# matching source checkout:
git clone --depth 1 --branch v1.8.0 https://github.com/gnolang/gno.git ~/gno-src
export GNOROOT=~/gno-src
```

Run the tests (13 tests: full lifecycle with partial settlement, reject →
resubmit, attempts-exhausted refund, both dispute outcomes, cancel/expire,
access control, validation, Render, escrow invariant across grants):

```bash
cd milestonevault
gno fmt -w . && gno lint . && gno test -v .
```

Deploy + seed a demo grant on Onyx: see [DEPLOY.md](DEPLOY.md) and
`scripts/deploy.sh` / `scripts/demo.sh`. Demo video script:
[DEMO.md](DEMO.md).

### Calling the realm (once deployed)

```bash
PKG=gno.land/r/g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk/milestonevault
RPC=https://rpc.onyx.testnets.gno.land:443

# Sponsor: 5 GNOT grant, 2 milestones, 3 reviewers, quorum 2,
# 48h dispute window, 30-day deadline. Attach exactly the milestone sum.
gnokey maketx call -pkgpath $PKG -func CreateGrant \
  -args <builder-g1> -args "Ship the thing" -args "Two tranches" \
  -args "<rev1>,<rev2>,<rev3>" -args 2 -args 48 -args 720 \
  -args "Prototype:2000000;Launch:3000000" \
  -send 5000000ugnot -gas-fee 10000ugnot -gas-wanted 10000000 \
  -broadcast -chainid onyx-1 -remote $RPC sponsor-key

# Builder: pin evidence for milestone 0
gnokey maketx call -pkgpath $PKG -func SubmitDeliverable \
  -args 1 -args 0 -args "https://example.com/deliverable" \
  -args <sha256-hex> \
  -gas-fee 10000ugnot -gas-wanted 10000000 \
  -broadcast -chainid onyx-1 -remote $RPC builder-key

# Reviewer: approve at score 90
gnokey maketx call -pkgpath $PKG -func Vote \
  -args 1 -args 0 -args true -args 90 -args "solid work" \
  -gas-fee 10000ugnot -gas-wanted 10000000 \
  -broadcast -chainid onyx-1 -remote $RPC reviewer-key

# Anyone, after the dispute window: settle
gnokey maketx call -pkgpath $PKG -func Release -args 1 -args 0 \
  -gas-fee 10000ugnot -gas-wanted 10000000 \
  -broadcast -chainid onyx-1 -remote $RPC any-key
```

Read-only views need no key: open the realm on gnoweb
(`https://onyx.testnets.gno.land/r/<addr>/milestonevault`), plus
`grant/<id>` and `who/<g1-address>` sub-pages, or query `EscrowLocked`,
`Totals`, `Reputation` via `gnokey query vm/qeval`.

## Security model

Written against the current Gno realm API (v1.8.0: `cur realm` first
parameter, `cur.Previous().Address()`, builtin `address`):

- **Caller identity** always comes from `cur.Previous()`, never from an
  address parameter.
- **The one payable entry point** (`CreateGrant`) requires
  `cur.Previous().IsUserCall()` *before* reading `unsafe.OriginSend()`, so
  the send envelope is guaranteed to have landed at this realm. An
  intermediary realm or `maketx run` script cannot fake a payment and drain
  other grants' escrow.
- **Non-payable entry points reject attached coins** (for direct user
  calls), so funds cannot be stranded here by accident.
- **Coins only leave** through a `BankerTypeRealmSend` banker — which can
  spend only this realm's own balance — and only after milestone state and
  books are final (checks-effects-interactions).
- **Auditable accounting:** `EscrowLocked()` recomputes the escrow total
  from milestone state alone; compare it with the realm balance on gnoweb.
  `Totals()` exposes lifetime locked/released/refunded.
- **Bounded state:** ≤12 milestones, ≤9 reviewers, length-capped strings,
  amount caps that make `amount × score` overflow impossible, and Render
  output caps + Markdown escaping so grant text cannot break or inject
  into the page.
- **No admin, no upgrade key, no sweep function.** Nobody — including the
  deployer — can move escrowed funds outside the rules above.

Known limits (honest list): reviewers are named by the sponsor, so a
sponsor can pick friendly reviewers (mitigated by independence rules and
public votes, not eliminated); evidence quality is a human judgment, the
realm only pins and scores it; reputation is per-address and Sybil-able
like every on-chain reputation; `disputeHours=0` removes the dispute
window by design for fast, low-value grants.

## Why Gno

Grant escrow is exactly the kind of long-lived, audit-me state Gno realms
are good at: the rules are readable Go-like code anyone can inspect in the
Source tab, state persists in the realm without a database, `Render()`
gives every grant a public page for free, and other realms can compose with
`Reputation()` / `EscrowLocked()` instead of trusting an API. A bounty board
or grants program on Gno.land could import this primitive rather than
re-implementing escrow.

## Roadmap (retention period)

- Reviewer staking / slashing for no-show reviewers, and reviewer
  reputation alongside builder reputation.
- GRC20-denominated grants in addition to ugnot.
- Grant templates (hackathon prizes, OSS maintenance, audit bounties) and
  a `p/` package extraction so other realms can embed milestone escrow.
- Mainnet deployment once Onyx usage proves the flow; monthly releases
  driven by real grant volume.

## Builder

Sanubari ([GitHub](https://github.com/Sanubari1994)) — previously shipped
milestone-verification and SLA-oracle contracts (GrantMilestoneVerifier,
SLAWatchdog, FactCheckOracle) on GenLayer Studio; MilestoneVault ports that
milestone-scoring idea into a native Gno realm with real escrow.

Built with AI assistance under the submitter's direction; every line was
reviewed and the full test suite passes before submission.

## License

MIT — see [LICENSE](LICENSE).
