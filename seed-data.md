# FrameQC — demo seed data & seeding commands

Purpose: after the realm is deployed to Onyx, seed three works and six
reviews so the leaderboard `Render` page shows real ranking and
per-dimension spread for judges and the demo video.

## The three works (demo hashes — read this first)

The works are three of the author's commercial AI comic-drama series.
**The hashes below are demo hashes**: SHA-256 of the title+description
text shown, *not* of any video file. They exist so seeding is
copy-paste ready. If Ernest prefers file-true attestation for the demo,
replace each hash with `sha256sum <clip>.mp4` of a real clip and a real
viewing URI before running the commands — the command sequence is
identical either way. Do not claim in the submission that these demo
hashes pin video bytes.

| id (expected) | Title (on-chain) | Demo SHA-256 (of the text in the next column) | Hashed text |
| --- | --- | --- | --- |
| 0 | Shenhao — AI comic-drama (demo) | `0244b84aa0cfee548824a06670285653c0d2e9cc909f89c2863a0c11bc36676c` | `FrameQC demo seed \| Shenhao (神豪) \| AI comic-drama series, demo hash of title+description text, not the video file` |
| 1 | Changsheng Fanpai — AI comic-drama (demo) | `90bbdfb2337ec76aabf05952f2e2660a50b2f186df7a14c87d31bb5010d4a0f4` | `FrameQC demo seed \| Changsheng Fanpai (长生反派) \| AI comic-drama series, demo hash of title+description text, not the video file` |
| 2 | Kaiju Yi Zhi Wuya — AI comic-drama (demo) | `c62d44fe3b12bd6d71f0e97f3684fa80eb4ae58ca52b8a469d65fafe685bbd1b` | `FrameQC demo seed \| Kaiju Yi Zhi Wuya (开局一只乌鸦) \| AI comic-drama series, demo hash of title+description text, not the video file` |

URI: left empty (`""`) for the demo seed — no public viewing link is
asserted for these works. Add a real http(s) link only if Ernest
supplies one.

## Review scores (two reviewers, four dimensions each)

Order per call: `composition color lighting motion`, each 0–100.
Reviewer A = `frameqc-reviewer-a`, Reviewer B = `frameqc-reviewer-b`
(two separate keys Ernest creates and funds; neither is the author).

| Work | Reviewer A | Reviewer B | Per-dimension averages | Overall |
| --- | --- | --- | --- | --- |
| 0 Shenhao | 88 92 85 79 | 84 90 88 82 | 86.00 / 91.00 / 86.50 / 80.50 | **86.00** |
| 1 Changsheng Fanpai | 93 89 94 86 | 91 92 90 88 | 92.00 / 90.50 / 92.00 / 87.00 | **90.37** |
| 2 Kaiju Yi Zhi Wuya | 81 85 78 90 | 85 82 84 87 | 83.00 / 83.50 / 81.00 / 88.50 | **84.00** |

Expected leaderboard order: **1 Changsheng Fanpai (90.37) → 0 Shenhao
(86.00) → 2 Kaiju Yi Zhi Wuya (84.00)**. Averages are stored ×100
(e.g. overall 9037) and rendered with two decimals; 90.375 truncates to
90.37 in integer arithmetic — that is expected, not a bug.

## Command sequence (run after deploy, step 4 of DEPLOY-CHECKLIST.md)

Placeholders: `<DEPLOYER>` = deployer `g1...` address (realm path
owner, also the author of the three works). Signing prompts ask for the
key password — Ernest types it for every transaction. Gas flags match
DEPLOY-CHECKLIST.md; if a call fails on gas, raise `-gas-wanted` and
retry — a failed call changes no state.

```sh
export PATH="$HOME/.gno/bin:$PATH"
RPC=https://rpc.onyx.testnets.gno.land:443
PKG=gno.land/r/<DEPLOYER>/frameqc
GAS="-gas-fee 1000000ugnot -gas-wanted 2000000 -broadcast -chainid onyx-1 -remote $RPC"

# --- author registers the three works (ids 0, 1, 2 in this order) ---
gnokey maketx call -pkgpath $PKG -func RegisterWork \
  -args "Shenhao — AI comic-drama (demo)" \
  -args "0244b84aa0cfee548824a06670285653c0d2e9cc909f89c2863a0c11bc36676c" \
  -args "" $GAS frameqc-deployer

gnokey maketx call -pkgpath $PKG -func RegisterWork \
  -args "Changsheng Fanpai — AI comic-drama (demo)" \
  -args "90bbdfb2337ec76aabf05952f2e2660a50b2f186df7a14c87d31bb5010d4a0f4" \
  -args "" $GAS frameqc-deployer

gnokey maketx call -pkgpath $PKG -func RegisterWork \
  -args "Kaiju Yi Zhi Wuya — AI comic-drama (demo)" \
  -args "c62d44fe3b12bd6d71f0e97f3684fa80eb4ae58ca52b8a469d65fafe685bbd1b" \
  -args "" $GAS frameqc-deployer

# --- reviewer A scores all three ---
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 0 -args 88 -args 92 -args 85 -args 79 $GAS frameqc-reviewer-a
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 1 -args 93 -args 89 -args 94 -args 86 $GAS frameqc-reviewer-a
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 2 -args 81 -args 85 -args 78 -args 90 $GAS frameqc-reviewer-a

# --- reviewer B scores all three ---
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 0 -args 84 -args 90 -args 88 -args 82 $GAS frameqc-reviewer-b
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 1 -args 91 -args 92 -args 90 -args 88 $GAS frameqc-reviewer-b
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 2 -args 85 -args 82 -args 84 -args 87 $GAS frameqc-reviewer-b
```

Note: `$GAS` word-splitting works in bash/zsh; in fish, expand the flags
inline. If `-args ""` for the empty URI is rejected by the CLI version,
pass a placeholder-free alternative only after checking
`gnokey maketx call -help` — do not invent a viewing link.

## Verify (read-only, no key needed)

```sh
gnokey query vm/qeval -remote $RPC -data "$PKG.WorkCount()"     # expect 3
gnokey query vm/qeval -remote $RPC -data "$PKG.Scores(1)"       # expect overall 9037
gnokey query vm/qeval -remote $RPC -data "$PKG.Render(\"\")"    # leaderboard markdown
gnokey query vm/qeval -remote $RPC -data "$PKG.Render(\"1\")"   # top work detail
```

Then open `https://onyx.testnets.gno.land/r/<DEPLOYER>/frameqc` and
confirm the board order matches the table above. Screenshot it for the
submission; if a fresh demo video is cut after deployment, this live
board replaces the local-chain footage in `demo.mp4`.

## Rejected-call capture (optional, for video/submission color)

Either must panic and leave state unchanged; capture the terminal
output:

```sh
# author reviewing own work
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 0 -args 100 -args 100 -args 100 -args 100 $GAS frameqc-deployer
# reviewer A scoring work 0 a second time
gnokey maketx call -pkgpath $PKG -func ReviewWork -args 0 -args 50 -args 50 -args 50 -args 50 $GAS frameqc-reviewer-a
```
