# FrameQC — Gnome Tavern submission package

Hackathon: Gnome Tavern (DoraHacks) · **Deadline 2026-12-18 09:00 Beijing**
(2026-12-18 01:00 UTC) · Target: $500 Builder Award (×14)
Entry: FrameQC (new build). The earlier Convene project is **not** being
submitted to this hackathon.
Chain: Onyx testnet (`onyx-1`) · RPC `https://rpc.onyx.testnets.gno.land:443`

Everything below is copy-paste ready. `<...>` placeholders are filled in
after deployment/publishing. Nothing in this package claims live chain
state that does not exist yet.

---

## 1. DoraHacks form copy (English)

### Project name

```
FrameQC — On-Chain Attestation & Four-Dimension Scoring for AI Video
```

### One-line / short description

```
A Gno.land realm that pins an AI-generated video by its content hash and
records four-dimension quality scores on-chain — which work, who scored
it, and proof the numbers never moved.
```

### Full description

```
AI video quality is judged today in spreadsheets, chat threads and
platform dashboards — all editable after the fact, none verifiable. When
a creator says "this cut scored 87", nobody can check which file was
judged, who scored it, or whether the numbers moved later.

FrameQC is a Gno.land realm that fixes the three things that matter:

1. Which work — a creator registers a work by title and content hash
   (e.g. the SHA-256 of the video file). The hash pins the exact bytes,
   and the same hash can never be registered twice, so a work cannot be
   quietly swapped or re-entered under a new title.
2. Who scored it — reviewers score each work on four dimensions from
   production AI-video QC practice: composition, color, lighting and
   motion (dynamic fluency), each 0–100. Every review is a transaction
   from the reviewer's own address, stored individually and shown in
   public.
3. That it can't change — one review per reviewer per work, scores are
   final, and the author cannot review their own work. The realm's
   Render page is the leaderboard: per-dimension averages and an overall
   score, computed by the realm itself. No backend, no database, no
   coins — every rule is enforced by realm code.

The core logic is chain-free plain functions (caller passed in), so the
full rule set — duplicate-hash rejection, self-review rejection,
duplicate-review rejection, integer averaging, ranking — is covered by
unit tests (5/5 passing, gno test -v, toolchain v1.8.0). Averages are
integer arithmetic scaled by 100, so rendering is exact on every node.

Demo seed: three of the author's commercial AI comic-drama series are
registered and scored by two independent reviewer accounts, so the
leaderboard shows real ranking and per-dimension spread. Seed hashes in
the demo are hashes of title+description text (labeled as demo hashes in
the repo); production use registers the SHA-256 of the video file
itself.
```

### Tech stack / tags (if the form asks)

```
Gno, Gno.land realm, Render, gnoweb, Onyx testnet
```

### Links

| Field | Value |
| --- | --- |
| Testnet deployment (realm) | `https://onyx.testnets.gno.land/r/<DEPLOYER>/frameqc` |
| Source repository | `https://github.com/lcclicheng/<REPO>` |
| Demo video | `<YOUTUBE_URL>` (82 s, English narration) |
| README | in repo root |

### Team / builder blurb (if asked)

```
Solo builder. Go backend engineer turned AI-video production lead;
built a four-dimension aesthetic evaluation system used for daily QC of
1,000+ AI video clips, and led AI comic-drama production (4 commercial
series, 791 storyboard segments). FrameQC puts that rubric on-chain.
```

---

## 2. Pre-submit checklist

Code & chain
- [ ] `gno fmt ./... && gno lint ./... && gno test ./...` green (GNOROOT set)
- [ ] `gnomod.toml` module renamed to `gno.land/r/<DEPLOYER>/frameqc`, tests re-run green
- [ ] Realm published to Onyx; `https://onyx.testnets.gno.land/r/<DEPLOYER>/frameqc` opens
- [ ] Seed data in (seed-data.md): `WorkCount()` = 3, `Scores(1)` overall = 9037
- [ ] Leaderboard order on gnoweb: Changsheng Fanpai 90.37 → Shenhao 86.00 → Kaiju Yi Zhi Wuya 84.00
- [ ] Screenshot of live leaderboard saved (optional, for submission images)

Repo
- [ ] Public GitHub repo created by Ernest, files per §4 pushed
- [ ] No keys/mnemonics/`*-key.txt`/toolchain in repo (check `git status` + file list)
- [ ] README links (deployment URL) updated with real `<DEPLOYER>` if desired

Video
- [ ] `demo.mp4` uploaded by Ernest (YouTube unlisted OK), URL in hand
- [ ] Optional upgrade: re-cut with live leaderboard footage after seeding
      (current cut labels the board as seed-data preview — honest as-is)

Submission
- [ ] DoraHacks account logged in, Gnome Tavern hackathon joined
- [ ] Form filled from §1, all four required pieces attached:
      deployment link / repo link / README / demo video URL
- [ ] Submitted **before 2026-12-17 evening Beijing** (buffer; hard deadline 12-18 09:00)
- [ ] Submission confirmation screenshot saved
- [ ] KYC / payout identity steps done by Ernest if/when requested
      (note: whether a mainland-China ID is accepted is unconfirmed —
      check the official Terms / ask in Discord before relying on prize)

---

## 3. Timeline (Beijing time)

| When | What | Who |
| --- | --- | --- |
| 12-12 | Create 3 keys (deployer + 2 reviewers), faucet-fund all three | Ernest |
| 12-12 | Rename module, re-run tests, publish realm to Onyx | Baxter prep / Ernest signs |
| 12-12 – 12-13 | Seed 3 works + 6 reviews (seed-data.md), verify board | Ernest signs each tx |
| 12-13 | Create GitHub repo, push file set (§4) | Ernest creates / Baxter prepares |
| 12-13 – 12-14 | Upload demo.mp4, get URL | Ernest |
| 12-14 – 12-16 | Buffer: fix anything broken, optional live-footage re-cut | both |
| **12-17 evening** | **DoraHacks submission sent** | Ernest |
| 12-18 09:00 | Hard deadline | — |
| after | Judging; KYC/payout if awarded | Ernest |

---

## 4. GitHub repository publishing checklist

**Repo name (suggested):** `frameqc-gno` — fallback `frameqc-realm`.
Description: `FrameQC — on-chain attestation & four-dimension scoring
for AI video (Gno.land realm, Gnome Tavern Hackathon)`. Public, MIT.

**Push exactly these files** (from `~/workspace/gnome-tavern/frameqc/`):

```
frameqc.gno
frameqc_test.gno
gnomod.toml          (after module rename to deployer path)
README.md
DEPLOY-CHECKLIST.md
seed-data.md
SUBMIT-PACKAGE.md
LICENSE
demo.mp4             (optional; 1.6 MB — include so judges can watch without YouTube)
.gitignore           (below)
evidence/            (optional: test-run.log, render-local.txt)
```

**Do not push:** `../toolchain/` (gno-src checkout), any key files,
mnemonics, the Convene project files from the parent directory.

**.gitignore** (already written into this directory):

```gitignore
# Gno toolchain / local chain state
toolchain/
gno-src/
*.db
gnodev.log

# Keys & secrets — never commit
*-key.txt
*.mnemonic
keybase/

# Build / OS noise
*.out
.DS_Store
```

**Commands** (Ernest creates the empty repo on GitHub first — no README
init — then, from a clean copy of the file set):

```sh
mkdir -p /tmp/frameqc-repo && cd /tmp/frameqc-repo
cp ~/workspace/gnome-tavern/frameqc/{frameqc.gno,frameqc_test.gno,gnomod.toml,README.md,DEPLOY-CHECKLIST.md,seed-data.md,SUBMIT-PACKAGE.md,LICENSE,.gitignore,demo.mp4} .
git init -b main
git add -A && git status          # eyeball: only the files above
git commit -m "FrameQC: on-chain attestation & four-dimension scoring realm for AI video"
git remote add origin https://github.com/lcclicheng/frameqc-gno.git
git push -u origin main
```

After pushing, open the repo page logged-out (or private window) and
confirm: README renders, `frameqc.gno` visible, no stray files.
