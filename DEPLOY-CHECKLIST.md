# FrameQC — Onyx testnet deploy & submission checklist

Hackathon: Gnome Tavern (DoraHacks) · Deadline **2026-12-18 09:00 Beijing**
(2026-12-18 01:00 UTC) · Target: $500 Builder Award (×14)
Chain: Onyx (`onyx-1`) · RPC `https://rpc.onyx.testnets.gno.land:443` ·
Explorer/gnoweb `https://onyx.testnets.gno.land` · Faucet https://faucet.gno.land

All funds are testnet GNOT from the faucet. Nothing here touches real money.

**Legend:** 🧑 = Ernest personally (identity / secret / account gate, Baxter
must not do it) · 🤖 = Baxter can do it · ✅ = already done in prep.

## 0. Toolchain ✅

```sh
export PATH="$HOME/.gno/bin:$PATH"          # gno/gnokey/gnodev v1.8.0
export GNOROOT="$HOME/workspace/gnome-tavern/toolchain/gno-src"  # v1.8.0 checkout; fixes baked-in CI GNOROOT
cd ~/workspace/gnome-tavern/frameqc
gno fmt ./... && gno lint ./... && gno test ./...   # must be green before deploying
```

## 1. Create the deploy key 🧑

```sh
gnokey add frameqc-deployer   # 🧑 SAVE the mnemonic offline; this key controls the realm path
gnokey list                   # note the g1... address = <DEPLOYER>
```

- 🧑 Mnemonic generation and custody are Ernest's alone. Baxter never sees,
  stores or transmits it.
- Alternative: reuse the existing Convene deployer key if Ernest prefers one
  identity for both realms — then the realm path is
  `gno.land/r/g1v2l7jppetl3fufg2m8h3454cf2f3yka8d7c8qy/frameqc` and step 2
  may already be funded. Decide before step 3; the path is permanent.

## 2. Fund it from the faucet 🧑 (hCaptcha)

- 🧑 Open https://faucet.gno.land, solve the hCaptcha, request Onyx test
  GNOT for `<DEPLOYER>` (field reports ~100 GNOT per claim; deployment
  deposit + gas is far below that).
- Repeat for 2 reviewer keys (`frameqc-reviewer-a`, `frameqc-reviewer-b`)
  if seeding the demo with distinct reviewers — each key creation is 🧑,
  each faucet claim is 🧑 (hCaptcha).

```sh
gnokey query bank/balances/<DEPLOYER> -remote https://rpc.onyx.testnets.gno.land:443
```

## 3. Point the module at the deployer address 🤖

In `gnomod.toml`, replace the placeholder module with:

```
module = "gno.land/r/<DEPLOYER>/frameqc"
gno = "0.9"
```

Re-run `gno test ./...` after the rename (must stay green).

## 4. Publish the realm 🤖 (after 🧑 approves the exact command)

```sh
gnokey maketx addpkg \
  -pkgpath "gno.land/r/<DEPLOYER>/frameqc" \
  -pkgdir . \
  -deposit 100000000ugnot \
  -gas-fee 1000000ugnot -gas-wanted 2000000 \
  -broadcast -chainid onyx-1 \
  -remote https://rpc.onyx.testnets.gno.land:443 frameqc-deployer
```

Signing prompts for the key password — 🧑 types it. Verify in the
explorer: `https://onyx.testnets.gno.land/r/<DEPLOYER>/frameqc`
(the Render board should show "No works registered yet").

## 5. Seed the demo (also the demo-video script) 🤖/🧑 sign

Three works, two reviewers, so the leaderboard shows real ranking and
per-dimension spread. Use real SHA-256 hashes of real clips:

```sh
sha256sum clip-a.mp4   # -> <HASH_A>, likewise B and C
RPC=https://rpc.onyx.testnets.gno.land:443
PKG=gno.land/r/<DEPLOYER>/frameqc

# author registers three works
gnokey maketx call -pkgpath $PKG -func RegisterWork \
  -args "Neon Alley Chase" -args "<HASH_A>" -args "https://<public-link-a>" \
  -gas-fee 1000000ugnot -gas-wanted 2000000 -broadcast -chainid onyx-1 -remote $RPC frameqc-deployer
# ... repeat for works B and C (ids 1 and 2)

# reviewer A scores all three (composition color lighting motion)
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 0 -args 88 -args 92 -args 85 -args 79 \
  -gas-fee 1000000ugnot -gas-wanted 2000000 -broadcast -chainid onyx-1 -remote $RPC frameqc-reviewer-a
# reviewer B scores all three with different numbers so averages are non-trivial

# read-only checks (no key needed)
gnokey query vm/qeval -remote $RPC -data "$PKG.Render(\"\")"
gnokey query vm/qeval -remote $RPC -data "$PKG.Render(\"0\")"
gnokey query vm/qeval -remote $RPC -data "$PKG.Scores(0)"
```

Also capture one rejected call for the video: author reviewing own work, or
reviewer A scoring work 0 twice — both must panic and leave state unchanged.

## 6. Public repository 🤖 prepare / 🧑 publish

- 🤖 Repo contents: `frameqc.gno`, `frameqc_test.gno`, `gnomod.toml`
  (deployer path), `README.md`, `DEPLOY-CHECKLIST.md`, LICENSE (MIT).
- 🧑 Creating/publishing the GitHub repo under Ernest's account
  (github.com/lcclicheng) is his gate; Baxter prepares the exact file set.
- No keys, mnemonics or `*-key.txt` files in the repo — check before push.

## 7. Demo video 🤖 produce / 🧑 upload

- 🤖 90-second captioned video from real materials only: live leaderboard
  Render, work detail page, one rejected call, tx hashes. Storyboard in
  README "Demo outline".
- 🧑 Upload to Ernest's YouTube (unlisted is fine) and supply the URL.

## 8. DoraHacks submission 🧑

- 🧑 Register/log in on DoraHacks, join the Gnome Tavern hackathon, submit
  before **2026-12-18 09:00 Beijing** with the four required pieces:
  1. testnet deployment link `https://onyx.testnets.gno.land/r/<DEPLOYER>/frameqc`
  2. public repo link (real Gno realm + tests)
  3. README (in repo)
  4. demo video URL
- 🧑 Any KYC / prize-payout identity steps are Ernest's alone.
- ⚠️ Decide vs Convene: a Convene submission package already exists
  (`../SUBMIT-PACKAGE.md`, realm already live on Onyx). Confirm whether
  FrameQC replaces it, or both are submitted if the rules allow multiple
  entries per builder — do not submit both blindly.

## Red lines (prep phase, already respected)

- No testnet deployment, no wallet/mnemonic creation, no account
  registration was done during preparation.
- Earn-only: no fees, no paid services; faucet test GNOT only.
