# DoraHacks submission draft — MilestoneVault

> Fill the two placeholders (live link, repo link, video link) after
> deploy/push/record. Deadline: 18 Dec 2026 01:00 UTC (08:00 WIB).
> Submit early — do not wait for the last hour.

## Project name

MilestoneVault

## Tagline (one line)

Milestone grant escrow on Gno.land: tranches locked up front, independent
reviewer quorum, scored partial settlement, dispute window, and on-chain
reputation — one realm, no frontend, no admin key.

## Description

Grant programs pay in one lump sum on one person's say-so. Sponsors get
ghosted, builders get stiffed, and nobody leaves a record the next sponsor
can check.

MilestoneVault splits a grant into up to 12 milestone tranches and locks
the full amount in a Gno realm up front. The builder submits hash-pinned
evidence per milestone. Independent reviewers (the realm rejects the
sponsor/builder as reviewers) vote with a completion score; quorum approval
settles proportionally — 80% done pays 80%, refunds 20% — after a dispute
window in which either party can force a final reviewer vote. Rejected
work can be resubmitted up to 3 attempts with reviewer notes on record;
exhausted attempts, deadlines, and cancellations refund automatically, so
funds can never lock forever. Every settlement feeds a public reputation
record and leaderboard rendered by the realm itself on gnoweb
(`grant/<id>`, `who/<address>` pages included).

Why it's not another bounty board: single-task escrow boards already exist
in this hackathon. MilestoneVault is the multi-tranche, multi-reviewer
grant primitive underneath them — the thing a grants program, hackathon
prize pool, or OSS maintenance fund actually needs.

Security: caller identity from `cur.Previous()` only; the payable entry
point requires `IsUserCall()` before reading `OriginSend` (no fake-payment
drain via intermediary realms); non-payable calls reject attached coins;
coins leave only via `BankerTypeRealmSend` after state is final; escrow
total is recomputable from state (`EscrowLocked()`) and auditable against
the realm balance; no admin, no upgrade key, no sweep function.

## Links

- Live deployment (Onyx testnet): https://onyx.testnets.gno.land/r/g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk/milestonevault
  (realm path `gno.land/r/g19r9kgdl6jd758sxjw3pd803ny5rj7905knkxvk/milestonevault`,
  deploy tx `hUdJn9Al2Og4u40FMNq7AjThb4e2zWfxDZ6bH+Yualo=`, height 1823233)
- Public repo: **TODO after push** — `https://github.com/Sanubari1994/milestonevault`
- Demo video: **TODO after recording** (script in DEMO.md, ~2 minutes)

## Tech

- Gno realm (gno v1.8.0 API: `cur realm`, `cur.Previous().Address()`,
  builtin `address`, `chain/banker`, `chain/runtime/unsafe` OriginSend
  pattern, `chain.Emit` events), stdlib only — no external package deps
- `Render()` Markdown UI on gnoweb: dashboard, grant pages with full vote
  history, reputation pages, leaderboard
- 13 unit tests passing (`gno test`), `gno lint` clean; tests cover partial
  settlement math, dispute outcomes both ways, refund paths, access
  control, validation, and the escrow invariant across grants

## How to try it (judges)

1. Open the live realm link — dashboard shows escrow totals, grants, and
   the builder leaderboard. Open `grant/1` for milestones, evidence, votes.
2. Get test GNOT from https://faucet.gno.land (Onyx).
3. From the realm's Actions tab (Adena) or `gnokey`, create your own grant
   with `CreateGrant` (attach the milestone sum in ugnot), submit evidence
   as the builder, vote as a reviewer, release after the window. Exact
   commands are in the README.

## Roadmap / retention

Reviewer staking + reviewer reputation, GRC20-denominated grants, grant
templates (hackathon prizes, OSS maintenance), `p/` package extraction for
other realms to embed, mainnet deployment driven by real grant volume,
monthly releases.

## Team

Sanubari (solo) — GitHub Sanubari1994. Previously shipped
GrantMilestoneVerifier, SLAWatchdog, and FactCheckOracle on GenLayer
Studio; MilestoneVault ports the milestone-scoring idea into a native Gno
realm with real escrow. Built with AI assistance under the submitter's
direction; code reviewed and fully tested before submission.
