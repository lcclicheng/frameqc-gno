# FrameQC — on-chain attestation & four-dimension scoring for AI video

**FrameQC is a Gno.land realm that pins an AI-generated video by its content
hash and records how reviewers scored it — permanently, in public.**
A creator registers a work (title + content hash + optional viewing link).
Reviewers score it on four dimensions, each 0–100. The realm computes
per-dimension averages and an overall score, and its `Render` page on
gnoweb *is* the leaderboard. No backend, no database, no coins — every rule
is enforced by the realm code itself.

Built for the **Gnome Tavern Hackathon** (Gno.land, DoraHacks). Target
network: **Gno.land testnet Onyx (`onyx-1`)**.

## Live on Onyx

- Realm: `gno.land/r/g1g3awp4lpzmffsuqdkycmn35eje8aajv7e57gn0/frameqc`
- Leaderboard: https://onyx.testnets.gno.land/r/g1g3awp4lpzmffsuqdkycmn35eje8aajv7e57gn0/frameqc
- Deployed at block 1780390; seeded with three demo works and six reviews
  (demo hashes pin title+description text, not video bytes — see seed-data.md).

## Why this exists

AI video quality is judged today in spreadsheets, chat threads and platform
dashboards — all editable after the fact, none verifiable. When a creator
says "this cut scored 87", nobody can check which file was judged, who
scored it, or whether the numbers moved later. FrameQC fixes the three
things that matter:

1. **Which work** — the content hash (e.g. SHA-256 of the video file) pins
   the exact bytes. The same hash can never be registered twice, so a work
   cannot be quietly swapped or re-entered under a new title.
2. **Who scored it** — every review is a transaction from the reviewer's
   own address, stored individually and shown on the work's page.
3. **That it can't change** — one review per reviewer per work, scores are
   final, and the author cannot review their own work. The leaderboard is
   arithmetic over public data, not an editor's choice.

## The four-dimension rubric

The rubric comes from production AI-video QC practice (thousands of clips
reviewed daily against it), not from a whiteboard:

| Dimension | What it measures |
| --- | --- |
| **Composition** | Framing, subject placement, shot design, visual hierarchy |
| **Color** | Palette coherence, grading, saturation/contrast control |
| **Lighting** | Light direction and quality, shadow/highlight detail, mood |
| **Motion** | Dynamic fluency: temporal smoothness, no flicker/warping, believable movement |

Each dimension is scored **0–100** by each reviewer. The realm shows the
per-dimension averages and an **overall** score = mean of the four
dimension averages. Averages are computed in integer arithmetic scaled by
100 (8750 = 87.50), so rendering is exact and needs no floating point.

## How it works

| Function | Who | What it does |
| --- | --- | --- |
| `RegisterWork(title, contentHash, uri)` | anyone | Registers a work, returns its id. Hash must be 32–128 hex chars and unique realm-wide; `uri` is an optional http(s) viewing link. |
| `ReviewWork(id, composition, color, lighting, motion)` | anyone but the author | Records your four scores (each 0–100). One final review per reviewer per work. |
| `GetWork(id)` / `Scores(id)` / `HasReviewed(id, who)` / `WorkIDByHash(hash)` / `WorkCount()` | anyone | Read-only queries for frontends and other realms. `Scores` returns averages ×100. |
| `Render(path)` | gnoweb | `""` is the leaderboard (ranked by overall, ties by review count, then registration order; unreviewed works listed last); `"<id>"` is one work's page with its hash and every individual review. |

## Rules the realm enforces

- One registration per content hash — no re-registering or swapping a work.
- The author cannot review their own work.
- One review per reviewer per work; scores are final (no editing, no
  deleting a bad review).
- Every dimension score must be within 0–100.
- Titles/URIs are sanitized (newlines, `|`, backticks stripped) so a
  crafted title cannot break the leaderboard's Markdown.

## Run it locally

Prerequisite: the Gno toolchain, **v1.8.0**.

```sh
# Install the toolchain (precompiled binaries, per docs.gno.land)
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh
export PATH="$HOME/.gno/bin:$PATH"
gno version   # gno version: v1.8.0
```

> **GNOROOT note (v1.8.0 prebuilt binaries):** the release binaries have
> their `GNOROOT` baked to the CI path `/__w/gno/gno`, so `gno test` fails
> with `package strconv is not in std (/__w/gno/gno/gnovm/stdlibs/strconv)`
> on a clean machine. Point `GNOROOT` at a v1.8.0 source checkout to fix it:
>
> ```sh
> git clone --depth 1 --branch v1.8.0 https://github.com/gnolang/gno.git ~/gno-src
> export GNOROOT="$HOME/gno-src"
> ```

Then, from this directory:

```sh
gno fmt ./...
gno lint ./...   # clean
gno test ./...   # 5 tests: registration, review rules, averages, leaderboard, render
```

Local chain with the web UI (hot reload, pre-funded dev accounts, no
faucet needed):

```sh
gnodev .   # realm served at http://localhost:8888
```

## Deploy to Onyx testnet

The realm path contains the deployer's address, so deployment is a short
runbook: create a key, fund it from the faucet, rename the module, publish,
then seed demo works and reviews. Full commands with the exact flags — and
which steps only the account owner can do (wallet/mnemonic, faucet
hCaptcha, DoraHacks submission) — are in
[DEPLOY-CHECKLIST.md](DEPLOY-CHECKLIST.md). Test GNOT comes from
https://faucet.gno.land — no real funds are involved at any step.

## Demo outline (90 seconds)

1. Open the leaderboard `Render` page: three seeded works ranked by
   overall score, per-dimension columns visible.
2. Open the top work's page: content hash, author, per-dimension averages,
   and every individual review with reviewer addresses.
3. Show a rejected call: the author trying to review their own work, or a
   reviewer scoring twice — the realm panics, the leaderboard doesn't move.
4. Register a new work live (hash of a real clip), have a second account
   review it, refresh: it appears on the board with its scores.

## Design notes

- **No coin handling on purpose.** Attestation and scoring don't need
  escrow or prizes; leaving the banker out removes the entire
  payment-attack surface. The realm never touches user funds.
- **Core logic is chain-free.** All rules live in plain functions that take
  the caller as a string; the exported crossing functions only read the
  caller from the realm context (`cur.Previous().Address()`) and delegate.
  That is why the test suite can exercise permissions, duplicate-hash and
  duplicate-review rejection, averaging and ranking directly.
- **Integer averages.** Scores are averaged as integers ×100; no floats,
  no rounding surprises, identical results on every node.
- **State is boring on purpose:** one slice of works, one hash→id map,
  reviews stored inline per work. Easy to audit — which is the point of
  putting a quality record on-chain.

## License

MIT
