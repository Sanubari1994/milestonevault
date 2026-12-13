# Demo video script (~2 minutes)

Record after deploy + `scripts/demo.sh` seed. Screen: browser on the live
realm (gnoweb) + a terminal for gnokey calls. Keep it tight; judges score
docs/demo at 20%.

## 0:00–0:20 — Problem + dashboard

Show the live realm dashboard.

> "Grants usually pay in one lump sum on one person's say-so. Sponsors get
> ghosted, builders get stiffed. MilestoneVault is a Gno realm that locks a
> grant in milestone tranches and only releases each one when independent
> reviewers score the evidence. This page is the realm's own Render output
> — no frontend, no backend."

Point at: escrow locked / paid / refunded totals, escrow audit line,
leaderboard.

## 0:20–0:50 — Create + submit

Terminal: run the `CreateGrant` call from README (or replay demo.sh output).

> "The sponsor locks 5 GNOT for two milestones and names three reviewers
> with quorum two. The realm rejects the sponsor or builder as reviewers —
> independence is enforced in code. The builder submits evidence with its
> sha256 pinned, so what reviewers score can't change afterwards."

Show `grant/1` page: milestone in review, evidence hash.

## 0:50–1:20 — Scored vote + partial settlement

Reviewer votes approve 80; second reviewer approves 80 → settling.

> "Reviewers don't just say yes or no — they score completion. Quorum
> approved at a mean of 80, so this tranche settles 80/20 instead of
> deadlocking over mostly-finished work. Either party could dispute inside
> the window and force a final vote."

Release after window; show balances / grant page: builder +1.6 GNOT,
sponsor refunded 0.4, 3 GNOT still locked for milestone two.

## 1:20–1:45 — Reputation + audit

Open `who/<builder-address>` and the dashboard leaderboard.

> "Every settlement updates a public reputation record — earned, released,
> refunded, mean score. The next sponsor checks this instead of trusting a
> pitch. And anyone can audit the escrow: the state-derived locked total
> matches the realm balance. There's no admin key and no sweep function."

## 1:45–2:00 — Close

Show Source tab briefly + repo tests.

> "Thirteen tests cover partial settlement, both dispute outcomes, refund
> paths, and the escrow invariant. MilestoneVault: grant escrow that
> neither side has to trust. Thanks for judging."

## Recording checklist

- [ ] Realm deployed, demo grant seeded, grant/1 shows a settled milestone
- [ ] Browser zoom readable, terminal font large, no keys/mnemonics on screen
- [ ] Balances visible before/after release (gnoweb header or gnokey query)
- [ ] Upload (YouTube unlisted / DoraHacks upload), paste link into
      SUBMISSION.md and the DoraHacks form
